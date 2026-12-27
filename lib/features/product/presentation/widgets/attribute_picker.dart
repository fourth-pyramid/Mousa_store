import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/design_system.dart';

class AttributePicker extends StatelessWidget {
  const AttributePicker({
    required this.values,
    required this.selectedValue,
    required this.onValueSelected,
    this.availableValues = const [],
    super.key,
  });

  final List<String> values;
  final List<String> availableValues;
  final String? selectedValue;
  final ValueChanged<String> onValueSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: values.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final value = values[index];
        final isSelected = selectedValue == value;
        final isAvailable = availableValues.contains(value);
        final displayName = value;

        return GestureDetector(
          onTap: isAvailable ? () => onValueSelected(value) : null,
          child: ClipRRect(
            borderRadius: context.radius.smBorder,
            child: CustomPaint(
              foregroundPainter: !isAvailable
                  ? _DiagonalStrikePainter(
                      color: context.colors.error.withValues(alpha: 0.65),
                    )
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.colors.primary
                      : (isAvailable
                            ? context.colors.transparent
                            : context.colors.surfaceStrong.withValues(
                                alpha: 0.5,
                              )),
                  borderRadius: context.radius.smBorder,
                  border: Border.all(
                    color: isSelected
                        ? context.colors.primary
                        : (isAvailable
                              ? context.colors.border
                              : context.colors.border.withValues(alpha: 0.7)),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    displayName,
                    style: context.typography.body.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? context.colors.onPrimary
                          : (isAvailable
                                ? context.colors.textPrimary
                                : context.colors.textMuted),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _DiagonalStrikePainter extends CustomPainter {
  const _DiagonalStrikePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, 0),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _DiagonalStrikePainter oldDelegate) =>
      oldDelegate.color != color;
}
