import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../ai_scan/presentation/add_part_tab.dart';
import '../../../ai_scan/presentation/screens/photo_upload_screen.dart'
    show PartPhoto;
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../ai_add_part_flow.dart';
import 'new_listing_screen.dart';
import 'part_photo_review_screen.dart';

/// The "+": two ways to add a part, as tabs. "AI mode" takes the photos and
/// fills in the rest; "Manual" is the listing form. Both keep what was put in
/// when the seller switches. Pops an [AddPartEnd] once the part is saved.
class AddPartScreen extends StatefulWidget {
  const AddPartScreen({super.key, required this.logo});

  final Widget logo;

  @override
  State<AddPartScreen> createState() => _AddPartScreenState();
}

class _AddPartScreenState extends State<AddPartScreen> {
  final _keys = [GlobalKey(), GlobalKey()];
  var _index = 0;

  /// The form is only built, and its lists loaded, once it is opened.
  var _manualOpened = false;

  Iterable<AddPartTab> get _tabs =>
      _keys.map((key) => key.currentState).whereType<AddPartTab>();

  bool get _busy => _tabs.any((tab) => tab.busy);

  void _select(int index) {
    // Its result would otherwise take over the other tab.
    if (index == _index || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _index = index;
      if (index == 1) _manualOpened = true;
    });
  }

  Future<void> _back() async {
    if (_busy) return;
    final current = _keys[_index].currentState;
    if (current is AddPartTab && (current as AddPartTab).stepBack()) return;
    if (_tabs.any((tab) => tab.unsaved)) {
      final l10n = AppLocalizations.of(context);
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.listingDiscardTitle),
          content: Text(l10n.addPartDiscardBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.listingKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.listingDiscard),
            ),
          ],
        ),
      );
      if (!(leave ?? false) || !mounted) return;
    }
    context.pop();
  }

  /// The AI steps open on top, so going back from them finds the photos here.
  Future<void> _analyse(List<PartPhoto> photos) async {
    final end = await addPartFromPhotos(context, photos);
    if (end != null && mounted) context.pop(end);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      // The tabs block the pop when there is something to lose, or a step to
      // go back to.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: SellerColors.page,
          body: SafeArea(
            child: Column(
              children: [
                Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                      child: Column(
                        spacing: 12,
                        children: [
                          AiTopBar(logo: widget.logo, onBack: _back),
                          _ModeTabs(
                            index: _index,
                            onSelect: _select,
                            tabs: [
                              (Icons.auto_awesome_rounded, l10n.addPartAiTab),
                              (Icons.edit_note_rounded, l10n.addPartManualTab),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _index,
                    sizing: StackFit.expand,
                    children: [
                      PartPhotoReviewScreen(
                        logo: widget.logo,
                        initialPhotos: const [],
                        confirmLeave: true,
                        tabKey: _keys[0],
                        onPhotos: _analyse,
                      ),
                      if (_manualOpened)
                        NewListingScreen(
                          key: _keys[1],
                          onListed: (id) => context.pop<AddPartEnd>((
                            listingId: id,
                            found: null,
                          )),
                        )
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two halves of one pill; the chosen one is filled.
class _ModeTabs extends StatelessWidget {
  const _ModeTabs({
    required this.index,
    required this.tabs,
    required this.onSelect,
  });

  final int index;
  final List<(IconData, String)> tabs;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SellerColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SellerColors.fieldBorder),
      ),
      child: Row(
        children: [
          for (final (i, (icon, label)) in tabs.indexed)
            Expanded(child: _tab(icon, label, i)),
        ],
      ),
    );
  }

  Widget _tab(IconData icon, String label, int i) {
    final selected = i == index;
    final color = selected ? Colors.white : SellerColors.text;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            gradient: selected ? SellerColors.button : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () => onSelect(i),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(icon, color: color, size: 22),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
