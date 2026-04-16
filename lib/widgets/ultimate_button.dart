import 'package:flutter/material.dart';

class UltimateButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool filled;
  final IconData? icon;

  const UltimateButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.filled = true,
    this.icon,
  });

  @override
  State<UltimateButton> createState() => _UltimateButtonState();
}

class _UltimateButtonState extends State<UltimateButton>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _tapDown(_) => setState(() => _scale = 0.95);
  @override
  Widget build(BuildContext context) {
    final Color blue = const Color(0xFF1A73E8); // Google Blue 600
    final Color blueLight = const Color(0xFF64B5F6); // Soft aqua blue

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: widget.filled
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(colors: [blue, blueLight]),
                boxShadow: [
                  BoxShadow(
                    color: blue.withValues(alpha: 0.45),
                    blurRadius: 25,
                    spreadRadius: 1,
                    offset: const Offset(0, 0),
                  ),
                ],
              )
            : BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: blue, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: blue.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTapDown: widget.onPressed != null ? _tapDown : null,
            onTapUp: widget.onPressed != null
                ? (_) => setState(() => _scale = 1.0)
                : null,
            onTapCancel: () => setState(() => _scale = 1.0),
            onTap: widget.onPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null)
                    Icon(
                      widget.icon,
                      color: widget.filled ? Colors.white : blue,
                    ),
                  if (widget.icon != null) const SizedBox(width: 8),
                  Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: widget.filled ? Colors.white : blue,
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
}
