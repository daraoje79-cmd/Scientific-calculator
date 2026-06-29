import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';
import 'package:casio/widgets/calc_button.dart';
import 'package:casio/utils/expression_evaluator.dart';

/// Scientific calculator screen: trig, hyperbolic trig, logarithms,
/// powers, roots, constants, and a Degree/Radian toggle.
class ScientificCalculatorScreen extends StatefulWidget {
  const ScientificCalculatorScreen({super.key});

  @override
  State<ScientificCalculatorScreen> createState() =>
      _ScientificCalculatorScreenState();
}

class _ScientificCalculatorScreenState
    extends State<ScientificCalculatorScreen> {
  String _expression = '';
  String _result = '';

  void _insert(String value) {
    setState(() {
      _expression += value;
    });
  }

  void _clear() {
    setState(() {
      _expression = '';
      _result = '';
    });
  }

  void _backspace() {
    setState(() {
      if (_expression.isNotEmpty) {
        _expression = _expression.substring(0, _expression.length - 1);
      }
    });
  }

  void _toggleAngleMode() {
    setState(() {
      ExpressionEvaluator.angleMode = ExpressionEvaluator.angleMode == AngleMode.degrees
          ? AngleMode.radians
          : AngleMode.degrees;
    });
  }

  void _calculate() {
    setState(() {
      try {
        double result = ExpressionEvaluator.evaluate(_expression);
        if (result == result.roundToDouble() && result.abs() < 1e15) {
          _result = result.toInt().toString();
        } else {
          _result = result
              .toStringAsFixed(8)
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '');
        }
      } catch (e) {
        _result = 'Error';
      }
    });
  }

  Widget _buildDisplay() {
    final bool isDegrees = ExpressionEvaluator.angleMode == AngleMode.degrees;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.screenBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: _toggleAngleMode,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isDegrees ? 'DEG' : 'RAD',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 24,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                _expression.isEmpty ? ' ' : _expression,
                style: AppTextStyles.expression,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                _result.isEmpty ? '0' : _result,
                style: AppTextStyles.display.copyWith(fontSize: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<Widget> buttons) => Row(children: buttons);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scientific Calculator')),
      body: Column(
        children: [
          _buildDisplay(),
          const SizedBox(height: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Column(
                children: [
                  _buildRow([
                    CalcButton(
                      label: 'sin',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('sin('),
                    ),
                    CalcButton(
                      label: 'cos',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('cos('),
                    ),
                    CalcButton(
                      label: 'tan',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('tan('),
                    ),
                    CalcButton(
                      label: 'C',
                      type: CalcButtonType.clear,
                      fontSize: 15,
                      onPressed: _clear,
                    ),
                    CalcButton(
                      label: '⌫',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: _backspace,
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: 'sinh',
                      type: CalcButtonType.function,
                      fontSize: 14,
                      onPressed: () => _insert('sinh('),
                    ),
                    CalcButton(
                      label: 'cosh',
                      type: CalcButtonType.function,
                      fontSize: 14,
                      onPressed: () => _insert('cosh('),
                    ),
                    CalcButton(
                      label: 'tanh',
                      type: CalcButtonType.function,
                      fontSize: 14,
                      onPressed: () => _insert('tanh('),
                    ),
                    CalcButton(
                      label: '(',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('('),
                    ),
                    CalcButton(
                      label: ')',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert(')'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: 'asin',
                      type: CalcButtonType.function,
                      fontSize: 14,
                      onPressed: () => _insert('asin('),
                    ),
                    CalcButton(
                      label: 'acos',
                      type: CalcButtonType.function,
                      fontSize: 14,
                      onPressed: () => _insert('acos('),
                    ),
                    CalcButton(
                      label: 'atan',
                      type: CalcButtonType.function,
                      fontSize: 14,
                      onPressed: () => _insert('atan('),
                    ),
                    CalcButton(
                      label: 'π',
                      type: CalcButtonType.function,
                      fontSize: 16,
                      onPressed: () => _insert('π'),
                    ),
                    CalcButton(
                      label: 'e',
                      type: CalcButtonType.function,
                      fontSize: 16,
                      onPressed: () => _insert('e'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: 'x²',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('^2'),
                    ),
                    CalcButton(
                      label: 'xʸ',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('^'),
                    ),
                    CalcButton(
                      label: '√',
                      type: CalcButtonType.function,
                      fontSize: 16,
                      onPressed: () => _insert('√('),
                    ),
                    CalcButton(
                      label: 'log',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('log('),
                    ),
                    CalcButton(
                      label: 'ln',
                      type: CalcButtonType.function,
                      fontSize: 15,
                      onPressed: () => _insert('ln('),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(label: '7', onPressed: () => _insert('7')),
                    CalcButton(label: '8', onPressed: () => _insert('8')),
                    CalcButton(label: '9', onPressed: () => _insert('9')),
                    CalcButton(
                      label: '÷',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _insert('÷'),
                    ),
                    CalcButton(
                      label: '!',
                      type: CalcButtonType.function,
                      onPressed: () => _insert('!'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(label: '4', onPressed: () => _insert('4')),
                    CalcButton(label: '5', onPressed: () => _insert('5')),
                    CalcButton(label: '6', onPressed: () => _insert('6')),
                    CalcButton(
                      label: '×',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _insert('×'),
                    ),
                    CalcButton(
                      label: '%',
                      type: CalcButtonType.function,
                      onPressed: () => _insert('/100'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(label: '1', onPressed: () => _insert('1')),
                    CalcButton(label: '2', onPressed: () => _insert('2')),
                    CalcButton(label: '3', onPressed: () => _insert('3')),
                    CalcButton(
                      label: '-',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _insert('-'),
                    ),
                    CalcButton(
                      label: '=',
                      type: CalcButtonType.equals,
                      onPressed: _calculate,
                    ),
                  ]),
                  _buildRow([
                    CalcButton(label: '0', onPressed: () => _insert('0')),
                    CalcButton(label: '.', onPressed: () => _insert('.')),
                    CalcButton(
                      label: '+',
                      type: CalcButtonType.operatorBtn,
                      flex: 2,
                      onPressed: () => _insert('+'),
                    ),
                    CalcButton(
                      label: '=',
                      type: CalcButtonType.equals,
                      onPressed: _calculate,
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}