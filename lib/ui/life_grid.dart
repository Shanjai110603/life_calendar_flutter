import 'package:flutter/material.dart';
import '../core/life_cell.dart';

class LifeGrid extends StatelessWidget {
  final List<LifeCell> cells;
  final Function(LifeCell) onCellTap;

  const LifeGrid({
    super.key,
    required this.cells,
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate grid dimensions
        const cols = 52;
        final width = constraints.maxWidth;
        final cellSize = width / cols;
        final rows = (cells.length / cols).ceil();
        final height = rows * cellSize;

        return SizedBox(
          height: height,
          width: width,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.fastOutSlowIn,
            builder: (context, value, child) {
              return CustomPaint(
                painter: _GridPainter(
                  cells: cells,
                  cellSize: cellSize,
                  padding: 2.0, // Gap
                  colors: _GridColors(context),
                  animationValue: value,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _GridColors {
  final Color filled;
  final Color empty;
  final Color current;
  final Color milestone;

  _GridColors(BuildContext context)
      : filled = const Color(0xFF2E7D32), // Forest Green
        empty = Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF303030)
            : const Color(0xFFF5F5F5),
        current = const Color(0xFF2979FF), // Electric Blue
        milestone = const Color(0xFFFFD740); // Amber
}

class _GridPainter extends CustomPainter {
  final List<LifeCell> cells;
  final double cellSize;
  final double padding;
  final _GridColors colors;
  final double animationValue;

  _GridPainter({
    required this.cells,
    required this.cellSize,
    required this.padding,
    required this.colors,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final cellInnerSize = cellSize - (padding * 2);
    const cols = 52;

    // Calculate how many cells to draw based on animation progress
    final totalCellsToDraw = (cells.length * animationValue).toInt();

    for (var i = 0; i < totalCellsToDraw; i++) {
      final cell = cells[i];

      // Determine color
      if (cell.hasMilestone) {
        paint.color = colors.milestone;
      } else if (cell.isCurrent) {
        paint.color = colors.current;
      } else if (cell.isPast) {
        paint.color = colors.filled;
      } else {
        paint.color = colors.empty;
      }

      final row = i ~/ cols;
      final col = i % cols;

      final dx = (col * cellSize) + padding;
      final dy = (row * cellSize) + padding;

      // Draw React
      // Using RRect for slightly rounded corners looks more premium
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(dx, dy, cellInnerSize, cellInnerSize),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.cells != cells;
  }
}
