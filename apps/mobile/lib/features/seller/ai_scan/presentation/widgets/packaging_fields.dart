import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../domain/part_packaging.dart';
import 'ai_analysis_art.dart';
import 'ai_results_widgets.dart';

const _assets = 'assets/images/packaging/';
const _cmPerInch = 2.54;

/// The size, weight and packing of the parcel, a card each. All of it is
/// optional. Belongs in a [Form], which checks what is typed.
class PackagingFields extends StatefulWidget {
  const PackagingFields({
    super.key,
    required this.initial,
    required this.onChanged,
    this.roomy = false,
  });

  final PartPackaging initial;
  final ValueChanged<PartPackaging> onChanged;

  /// More space around everything, as on the form for adding by hand.
  final bool roomy;

  @override
  State<PackagingFields> createState() => _PackagingFieldsState();
}

class _PackagingFieldsState extends State<PackagingFields> {
  late var _length = widget.initial.lengthCm;
  late var _width = widget.initial.widthCm;
  late var _height = widget.initial.heightCm;
  late var _weight = widget.initial.weightKg;
  late var _inches = widget.initial.inInches;
  late final _options = {...widget.initial.options};
  late final _notes = TextEditingController(text: widget.initial.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  double _space(double compact, double roomy) => widget.roomy ? roomy : compact;

  void _changed() => widget.onChanged(
    PartPackaging(
      lengthCm: _length,
      widthCm: _width,
      heightCm: _height,
      weightKg: _weight,
      options: {..._options},
      notes: _notes.text.trim(),
      inInches: _inches,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      spacing: _space(10, 16),
      children: [_sizes(l10n), _weightCard(l10n), _handling(l10n)],
    );
  }

  // ---- size and weight

  Widget _sizes(AppLocalizations l10n) {
    final unit = _inches ? l10n.packagingInch : l10n.packagingCm;
    final factor = _inches ? _cmPerInch : 1.0;
    Widget tile(
      String art,
      double artSize,
      String label,
      double? cm,
      ValueChanged<double?> onChanged,
    ) => Expanded(
      child: _Outlined(
        padding: widget.roomy
            ? const EdgeInsets.fromLTRB(7, 11, 7, 8)
            : const EdgeInsets.fromLTRB(5, 6, 5, 5),
        child: Column(
          children: [
            SizedBox(
              height: 20 * MediaQuery.textScalerOf(context).scale(1),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  spacing: 7,
                  children: [
                    _Art(art, size: artSize),
                    _Label(label),
                  ],
                ),
              ),
            ),
            SizedBox(height: _space(5, 10)),
            _MeasureField(
              padding: _space(8, 12),
              label: label,
              unit: unit,
              value: cm == null ? null : cm / factor,
              decimals: 1,
              max: maxPackageSideCm / factor,
              onChanged: (value) =>
                  onChanged(value == null ? null : value * factor),
            ),
          ],
        ),
      ),
    );

    return AiCard(
      padding: _space(10, 14),
      child: Column(
        children: [
          _CardHeading(
            art: 'dimensions',
            title: l10n.packagingDimensions,
            optional: true,
            body: l10n.packagingDimensionsBody,
            info: l10n.packagingDimensionsInfo,
            trailing: _UnitSwitch(
              inches: _inches,
              onChanged: (inches) {
                setState(() => _inches = inches);
                _changed();
              },
            ),
          ),
          SizedBox(height: _space(10, 18)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              tile('length', 15, l10n.packagingLength, _length, (value) {
                _length = value;
                _changed();
              }),
              tile('width', 8, l10n.packagingWidth, _width, (value) {
                _width = value;
                _changed();
              }),
              tile('height', 16, l10n.packagingHeight, _height, (value) {
                _height = value;
                _changed();
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weightCard(AppLocalizations l10n) => AiCard(
    padding: _space(10, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardHeading(
          art: 'weight',
          title: l10n.packagingWeightTitle,
          optional: true,
          body: l10n.packagingWeightBody,
        ),
        SizedBox(height: _space(8, 16)),
        _Outlined(
          padding: EdgeInsets.fromLTRB(_space(9, 12), 2, 6, 2),
          child: Row(
            children: [
              const _Art('scale', size: 14),
              const SizedBox(width: 8),
              _Label(l10n.packagingWeight),
              const SizedBox(width: 12),
              Expanded(
                child: _MeasureField(
                  padding: _space(8, 13),
                  label: l10n.packagingWeight,
                  unit: l10n.packagingKg,
                  value: _weight,
                  decimals: 2,
                  max: maxPackageWeightKg,
                  outlined: false,
                  textAlign: TextAlign.start,
                  onChanged: (value) {
                    _weight = value;
                    _changed();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ---- packing

  Widget _handling(AppLocalizations l10n) {
    Widget option(PackingOption option, String art, String title, String body) {
      final selected = _options.contains(option);
      return Expanded(
        child: _PackingTile(
          art: art,
          title: title,
          body: body,
          selected: selected,
          onTap: () {
            setState(
              () => selected ? _options.remove(option) : _options.add(option),
            );
            _changed();
          },
        ),
      );
    }

    return AiCard(
      padding: _space(10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(
            art: 'handling',
            title: l10n.packagingHandling,
            body: l10n.packagingHandlingBody,
          ),
          SizedBox(height: _space(10, 18)),
          Row(
            spacing: _space(7, 9),
            children: [
              option(
                PackingOption.standard,
                'standard',
                l10n.packagingStandard,
                l10n.packagingStandardBody,
              ),
              option(
                PackingOption.fragile,
                'fragile',
                l10n.packagingFragile,
                l10n.packagingFragileBody,
              ),
              option(
                PackingOption.water,
                'water',
                l10n.packagingWater,
                l10n.packagingWaterBody,
              ),
            ],
          ),
          Divider(height: _space(13, 36), color: AiColors.line),
          Row(
            children: [
              const SizedBox(width: 4),
              const _Art('notes', size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: l10n.packagingNotes,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    children: [
                      TextSpan(
                        text: ' ${l10n.packagingOptional}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  style: aiValueStyle,
                ),
              ),
            ],
          ),
          SizedBox(height: _space(6, 12)),
          Padding(
            padding: EdgeInsetsDirectional.only(start: _space(24, 0)),
            child: TextField(
              controller: _notes,
              onChanged: (_) => _changed(),
              minLines: 2,
              maxLines: 5,
              maxLength: maxPackagingNotes,
              textCapitalization: TextCapitalization.sentences,
              style: _fieldStyle.copyWith(fontSize: 14, height: 1.3),
              decoration: _fieldDecoration(
                hint: l10n.packagingNotesHint,
                padding: EdgeInsets.all(_space(9, 13)),
              ),
              buildCounter:
                  (
                    context, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => Text(
                    '$currentLength / $maxLength',
                    style: aiValueStyle.copyWith(
                      color: AiColors.text,
                      fontSize: 13,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

const _fieldStyle = TextStyle(
  color: AiColors.navy,
  fontSize: 15.5,
  letterSpacing: -0.2,
  fontWeight: FontWeight.w500,
);

InputDecoration _fieldDecoration({
  String? hint,
  required EdgeInsets padding,
  bool outlined = true,
}) {
  InputBorder border(Color color) => outlined
      ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color),
        )
      : InputBorder.none;
  return InputDecoration(
    isDense: true,
    filled: false,
    contentPadding: padding,
    hintText: hint,
    hintMaxLines: 3,
    hintStyle: _fieldStyle.copyWith(
      color: AiColors.waiting.withValues(alpha: 0.6),
      fontSize: 14,
    ),
    errorMaxLines: 3,
    errorStyle: const TextStyle(fontSize: 11.5, height: 1.15),
    border: border(AiColors.line),
    enabledBorder: border(AiColors.line),
    focusedBorder: border(AiColors.violet),
    errorBorder: border(const Color(0xFFDC2626)),
    focusedErrorBorder: border(const Color(0xFFDC2626)),
  );
}

/// One of the pictures, in the mock-up's violet.
class _Art extends StatelessWidget {
  const _Art(this.name, {required this.size});

  final String name;

  /// Its height.
  final double size;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: Image.asset('$_assets$name.png', height: size));
}

class _Outlined extends StatelessWidget {
  const _Outlined({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: AiColors.line, width: 1.2),
    ),
    child: child,
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // The field says it.
    child: Text(
      text,
      style: aiValueStyle.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700),
    ),
  );
}

/// The top of a card: a picture, the title and a line below it.
class _CardHeading extends StatelessWidget {
  const _CardHeading({
    required this.art,
    required this.title,
    required this.body,
    this.optional = false,
    this.info,
    this.trailing,
  });

  final String art;
  final String title;
  final String body;

  /// Says so after the title.
  final bool optional;

  /// Behind an "i" after the title.
  final String? info;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _content(
      AppLocalizations.of(context),
      // Large text on a small phone leaves no room beside the title.
      trailingBelow:
          constraints.maxWidth < MediaQuery.textScalerOf(context).scale(240),
    ),
  );

  Widget _content(AppLocalizations l10n, {required bool trailingBelow}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(width: 28, child: Center(child: _Art(art, size: 25))),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text.rich(
                      TextSpan(
                        text: title,
                        children: [
                          if (optional)
                            TextSpan(
                              text: ' ${l10n.packagingOptional}',
                              style: const TextStyle(
                                color: AiColors.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                      style: aiHeadingStyle.copyWith(fontSize: 17, height: 1.2),
                    ),
                  ),
                ),
                if (info case final info?) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: info,
                    triggerMode: TooltipTriggerMode.tap,
                    showDuration: const Duration(seconds: 5),
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: AiColors.text,
                      size: 19,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Text(
              body,
              style: aiValueStyle.copyWith(color: AiColors.text, fontSize: 13),
            ),
            if (trailingBelow && trailing != null) ...[
              const SizedBox(height: 6),
              trailing!,
            ],
          ],
        ),
      ),
      if (!trailingBelow && trailing != null) ...[
        const SizedBox(width: 6),
        trailing!,
      ],
    ],
  );
}

/// "cm | inch".
class _UnitSwitch extends StatelessWidget {
  const _UnitSwitch({required this.inches, required this.onChanged});

  final bool inches;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget side(String text, bool value) {
      final selected = inches == value;
      return Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(value),
          child: Container(
            constraints: const BoxConstraints(minWidth: 42, minHeight: 28),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AiColors.violet : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              text,
              style: aiValueStyle.copyWith(
                color: selected ? Colors.white : AiColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AiColors.lavender,
        borderRadius: BorderRadius.circular(16),
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IntrinsicWidth(child: side(l10n.packagingCm, false)),
            IntrinsicWidth(child: side(l10n.packagingInch, true)),
          ],
        ),
      ),
    );
  }
}

/// A number with its unit, "56.0 cm"; only the number while it is typed.
class _MeasureField extends StatefulWidget {
  const _MeasureField({
    required this.label,
    required this.unit,
    required this.value,
    required this.decimals,
    required this.max,
    required this.onChanged,
    this.outlined = true,
    this.textAlign = TextAlign.center,
    this.padding = 8,
  });

  final String label;
  final String unit;
  final double? value;
  final int decimals;

  /// In [unit].
  final double max;

  /// Null when it isn't a size or weight.
  final ValueChanged<double?> onChanged;
  final bool outlined;
  final TextAlign textAlign;

  /// Above and below the number.
  final double padding;

  @override
  State<_MeasureField> createState() => _MeasureFieldState();
}

class _MeasureFieldState extends State<_MeasureField> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  /// As last typed, or as given when the unit changes.
  late double? _value = widget.value;

  double? _allowed(double? value) =>
      value != null && value <= widget.max ? value : null;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_show);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _show();
  }

  @override
  void didUpdateWidget(_MeasureField old) {
    super.didUpdateWidget(old);
    if (old.unit != widget.unit) {
      _value = widget.value;
      // Not while the form is being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show();
      });
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _show() {
    final value = _value;
    // What can't be read stays, for the seller to correct.
    if (value == null) return;
    var text = value.toStringAsFixed(widget.decimals);
    if (Localizations.localeOf(context).languageCode == 'fr') {
      text = text.replaceAll('.', ',');
    }
    if (!_focus.hasFocus) text = '$text ${widget.unit}';
    if (text == _text.text) return;
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: 0, extentOffset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: TextFormField(
      controller: _text,
      focusNode: _focus,
      textAlign: widget.textAlign,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
        LengthLimitingTextInputFormatter(7),
      ],
      style: _fieldStyle,
      decoration: _fieldDecoration(
        hint: '0 ${widget.unit}',
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: widget.padding),
        outlined: widget.outlined,
      ),
      onChanged: (text) =>
          widget.onChanged(_value = _allowed(parseMeasure(text))),
      validator: (_) {
        // Every size may be left out; what is typed must be right.
        if (_value != null || _text.text.trim().isEmpty) return null;
        final l10n = AppLocalizations.of(context);
        return parseMeasure(_text.text) == null
            ? l10n.packagingInvalid
            : l10n.packagingTooLarge;
      },
    ),
  );
}

class _PackingTile extends StatelessWidget {
  const _PackingTile({
    required this.art,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final String art;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // One line each: shrinks in a narrow tile instead of wrapping.
    // Its height stays, so the three tiles are as tall as each other.
    Widget line(String text, TextStyle style) => SizedBox(
      height: MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.35,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, style: style),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: selected,
        child: Stack(
          children: [
            Material(
              color: selected ? AiColors.lavender : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
                side: BorderSide(
                  color: selected ? AiColors.violet : AiColors.line,
                  width: 1.2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        _Art(art, size: 28),
                        const SizedBox(height: 9),
                        line(
                          title,
                          aiValueStyle.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        line(
                          body,
                          aiValueStyle.copyWith(
                            color: AiColors.text,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (selected)
              // Clear of the border, all around.
              const Positioned(
                top: 6,
                right: 6,
                child: IgnorePointer(
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: AiColors.violet,
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
