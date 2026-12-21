import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../data/vehicle_data.dart';

/// A vehicle picture whose edges fade out, so its light background blends
/// into any card. Without a picture: a car icon.
class VehiclePicture extends StatelessWidget {
  const VehiclePicture({super.key, required this.name, required this.height});

  final String? name;
  final double height;

  @override
  Widget build(BuildContext context) {
    final icon = SizedBox(
      height: height,
      child: Icon(
        Icons.directions_car_filled_rounded,
        size: height * 0.62,
        color: AppColors.secondary.withValues(alpha: 0.55),
      ),
    );
    final name = this.name;
    if (name == null) return icon;

    return _fade(
      Axis.horizontal,
      _fade(
        Axis.vertical,
        Image.asset(
          VehicleCatalog.asset(name),
          height: height,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => icon,
        ),
      ),
    );
  }

  static Widget _fade(Axis axis, Widget child) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => LinearGradient(
      begin: axis == Axis.horizontal
          ? Alignment.centerLeft
          : Alignment.topCenter,
      end: axis == Axis.horizontal
          ? Alignment.centerRight
          : Alignment.bottomCenter,
      colors: const [
        Colors.transparent,
        Colors.black,
        Colors.black,
        Colors.transparent,
      ],
      stops: const [0, 0.07, 0.93, 1],
    ).createShader(bounds),
    child: child,
  );
}
