import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../add_part_tab.dart';
import '../widgets/ai_step_bar.dart';
import '../widgets/photo_file_image.dart';

const _navy = Color(0xff022457);
const _purple = Color(0xff6954D9);
const _teal = Color(0xff087F73);
const _bg = Color(0xffF7F8FC);
const _lavender = Color(0xffF0EDFF);
const _mint = Color(0xffE6F8F5);
const _red = Color(0xffDC2626);
const _issueBg = Color(0xffFEEFF1);
const _assets = 'assets/images/photo_upload/';

const _maxBytes = 5 * 1024 * 1024;
const _maxSide = 2048.0;
const _imageQuality = 90;

/// The five guided angles, then [extra] for photos past them.
enum PhotoAngle { main, back, side, top, closeUp, extra }

enum PhotoIssue {
  blurry,
  tooDark,
  lowResolution,
  other;

  /// The API's issue code; any other code is [other].
  static PhotoIssue fromCode(String code) => switch (code) {
    'blurry' => blurry,
    'tooDark' => tooDark,
    'lowResolution' => lowResolution,
    _ => other,
  };
}

/// One photo of the part. [file] is the picked image; [demoAsset] is only
/// used by the preview.
class PartPhoto {
  const PartPhoto({
    required this.id,
    required this.angle,
    this.file,
    this.demoAsset,
  });

  final String id;
  final PhotoAngle angle;
  final XFile? file;
  final String? demoAsset;

  PartPhoto withAngle(PhotoAngle angle) =>
      PartPhoto(id: id, angle: angle, file: file, demoAsset: demoAsset);
}

/// The guided angles.
final _guided = [
  for (final angle in PhotoAngle.values)
    if (angle != PhotoAngle.extra) angle,
];

/// The photos in their boxes: one per guided angle, null when it is empty,
/// then the extras.
List<PartPhoto?> photoSlots(List<PartPhoto> photos) {
  final slots = List<PartPhoto?>.filled(_guided.length, null, growable: true);
  for (final photo in photos) {
    final box = photo.angle.index;
    if (box < _guided.length && slots[box] == null) {
      slots[box] = photo;
    } else {
      slots.add(photo);
    }
  }
  return slots;
}

/// The photos of [slots] in order, each with the angle of its box.
List<PartPhoto> _photosIn(List<PartPhoto?> slots) => [
  for (final (i, photo) in slots.indexed)
    if (photo != null)
      photo.withAngle(i < _guided.length ? _guided[i] : PhotoAngle.extra),
];

/// The check's answer for one photo. Empty [issues] means it passed.
class PhotoQualityResult {
  const PhotoQualityResult(this.photoId, this.issues);

  final String photoId;
  final List<PhotoIssue> issues;
}

/// Checks every photo and returns exactly one result per photo.
typedef QualityChecker = Future<List<PhotoQualityResult>> Function(
  List<PartPhoto> photos,
);

/// Called once every photo passes, with the photos in order and the primary.
typedef PhotoContinuation = Future<void> Function(
  List<PartPhoto> photos,
  String primaryId,
);

/// Photo upload, then the quality check. Both views are this one screen, so
/// the photos, their order and the primary photo carry over between them.
class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({
    super.key,
    required this.logo,
    this.initialPhotos = const [],
    this.initialPrimaryId,
    this.onCheckQuality,
    this.onContinue,
    this.preview = false,
    this.previewQuality = false,
    this.maxPhotos = 5,
    this.initialResults,
    this.confirmLeave = false,
    this.embedded = false,
  });

  final Widget logo;
  final List<PartPhoto> initialPhotos;
  final String? initialPrimaryId;
  final QualityChecker? onCheckQuality;
  final PhotoContinuation? onContinue;

  /// Demo photos, never sent anywhere.
  final bool preview;

  /// Demo of the quality view with example results.
  final bool previewQuality;

  /// Most photos on the part. The first five have guided angles.
  final int maxPhotos;

  /// The check's answers, when the review opens after a check.
  final Map<String, List<PhotoIssue>>? initialResults;

  /// Going back loses the photos: ask first.
  final bool confirmLeave;

  /// A tab of the Add part page, which has the top bar and handles leaving.
  final bool embedded;

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen>
    implements AddPartTab {
  final _picker = ImagePicker();

  /// In the order of their boxes.
  late List<PartPhoto> _photos;

  /// The primary photo the seller chose.
  String? _chosen;

  /// The first photo, until the seller chooses another.
  String? get _primary =>
      _photos.any((p) => p.id == _chosen) ? _chosen : _photos.firstOrNull?.id;

  /// Set once a check has run: the quality view shows these results.
  Map<String, List<PhotoIssue>>? _results;
  bool _busy = false;

  /// The quality check is running.
  bool _checking = false;
  int _serial = 0;

  bool get _fr => Localizations.localeOf(context).languageCode == 'fr';
  String tr(String en, String fr) => _fr ? fr : en;

  @override
  void initState() {
    super.initState();
    _photos = _photosIn(
      photoSlots(widget.initialPhotos.take(widget.maxPhotos).toList()),
    );
    _chosen = widget.initialPrimaryId;
    _results = widget.initialResults;
    if (widget.preview && _photos.isEmpty) {
      _photos = [
        for (final angle in _guided)
          PartPhoto(
            id: 'demo-${angle.name}',
            angle: angle,
            demoAsset:
                'headlight_${angle == PhotoAngle.closeUp ? 'closeup' : angle.name}.png',
          ),
      ];
    }
    if (widget.preview && widget.previewQuality) {
      const names = ['good', 'blurry', 'dark', 'side'];
      _photos = [
        for (var i = 0; i < names.length; i++)
          PartPhoto(
            id: 'quality-$i',
            angle: PhotoAngle.values[i],
            demoAsset: 'alternator_${names[i]}.png',
          ),
      ];
      _results = {
        'quality-0': const [],
        'quality-1': const [PhotoIssue.blurry],
        'quality-2': const [PhotoIssue.tooDark],
        'quality-3': const [],
      };
    }
    if (!widget.preview && defaultTargetPlatform == TargetPlatform.android) {
      _recoverLostPhotos();
    }
  }

  /// Android can end the app while the camera or gallery is open; photos
  /// taken meanwhile are handed back here and join the list.
  Future<void> _recoverLostPhotos() async {
    // Best effort: a failed recovery must not break the screen.
    final LostDataResponse response;
    try {
      response = await _picker.retrieveLostData();
    } catch (_) {
      return;
    }
    final files = response.files;
    if (response.isEmpty || files == null || !mounted) return;
    setState(() {
      if (_photos.length >= widget.maxPhotos) return;
      for (final file in files.take(widget.maxPhotos - _photos.length)) {
        _addPhoto(file);
      }
    });
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}-${_serial++}';

  /// Puts a photo in the box of [angle], or in the first empty box.
  void _addPhoto(XFile file, [PhotoAngle? angle]) {
    final used = {for (final p in _photos) p.angle};
    final box =
        angle ??
        _guided.where((a) => !used.contains(a)).firstOrNull ??
        PhotoAngle.extra;
    _photos = _photosIn(
      photoSlots([..._photos, PartPhoto(id: _newId(), angle: box, file: file)]),
    );
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  /// The photo types phones make, read from the file's first bytes (not its
  /// name): JPEG, PNG, WebP and HEIF (HEIC from iPhones, AVIF). The server
  /// accepts the same ones.
  static bool _isPhotoType(List<int> b) {
    bool at(int offset, String text) =>
        b.length >= offset + text.length &&
        String.fromCharCodes(b.sublist(offset, offset + text.length)) == text;
    final jpeg = b.length >= 3 && b[0] == 0xff && b[1] == 0xd8 && b[2] == 0xff;
    final png = b.length >= 8 && b[0] == 0x89 && at(1, 'PNG');
    final webp = at(0, 'RIFF') && at(8, 'WEBP');
    const heifBrands = {
      'heic', 'heix', 'hevc', 'hevx', 'heim', 'heis', //
      'mif1', 'msf1', 'avif', 'avis',
    };
    final heif =
        b.length >= 12 &&
        at(4, 'ftyp') &&
        heifBrands.contains(String.fromCharCodes(b.sublist(8, 12)));
    return jpeg || png || webp || heif;
  }

  /// Size, type and decodability. The image is decoded small, so a large
  /// photo does not take much memory to check.
  Future<void> _validate(XFile file) async {
    if (await file.length() > _maxBytes) {
      throw FormatException(
        tr('Maximum 5 MB per image.', 'Maximum 5 Mo par image.'),
      );
    }
    final bytes = await file.readAsBytes();
    if (!_isPhotoType(bytes)) {
      throw FormatException(
        tr(
          'Choose a JPG, PNG, WebP or HEIC photo.',
          'Choisissez une photo JPG, PNG, WebP ou HEIC.',
        ),
      );
    }
    final ui.Codec codec;
    try {
      codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
    } catch (_) {
      throw FormatException(
        tr(
          'This file is not a readable image. Choose another photo.',
          'Ce fichier n’est pas une image lisible. Choisissez une autre photo.',
        ),
      );
    }
    try {
      final frame = await codec.getNextFrame();
      frame.image.dispose();
    } finally {
      codec.dispose();
    }
  }

  /// In place of photo [replace], or for the box of [angle]. The gallery can
  /// give several: the others go to the next empty boxes.
  Future<void> _pick({
    bool camera = false,
    int? replace,
    PhotoAngle? angle,
  }) async {
    if (_busy || (replace == null && _photos.length >= widget.maxPhotos)) {
      return;
    }
    setState(() => _busy = true);
    var files = <XFile>[];
    try {
      if (camera || replace != null) {
        final file = await _picker.pickImage(
          source: camera ? ImageSource.camera : ImageSource.gallery,
          maxWidth: _maxSide,
          maxHeight: _maxSide,
          imageQuality: _imageQuality,
        );
        if (file != null) files = [file];
      } else {
        files = await _picker.pickMultiImage(
          maxWidth: _maxSide,
          maxHeight: _maxSide,
          imageQuality: _imageQuality,
        );
      }
      final room = replace == null ? widget.maxPhotos - _photos.length : 1;
      for (final (i, file) in files.take(room).indexed) {
        await _validate(file);
        if (!mounted) return;
        setState(() {
          if (replace == null) {
            // Other photos all stay out of the guided boxes.
            _addPhoto(file, i == 0 || angle == PhotoAngle.extra ? angle : null);
          } else {
            // Keeps the id, angle and primary; the old check result is stale.
            final old = _photos[replace];
            _photos[replace] = PartPhoto(
              id: old.id,
              angle: old.angle,
              file: file,
            );
            _results?.remove(old.id);
          }
        });
      }
      if (files.length > room) {
        _message(
          tr(
            'At most ${widget.maxPhotos} photos.',
            '${widget.maxPhotos} photos au maximum.',
          ),
        );
      }
    } on FormatException catch (e) {
      _message(e.message);
    } catch (_) {
      _message(
        tr(
          'Unable to load image. Check permissions or try another file.',
          'Impossible de charger la photo. Vérifiez les autorisations.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _remove(int index) {
    setState(() {
      final removed = _photos.removeAt(index);
      _results?.remove(removed.id);
    });
  }

  /// Swaps two boxes; one of them may be empty.
  void _swap(int from, int to) {
    setState(() {
      final slots = photoSlots(_photos);
      final photo = slots[from];
      slots[from] = slots[to];
      slots[to] = photo;
      _photos = _photosIn(slots);
    });
  }

  /// Only warnings: sharpness, brightness, size. A photo the server could
  /// not read ("other") must be replaced, so it blocks this.
  bool get _canUseAnyway =>
      _results != null &&
      _results!.values.every((issues) => !issues.contains(PhotoIssue.other));

  /// Carries on with the photos as they are, warnings included.
  Future<void> _useAnyway() async {
    final next = widget.onContinue;
    if (_busy || _photos.isEmpty || !_canUseAnyway) return;
    if (widget.preview || next == null) {
      _message(
        tr(
          'Preview only. No images submitted.',
          'Aperçu uniquement. Aucune photo envoyée.',
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await next(List<PartPhoto>.unmodifiable(_photos), _primary!);
      // Back from the next steps: the photos, not the old check.
      if (widget.embedded && mounted) setState(() => _results = null);
    } catch (_) {
      _message(
        tr(
          'Unable to continue. Try again.',
          'Impossible de continuer. Réessayez.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _check() async {
    if (_busy || _photos.isEmpty) return;
    if (widget.preview) {
      _message(
        tr(
          'Preview only. No images submitted.',
          'Aperçu uniquement. Aucune photo envoyée.',
        ),
      );
      return;
    }
    final check = widget.onCheckQuality;
    final next = widget.onContinue;
    if (check == null || next == null) {
      _message(
        tr(
          'Connect the quality-check and continuation services first.',
          'Connectez les services de contrôle et de continuation.',
        ),
      );
      return;
    }
    setState(() => _busy = _checking = true);
    try {
      for (final photo in _photos) {
        final file = photo.file;
        if (file == null) throw StateError('Photo without a file');
        await _validate(file);
      }
      final snapshot = List<PartPhoto>.unmodifiable(_photos);
      final results = await check(snapshot);
      // A missing or extra answer is a failure, never a pass.
      final ids = {for (final p in snapshot) p.id};
      final answered = {for (final r in results) r.photoId};
      if (results.length != snapshot.length ||
          answered.length != ids.length ||
          !answered.containsAll(ids)) {
        throw StateError('Incomplete quality response');
      }
      if (!mounted) return;
      if (results.every((r) => r.issues.isEmpty)) {
        // Straight on: the quality view would only flash by.
        await next(snapshot, _primary!);
      } else {
        setState(
          () => _results = {for (final r in results) r.photoId: r.issues},
        );
      }
    } catch (_) {
      _message(
        tr(
          'Quality check could not complete. Please try again.',
          'Le contrôle a échoué. Réessayez.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = _checking = false);
    }
  }

  String _angleName(PhotoAngle a) => switch (a) {
    PhotoAngle.main => tr('Main', 'Principale'),
    PhotoAngle.back => tr('Back', 'Arrière'),
    PhotoAngle.side => tr('Side', 'Côté'),
    PhotoAngle.top => tr('Top', 'Dessus'),
    PhotoAngle.closeUp => tr('Close-up', 'Gros plan'),
    PhotoAngle.extra => tr('Extra photo', 'Photo supplémentaire'),
  };

  String _issueName(PhotoIssue i) => switch (i) {
    PhotoIssue.blurry => tr('Blurry', 'Floue'),
    PhotoIssue.tooDark => tr('Too Dark', 'Trop sombre'),
    PhotoIssue.lowResolution => tr('Low resolution', 'Faible résolution'),
    PhotoIssue.other => tr('Needs update', 'À corriger'),
  };

  String _issueAdvice(PhotoIssue i) => switch (i) {
    PhotoIssue.blurry => tr(
      'Keep the camera steady and focus on the part.',
      'Stabilisez la caméra et faites la mise au point.',
    ),
    PhotoIssue.tooDark => tr(
      'Use better lighting.',
      'Utilisez un meilleur éclairage.',
    ),
    PhotoIssue.lowResolution => tr(
      'Choose a higher-resolution photograph.',
      'Choisissez une photo de meilleure résolution.',
    ),
    PhotoIssue.other => tr(
      'Replace this photograph and check again.',
      'Remplacez cette photo et vérifiez à nouveau.',
    ),
  };

  Widget _image(PartPhoto photo) {
    if (photo.file != null) {
      return PhotoFileImage(file: photo.file!, fit: BoxFit.cover);
    }
    if (photo.demoAsset != null) {
      return Image.asset('$_assets${photo.demoAsset}', fit: BoxFit.cover);
    }
    return const Icon(Icons.image_outlined);
  }

  Widget _card(Widget child, {Color color = Colors.white}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x166954D9),
          blurRadius: 9,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );

  Widget _title(
    IconData icon,
    String text, {
    Color color = _purple,
    double fontSize = 18,
  }) => Row(
    children: [
      Icon(icon, color: color, size: fontSize + 8),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
      ),
    ],
  );

  Widget _header(bool quality) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(
              quality
                  ? Icons.image_search_outlined
                  : Icons.photo_camera_outlined,
              quality
                  ? tr('Image Quality Check', 'Contrôle des photos')
                  : tr('Photo Upload', 'Ajout de photos'),
              fontSize: 26,
            ),
            const SizedBox(height: 8),
            Text(
              _checking
                  ? tr('Checking your photos…', 'Contrôle de vos photos…')
                  : quality
                  ? tr(
                      'We checked your photos. Update the highlighted ones before continuing.',
                      'Vos photos ont été contrôlées. Corrigez celles signalées.',
                    )
                  : tr(
                      'Upload multiple clear images of your automotive part.',
                      'Ajoutez des photos nettes de votre pièce.',
                    ),
              style: const TextStyle(color: _navy),
            ),
          ],
        ),
      ),
      if (!quality)
        SizedBox(
          width: MediaQuery.sizeOf(context).width > 600 ? 260 : 150,
          child: Image.asset('${_assets}photo_upload_hero.png'),
        ),
    ],
  );

  /// A box without a photo.
  Widget _emptyBox({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
  }) => OutlinedButton(
    onPressed: _busy ? null : onPressed,
    style: OutlinedButton.styleFrom(
      backgroundColor: _lavender,
      foregroundColor: _purple,
      side: const BorderSide(color: _purple, width: 1.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      // The default side padding squeezes the text into several lines.
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    // One line each: shrinks to fit a narrow box instead of wrapping.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          Icon(icon, size: 30),
          Text(
            title,
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          Text(subtitle, maxLines: 1, style: const TextStyle(fontSize: 12)),
        ],
      ),
    ),
  );

  /// The box after the guided ones, for photos of anything else.
  Widget _otherTile() => _emptyBox(
    icon: Icons.add_photo_alternate_outlined,
    title: tr('Other Photos', 'Autres photos'),
    subtitle:
        '(${widget.maxPhotos - _photos.length} ${tr('remaining', 'restantes')})',
    onPressed: () => _choose(angle: PhotoAngle.extra),
  );

  Widget _angleTile(PhotoAngle angle) => _emptyBox(
    icon: Icons.add_photo_alternate_outlined,
    title: _angleName(angle),
    subtitle: tr('Add photo', 'Ajouter'),
    onPressed: () => _choose(angle: angle),
  );

  /// Camera or gallery, for the box of [angle] or in place of photo [replace].
  Future<void> _choose({PhotoAngle? angle, int? replace}) =>
      showModalBottomSheet<void>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(tr('Take a photo', 'Prendre la photo')),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pick(camera: true, angle: angle, replace: replace);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(
                  tr('Choose from gallery', 'Choisir dans la galerie'),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pick(angle: angle, replace: replace);
                },
              ),
            ],
          ),
        ),
      );

  Widget _tile(int index, bool quality) {
    final photo = _photos[index];
    final issues = _results?[photo.id];
    final passed = issues != null && issues.isEmpty;
    final isPrimary = photo.id == _primary;
    final statusColor = issues == null ? _purple : (passed ? _teal : _red);
    final label = !quality
        ? _angleName(photo.angle)
        : issues == null
        ? tr('Recheck', 'Revérifier')
        : passed
        ? tr('Good', 'Bonne')
        : issues.map(_issueName).join(', ');

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: quality
              ? statusColor
              : (isPrimary ? _purple : Colors.transparent),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: _busy ? null : () => _options(index),
            child: _image(photo),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Material(
              color: _navy.withValues(alpha: .8),
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: tr('Remove photo', 'Supprimer la photo'),
                onPressed: _busy ? null : () => _remove(index),
                icon: const Icon(Icons.close, color: Colors.white, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          if (!quality && isPrimary)
            Positioned(
              top: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tr('Primary', 'Principale'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Material(
              color: quality ? statusColor : Colors.black54,
              child: InkWell(
                onTap: _busy ? null : () => _options(index),
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _options(int index) async {
    final photo = _photos[index];
    final slots = photoSlots(_photos);
    final box = slots.indexOf(photo);
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: Text(tr('Set as primary', 'Définir comme principale')),
              onTap: () {
                Navigator.pop(sheetContext);
                setState(() => _chosen = photo.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(tr('Retake photo', 'Reprendre la photo')),
              onTap: () {
                Navigator.pop(sheetContext);
                _pick(camera: true, replace: index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                tr('Replace from gallery', 'Remplacer depuis la galerie'),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _pick(replace: index);
              },
            ),
            if (box > 0)
              ListTile(
                leading: const Icon(Icons.arrow_back),
                title: Text(tr('Move earlier', 'Déplacer avant')),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _swap(box, box - 1);
                },
              ),
            if (box < slots.length - 1)
              ListTile(
                leading: const Icon(Icons.arrow_forward),
                title: Text(tr('Move later', 'Déplacer après')),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _swap(box, box + 1);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _grid(bool quality) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (quality || constraints.maxWidth < 300) ? 2 : 3;
      // The quality view only shows photos. The upload shows every guided
      // box, empty or not, the other photos, then a box to add one.
      final slots = quality ? <PartPhoto?>[..._photos] : photoSlots(_photos);
      final canAdd = !quality && _photos.length < widget.maxPhotos;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: quality ? 1.5 : 1.0,
        ),
        itemCount: slots.length + (canAdd ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == slots.length) return _otherTile();
          final photo = slots[i];
          return photo == null
              ? _angleTile(_guided[i])
              : _tile(_photos.indexOf(photo), quality);
        },
      );
    },
  );

  Widget _photosCard(bool quality) {
    final good = _photos.where((p) => _results?[p.id]?.isEmpty ?? false).length;
    final needUpdate = _photos.length - good;
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(
            Icons.photo_library_outlined,
            quality
                ? '${tr('Uploaded Images', 'Photos')} (${_photos.length})'
                : tr('Upload Images', 'Ajouter des photos'),
          ),
          const SizedBox(height: 8),
          if (quality)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Chip(
                backgroundColor: _mint,
                label: Text(
                  '$good ${tr('Good', 'Bonnes')} · $needUpdate ${tr('Need update', 'À corriger')}',
                ),
              ),
            ),
          _grid(quality),
        ],
      ),
    );
  }

  Widget _issuesCard() {
    final rows = <Widget>[];
    for (var i = 0; i < _photos.length; i++) {
      final issues = _results?[_photos[i].id];
      if (issues == null || issues.isEmpty) continue;
      rows.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: SizedBox(
            width: 56,
            height: 50,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _image(_photos[i]),
            ),
          ),
          title: Text(
            '${tr('Image', 'Photo')} ${i + 1} – ${issues.map(_issueName).join(', ')}',
            style: const TextStyle(color: _red, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(issues.map(_issueAdvice).join(' ')),
          trailing: IconButton(
            tooltip: tr('Replace photo', 'Remplacer la photo'),
            onPressed: _busy ? null : () => _choose(replace: i),
            icon: const Icon(Icons.photo_camera_outlined),
          ),
        ),
      );
    }
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(
            Icons.warning_amber_rounded,
            tr('Issues Found', 'Problèmes détectés'),
            color: _red,
          ),
          Text(
            _canUseAnyway
                ? tr(
                    'These are warnings. You can still use these photos.',
                    'Ce sont des avertissements. Vous pouvez quand même utiliser ces photos.',
                  )
                : tr(
                    'Replace the photos marked Needs update to continue.',
                    'Remplacez les photos marquées « À corriger » pour continuer.',
                  ),
            style: const TextStyle(color: _navy),
          ),
          ...rows,
          if (_canUseAnyway)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _busy ? null : _useAnyway,
                child: Text(
                  tr(
                    'Use these photos anyway',
                    'Utiliser quand même ces photos',
                  ),
                ),
              ),
            ),
        ],
      ),
      color: _issueBg,
    );
  }

  Widget _tipsCard() => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(Icons.lightbulb_outline, tr('Photo Tips', 'Conseils photo')),
        const SizedBox(height: 10),
        for (final tip in [
          tr(
            'Use good lighting (natural light is best).',
            'Utilisez un bon éclairage naturel.',
          ),
          tr(
            'Keep the part clean and in focus.',
            'Gardez la pièce propre et nette.',
          ),
          tr(
            'Capture from multiple angles.',
            'Photographiez sous plusieurs angles.',
          ),
          tr(
            'Show the brand, part number or label.',
            'Montrez la marque ou la référence.',
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: _purple,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(tip, style: const TextStyle(color: _navy)),
                ),
              ],
            ),
          ),
      ],
    ),
    color: _lavender,
  );

  /// From the check to the photos; from the photos, asks before losing them.
  @override
  bool get busy => _busy;

  @override
  bool get unsaved => widget.confirmLeave && _photos.isNotEmpty;

  @override
  bool stepBack() {
    if (_results == null) return false;
    setState(() => _results = null);
    return true;
  }

  Future<void> _back() async {
    if (_busy || stepBack()) return;
    // Read now: the dialog still fades out after this screen is gone.
    final title = tr('Leave without saving?', 'Quitter sans enregistrer ?');
    final body = tr('Your photos will be lost.', 'Vos photos seront perdues.');
    final stayLabel = tr('Stay', 'Rester');
    final leaveLabel = tr('Leave', 'Quitter');
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(stayLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(leaveLabel),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) Navigator.pop(context);
  }

  Widget _bottomBar(bool quality) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          if (quality) ...[
            Expanded(
              flex: 4,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: _purple, width: 1.4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                ),
                onPressed: _busy ? null : () => setState(() => _results = null),
                icon: const Icon(Icons.camera_alt_outlined),
                // One line: shrinks on a narrow phone instead of wrapping.
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tr('Retake Selected', 'Reprendre la sélection'),
                    maxLines: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 5,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _purple,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _busy || _photos.isEmpty ? null : _check,
              icon: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(quality ? Icons.check : Icons.arrow_forward),
              label: Text(
                quality
                    ? tr(
                        'Use Updated Images',
                        'Utiliser les photos mises à jour',
                      )
                    : tr('Next Step', 'Étape suivante'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final quality = _results != null;
    final hasIssues = quality && _results!.values.any((i) => i.isNotEmpty);
    return PopScope(
      canPop: !quality && !_busy && !unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.embedded) _back();
      },
      child: Scaffold(
        // The Add part page has its own background.
        backgroundColor: widget.embedded ? Colors.transparent : _bg,
        appBar: widget.embedded
            ? null
            : AppBar(
                backgroundColor: _bg,
                foregroundColor: _navy,
                centerTitle: true,
                title: widget.logo,
              ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  if (widget.embedded) ...[
                    const AiStepBar(AiAddStep.photos),
                    const SizedBox(height: 14),
                  ],
                  _header(quality),
                  const SizedBox(height: 14),
                  if (widget.preview)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        tr('DEMO — no real upload', 'DÉMO — aucun envoi réel'),
                        style: const TextStyle(
                          color: _purple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  _photosCard(quality),
                  if (hasIssues) _issuesCard(),
                  _tipsCard(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: _bottomBar(quality),
      ),
    );
  }
}
