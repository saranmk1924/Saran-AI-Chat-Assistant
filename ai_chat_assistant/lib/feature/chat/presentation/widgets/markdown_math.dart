import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

/// Finds LaTeX in the AI's text and turns it into a `math` element.
class MathInlineSyntax extends md.InlineSyntax {
  MathInlineSyntax()
      : super(
          r'\$\$([\s\S]+?)\$\$' //                    $$ ... $$  (display)
          r'|\\\[([\s\S]+?)\\\]' //                   \[ ... \]  (display)
          r'|\\\(([\s\S]+?)\\\)' //                   \( ... \)  (inline)
          r'|\$(?![\s$])([^$\n]+?)(?<!\s)\$(?!\d)', // $ ... $    (inline)
        );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final isDisplay = match[1] != null || match[2] != null;
    final tex = (match[1] ?? match[2] ?? match[3] ?? match[4])!.trim();

    final element = md.Element.text('math', tex)
      ..attributes['display'] = isDisplay.toString();
    parser.addNode(element);
    return true;
  }
}

/// Draws a `math` element as a real formula.
class MathBuilder extends MarkdownElementBuilder {
  final TextStyle textStyle;

  MathBuilder({required this.textStyle});

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final tex = element.textContent;
    final isDisplay = element.attributes['display'] == 'true';

    final math = Math.tex(
      tex,
      mathStyle: isDisplay ? MathStyle.display : MathStyle.text,
      textStyle: textStyle,
      // Invalid LaTeX: show the original text, never an error box.
      onErrorFallback: (_) => Text(tex, style: textStyle),
    );

    // A wide display formula scrolls sideways instead of overflowing.
    if (!isDisplay) return math;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: math,
    );
  }
}