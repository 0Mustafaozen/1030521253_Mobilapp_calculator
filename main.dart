import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scientific Calculator',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _KeyboardHandler extends StatelessWidget {
  final Widget child;
  final Function(String) onKey;

  const _KeyboardHandler({
    required this.child,
    required this.onKey,
  });

  @override
  Widget build(BuildContext context) {
    return Focus(
      onKey: (node, event) {
        if (event.isKeyPressed(LogicalKeyboardKey.digit0)) {
          onKey('0');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit1)) {
          onKey('1');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit2)) {
          onKey('2');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit3)) {
          onKey('3');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit4)) {
          onKey('4');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit5)) {
          onKey('5');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit6)) {
          onKey('6');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit7)) {
          onKey('7');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit8)) {
          onKey('8');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.digit9)) {
          onKey('9');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.period)) {
          onKey('.');
          return KeyEventResult.handled;
        } else if (event.character == '+') {
          onKey('+');
          return KeyEventResult.handled;
        } else if (event.character == '-') {
          onKey('-');
          return KeyEventResult.handled;
        } else if (event.character == '*') {
          onKey('×');
          return KeyEventResult.handled;
        } else if (event.character == '/') {
          onKey('÷');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.equal)) {
          onKey('=');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.enter)) {
          onKey('=');
          return KeyEventResult.handled;
        } else if (event.isKeyPressed(LogicalKeyboardKey.backspace)) {
          onKey('⌫');
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        display = '0';
      } else if (value == '⌫') {
        if (display.isNotEmpty && display != '0') {
          display = display.substring(0, display.length - 1);
          if (display.isEmpty) display = '0';
        }
      } else if (value == '=') {
        _calculateResult();
      } else if (['sin(', 'cos(', 'tan(', 'log(', 'sqrt('].contains(value)) {
        if (display == '0') {
          display = value;
        } else {
          display += value;
        }
      } else if (value == '(' || value == ')') {
        if (display == '0' && value == '(') {
          display = value;
        } else if (display != '0') {
          display += value;
        }
      } else if (['+', '-', '×', '÷'].contains(value)) {
        if (display.isNotEmpty && display != '0') {
          display += value;
        }
      } else if (value == '^') {
        if (display.isNotEmpty && display != '0') {
          display += value;
        }
      } else if (value == '.') {
        if (!display.endsWith('.') && !display.contains('.')) {
          display += '.';
        }
      } else {
        if (display == '0') {
          display = value;
        } else {
          display += value;
        }
      }
    });
  }

  void _calculateResult() {
    try {
      double result = _evaluateExpression(display);
      setState(() {
        display = _formatResult(result);
      });
    } catch (e) {
      setState(() {
        display = 'Error';
      });
    }
  }

  double _evaluateExpression(String expr) {
    expr = expr.replaceAll('×', '*').replaceAll('÷', '/');
    expr = _replaceFunctions(expr);
    expr = expr.replaceAll('^', '**');
    return _evaluate(expr);
  }

  String _replaceFunctions(String expr) {
    expr = expr.replaceAll('sin(', 'SIN(');
    expr = expr.replaceAll('cos(', 'COS(');
    expr = expr.replaceAll('tan(', 'TAN(');
    expr = expr.replaceAll('log(', 'LOG(');
    expr = expr.replaceAll('sqrt(', 'SQRT(');
    return expr;
  }

  double _evaluate(String expr) {
    final RegExp functionPattern =
        RegExp(r'(SIN|COS|TAN|LOG|SQRT)\(([^)]+)\)');
    String evaluatedExpr = expr;
    while (functionPattern.hasMatch(evaluatedExpr)) {
      evaluatedExpr = evaluatedExpr.replaceFirstMapped(functionPattern, (match) {
        final func = match.group(1)!;
        final argStr = match.group(2)!;
        final arg = _evaluate(argStr);
        switch (func) {
          case 'SIN':
            return (math.sin(arg * math.pi / 180)).toString();
          case 'COS':
            return (math.cos(arg * math.pi / 180)).toString();
          case 'TAN':
            return (math.tan(arg * math.pi / 180)).toString();
          case 'LOG':
            return (math.log(arg) / math.ln10).toString();
          case 'SQRT':
            return (math.sqrt(arg)).toString();
          default:
            return '0';
        }
      });
    }
    return _evaluateSimpleMath(evaluatedExpr);
  }

  double _evaluateSimpleMath(String expr) {
    expr = expr.replaceAll(' ', '');
    expr = _handlePowers(expr);
    return _parseExpression(expr);
  }

  String _handlePowers(String expr) {
    final RegExp powerPattern = RegExp(r'(\d+\.?\d*)\*\*(\d+\.?\d*)');
    return expr.replaceAllMapped(powerPattern, (match) {
      final base = double.parse(match.group(1)!);
      final exp = double.parse(match.group(2)!);
      return (math.pow(base, exp)).toString();
    });
  }

  double _parseExpression(String expr) {
    List<String> tokens = _tokenize(expr);
    return _evaluateTokens(tokens);
  }

  List<String> _tokenize(String expr) {
    List<String> tokens = [];
    String current = '';

    for (int i = 0; i < expr.length; i++) {
      final char = expr[i];
      if ('+-*/()'.contains(char)) {
        if (current.isNotEmpty) {
          tokens.add(current);
          current = '';
        }
        tokens.add(char);
      } else {
        current += char;
      }
    }
    if (current.isNotEmpty) {
      tokens.add(current);
    }
    return tokens;
  }

  double _evaluateTokens(List<String> tokens) {
    while (tokens.contains('(')) {
      int start = tokens.lastIndexOf('(');
      int end = tokens.indexOf(')', start);
      final subResult = _evaluateTokens(tokens.sublist(start + 1, end));
      tokens = [
        ...tokens.sublist(0, start),
        subResult.toString(),
        ...tokens.sublist(end + 1)
      ];
    }
    for (int i = 1; i < tokens.length; i += 2) {
      if (tokens[i] == '*' || tokens[i] == '/') {
        final left = double.parse(tokens[i - 1]);
        final right = double.parse(tokens[i + 1]);
        final result = tokens[i] == '*' ? left * right : left / right;
        tokens = [
          ...tokens.sublist(0, i - 1),
          result.toString(),
          ...tokens.sublist(i + 2)
        ];
        i -= 2;
      }
    }
    double result = double.parse(tokens[0]);
    for (int i = 1; i < tokens.length; i += 2) {
      final right = double.parse(tokens[i + 1]);
      result = tokens[i] == '+' ? result + right : result - right;
    }
    return result;
  }

  String _formatResult(double result) {
    if (result.isNaN || result.isInfinite) {
      return 'Error';
    }
    if (result == result.toInt()) {
      return result.toInt().toString();
    }
    return result.toStringAsFixed(10).replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return _KeyboardHandler(
      onKey: _onButtonPressed,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  reverse: true,
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    display,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _buildButtonRow(['sin(', 'cos(', 'tan(', 'log(']),
                      _buildButtonRow(['sqrt(', '^', '(', ')']),
                      _buildButtonRow(['7', '8', '9', '÷']),
                      _buildButtonRow(['4', '5', '6', '×']),
                      _buildButtonRow(['1', '2', '3', '-']),
                      _buildButtonRow(['0', '.', '⌫', '+']),
                      _buildWideButtonRow(['C', '=']),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonRow(List<String> buttons) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: buttons
            .map((btn) => _buildButton(btn, 1))
            .toList(),
      ),
    );
  }

  Widget _buildWideButtonRow(List<String> buttons) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: buttons
            .map((btn) => _buildButton(btn, 2))
            .toList(),
      ),
    );
  }

  Widget _buildButton(String label, int flex) {
    Color buttonColor;
    Color textColor = Colors.white;

    if (['+', '-', '×', '÷', '(', ')', 'sin(', 'cos(', 'tan(', 'log(', 'sqrt(', '^'].contains(label)) {
      buttonColor = const Color(0xFFEA580C);
    } else if (label == '=') {
      buttonColor = const Color(0xFF16A34A);
    } else {
      buttonColor = const Color(0xFF374151);
    }

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Material(
          color: buttonColor,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _onButtonPressed(label),
            child: Container(
              height: 30,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
