import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

/// Angle mode used for trigonometric functions.
enum AngleMode { degrees, radians }

/// Evaluates calculator expression strings (e.g. "12+5*sin(30)").
///
/// This wraps the math_expressions package and adds support for:
/// - Degree/Radian aware trig functions (sin, cos, tan, asin, acos, atan)
/// - Hyperbolic trig functions (sinh, cosh, tanh)
/// - Factorial using "!" (e.g. "5!")
/// - Square root symbol "√", power symbol "^", and "π" / "e" constants
class ExpressionEvaluator {
  static AngleMode angleMode = AngleMode.degrees;

  /// Evaluates [rawExpression] and returns the numeric result.
  /// Throws a [FormatException] with a friendly message if evaluation fails.
  static double evaluate(String rawExpression) {
    if (rawExpression.trim().isEmpty) {
      throw const FormatException('Empty expression');
    }

    String expr = _preprocess(rawExpression);

    try {
      Parser parser = Parser();
      Expression parsedExpr = parser.parse(expr);
      ContextModel contextModel = ContextModel();
      double result = parsedExpr.evaluate(EvaluationType.REAL, contextModel);

      if (result.isNaN || result.isInfinite) {
        throw const FormatException('Math error');
      }
      return result;
    } catch (e) {
      throw const FormatException('Invalid expression');
    }
  }

  /// Preprocesses the raw input string into something math_expressions
  /// can evaluate correctly.
  static String _preprocess(String input) {
    String expr = input;

    // Replace calculator symbols with parser-friendly equivalents.
    expr = expr.replaceAll('×', '*');
    expr = expr.replaceAll('÷', '/');
    expr = expr.replaceAll('π', math.pi.toString());
    expr = expr.replaceAll('√', 'sqrt');
    // Replace the Euler's number symbol with its numeric value. This is
    // done with a word-boundary regex (rather than a plain replaceAll)
    // so it doesn't corrupt function names that contain the letter 'e'.
    expr = expr.replaceAll(RegExp(r'(?<![a-zA-Z])e(?![a-zA-Z])'), math.e.toString());

    // Handle factorial: replace "n!" with its computed numeric value,
    // since math_expressions has no native factorial support.
    expr = _handleFactorials(expr);

    // Resolve degree-aware trig, hyperbolic trig, and logarithm function
    // calls, innermost-first, so any level of nesting (e.g.
    // "log(sin(30))" or "sinh(log(2))") is handled correctly.
    expr = _resolveSpecialFunctions(expr);

    return expr;
  }

  /// Repeatedly finds the innermost call to one of the "special" functions
  /// below (the ones math_expressions cannot evaluate directly, or whose
  /// behaviour we need to control ourselves for degree/radian handling)
  /// and replaces it with its computed numeric value. Resolving innermost
  /// calls first guarantees correct results for any nesting, e.g.
  /// "log(sin(30))" or "sinh(log(2))".
  static String _resolveSpecialFunctions(String expr) {
    Map<String, double Function(double)> functions = {
      'sin': (x) => math.sin(_toRadians(x)),
      'cos': (x) => math.cos(_toRadians(x)),
      'tan': (x) => math.tan(_toRadians(x)),
      'asin': (x) => _fromRadians(math.asin(x)),
      'acos': (x) => _fromRadians(math.acos(x)),
      'atan': (x) => _fromRadians(math.atan(x)),
      'sinh': (x) => (math.exp(x) - math.exp(-x)) / 2,
      'cosh': (x) => (math.exp(x) + math.exp(-x)) / 2,
      'tanh': (x) {
        final double ex = math.exp(x);
        final double enx = math.exp(-x);
        return (ex - enx) / (ex + enx);
      },
      'log': (x) {
        if (x <= 0) throw const FormatException('Logarithm requires a positive number');
        return math.log(x) / math.ln10;
      },
      'ln': (x) {
        if (x <= 0) throw const FormatException('Logarithm requires a positive number');
        return math.log(x);
      },
    };

    String result = expr;
    final RegExp namePattern =
        RegExp(r'\b(sinh|cosh|tanh|asin|acos|atan|sin|cos|tan|log|ln)\(');

    while (true) {
      // Find the call whose matching closing paren comes soonest, i.e.
      // the innermost call currently in the string.
      RegExpMatch? bestMatch;
      int? bestClose;
      for (final m in namePattern.allMatches(result)) {
        final int openParenIndex = m.end - 1;
        final int? closeIndex = _findMatchingParen(result, openParenIndex);
        if (closeIndex == null) continue;
        if (bestClose == null || closeIndex < bestClose) {
          bestMatch = m;
          bestClose = closeIndex;
        }
      }
      if (bestMatch == null || bestClose == null) break;

      String name = bestMatch.group(1)!;
      int openParenIndex = bestMatch.end - 1;
      String argExpr = result.substring(openParenIndex + 1, bestClose);
      double argValue = _evaluateNumericSubExpression(argExpr);
      double computed = functions[name]!(argValue);

      // Wrap in parentheses so a negative result (e.g. "-0.5") can't be
      // misread as a binary operator when adjacent to another operator,
      // e.g. "5*(-0.5)" instead of the ambiguous "5*-0.5".
      result = result.substring(0, bestMatch.start) +
          '(${computed.toString()})' +
          result.substring(bestClose + 1);
    }
    return result;
  }

  /// Converts [degreesOrRadians] to radians if the calculator is currently
  /// in degree mode; otherwise returns it unchanged.
  static double _toRadians(double degreesOrRadians) {
    return angleMode == AngleMode.degrees
        ? degreesOrRadians * math.pi / 180
        : degreesOrRadians;
  }

  /// Converts a radians value back to degrees if the calculator is
  /// currently in degree mode; otherwise returns it unchanged.
  static double _fromRadians(double radians) {
    return angleMode == AngleMode.degrees ? radians * 180 / math.pi : radians;
  }

  /// Given the index of an opening '(' in [text], returns the index of its
  /// matching closing ')', or null if unbalanced.
  static int? _findMatchingParen(String text, int openIndex) {
    int depth = 0;
    for (int i = openIndex; i < text.length; i++) {
      if (text[i] == '(') depth++;
      if (text[i] == ')') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return null;
  }

  /// Replaces "5!" or "(expr)!" with its computed numeric factorial value.
  /// math_expressions has no built-in factorial function, so factorials
  /// are resolved to plain numbers here before parsing.
  static String _handleFactorials(String expr) {
    final RegExp factorialPattern = RegExp(r'(\d+(\.\d+)?)!');
    String result = expr;
    while (factorialPattern.hasMatch(result)) {
      result = result.replaceAllMapped(factorialPattern, (match) {
        String operand = match.group(1)!;
        double value = double.parse(operand);
        if (value < 0 || value != value.roundToDouble()) {
          throw const FormatException('Factorial requires a non-negative integer');
        }
        double computed = factorial(value.toInt());
        return computed.toString();
      });
    }
    return result;
  }

  /// Evaluates a numeric-only sub-expression (no custom functions) using
  /// the parser, used internally to resolve arguments of sin/cos/tan/
  /// sinh/cosh/tanh/log/ln before substituting their computed numeric
  /// result back into the outer expression.
  static double _evaluateNumericSubExpression(String expr) {
    try {
      Parser parser = Parser();
      Expression parsedExpr = parser.parse(expr);
      ContextModel contextModel = ContextModel();
      return parsedExpr.evaluate(EvaluationType.REAL, contextModel);
    } catch (e) {
      throw const FormatException('Invalid expression inside function call');
    }
  }

  /// Computes the factorial of a non-negative integer [n].
  /// Used by higher-level screens (e.g. permutations/combinations).
  static double factorial(int n) {
    if (n < 0) {
      throw const FormatException('Factorial of negative number');
    }
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  /// nPr = n! / (n-r)!
  static double permutation(int n, int r) {
    if (r > n || r < 0 || n < 0) {
      throw const FormatException('Invalid permutation input');
    }
    return factorial(n) / factorial(n - r);
  }

  /// nCr = n! / (r! * (n-r)!)
  static double combination(int n, int r) {
    if (r > n || r < 0 || n < 0) {
      throw const FormatException('Invalid combination input');
    }
    return factorial(n) / (factorial(r) * factorial(n - r));
  }
}