import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

OverlayEntry? _current;

/// Shows a short message at the top of the screen: full width on a phone,
/// top-right on a wide screen. Closes by itself, or on tap.
void showAppToast(BuildContext context, String message) {
  _current?.remove();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _AppToast(
      message: message,
      onDispose: () {
        // The screen went away with the toast still open.
        if (_current == entry) _current = null;
      },
      onClose: () {
        if (_current != entry) return;
        entry.remove();
        _current = null;
      },
    ),
  );

  _current = entry;
  Overlay.of(context).insert(entry);
}

class _AppToast extends StatefulWidget {
  const _AppToast({
    required this.message,
    required this.onClose,
    required this.onDispose,
  });

  final String message;
  final VoidCallback onClose;
  final VoidCallback onDispose;

  @override
  State<_AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<_AppToast> {
  late final Timer _timer = Timer(const Duration(seconds: 5), widget.onClose);

  @override
  void initState() {
    super.initState();
    _timer; // Starts the countdown.
  }

  @override
  void dispose() {
    _timer.cancel();
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 64,
      left: 16,
      right: 16,
      child: Align(
        alignment: Alignment.topRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: AppColors.primary,
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onClose,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.message,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
