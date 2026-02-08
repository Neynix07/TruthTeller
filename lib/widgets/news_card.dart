import 'package:flutter/material.dart';
import '../models/article_model.dart';
import '../services/gemini_service.dart';

class NewsCard extends StatefulWidget {
  final Article article;
  NewsCard({required this.article});

  @override
  _NewsCardState createState() => _NewsCardState();
}

class _NewsCardState extends State<NewsCard> {
  String? _analysis;
  bool _isChecking = false;

  void _analyze() async {
    setState(() => _isChecking = true);
    final gemini = GeminiService();
    String result = await gemini.crossCheckArticle(
      widget.article.title, 
      widget.article.description ?? ""
    );
    setState(() {
      _analysis = result;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: Colors.blue, child: Text("N")),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.article.sourceName, 
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(widget.article.title, style: TextStyle(color: Colors.white, fontSize: 16)),
            if (widget.article.urlToImage != null)
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Image.network(widget.article.urlToImage!),
              ),
            SizedBox(height: 10),
            Divider(color: Colors.grey),
            if (_analysis != null)
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[900]!.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue)
                ),
                child: Text("Gemini Cross-Check:\n$_analysis", style: TextStyle(color: Colors.white70, fontSize: 12)),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  icon: _isChecking ? SizedBox(width:16, height:16, child:CircularProgressIndicator(strokeWidth: 2)) : Icon(Icons.fact_check_outlined),
                  label: Text("Verify & Rate"),
                  onPressed: _analyze,
                ),
                Icon(Icons.share, color: Colors.grey),
              ],
            )
          ],
        ),
      ),
    );
  }
}