import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';
import 'package:casio/widgets/calc_button.dart';
import 'package:casio/utils/expression_evaluator.dart';

/// Basic calculator screen: addition, subtraction, multiplication,
/// division, with a Casio-style two-line display (expression + result).
class BasicCalculatorScreen extends StatefulWidget {
  const BasicCalculatorScreen({super.key});

  @override
  State<BasicCalculatorScreen> createState() => _BasicCalculatorScreenState();
}

class _BasicCalculatorScreenState extends State<BasicCalculatorScreen> {
  String _expression = '';
  String _result = '';

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _expression = '';
        _result = '';
      } else if (value == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (value == '=') {
        _calculateResult();
      } else {
        _expression += value;
      }
    });
  }

  void _calculateResult() {
    try {
      double result = ExpressionEvaluator.evaluate(_expression);
      // Show integers without a trailing ".0" for a cleaner Casio look.
      if (result == result.roundToDouble()) {
        _result = result.toInt().toString();
      } else {
        _result = result.toStringAsFixed(8).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
      }
    } catch (e) {
      _result = 'Error';
    }
  }

  Widget _buildDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
            height: 48,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                _result.isEmpty ? '0' : _result,
                style: AppTextStyles.display,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<Widget> buttons) {
    return Row(children: buttons);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Basic Calculator')),
      body: Column(
        children: [
          _buildDisplay(),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  _buildRow([
                    CalcButton(
                      label: 'C',
                      type: CalcButtonType.clear,
                      onPressed: () => _onButtonPressed('C'),
                    ),
                    CalcButton(
                      label: '⌫',
                      type: CalcButtonType.function,
                      onPressed: () => _onButtonPressed('⌫'),
                    ),
                    CalcButton(
                      label: '(',
                      type: CalcButtonType.function,
                      onPressed: () => _onButtonPressed('('),
                    ),
                    CalcButton(
                      label: ')',
                      type: CalcButtonType.function,
                      onPressed: () => _onButtonPressed(')'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: '7',
                      onPressed: () => _onButtonPressed('7'),
                    ),
                    CalcButton(
                      label: '8',
                      onPressed: () => _onButtonPressed('8'),
                    ),
                    CalcButton(
                      label: '9',
                      onPressed: () => _onButtonPressed('9'),
                    ),
                    CalcButton(
                      label: '÷',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _onButtonPressed('÷'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: '4',
                      onPressed: () => _onButtonPressed('4'),
                    ),
                    CalcButton(
                      label: '5',
                      onPressed: () => _onButtonPressed('5'),
                    ),
                    CalcButton(
                      label: '6',
                      onPressed: () => _onButtonPressed('6'),
                    ),
                    CalcButton(
                      label: '×',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _onButtonPressed('×'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: '1',
                      onPressed: () => _onButtonPressed('1'),
                    ),
                    CalcButton(
                      label: '2',
                      onPressed: () => _onButtonPressed('2'),
                    ),
                    CalcButton(
                      label: '3',
                      onPressed: () => _onButtonPressed('3'),
                    ),
                    CalcButton(
                      label: '-',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _onButtonPressed('-'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: '0',
                      flex: 2,
                      onPressed: () => _onButtonPressed('0'),
                    ),
                    CalcButton(
                      label: '.',
                      onPressed: () => _onButtonPressed('.'),
                    ),
                    CalcButton(
                      label: '+',
                      type: CalcButtonType.operatorBtn,
                      onPressed: () => _onButtonPressed('+'),
                    ),
                  ]),
                  _buildRow([
                    CalcButton(
                      label: '=',
                      type: CalcButtonType.equals,
                      flex: 4,
                      onPressed: () => _onButtonPressed('='),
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