import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';

/// Supported matrix operations.
enum MatrixOp { add, subtract, multiply, determinant, inverse, transpose }

/// Matrix calculator screen: supports 2x2 up to 4x4 matrices with
/// addition, subtraction, multiplication, determinant, inverse, and
/// transpose.
class MatrixScreen extends StatefulWidget {
  const MatrixScreen({super.key});

  @override
  State<MatrixScreen> createState() => _MatrixScreenState();
}

class _MatrixScreenState extends State<MatrixScreen> {
  int _size = 2;
  MatrixOp _operation = MatrixOp.add;

  // Controllers for matrix A and matrix B, sized for the maximum 4x4
  // up front so they don't need to be recreated when size changes.
  final List<List<TextEditingController>> _controllersA = List.generate(
    4,
    (_) => List.generate(4, (_) => TextEditingController(text: '0')),
  );
  final List<List<TextEditingController>> _controllersB = List.generate(
    4,
    (_) => List.generate(4, (_) => TextEditingController(text: '0')),
  );

  String _resultText = '';

  bool get _needsMatrixB =>
      _operation == MatrixOp.add ||
      _operation == MatrixOp.subtract ||
      _operation == MatrixOp.multiply;

  List<List<double>> _readMatrix(List<List<TextEditingController>> controllers) {
    return List.generate(
      _size,
      (i) => List.generate(
        _size,
        (j) => double.tryParse(controllers[i][j].text.trim()) ?? 0.0,
      ),
    );
  }

  List<List<double>> _add(List<List<double>> a, List<List<double>> b) {
    return List.generate(
      _size,
      (i) => List.generate(_size, (j) => a[i][j] + b[i][j]),
    );
  }

  List<List<double>> _subtract(List<List<double>> a, List<List<double>> b) {
    return List.generate(
      _size,
      (i) => List.generate(_size, (j) => a[i][j] - b[i][j]),
    );
  }

  List<List<double>> _multiply(List<List<double>> a, List<List<double>> b) {
    return List.generate(_size, (i) {
      return List.generate(_size, (j) {
        double sum = 0;
        for (int k = 0; k < _size; k++) {
          sum += a[i][k] * b[k][j];
        }
        return sum;
      });
    });
  }

  List<List<double>> _transpose(List<List<double>> a) {
    return List.generate(_size, (i) => List.generate(_size, (j) => a[j][i]));
  }

  /// Computes the determinant of an n x n matrix via Laplace (cofactor)
  /// expansion. This is adequate for the small sizes supported here
  /// (up to 4x4).
  double _determinant(List<List<double>> m) {
    int n = m.length;
    if (n == 1) return m[0][0];
    if (n == 2) return m[0][0] * m[1][1] - m[0][1] * m[1][0];

    double det = 0;
    for (int col = 0; col < n; col++) {
      det += (col.isEven ? 1 : -1) * m[0][col] * _determinant(_minor(m, 0, col));
    }
    return det;
  }

  /// Returns the minor matrix obtained by removing row [rowToRemove] and
  /// column [colToRemove] from [m].
  List<List<double>> _minor(List<List<double>> m, int rowToRemove, int colToRemove) {
    List<List<double>> result = [];
    for (int i = 0; i < m.length; i++) {
      if (i == rowToRemove) continue;
      List<double> newRow = [];
      for (int j = 0; j < m[i].length; j++) {
        if (j == colToRemove) continue;
        newRow.add(m[i][j]);
      }
      result.add(newRow);
    }
    return result;
  }

  /// Computes the inverse of an n x n matrix using the cofactor
  /// (adjugate) method: inverse = adjugate / determinant.
  List<List<double>> _inverse(List<List<double>> m) {
    double det = _determinant(m);
    if (det == 0) {
      throw const FormatException('Matrix is singular (determinant is 0); no inverse exists');
    }
    int n = m.length;
    List<List<double>> cofactors = List.generate(
      n,
      (i) => List.generate(n, (j) {
        double minorDet = _determinant(_minor(m, i, j));
        return ((i + j).isEven ? 1 : -1) * minorDet;
      }),
    );
    // Adjugate is the transpose of the cofactor matrix.
    List<List<double>> adjugate = _transpose(cofactors);
    return List.generate(
      n,
      (i) => List.generate(n, (j) => adjugate[i][j] / det),
    );
  }

  String _formatMatrix(List<List<double>> m) {
    return m
        .map((row) => row.map((v) => _formatNumber(v)).join('\t'))
        .join('\n');
  }

  String _formatNumber(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  void _calculate() {
    setState(() {
      try {
        List<List<double>> a = _readMatrix(_controllersA);
        switch (_operation) {
          case MatrixOp.add:
            _resultText = _formatMatrix(_add(a, _readMatrix(_controllersB)));
            break;
          case MatrixOp.subtract:
            _resultText = _formatMatrix(_subtract(a, _readMatrix(_controllersB)));
            break;
          case MatrixOp.multiply:
            _resultText = _formatMatrix(_multiply(a, _readMatrix(_controllersB)));
            break;
          case MatrixOp.determinant:
            _resultText = 'det(A) = ${_formatNumber(_determinant(a))}';
            break;
          case MatrixOp.inverse:
            _resultText = _formatMatrix(_inverse(a));
            break;
          case MatrixOp.transpose:
            _resultText = _formatMatrix(_transpose(a));
            break;
        }
      } catch (e) {
        _resultText = e is FormatException ? e.message : 'Error';
      }
    });
  }

  Widget _buildMatrixGrid(String label, List<List<TextEditingController>> controllers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.buttonText, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Column(
          children: List.generate(_size, (i) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: List.generate(_size, (j) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: SizedBox(
                      width: 56,
                      child: TextField(
                        controller: controllers[i][j],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.buttonText),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.numberButton,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Matrix Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Matrix size', style: TextStyle(color: AppColors.buttonText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [2, 3, 4].map((n) {
                final bool selected = _size == n;
                return ChoiceChip(
                  label: Text('$n × $n'),
                  selected: selected,
                  onSelected: (_) => setState(() => _size = n),
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.numberButton,
                  labelStyle: TextStyle(color: selected ? AppColors.background : AppColors.buttonText),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Operation', style: TextStyle(color: AppColors.buttonText, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MatrixOp.values.map((op) {
                final bool selected = _operation == op;
                return ChoiceChip(
                  label: Text(_opLabel(op)),
                  selected: selected,
                  onSelected: (_) => setState(() => _operation = op),
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.numberButton,
                  labelStyle: TextStyle(color: selected ? AppColors.background : AppColors.buttonText),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _buildMatrixGrid('Matrix A', _controllersA),
            if (_needsMatrixB) ...[
              const SizedBox(height: 16),
              _buildMatrixGrid('Matrix B', _controllersB),
            ],
            const SizedBox(height: 20),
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
          ],
        ),
      ),
    );
  }

  String _opLabel(MatrixOp op) {
    switch (op) {
      case MatrixOp.add:
        return 'A + B';
      case MatrixOp.subtract:
        return 'A − B';
      case MatrixOp.multiply:
        return 'A × B';
      case MatrixOp.determinant:
        return 'det(A)';
      case MatrixOp.inverse:
        return 'A⁻¹';
      case MatrixOp.transpose:
        return 'Aᵗ';
    }
  }
}