import 'package:flutter/material.dart';

import '../core/app_state.dart';
import 'design.dart';

/// Original illustrated picture of a supported city (KUL, PEN, BKK, CNX, SIN, DPS, JKT).
/// Pictures are bundled in assets/cities/<code>.jpg; replace a file to use another picture.
/// Unknown codes show a simple placeholder instead of an error.
class CityImage extends StatelessWidget {
  const CityImage(this.code, {super.key, this.name, this.height = 180});
  final String code;
  final String? name;
  final double height;

  static const codes = {'KUL', 'PEN', 'BKK', 'CNX', 'SIN', 'DPS', 'JKT'};

  @override
  Widget build(BuildContext context) {
    final label = context.t(
      'Illustration of ${name ?? code}',
      'Ilustrasi ${name ?? code}',
    );
    final placeholder = Container(
      height: height,
      color: Palette.mint,
      alignment: Alignment.center,
      child: const Icon(
        Icons.landscape_outlined,
        color: Palette.teal,
        size: 48,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Semantics(
        image: true,
        label: label,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: codes.contains(code.toUpperCase())
              ? Image.asset(
                  'assets/cities/${code.toLowerCase()}.jpg',
                  height: height,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => placeholder,
                )
              : placeholder,
        ),
      ),
    );
  }
}

/// Fades between city pictures when the chosen city changes.
class SwitchingCityImage extends StatelessWidget {
  const SwitchingCityImage(
    this.code, {
    super.key,
    this.name,
    this.height = 180,
  });
  final String code;
  final String? name;
  final double height;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 350),
    child: CityImage(code, key: ValueKey(code), name: name, height: height),
  );
}

/// Original travel scene from assets/scenes (hero, flight, hotel, food, journey).
class SceneImage extends StatelessWidget {
  const SceneImage(
    this.name, {
    super.key,
    required this.label,
    this.height = 160,
    this.radius = 18,
    this.bottomGap = 18,
    this.alignment = Alignment.center,
  });
  final String name;
  final String label;
  final double height;
  final double radius;
  final double bottomGap;

  /// Which part of the picture stays visible when it is cropped to fit.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: bottomGap),
    child: Semantics(
      image: true,
      label: label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/scenes/$name.jpg',
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          alignment: alignment,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) =>
              Container(height: height, color: Palette.mint),
        ),
      ),
    ),
  );
}
