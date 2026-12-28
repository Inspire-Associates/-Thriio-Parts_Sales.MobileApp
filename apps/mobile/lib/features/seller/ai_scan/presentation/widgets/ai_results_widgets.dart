import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../screens/photo_upload_screen.dart' show PartPhoto;
import 'ai_analysis_art.dart';
import 'photo_file_image.dart';

/// Shared by the screens that show what the AI found.

const aiHeadingStyle = TextStyle(
  fontFamily: AppTypography.headingFont,
  color: AiColors.navy,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.4,
);

/// Labels and values. The labels are bolder.
const aiValueStyle = TextStyle(
  color: AiColors.navy,
  fontSize: 14.5,
  height: 1.2,
  letterSpacing: -0.2,
  fontWeight: FontWeight.w500,
);

/// Before the title while the details are fields.
const aiEditIcon = Icon(Icons.edit_outlined, color: AiColors.violet, size: 44);

/// The page: top bar, header with its picture, cards, and the two buttons.
class AiResultsFrame extends StatelessWidget {
  const AiResultsFrame({
    super.key,
    required this.topBar,
    required this.icon,
    required this.title,
    required this.body,
    required this.cards,
    required this.editLabel,
    required this.useLabel,
    required this.onEdit,
    required this.onUse,
    this.art = const Image(
      image: AssetImage('assets/images/ai_analysis/robot.png'),
      width: 182,
    ),
    this.titleAboveArt = false,
    this.editIcon = Icons.edit_outlined,
  });

  final Widget topBar;
  final Widget icon;
  final String title;
  final String body;
  final List<Widget> cards;
  final String editLabel;
  final String useLabel;
  final VoidCallback onEdit;
  final VoidCallback onUse;

  /// At the end of the header; the robot unless told otherwise.
  final Widget art;

  /// Low [art]: the title may use the full width above it.
  final bool titleAboveArt;

  /// On the first button.
  final IconData editIcon;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFFCFBFF),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                    child: topBar,
                  ),
                  Expanded(
                    // Not a lazy list: fields out of sight must exist too, to
                    // scroll to them and to save them.
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            child: Column(spacing: 10, children: cards),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buttons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    // The picture stands on the card below, behind the end of the text.
    return Stack(
      children: [
        Positioned(right: 0, bottom: 0, child: ExcludeSemantics(child: art)),
        Padding(
          padding: EdgeInsets.fromLTRB(14, 8, titleAboveArt ? 14 : 98, 20),
          child: Row(
            children: [
              icon,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: aiHeadingStyle.copyWith(
                          fontSize: 23,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: EdgeInsets.only(right: titleAboveArt ? 84 : 0),
                      child: Text(
                        body,
                        style: const TextStyle(
                          color: AiColors.text,
                          fontSize: 14.5,
                          height: 1.25,
                          letterSpacing: -0.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buttons() {
    Widget label(IconData icon, String text, Color color) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 7),
          Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppTypography.headingFont,
              color: color,
              fontSize: 16,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(11),
    );
    const padding = EdgeInsets.symmetric(horizontal: 8);

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 9, 12),
      child: Row(
        children: [
          Expanded(
            flex: 168,
            child: OutlinedButton(
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                padding: padding,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AiColors.violet, width: 1.2),
                shape: shape,
              ),
              child: label(editIcon, editLabel, AiColors.navy),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            flex: 197,
            child: FilledButton(
              onPressed: onUse,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                padding: padding,
                backgroundColor: const Color(0xFF4A00EE),
                shape: shape,
              ),
              child: label(Icons.check_rounded, useLabel, Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class AiCard extends StatelessWidget {
  const AiCard({super.key, required this.child, this.padding = 10});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1F5A00FF),
          blurRadius: 9,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

/// Brings the card with [key] into view once it is laid out: its values just
/// became fields, or the other way round. The page's top when the card
/// already shows well from there, unless [always].
void showAiCard(GlobalKey key, {bool always = false}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final card = key.currentContext;
    if (card == null) return;
    final page = Scrollable.of(card).position;
    final box = card.findRenderObject()!;
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    page.animateTo(
      !always && top < page.viewportDimension * 0.6
          ? 0
          : top.clamp(0, page.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  });
}

/// Whether to leave the fields although changes would be lost.
Future<bool> confirmAiDiscard(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.listingDiscardTitle),
      content: Text(l10n.aiEditDiscard),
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
  return leave ?? false;
}

/// Beside the photo: the part and its category.
class AiPartSummary extends StatelessWidget {
  const AiPartSummary({
    super.key,
    required this.title,
    required this.category,
    this.confidence,
  });

  final String title;
  final String category;

  /// Null while editing: the details are then the seller's to change.
  final double? confidence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final confidence = this.confidence;
    final pillText = aiValueStyle.copyWith(
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiPill(
          color: AiColors.greenSoft,
          icon: confidence == null
              ? const Icon(Icons.auto_awesome, color: AiColors.green, size: 19)
              : const AiCheck(),
          child: Text(
            confidence == null
                ? l10n.aiEditGenerated
                : l10n.aiResultsIdentified,
            style: pillText.copyWith(
              color: AiColors.green,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          // "(Left Side)" goes on its own line.
          title.replaceFirst(' (', '\n('),
          style: aiHeadingStyle.copyWith(fontSize: 22, height: 1.12),
        ),
        const SizedBox(height: 9),
        AiPill(
          icon: const Icon(
            Icons.category_outlined,
            color: AiColors.violet,
            size: 20,
          ),
          child: Text(category, style: pillText),
        ),
        if (confidence != null) ...[
          const SizedBox(height: 8),
          AiPill(
            icon: const Icon(
              Icons.my_location_rounded,
              color: AiColors.violet,
              size: 19,
            ),
            child: Text.rich(
              TextSpan(
                text: '${l10n.aiResultsConfidence} ',
                children: [
                  TextSpan(
                    text: '${(confidence.clamp(0.0, 1.0) * 100).round()}%',
                    style: const TextStyle(color: AiColors.green, fontSize: 15),
                  ),
                ],
              ),
              style: pillText.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// An icon and a heading at the top of a card.
class AiCardTitle extends StatelessWidget {
  const AiCardTitle({
    super.key,
    required this.icon,
    required this.text,
    this.fontSize = 18,
    this.color = AiColors.navy,
    this.trailing,
  });

  final IconData icon;
  final String text;
  final double fontSize;
  final Color color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox(width: 4),
      Icon(icon, color: AiColors.violet, size: 26),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: aiHeadingStyle.copyWith(fontSize: fontSize, color: color),
        ),
      ),
      ?trailing,
    ],
  );
}

class AiPill extends StatelessWidget {
  const AiPill({
    super.key,
    this.color = AiColors.lavender,
    this.icon,
    required this.child,
  });

  final Color color;
  final Widget? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 4.5, 10, 4.5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon case final icon?) ...[icon, const SizedBox(width: 6)],
        Flexible(child: child),
      ],
    ),
  );
}

/// "OEM: 81170-02E60" after a barcode.
class AiOemPill extends StatelessWidget {
  const AiOemPill(this.number, {super.key});

  final String number;

  @override
  Widget build(BuildContext context) => AiPill(
    icon: const Icon(CupertinoIcons.barcode, color: AiColors.violet, size: 20),
    child: Text.rich(
      TextSpan(
        text: '${AppLocalizations.of(context).compatibilityOem} ',
        children: [
          TextSpan(
            text: number,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      style: aiValueStyle,
    ),
  );
}

class AiCheck extends StatelessWidget {
  const AiCheck({super.key, this.radius = 9.5});

  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: AiColors.check,
    child: Icon(Icons.check_rounded, color: Colors.white, size: radius * 1.5),
  );
}

/// The brand, with its logo when there is one.
class AiBrand extends StatelessWidget {
  const AiBrand({super.key, required this.name, this.logo});

  final String name;
  final String? logo;

  @override
  Widget build(BuildContext context) {
    final logo = this.logo;
    if (logo == null) return Text(name, style: aiValueStyle);
    return Row(
      children: [
        ExcludeSemantics(child: Image.asset(logo, height: 23)),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            name.toUpperCase(),
            style: aiValueStyle.copyWith(
              color: const Color(0xFFD4131C),
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

/// The lavender note above the buttons.
class AiNote extends StatelessWidget {
  const AiNote({super.key, this.title, required this.body});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
    decoration: BoxDecoration(
      color: AiColors.lavender,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          color: AiColors.violet,
          size: 28,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title case final title?) ...[
                Text(
                  title,
                  style: aiHeadingStyle.copyWith(fontSize: 16.5, height: 1.25),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                body,
                style: const TextStyle(
                  color: AiColors.text,
                  fontSize: 14,
                  height: 1.25,
                  letterSpacing: -0.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The seller's photos as small squares.
class AiPhotoStrip extends StatelessWidget {
  const AiPhotoStrip(this.photos, {super.key, this.size = 36});

  final List<PartPhoto> photos;
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 5,
    runSpacing: 5,
    children: [
      for (final photo in photos)
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox.square(dimension: size, child: AiPartPhoto(photo)),
        ),
    ],
  );
}

/// One of the seller's photos, filling its space.
class AiPartPhoto extends StatelessWidget {
  const AiPartPhoto(this.photo, {super.key});

  final PartPhoto photo;

  @override
  Widget build(BuildContext context) => switch (photo) {
    PartPhoto(:final file?) => PhotoFileImage(file: file),
    PartPhoto(:final demoAsset?) => Image.asset(
      'assets/images/photo_upload/$demoAsset',
      fit: BoxFit.cover,
    ),
    _ => const Icon(Icons.image_outlined, color: AiColors.violet),
  };
}
