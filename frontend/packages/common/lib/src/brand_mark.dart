import 'package:material_ui/material_ui.dart';

/// RuoQi favicon's RQ-loop silhouette without a surrounding tile.
class RuQiBrandMark extends StatelessWidget {
  const RuQiBrandMark({super.key, this.size = 26, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final paintColor = color ?? Theme.of(context).colorScheme.onSurface;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          key: const ValueKey('ruoqi-brand-mark-logo'),
          painter: _RqLoopPainter(paintColor),
        ),
      ),
    );
  }
}

class _RqLoopPainter extends CustomPainter {
  const _RqLoopPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final mark = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(386, 264)
      ..lineTo(518, 264)
      ..cubicTo(662, 264, 768, 363, 768, 502)
      ..cubicTo(768, 564, 744, 621, 704, 663)
      ..lineTo(786, 745)
      ..lineTo(716, 815)
      ..lineTo(618, 717)
      ..cubicTo(588, 728, 554, 734, 518, 734)
      ..lineTo(386, 734)
      ..cubicTo(300, 734, 244, 679, 244, 593)
      ..lineTo(244, 406)
      ..cubicTo(244, 320, 300, 264, 386, 264)
      ..close()
      ..moveTo(394, 362)
      ..cubicTo(362, 362, 342, 382, 342, 414)
      ..lineTo(342, 526)
      ..lineTo(430, 526)
      ..lineTo(526, 636)
      ..cubicTo(610, 632, 666, 580, 666, 502)
      ..cubicTo(666, 418, 607, 362, 518, 362)
      ..lineTo(394, 362)
      ..close();

    final bounds = mark.getBounds();
    final scale = size.shortestSide / bounds.longestSide;
    final matrix = Matrix4.identity()
      ..translateByDouble(
        (size.width - bounds.width * scale) / 2 - bounds.left * scale,
        (size.height - bounds.height * scale) / 2 - bounds.top * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
    final scaled = mark.transform(matrix.storage)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(scaled, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _RqLoopPainter oldDelegate) =>
      oldDelegate.color != color;
}
