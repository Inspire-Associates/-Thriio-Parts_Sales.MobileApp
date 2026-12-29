import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'
    show ImagePicker, ImageSource, XFile;

import '../widgets/photo_file_image.dart';

/// The five guided angles. The first five photos fill these slots; any
/// further photos are extras, up to the screen's [CapturePartPhotosScreen.maxPhotos].
enum PartPhotoAngle { main, back, side, top, closeUp }

class CapturePartPhotosScreen extends StatefulWidget {
  const CapturePartPhotosScreen({
    super.key,
    required this.logo,
    required this.onContinue,
    this.initialPhotos = const [],
    this.maxPhotos = 10,
    this.preview = false,
  });
  final Widget logo;

  /// Called when the seller taps Continue. The first five places are the
  /// guided angles, null when no photo was taken; the rest are extras.
  final Future<void> Function(List<XFile?>) onContinue;

  /// Photos already taken (for example, the photos of a listing being edited),
  /// placed like the ones [onContinue] gets.
  final List<XFile?> initialPhotos;

  /// Most photos the screen returns.
  final int maxPhotos;
  final bool preview;
  @override
  State<CapturePartPhotosScreen> createState() =>
      _CapturePartPhotosScreenState();
}

class _CapturePartPhotosScreenState extends State<CapturePartPhotosScreen>
    with WidgetsBindingObserver {
  static const bg = Color(0xFF0B0C14);
  static const purple = Color(0xFF8270F5);
  static const panel = Color(0xFF211E31);
  static const asset = 'assets/images/part_capture/';
  static const angleCount = 5;
  static const double _slotWidth = 72;

  /// Slots 0-4 are the guided angles and may be empty (null). Slots after
  /// them hold extra photos. A trailing empty slot is the "add" tile.
  late final List<XFile?> shots;
  final picker = ImagePicker();
  CameraController? camera;
  List<CameraDescription> cameras = [];
  int cameraIndex = 0, index = 0;
  bool grid = true, busy = false, active = true;
  int generation = 0;
  FlashMode flash = FlashMode.off;
  String? error;
  bool get demo => kDebugMode && widget.preview;
  bool get fr => Localizations.localeOf(context).languageCode == 'fr';
  String tr(String en, String french) => fr ? french : en;
  String label(int i) => (fr
      ? ['Principale', 'Arrière', 'Côté', 'Dessus', 'Gros plan']
      : ['Main', 'Back', 'Side', 'Top', 'Close-up'])[i];

  int get count => shots.whereType<XFile>().length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initial = widget.initialPhotos.take(widget.maxPhotos).toList();
    shots = [
      for (var i = 0; i < angleCount; i++)
        i < initial.length ? initial[i] : null,
      for (var i = angleCount; i < initial.length; i++) initial[i],
    ];
    _tidy();
    index = _nextFree();
    if (!demo) {
      _open();
      _recoverLostPhotos();
    }
  }

  /// Keeps the slots in shape: no empty extras, and one empty "add" slot at
  /// the end while there is room for more photos.
  void _tidy() {
    while (shots.length > angleCount && shots.last == null) {
      shots.removeLast();
    }
    if (shots.length < widget.maxPhotos && shots.last != null) {
      shots.add(null);
    }
    index = index.clamp(0, shots.length - 1);
  }

  /// The first empty slot, or the last slot when everything is full.
  int _nextFree() {
    final free = shots.indexOf(null);
    return free >= 0 ? free : shots.length - 1;
  }

  void _place(XFile file, int at) {
    shots[at] = file;
    _tidy();
    index = _nextFree();
  }

  Future<void> _open() async {
    final ticket = ++generation;
    final old = camera;
    camera = null;
    if (mounted) setState(() => error = null);
    CameraController? next;
    try {
      await old?.dispose();
      cameras = await availableCameras();
      if (!mounted || !active || ticket != generation) return;
      if (cameras.isEmpty) throw StateError('No camera');
      cameraIndex %= cameras.length;
      next = CameraController(
        cameras[cameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );
      await next.initialize();
      if (!mounted || !active || ticket != generation) {
        await next.dispose();
        return;
      }
      setState(() {
        camera = next;
        flash = FlashMode.off;
      });
    } catch (_) {
      await next?.dispose();
      if (mounted && active && ticket == generation) {
        setState(() => error = 'camera');
      }
    }
  }

  /// Android can end the app while the gallery is open; the photos picked
  /// meanwhile are handed back here. They fill the first empty slots.
  Future<void> _recoverLostPhotos() async {
    if (!Platform.isAndroid) return;
    final response = await picker.retrieveLostData();
    final recovered = response.files;
    if (response.isEmpty || recovered == null || !mounted) return;
    setState(() {
      for (final file in recovered) {
        final free = shots.indexOf(null);
        if (free >= 0) {
          shots[free] = file;
        } else if (shots.length < widget.maxPhotos) {
          shots.add(file);
        }
      }
      _tidy();
      index = _nextFree();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (demo) return;
    if (state == AppLifecycleState.resumed) {
      active = true;
      _open();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      active = false;
      generation++;
      final old = camera;
      camera = null;
      old?.dispose();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    generation++;
    active = false;
    camera?.dispose();
    super.dispose();
  }

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> capture({bool gallery = false}) async {
    if (busy || demo) {
      if (demo) message(tr('Preview only', 'Aperçu uniquement'));
      return;
    }
    final target = index;
    setState(() => busy = true);
    try {
      XFile? file;
      if (gallery) {
        file = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 85,
        );
      } else {
        final c = camera;
        if (c == null || !c.value.isInitialized) {
          throw StateError('Camera unavailable');
        }
        file = await c.takePicture();
      }
      if (!mounted || file == null) return;
      setState(() => _place(file!, target));
    } catch (_) {
      message(
        tr(
          'Could not capture photo. Try again.',
          'Impossible de prendre la photo. Réessayez.',
        ),
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void remove(int i) {
    setState(() {
      if (i < angleCount) {
        shots[i] = null;
      } else {
        shots.removeAt(i);
      }
      _tidy();
    });
  }

  Future<void> toggleFlash() async {
    final c = camera;
    if (busy || c == null) return;
    final next = flash == FlashMode.off
        ? FlashMode.auto
        : flash == FlashMode.auto
        ? FlashMode.always
        : FlashMode.off;
    try {
      await c.setFlashMode(next);
      if (mounted && camera == c) setState(() => flash = next);
    } catch (_) {
      message(tr('Flash unavailable', 'Flash indisponible'));
    }
  }

  Future<void> finish() async {
    if (busy || demo || count == 0) return;
    setState(() => busy = true);
    try {
      final last = shots.lastIndexWhere((shot) => shot != null);
      await widget.onContinue(List.unmodifiable(shots.take(last + 1)));
    } catch (_) {
      message(
        tr(
          'Unable to continue. Try again.',
          'Impossible de continuer. Réessayez.',
        ),
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String slotTitle(int i) => i < angleCount
      ? '${label(i)} ${tr('View', 'Vue')} (${i + 1}/$angleCount)'
      : '${tr('Extra photo', 'Photo supplémentaire')} ${i - angleCount + 1}';

  Widget control(IconData icon, String tooltip, VoidCallback? action) =>
      IconButton(
        tooltip: tooltip,
        onPressed: action,
        icon: Icon(icon, color: Colors.white),
        style: IconButton.styleFrom(
          backgroundColor: panel,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFF49465B)),
          ),
        ),
      );

  Widget liveView() {
    final file = shots[index];
    if (file != null) {
      return PhotoFileImage(file: file, fit: BoxFit.cover);
    }
    if (demo) {
      return Image.asset('${asset}headlight_preview.png', fit: BoxFit.cover);
    }
    final c = camera;
    if (c != null && c.value.isInitialized) {
      return LayoutBuilder(
        builder: (_, b) {
          final size = c.value.previewSize!;
          final portrait =
              MediaQuery.orientationOf(context) == Orientation.portrait;
          return ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: portrait ? size.height : size.width,
                height: portrait ? size.width : size.height,
                child: CameraPreview(c),
              ),
            ),
          );
        },
      );
    }
    return Center(
      child: error == null
          ? const CircularProgressIndicator(color: purple)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr(
                    'Camera unavailable. Check permissions.',
                    'Caméra indisponible. Vérifiez les autorisations.',
                  ),
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: _open,
                  child: Text(tr('Retry', 'Réessayer')),
                ),
                TextButton(
                  onPressed: () => capture(gallery: true),
                  child: Text(
                    tr('Choose from gallery', 'Choisir dans la galerie'),
                  ),
                ),
              ],
            ),
    );
  }

  Widget slot(int i) {
    final file = shots[i];
    final sample = demo && i == 0;
    final isAdd = file == null && i >= angleCount;
    final caption = i < angleCount
        ? label(i)
        : (isAdd ? tr('Add', 'Ajouter') : '${i - angleCount + 1}');
    return SizedBox(
      width: _slotWidth,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: InkWell(
          onTap: busy ? null : () => setState(() => index = i),
          onLongPress: file == null || busy ? null : () => remove(i),
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: index == i ? purple : const Color(0xFF49465B),
                width: index == i ? 2 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (file != null)
                    PhotoFileImage(file: file, fit: BoxFit.cover)
                  else if (sample)
                    Image.asset(
                      '${asset}headlight_thumbnail.png',
                      fit: BoxFit.cover,
                    )
                  else
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Icon(
                          isAdd ? Icons.add_rounded : Icons.camera_alt_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (file != null || sample)
                    const Positioned(
                      top: 3,
                      right: 3,
                      child: Icon(Icons.check_circle, color: purple, size: 19),
                    ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        caption,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData.dark().copyWith(
      colorScheme: const ColorScheme.dark(primary: purple, surface: panel),
    ),
    child: Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  control(
                    Icons.arrow_back,
                    tr('Back', 'Retour'),
                    busy ? null : () => Navigator.maybePop(context),
                  ),
                  Expanded(child: Center(child: widget.logo)),
                  control(
                    flash == FlashMode.off
                        ? Icons.flash_off
                        : flash == FlashMode.auto
                        ? Icons.flash_auto
                        : Icons.flash_on,
                    tr('Flash', 'Flash'),
                    toggleFlash,
                  ),
                  const SizedBox(width: 6),
                  control(
                    grid ? Icons.grid_on : Icons.grid_off,
                    tr('Grid', 'Grille'),
                    () => setState(() => grid = !grid),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        tr('Capture Part Photos', 'Photographier la pièce'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 5, 22, 12),
                        child: Text(
                          tr(
                            'Take clear, well-lit photos of the automotive part from different angles.',
                            'Prenez des photos nettes et bien éclairées de la pièce sous différents angles.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: SizedBox(
                          height: (constraints.maxHeight * .54)
                              .clamp(220.0, 440.0)
                              .toDouble(),
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              liveView(),
                              IgnorePointer(
                                child: CustomPaint(
                                  painter: _GuidePainter(grid),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 10,
                                right: 10,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    control(
                                      Icons.chevron_left,
                                      tr('Previous photo', 'Photo précédente'),
                                      index > 0 && !busy
                                          ? () => setState(() => index--)
                                          : null,
                                    ),
                                    Flexible(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                        ),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          slotTitle(index),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    control(
                                      Icons.chevron_right,
                                      tr('Next photo', 'Photo suivante'),
                                      index < shots.length - 1 && !busy
                                          ? () => setState(() => index++)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
                        child: SizedBox(
                          height: 84,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            children: [
                              for (var i = 0; i < shots.length; i++) slot(i),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: panel,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF49465B)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              color: Color(0xFFD6A5FF),
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Photo Tips', 'Conseils photo'),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  for (final tip in [
                                    tr(
                                      'Use good lighting (natural light is best)',
                                      'Utilisez un bon éclairage (naturel de préférence)',
                                    ),
                                    tr(
                                      'Keep the part clean and in focus',
                                      'Gardez la pièce propre et nette',
                                    ),
                                    tr(
                                      'Capture from multiple angles',
                                      'Photographiez sous plusieurs angles',
                                    ),
                                    tr(
                                      'Show any brand, part number or label',
                                      'Montrez la marque, la référence ou l’étiquette',
                                    ),
                                  ])
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline,
                                            size: 17,
                                            color: Color(0xFFD6A5FF),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              tip,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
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
                        ),
                      ),
                      if (demo)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            tr(
                              'Demo image – not a captured photo',
                              'Image de démonstration – non capturée',
                            ),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  control(
                    Icons.photo_library_outlined,
                    tr('Gallery', 'Galerie'),
                    busy ? null : () => capture(gallery: true),
                  ),
                  Semantics(
                    button: true,
                    label: tr('Take photo', 'Prendre une photo'),
                    child: InkWell(
                      onTap: busy ? null : () => capture(),
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        width: 82,
                        height: 82,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: purple, width: 5),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: busy
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: purple,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  control(
                    Icons.cameraswitch_outlined,
                    tr('Switch camera', 'Changer de caméra'),
                    busy || cameras.length < 2
                        ? null
                        : () {
                            cameraIndex = (cameraIndex + 1) % cameras.length;
                            _open();
                          },
                  ),
                ],
              ),
            ),
            if (count > 0 && !demo)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: busy ? null : finish,
                    child: Text(
                      '${tr('Continue', 'Continuer')} ($count/${widget.maxPhotos})',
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

class _GuidePainter extends CustomPainter {
  final bool grid;
  _GuidePainter(this.grid);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(24, 18, size.width - 48, size.height - 58);
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const l = 23.0;
    for (final corner in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      final (o, x, y) = corner;
      canvas.drawPath(
        Path()
          ..moveTo(o.dx + x * l, o.dy)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx, o.dy + y * l),
        p,
      );
    }
    if (grid) {
      p.color = Colors.white24;
      p.strokeWidth = 0.7;
      for (var i = 1; i < 3; i++) {
        final x = r.left + r.width * i / 3;
        final y = r.top + r.height * i / 3;
        canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), p);
        canvas.drawLine(Offset(r.left, y), Offset(r.right, y), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GuidePainter oldDelegate) =>
      oldDelegate.grid != grid;
}
