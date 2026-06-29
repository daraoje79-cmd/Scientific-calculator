import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';

/// Statistics screen: computes mean, median, mode, variance, and
/// standard deviation (both population and sample) for a list of
/// numbers entered by the user.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final TextEditingController _dataController = TextEditingController();
  String _resultText = '';

  /// Parses the comma/space separated input into a list of doubles.
  /// Throws a [FormatException] with a friendly message on invalid input.
  List<double> _parseData(String input) {
    if (input.trim().isEmpty) {
      throw const FormatException('Enter at least one number');
    }
    List<String> parts = input.split(RegExp(r'[,\s]+')).where((s) => s.isNotEmpty).toList();
    List<double> values = [];
    for (String part in parts) {
      double? value = double.tryParse(part.trim());
      if (value == null) {
        throw FormatException('"$part" is not a valid number');
      }
      values.add(value);
    }
    if (values.isEmpty) {
      throw const FormatException('Enter at least one number');
    }
    return values;
  }

  double _mean(List<double> data) {
    return data.reduce((a, b) => a + b) / data.length;
  }

  double _median(List<double> data) {
    List<double> sorted = List.of(data)..sort();
    int n = sorted.length;
    if (n.isOdd) {
      return sorted[n ~/ 2];
    } else {
      return (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
    }
  }

  /// Returns all values that occur most frequently. If every value is
  /// equally frequent (e.g. all unique), returns an empty list to
  /// indicate "no mode".
  List<double> _mode(List<double> data) {
    Map<double, int> counts = {};
    for (double v in data) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    int maxCount = counts.values.reduce((a, b) => a > b ? a : b);
    if (maxCount == 1) return [];
    return counts.entries.where((e) => e.value == maxCount).map((e) => e.key).toList()..sort();
  }

  /// Population variance: divides by n.
  double _populationVariance(List<double> data, double mean) {
    double sumSquares = data.fold(0.0, (sum, v) => sum + (v - mean) * (v - mean));
    return sumSquares / data.length;
  }

  /// Sample variance: divides by (n - 1). Requires at least 2 data points.
  double _sampleVariance(List<double> data, double mean) {
    double sumSquares = data.fold(0.0, (sum, v) => sum + (v - mean) * (v - mean));
    return sumSquares / (data.length - 1);
  }

  String _formatNumber(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  void _calculate() {
    setState(() {
      try {
        List<double> data = _parseData(_dataController.text);
        double mean = _mean(data);
        double median = _median(data);
        List<double> mode = _mode(data);
        double popVariance = _populationVariance(data, mean);
        double popStdDev = _sqrt(popVariance);

        StringBuffer sb = StringBuffer();
        sb.writeln('n = ${data.length}');
        sb.writeln('Sum = ${_formatNumber(data.reduce((a, b) => a + b))}');
        sb.writeln('Mean = ${_formatNumber(mean)}');
        sb.writeln('Median = ${_formatNumber(median)}');
        sb.writeln('Mode = ${mode.isEmpty ? "none" : mode.map(_formatNumber).join(", ")}');
        sb.writeln('Min = ${_formatNumber(data.reduce((a, b) => a < b ? a : b))}');
        sb.writeln('Max = ${_formatNumber(data.reduce((a, b) => a > b ? a : b))}');
        sb.writeln('Range = ${_formatNumber(data.reduce((a, b) => a > b ? a : b) - data.reduce((a, b) => a < b ? a : b))}');
        sb.writeln('Population Variance (σ²) = ${_formatNumber(popVariance)}');
        sb.writeln('Population Std Dev (σ) = ${_formatNumber(popStdDev)}');

        if (data.length > 1) {
          double sampleVariance = _sampleVariance(data, mean);
          double sampleStdDev = _sqrt(sampleVariance);
          sb.writeln('Sample Variance (s²) = ${_formatNumber(sampleVariance)}');
          sb.write('Sample Std Dev (s) = ${_formatNumber(sampleStdDev)}');
        } else {
          sb.write('Sample Variance/Std Dev require at least 2 values');
        }

        _resultText = sb.toString();
      } catch (e) {
        _resultText = e is FormatException ? e.message : 'Error';
      }
    });
  }

  /// Simple Newton's-method square root, avoiding a dependency on
  /// dart:math here since this screen otherwise has none.
  double _sqrt(double value) {
    if (value < 0) return double.nan;
    if (value == 0) return 0;
    double guess = value;
    for (int i = 0; i < 50; i++) {
      guess = 0.5 * (guess + value / guess);
    }
    return guess;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter data values separated by commas or spaces',
              style: TextStyle(color: AppColors.buttonText, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _dataController,
              maxLines: 3,
              style: const TextStyle(color: AppColors.buttonText),
              decoration: InputDecoration(
                hintText: 'e.g. 4, 8, 6, 5, 3, 9, 7',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: AppColors.numberButton,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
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
                _resultText.isEmpty ? 'Results will appear here' : _resultText,
                style: const TextStyle(color: AppColors.screenText, fontFamily: 'monospace', fontSize: 15, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}