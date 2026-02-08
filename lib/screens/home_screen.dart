import 'package:flutter/material.dart';
import '../services/news_service.dart';
import '../services/gemini_service.dart';
import '../models/article_model.dart';
import 'article_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NewsService _newsService = NewsService();
  List<Article> _articles = [];
  bool _isLoading = true;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNews(); // Load default feed
  }

  void _loadNews() async {
    setState(() => _isLoading = true);
    var news = await _newsService.fetchNews();
    if (mounted) {
      setState(() {
        _articles = news;
        _isLoading = false;
      });
    }
  }

  // --- NEW: SMART SEARCH FUNCTION ---
  void _performSearch(String query) async {
    if (query.isEmpty) {
      _loadNews();
      return;
    }

    setState(() => _isLoading = true);

    // 1. Ask AI to "Smart Expand" the query (Fix typos + Add related topics)
    // We run this in the background
    String smartQuery = query;
    try {
      // Use the Gemini Service we created
      final GeminiService _gemini = GeminiService(); 
      smartQuery = await _gemini.expandSearchQuery(query);
    } catch (e) {
      print("Smart search skipped: $e");
    }

    // 2. Search Google with the SMARTER query
    var searchResults = await _newsService.searchNews(smartQuery);
    
    if (mounted) {
      setState(() {
        _articles = searchResults;
        _isLoading = false;
      });
      
      // Optional: Show a snackbar telling the user what we searched for
      if (smartQuery != query) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🤖 AI searched for: '$smartQuery'"),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.blueAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("TruthStream", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      Icon(Icons.verified_user_outlined, color: Colors.blue),
                    ],
                  ),
                  SizedBox(height: 15),
                  
                  // --- SEARCH BAR ---
                  TextField(
                    controller: _searchController,
                    // We search when the user presses "Enter" or "Done" on keyboard
                    onSubmitted: _performSearch,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search any topic (e.g. 'Bitcoin', 'Flood')",
                      hintStyle: TextStyle(color: Colors.grey),
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      // Add a "Clear" button
                      suffixIcon: IconButton(
                        icon: Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _loadNews(); // Reset to home feed
                        },
                      ),
                      filled: true,
                      fillColor: Colors.grey[900],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      contentPadding: EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ],
              ),
            ),
            
            // News List
            Expanded(
              child: _isLoading
                  ? Center(child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text("Searching global news...", style: TextStyle(color: Colors.white54))
                      ],
                    ))
                  : _articles.isEmpty 
                      ? Center(child: Text("No news found. Try a different keyword.", style: TextStyle(color: Colors.grey)))
                      : ListView.builder(
                          itemCount: _articles.length,
                          itemBuilder: (context, index) {
                            return _buildNewsCard(_articles[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsCard(Article article) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (_) => ArticleDetailScreen(
            article: article,
            allArticles: _articles, // Pass the current search results for context
          ))
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 5, offset: Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(article.sourceName, style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12)),
            SizedBox(height: 8),
            Text(article.title, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, height: 1.3)),
            SizedBox(height: 8),
            Text(article.pubDate, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            SizedBox(height: 12),
            Divider(color: Colors.white10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Tap to Verify with AI", style: TextStyle(color: Colors.blueAccent, fontSize: 12)),
                Icon(Icons.arrow_forward_ios, color: Colors.blueAccent, size: 12),
              ],
            )
          ],
        ),
      ),
    );
  }
}