import '../index.dart';

class AvoidHardCodedColors extends DartLintRule {
  const AvoidHardCodedColors() : super(code: _code);

  static const _code = LintCode(
    name: 'avoid_hard_coded_colors',
    problemMessage:
        'Avoid hard-coding colors, except for Colors.transparent, such as Color(0xFFFFFF) and Colors.white.\nPlease use \'AppColors\' instead',
  );

  @override
  void run(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    resolver
        .getResolvedUnitResult()
        .then((value) => value.unit.visitChildren(VariableAndArgumentVisitor(
              onVisitInstanceCreationExpression: (InstanceCreationExpression node) {
                node.argumentList.arguments.forEach((element) {
                  if (element is NamedExpression) {
                    if (_isHardCoded(element.expression.toString())) {
                      reporter.atNode(element.expression, code);
                    }
                  } else if (_isHardCoded(element.toString())) {
                    reporter.atNode(element, code);
                  }
                });
              },
              onVisitVariableDeclaration: (VariableDeclaration node) {
                if (node.initializer != null && _isHardCoded(node.initializer.toString())) {
                  reporter.atNode(node.initializer!, code);
                }
              },
              onVisitAssignmentExpression: (AssignmentExpression node) {
                if (_isHardCoded(node.rightHandSide.toString())) {
                  reporter.atNode(node.rightHandSide, code);
                }
              },
              onVisitConstructorFieldInitializer: (ConstructorFieldInitializer node) {
                if (_isHardCoded(node.expression.toString())) {
                  reporter.atNode(node.expression, code);
                }
              },
              onVisitSuperConstructorInvocation: (SuperConstructorInvocation node) {
                node.argumentList.arguments.forEach((element) {
                  if (element is NamedExpression) {
                    if (_isHardCoded(element.expression.toString())) {
                      reporter.atNode(element.expression, code);
                    }
                  } else if (_isHardCoded(element.toString())) {
                    reporter.atNode(element, code);
                  }
                });
              },
              onVisitConstructorDeclaration: (ConstructorDeclaration node) {
                for (final parameter in node.parameters.parameters.whereType<DefaultFormalParameter>()) {
                  final value = parameter.defaultValue;
                  if (value != null && _isHardCoded(value.toSource())) {
                    reporter.atNode(value, code);
                  }
                }
              },
              onVisitArgumentList: (node) {
                node.arguments.forEach((element) {
                  if (element is NamedExpression) {
                    if (_isHardCoded(element.expression.toString())) {
                      reporter.atNode(element.expression, code);
                    }
                  } else if (_isHardCoded(element.toString())) {
                    reporter.atNode(element, code);
                  }
                });
              },
            )));
  }

  bool _isHardCoded(String color) {
    if (color == 'Colors.transparent') {
      return false;
    }

    if (color.replaceAll(' ', '').startsWith('Color(') ||
        color.replaceAll(' ', '').startsWith('Colors.') ||
        color.replaceAll(' ', '').startsWith('Color.')) {
      return true;
    }

    return false;
  }
}
