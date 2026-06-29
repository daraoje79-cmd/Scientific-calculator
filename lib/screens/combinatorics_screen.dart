import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';
import 'package:casio/utils/expression_evaluator.dart';

/// Which combinatorics calculation is currently selected.
enum CombinatoricsOp { permutation, combination, factorial }

/// Permutations & Combinations screen: computes nPr, nCr, and n!.
class CombinatoricsScreen extends StatefulWidget {
  const CombinatoricsScreen({super.key});

  @override
  State<CombinatoricsScreen> createState() => _CombinatoricsScreenState();
}

class _CombinatoricsScreenState extends State<CombinatoricsScreen> {
  CombinatoricsOp _operation = CombinatoricsOp.permutation;
  final TextEditingController _nController = TextEditingController();
  final TextEditingController _rController = TextEditingController();
  String _resultText = '';

  bool get _needsR => _operation != CombinatoricsOp.factorial;

  void _calculate() {
    setState(() {
      try {
        int? n = int.tryParse(_nController.text.trim());
        if (n == null) {
          _resultText = 'Enter a valid whole number for n';
          return;
        }

        if (_operation == CombinatoricsOp.factorial) {
          double result = ExpressionEvaluator.factorial(n);
          _resultText = '$n! = ${_formatNumber(result)}';
          return;
        }

        int? r = int.tryParse(_rController.text.trim());
        if (r == null) {
          _resultText = 'Enter a valid whole number for r';
          return;
        }

        if (_operation == CombinatoricsOp.permutation) {
          double result = ExpressionEvaluator.permutation(n, r);
          _resultText = 'P($n, $r) = ${_formatNumber(result)}';
        } else {
          double result = ExpressionEvaluator.combination(n, r);
          _resultText = 'C($n, $r) = ${_formatNumber(result)}';
        }
      } catch (e) {
        _resultText = e is FormatException ? e.message : 'Error';
      }
    });
  }

  String _formatNumber(double v) {
    if (v == v.roundToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    // Large factorials can exceed integer precision; show in scientific
    // notation-friendly form via toString() in that case.
    return v.toString();
  }

  Widget _buildOpSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: CombinatoricsOp.values.map((op) {
        final bool selected = _operation == op;
        return ChoiceChip(
          label: Text(_opLabel(op)),
          selected: selected,
          onSelected: (_) => setState(() => _operation = op),
          selectedColor: AppColors.accent,
          backgroundColor: AppColors.numberButton,
          labelStyle: TextStyle(
            color: selected ? AppColors.background : AppColors.buttonText,
          ),
        );
      }).toList(),
    );
  }

  String _opLabel(CombinatoricsOp op) {
    switch (op) {
      case CombinatoricsOp.permutation:
        return 'Permutation (nPr)';
      case CombinatoricsOp.combination:
        return 'Combination (nCr)';
      case CombinatoricsOp.factorial:
        return 'Factorial (n!)';
    }
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: AppColors.buttonText),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.accent),
          filled: true,
          fillColor: AppColors.numberButton,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permutations & Combinations')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select calculation',
              style: TextStyle(color: AppColors.buttonText, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildOpSelector(),
            const SizedBox(height: 20),
            _buildInputField('n', _nController),
            if (_needsR) _buildInputField('r', _rController),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.equalsButton,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Calculate', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.screenBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _resultText.isEmpty ? 'Result will appear here' : _resultText,
                style: const TextStyle(color: AppColors.screenText, fontFamily: 'monospace', fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'nPr = n! / (n − r)!\nnCr = n! / (r! × (n − r)!)',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}