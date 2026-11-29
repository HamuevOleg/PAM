import 'package:flutter/material.dart';

const ink = Color(0xFF182C24);
const volt = Color(0xFFD6F26B);

class Eyebrow extends StatelessWidget {
  final String text;
  const Eyebrow(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: Theme.of(context).textTheme.labelSmall);
}

class SectionHeading extends StatelessWidget {
  final String number, title;
  final Widget? trailing;
  const SectionHeading(this.number, this.title, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 30, bottom: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    ),
  );
}

class CutPanel extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  const CutPanel({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(22),
  });
  @override
  Widget build(BuildContext context) => Material(
    clipBehavior: Clip.antiAlias,
    color: color ?? Theme.of(context).colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(26),
    child: Padding(padding: padding, child: child),
  );
}

class Metric extends StatelessWidget {
  final String value, label;
  const Metric(this.value, this.label, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 5),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.route_rounded, color: volt, size: 23),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'RUNBAZA',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontSize: 20, letterSpacing: -.8),
          ),
        ),
      ),
    ],
  );
}

/// The track is an illustration, not a geographic route.
class TrackArt extends StatelessWidget {
  final double height;
  const TrackArt({super.key, this.height = 180});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(child: CustomPaint(painter: _TrackPainter())),
    ),
  );
}

class _TrackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * .5, size.height * .5);
    canvas.rotate(-.35);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (var i = 0; i < 7; i++) {
      final w = size.width * .68 + i * 15;
      final h = size.height * .48 + i * 14;
      p.color = volt.withValues(alpha: .16 + i * .08);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Radius.circular(h / 2),
        ),
        p,
      );
    }
    canvas.drawCircle(
      Offset(size.width * .21, -size.height * .29),
      7,
      Paint()..color = volt,
    );
    canvas.drawCircle(
      Offset(-size.width * .18, size.height * .28),
      5,
      Paint()..color = Colors.white,
    );
    canvas.restore();
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .08)
      ..strokeWidth = 1;
    for (double x = 12; x < size.width; x += 24) {
      for (double y = 8; y < size.height; y += 24) {
        canvas.drawCircle(Offset(x, y), .7, line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class IntroPanel extends StatelessWidget {
  final String label, title, description;
  const IntroPanel({
    super.key,
    required this.label,
    required this.title,
    required this.description,
  });
  @override
  Widget build(BuildContext context) => CutPanel(
    color: ink,
    padding: EdgeInsets.zero,
    child: Stack(
      children: [
        const Positioned(
          right: -65,
          top: 0,
          width: 230,
          child: Opacity(opacity: .5, child: TrackArt(height: 210)),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: volt,
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 14),
              Text(
                description,
                style: const TextStyle(color: Color(0xFFC7D5CC), height: 1.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Finite entrance motion also respects the system reduced-motion setting.
class Reveal extends StatelessWidget {
  final Widget child;
  const Reveal({super.key, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0,
      end: 1,
    ),
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 14 * (1 - value)),
        child: child,
      ),
    ),
    child: child,
  );
}
