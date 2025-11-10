import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '';

  final List<String> buttons = [
    'AC', '÷', '×', '⌫',
    '7', '8', '9', '−',
    '4', '5', '6', '+',
    '1', '2', '3', '=',
    '0', '.',
  ];

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'AC') {
        _expression = '';
        _result = '';
      } else if (buttonText == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (buttonText == '=') {
        _calculate();
      } else {
        if (_isInvalidInput(buttonText)) return;
        _expression += buttonText;
      }
    });
  }

  bool _isInvalidInput(String newChar) {
    if (_expression.isEmpty && ['+', '−', '×', '÷'].contains(newChar)) return true;
    if (_expression.isNotEmpty &&
        ['+', '−', '×', '÷'].contains(_expression[_expression.length - 1]) &&
        ['+', '−', '×', '÷'].contains(newChar)) return true;
    return false;
  }

  void _calculate() {
    try {
      String exp = _expression.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
      final result = _evaluate(exp);
      _result = result.toString();
    } catch (_) {
      _result = 'Error';
    }
  }

  double _evaluate(String expression) {
    // Using Dart's built-in expression evaluator via 'dart:math' would be unsafe,
    // so we parse safely using 'RegExp' and basic arithmetic
    final tokens = RegExp(r'(\d+\.?\d*|\+|\-|\*|\/)').allMatches(expression).map((m) => m.group(0)!).toList();

    // Convert infix to postfix and evaluate
    final output = <String>[];
    final ops = <String>[];
    final prec = {'+': 1, '-': 1, '*': 2, '/': 2};

    for (var token in tokens) {
      if (double.tryParse(token) != null) {
        output.add(token);
      } else {
        while (ops.isNotEmpty && prec[ops.last]! >= prec[token]!) {
          output.add(ops.removeLast());
        }
        ops.add(token);
      }
    }
    output.addAll(ops.reversed);

    final stack = <double>[];
    for (var token in output) {
      if (double.tryParse(token) != null) {
        stack.add(double.parse(token));
      } else {
        final b = stack.removeLast();
        final a = stack.removeLast();
        switch (token) {
          case '+':
            stack.add(a + b);
            break;
          case '-':
            stack.add(a - b);
            break;
          case '*':
            stack.add(a * b);
            break;
          case '/':
            stack.add(a / b);
            break;
        }
      }
    }
    return stack.last;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        actions: [
          IconButton(
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.wb_sunny
                : Icons.nightlight_round),
            onPressed: () {
              // Use inherited provider to toggle theme
              final provider = context.findAncestorStateOfType<State<StatefulWidget>>()?.context
                  .dependOnInheritedWidgetOfExactType<InheritedTheme>();
            },
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            alignment: Alignment.centerRight,
            child: Text(
              _expression,
              style: const TextStyle(fontSize: 32),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            alignment: Alignment.centerRight,
            child: Text(
              _result,
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(),
          Expanded(
            child: GridView.builder(
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final text = buttons[index];
                final isOperator = ['+', '−', '×', '÷', '='].contains(text);
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isOperator
                        ? Colors.orangeAccent
                        : Theme.of(context).colorScheme.secondaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _buttonPressed(text),
                  child: Text(
                    text,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
