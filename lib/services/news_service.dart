import 'package:http/http.dart' as http;
import 'package:webfeed/webfeed.dart';
import '../models/article_model.dart';

class NewsService {
  // 1. Default sources for the "Home Feed"
  final Map<String, String> _defaultSources = {
    'Astro Awani': 'https://corsproxy.io/?' + Uri.encodeComponent('https://news.google.com/rss/search?q=site:astroawani.com&hl=en-MY&gl=MY&ceid=MY:en'),
    'The Star': 'https://corsproxy.io/?' + Uri.encodeComponent('https://www.thestar.com.my/rss/editors-choice/visuals'),
    'Sin Chew': 'https://corsproxy.io/?' + Uri.encodeComponent('https://news.google.com/rss/search?q=site:sinchew.com.my&hl=en-MY&gl=MY&ceid=MY:en'),
    'Nanyang': 'https://corsproxy.io/?' + Uri.encodeComponent('https://news.google.com/rss/search?q=site:enanyang.my&hl=en-MY&gl=MY&ceid=MY:en'),
  };

  // --- FETCH MAIN FEED ---
  Future<List<Article>> fetchNews() async {
    return _fetchFromSources(_defaultSources);
  }

  // --- NEW: SEARCH SPECIFIC TOPIC ---
  Future<List<Article>> searchNews(String query) async {
    // We construct a dynamic Google News RSS URL for the specific topic
    // "when:7d" ensures we only get news from the last 7 days
    String searchUrl = 'https://news.google.com/rss/search?q=$query+when:7d&hl=en-MY&gl=MY&ceid=MY:en';
    
    // Wrap it in the Proxy
    String proxyUrl = 'https://corsproxy.io/?' + Uri.encodeComponent(searchUrl);

    Map<String, String> searchSource = {'Google Search': proxyUrl};
    return _fetchFromSources(searchSource);
  }

  // --- HELPER: Downloads and Parses the Feed ---
  Future<List<Article>> _fetchFromSources(Map<String, String> sources) async {
    List<Article> allNews = [];

    for (var sourceName in sources.keys) {
      try {
        var url = Uri.parse(sources[sourceName]!);
        var response = await http.get(url);

        if (response.statusCode == 200) {
          var feed = RssFeed.parse(response.body);
          if (feed.items != null) {
            for (var item in feed.items!) {
              String cleanTitle = _cleanText(item.title);
              String cleanDesc = _cleanText(item.description ?? item.content?.value);

              // Filter Spam
              if (_isJunk(cleanTitle) || _isJunk(cleanDesc)) continue;

              if (cleanDesc.length < 10) {
                cleanDesc = "Click to read the full coverage of this story.";
              }

              allNews.add(Article(
                sourceName: item.source?.value ?? sourceName,
                title: cleanTitle,
                link: item.link ?? "",
                description: cleanDesc,
                pubDate: item.pubDate?.toString() ?? "Recent",
              ));
            }
          }
        }
      } catch (e) {
        print("Error loading $sourceName: $e");
      }
    }
    
    // Shuffle only if it's the main feed, but for search, relevance matters (Google sorts by relevance automatically)
    if (sources.length > 1) allNews.shuffle();
    return allNews;
  }

  bool _isJunk(String text) {
    String lower = text.toLowerCase();
    List<String> bannedWords = ["shop", "vendor", "faq", "store", "price", "sale", "lazada", "shopee"];
    for (var word in bannedWords) {
      if (lower.contains(word)) return true;
    }
    return false;
  }

  String _cleanText(String? text) {
    if (text == null) return "";
    var cleaned = text.replaceAll(RegExp(r'<[^>]*>'), '');
    cleaned = cleaned.replaceAll('&nbsp;', ' ').replaceAll('&quot;', '"').replaceAll('View Full Coverage on Google News', '');
    return cleaned.trim();
  }
}