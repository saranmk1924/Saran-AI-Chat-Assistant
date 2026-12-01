import 'package:ai_chat_assistant/feature/chat/presentation/widgets/markdown_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown/markdown.dart' as md;

String _html(String source) =>
    md.markdownToHtml(source, inlineSyntaxes: [MathInlineSyntax()]);

int _count(String html) => '<math'.allMatches(html).length;

void main() {
  test('single-letter formulas are found', () {
    expect(_count(_html(r'Sides $a$ and $b$.')), 2);
  });

  test('a formula inside brackets is found', () {
    expect(_count(_html(r'the side ($a$) is 3')), 1);
  });

  test('a formula inside bold is found', () {
    final html = _html(r'**$a^2 + b^2 = c^2$**');
    expect(_count(html), 1);
    expect(html, contains('<strong><math'));
  });

  test('dollar amounts are not treated as maths', () {
    expect(_count(_html(r'I paid $5 and $10 for lunch')), 0);
  });

  test('display and bracket styles are found', () {
    expect(_html(r'$$x^2$$'), contains('display="true"'));
    expect(_html(r'see \(a=0\) here'), contains('display="false"'));
    expect(_html(r'\[ x = 1 \]'), contains('display="true"'));
  });
}