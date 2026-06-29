import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';

/// Button type determines the color styling of the button.
enum CalcButtonType {
  number,
  operatorBtn,
  function,
  equals,
  clear,
}

/// A reusable calculator button used across all screens
/// (basic, scientific, matrix, combinatorics, statistics).
class CalcButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final CalcButtonType type;
  final double fontSize;
  final int flex;

  const CalcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = CalcButtonType.number,
    this.fontSize = 20,
    this.flex = 1,
  });

  Color _backgroundColor() {
    switch (type) {
      case CalcButtonType.number:
        return AppColors.numberButton;
      case CalcButtonType.operatorBtn:
        return AppColors.operatorButton;
      case CalcButtonType.function:
        return AppColors.functionButton;
      case CalcButtonType.equals:
        return AppColors.equalsButton;
      case CalcButtonType.clear:
        return AppColors.clearButton;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Material(
          color: _backgroundColor(),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onPressed,
            child: Container(
              alignment: Alignment.center,
              height: 56,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.buttonText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}