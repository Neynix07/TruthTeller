import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'package:flutter/foundation.dart'; // Needed to check Web/Windows
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article_model.dart';
import '../services/gemini_service.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;
  final List<Article> allArticles;

  const ArticleDetailScreen({
    super.key, 
    required this.article,
    required this.allArticles
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  
  final GeminiService _gemini = GeminiService();
  WebViewController? _webController; 
  
  bool _isLoadingAI = true;
  Map<String, dynamic>? _aiResult;
  int _selectedTab = 0; 

 @override
  void initState() {
    super.initState();
    _startVerification();
    
    // --- CRASH FIX ---
    // Only initialize WebView if we are on Android or iOS.
    // We check !kIsWeb first to avoid errors on the web.
    // Then we check the specific platform.
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      try {
        _webController = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(widget.article.link));
      } catch (e) {
        print("WebView error: $e");
      }
    }
    // On Windows or Web, _webController stays NULL.
    // This triggers the "External Source" screen automatically.
  }

 final FirestoreService _firestore = FirestoreService(); // Add this line

  void _startVerification() async {
    setState(() => _isLoadingAI = true);

    // STEP 1: Check Firebase Cache First
    var cachedResult = await _firestore.checkCache(widget.article.link);

    if (cachedResult != null) {
      // USE CACHED DATA (Fast!)
      if (mounted) {
        setState(() {
          _aiResult = cachedResult;
          _isLoadingAI = false;
        });
      }
      return; // Stop here, don't call Gemini
    }

    // STEP 2: If not in cache, Call Gemini (Slow & Costs Quota)
    List<String> otherHeadlines = widget.allArticles
        .where((a) => a.title != widget.article.title)
        .map((a) => "${a.sourceName}: ${a.title}")
        .toList();

    try {
      final result = await _gemini.verifyNews(
        widget.article.title, 
        widget.article.sourceName,
        widget.article.description,
        otherHeadlines
      );

      // STEP 3: Save to Firebase for next time
      _firestore.saveResult(widget.article.link, result);

      if (mounted) {
        setState(() {
          _aiResult = result;
          _isLoadingAI = false;
        });
      }
    } catch (e) {
      print("Gemini Failed: $e");
      // Handle error UI here
      if (mounted) setState(() => _isLoadingAI = false);
    }
  }

  void _launchURL() async {
    final uri = Uri.parse(widget.article.link);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          _selectedTab == 0 ? "AI Analysis" : "Original Source", 
          style: TextStyle(fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xFF121212),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: "AI Analysis"),
          BottomNavigationBarItem(icon: Icon(Icons.public), label: "Read Article"),
        ],
      ),
      body: _selectedTab == 0 ? _buildAIView() : _buildReadView(),
    );
  }

  Widget _buildAIView() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF1E1E1E), 
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.newspaper, color: Colors.blueAccent, size: 18),
                    SizedBox(width: 8),
                    Text(widget.article.sourceName, style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
                SizedBox(height: 12),
                Text(widget.article.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 12),
                Text(
                  widget.article.description.isEmpty ? "No description available." : widget.article.description,
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _launchURL,
                    icon: Icon(Icons.open_in_new, size: 16),
                    label: Text("Open Original Source"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blueAccent,
                      side: BorderSide(color: Colors.blueAccent.withOpacity(0.5)),
                    ),
                  ),
                )
              ],
            ),
          ),
          SizedBox(height: 25),
          if (_isLoadingAI)
             Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
          else
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF4527A0)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text("${_aiResult!['score']}%", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text("Reliability Score", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  SizedBox(height: 20),
                  Text(_aiResult!['summary'], textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.white)),
                  SizedBox(height: 20),
                  
                  // SAFE MATCH DISPLAY
                  _buildMatchRow(
                    (_aiResult!['matches'] != null && _aiResult!['matches'].length > 0)
                        ? _aiResult!['matches'][0] 
                        : "No direct match found"
                  ),
                  SizedBox(height: 5),
                  _buildMatchRow(
                    (_aiResult!['matches'] != null && _aiResult!['matches'].length > 1)
                        ? _aiResult!['matches'][1] 
                        : "Checked global knowledge base"
                  ),
                ],
              ),
            )
        ],
      ),
    );
  }

 Widget _buildReadView() {
    // 1. CHECK: Are we on a Phone? (Android/iOS)
    if (!kIsWeb && _webController != null) {
      return WebViewWidget(controller: _webController!);
    }

    // 2. FALLBACK: Windows / Web
    return Container(
      width: double.infinity,
      color: Colors.black,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.public, size: 80, color: Colors.blueAccent.withOpacity(0.5)),
          SizedBox(height: 30),
          Text(
            "External Source",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "This news source requires a full browser to view correctly.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          SizedBox(height: 40),
          ElevatedButton.icon(
            onPressed: _launchURL,
            icon: Icon(Icons.open_in_new),
            label: Text("Open Article in Browser"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 18),
              textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildMatchRow(String text) {
    return Row(children: [
      Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
      SizedBox(width: 8),
      Expanded(child: Text(text, style: TextStyle(color: Colors.white70, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
    ]);
  }
}