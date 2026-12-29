import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../listings/domain/seller_listing.dart' show ListingCondition;
import '../../domain/ai_identification.dart';
import '../widgets/ai_analysis_art.dart';
import '../widgets/ai_results_widgets.dart';
import '../widgets/ai_step_bar.dart';
import '../widgets/ai_top_bar.dart';
import 'photo_upload_screen.dart' show PartPhoto;

/// What the analysis does, in order.
enum AiAnalysisStep { images, identify, quality, details, catalogue }

/// Where the analysis is.
class AiAnalysisProgress {
  const AiAnalysisProgress({
    required this.value,
    required this.step,
    this.partName,
  });

  /// From 0 to 1.
  final double value;

  /// The step running now: those before it are done, those after it wait.
  /// Null once every step is done.
  final AiAnalysisStep? step;

  /// The part the analysis recognised, e.g. "Headlight". Null until then.
  final String? partName;
}

/// "AI Analysis in Progress". Only the view: it shows the [progress] it is
/// given and knows nothing about the analysis itself.
class AiAnalysisScreen extends StatelessWidget {
  const AiAnalysisScreen({
    super.key,
    required this.logo,
    required this.progress,
    this.image = const AssetImage('assets/images/ai_analysis/headlight.png'),
    this.photos = const [],
    this.onBack,
  });

  final Widget logo;
  final AiAnalysisProgress progress;

  /// The part inside the ring.
  final ImageProvider image;

  /// The seller's photos, the cover first.
  final List<PartPhoto> photos;

  /// Also behind "Cancel Analysis".
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AiColors.page,
        body: SafeArea(
          child: Column(
            children: [
              _content(
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                  child: AiTopBar(logo: logo, onBack: onBack),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    _content(
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                        child: AiStepBar(
                          AiAddStep.analysis,
                          progress: progress.value,
                        ),
                      ),
                    ),
                    _content(
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                        child: _heading(l10n),
                      ),
                    ),
                    _artwork(context),
                    const SizedBox(height: 6),
                    _content(
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          children: [
                            _percent(l10n),
                            const SizedBox(height: 16),
                            _steps(l10n),
                            const SizedBox(height: 16),
                            if (photos.isNotEmpty) ...[
                              _photos(l10n),
                              const SizedBox(height: 16),
                            ],
                            _wait(l10n),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onBack != null)
                _content(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
                    child: OutlinedButton(
                      onPressed: onBack,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: AiColors.violet,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: Text(
                        l10n.aiAnalysisCancel,
                        style: aiHeadingStyle.copyWith(fontSize: 16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Keeps a readable width on tablets.
  Widget _content(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: child,
    ),
  );

  Widget _heading(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const AiChipIcon(size: 50),
        const SizedBox(width: 13),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.aiAnalysisTitle,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: AppTypography.headingFont,
                      color: AiColors.navy,
                      fontSize: 28,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.aiAnalysisBody,
                style: const TextStyle(
                  color: AiColors.text,
                  fontSize: 16,
                  letterSpacing: -0.15,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _artwork(BuildContext context) {
    // Smaller on short phones, so the steps stay in view.
    final height = MediaQuery.sizeOf(context).height;
    final size = (height * 0.325).clamp(170.0, 300.0);
    return SizedBox(
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(child: AiWaves()),
          AiScanRing(size: size, value: progress.value, image: image),
        ],
      ),
    );
  }

  Widget _percent(AppLocalizations l10n) {
    final value = progress.value.clamp(0.0, 1.0);
    final percent = (value * 100).floor();
    return Semantics(
      label: '${l10n.aiAnalysisAnalyzing} $percent%',
      excludeSemantics: true,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
                children: [
                  TextSpan(
                    text: '${l10n.aiAnalysisAnalyzing} ',
                    style: const TextStyle(
                      color: AiColors.navy,
                      fontSize: 26,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  TextSpan(
                    text: '$percent%',
                    style: const TextStyle(
                      color: AiColors.violet,
                      fontSize: 32,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 14,
              color: AiColors.violet,
              backgroundColor: const Color(0xFFD6D3EC),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _steps(AppLocalizations l10n) {
    final current = progress.step?.index ?? AiAnalysisStep.values.length;
    final part = progress.partName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F5A00FF),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (final step in AiAnalysisStep.values)
            _StepRow(
              icon: switch (step) {
                AiAnalysisStep.images => Icons.image_outlined,
                AiAnalysisStep.identify => Icons.sell_outlined,
                AiAnalysisStep.quality => Icons.layers_outlined,
                AiAnalysisStep.details => Icons.verified_user_outlined,
                AiAnalysisStep.catalogue => Icons.directions_car_outlined,
              },
              label: switch (step) {
                AiAnalysisStep.images => l10n.aiAnalysisStepImages,
                AiAnalysisStep.identify =>
                  part == null
                      ? l10n.aiAnalysisStepIdentify
                      : l10n.aiAnalysisStepIdentified(part),
                AiAnalysisStep.quality => l10n.aiAnalysisStepQuality,
                AiAnalysisStep.details => l10n.aiAnalysisStepDetails,
                AiAnalysisStep.catalogue => l10n.aiAnalysisStepCatalogue,
              },
              state: step.index < current
                  ? _StepState.done
                  : step.index == current
                  ? _StepState.running
                  : _StepState.waiting,
              stateLabel: step.index < current
                  ? l10n.aiAnalysisDone
                  : step.index == current
                  ? l10n.aiAnalysisRunning
                  : l10n.aiAnalysisWaiting,
              // No line next to the highlighted row, as it has its own edge.
              divider: step.index + 1 < current,
            ),
        ],
      ),
    );
  }

  Widget _photos(AppLocalizations l10n) => AiCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        AiCardTitle(
          icon: Icons.photo_library_outlined,
          text: l10n.aiAnalysisPhotos(photos.length),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, photo) in photos.indexed)
              SizedBox.square(
                dimension: 76,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: ExcludeSemantics(child: AiPartPhoto(photo)),
                      ),
                    ),
                    if (index == 0)
                      Positioned(
                        left: 4,
                        right: 4,
                        bottom: 4,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.bottomLeft,
                          child: AiPill(
                            child: Text(
                              l10n.listingPhotoCover,
                              style: aiValueStyle.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _wait(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 11, 15, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE4FC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AiColors.violet,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiAnalysisWaitTitle,
                  style: const TextStyle(
                    fontFamily: AppTypography.headingFont,
                    color: AiColors.navy,
                    fontSize: 18,
                    letterSpacing: -0.15,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.aiAnalysisWaitBody,
                  style: const TextStyle(
                    color: AiColors.text,
                    fontSize: 15,
                    letterSpacing: -0.15,
                    height: 1.25,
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
}

enum _StepState { done, running, waiting }

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.icon,
    required this.label,
    required this.state,
    required this.stateLabel,
    required this.divider,
  });

  final IconData icon;
  final String label;
  final _StepState state;
  final String stateLabel;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final waiting = state == _StepState.waiting;

    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.fromLTRB(15, 3, 12, 3),
        decoration: BoxDecoration(
          color: state == _StepState.running
              ? const Color(0xFFE9E3FC)
              : Colors.transparent,
          borderRadius: divider ? null : BorderRadius.circular(9),
          border: divider
              ? const Border(bottom: BorderSide(color: Color(0xFFE9E7F3)))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: waiting ? AiColors.waiting : AiColors.violet,
              size: 25,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: waiting ? AiColors.waiting : AiColors.navy,
                  fontSize: 15.5,
                  letterSpacing: -0.15,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              label: stateLabel,
              child: switch (state) {
                _StepState.done => const CircleAvatar(
                  radius: 11,
                  backgroundColor: Color(0xFF079A0B),
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                _StepState.running => const DottedSpinner(size: 22),
                _StepState.waiting => const Icon(
                  Icons.schedule_rounded,
                  color: AiColors.waiting,
                  size: 23,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The screen with a simulated analysis, until the real one is connected:
/// fills up in [duration], then calls [onDone] with a sample answer. Nothing
/// is analysed.
///
/// To connect the real analysis, show [AiAnalysisScreen] with its progress
/// instead of this widget.
class SimulatedAiAnalysis extends StatefulWidget {
  const SimulatedAiAnalysis({
    super.key,
    required this.logo,
    required this.onDone,
    this.photos = const [],
    this.onBack,
    this.duration = const Duration(seconds: 8),
  });

  final Widget logo;
  final ValueChanged<AiIdentification> onDone;
  final List<PartPhoto> photos;
  final VoidCallback? onBack;
  final Duration duration;

  /// The mock-up's step for each point of the progress.
  static AiAnalysisStep? stepAt(double value) => switch (value) {
    < 0.2 => AiAnalysisStep.images,
    < 0.4 => AiAnalysisStep.identify,
    < 0.55 => AiAnalysisStep.quality,
    < 0.8 => AiAnalysisStep.details,
    < 1 => AiAnalysisStep.catalogue,
    _ => null,
  };

  /// The mock-up's part.
  static AiIdentification sampleIdentification(AppLocalizations l10n) =>
      AiIdentification(
        title: l10n.aiSampleTitle,
        partName: l10n.aiSamplePartName,
        category: l10n.aiSampleCategory,
        confidence: 0.98,
        brand: 'Toyota',
        brandLogo: 'assets/images/ai_analysis/toyota_logo.png',
        oemNumber: '81170-02E60',
        condition: ListingCondition.used,
        description: l10n.aiSampleDescription,
        categorySlug: 'headlights',
        price: const PriceSuggestion(
          lowestCents: 7700,
          averageCents: 9400,
          highestCents: 11000,
          suggestedCents: 9600,
          similarListings: 167,
        ),
        compatibility: VehicleCompatibility(
          partTitle: l10n.compatibilitySampleTitle,
          vehicles: const [
            CompatibleVehicle(
              make: 'Toyota',
              model: 'Vitz',
              yearFrom: 2010,
              yearTo: 2017,
              confidence: 0.99,
              imageAsset: 'assets/images/ai_analysis/car_hatchback.png',
            ),
            CompatibleVehicle(
              make: 'Toyota',
              model: 'Axio',
              yearFrom: 2006,
              yearTo: 2017,
              confidence: 0.98,
              imageAsset: 'assets/images/ai_analysis/car_sedan.png',
            ),
            CompatibleVehicle(
              make: 'Toyota',
              model: 'Corolla',
              yearFrom: 2007,
              yearTo: 2013,
              confidence: 0.97,
              imageAsset: 'assets/images/ai_analysis/car_sedan.png',
            ),
            CompatibleVehicle(
              make: 'Toyota',
              model: 'Yaris',
              yearFrom: 2006,
              yearTo: 2014,
              confidence: 0.96,
              imageAsset: 'assets/images/ai_analysis/car_hatchback.png',
            ),
          ],
        ),
      );

  @override
  State<SimulatedAiAnalysis> createState() => _SimulatedAiAnalysisState();
}

class _SimulatedAiAnalysisState extends State<SimulatedAiAnalysis>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    // Runs its full time even when the phone has animations turned off.
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (!mounted) return;
      widget.onDone(
        SimulatedAiAnalysis.sampleIdentification(AppLocalizations.of(context)),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // Full just before the end, so 100% can be read.
        final value = math.min(1.0, _controller.value / 0.92);
        return AiAnalysisScreen(
          logo: widget.logo,
          progress: AiAnalysisProgress(
            value: value,
            step: SimulatedAiAnalysis.stepAt(value),
            partName: value < 0.4 ? null : l10n.aiAnalysisSamplePart,
          ),
          photos: widget.photos,
          onBack: widget.onBack,
        );
      },
    );
  }
}
