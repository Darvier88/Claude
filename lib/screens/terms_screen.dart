import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class TermsScreen extends StatelessWidget {
  final String title;
  final String content;

  const TermsScreen({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Markdown(
        data: content,
        padding: const EdgeInsets.all(16),
        styleSheet: MarkdownStyleSheet(
          h1: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          h2: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          h3: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          p: TextStyle(fontSize: 16),
          blockquote: TextStyle(
            fontStyle: FontStyle.italic,
            color: Colors.grey[600],
          ),
          listBullet: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
