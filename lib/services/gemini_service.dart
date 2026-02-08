import 'package:google_generative_ai/google_generative_ai.dart';
import '../api_keys.dart';

class GeminiService {
  late final GenerativeModel _model;

  Future<String> expandSearchQuery(String userQuery) async {
    final prompt = '''
      The user is searching for news about: "$userQuery".
      
      Task:
      1. Correct any spelling errors (e.g. "cyptocurrency" -> "cryptocurrency").
      2. Identify 2-3 strongly related keywords (e.g. for "Apple", add "iPhone" and "Tim Cook").
      3. Return a SINGLE string combining them with OR operators.
      
      Example Input: "Tesla"
      Example Output: Tesla OR Elon Musk OR EV
      
      Output strictly the query string. No other text.
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      String expanded = response.text?.replaceAll('\n', ' ').trim() ?? userQuery;
      print("Original: $userQuery | AI Expanded: $expanded"); // Debug print
      return expanded;
    } catch (e) {
      print("AI Search Expansion failed: $e");
      return userQuery; // Fallback to original if AI fails
    }
  }

  GeminiService() {
    _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: ApiKeys.geminiApiKey);
  }

  // Now accepts 'otherHeadlines' to do a REAL comparison
  Future<Map<String, dynamic>> verifyNews(String title, String source, String content, List<String> otherHeadlines) async {
    
    // We join the other headlines into a single string for the AI to read
    String headlinesContext = otherHeadlines.take(20).join("\n- ");

    final prompt = '''
      You are a Verification System.
      
      TARGET ARTICLE:
      Source: $source
      Title: "$title"
      Content: "$content"

      AVAILABLE OTHER NEWS IN DATABASE:
      - $headlinesContext

      TASK:
      1. Search the "AVAILABLE OTHER NEWS" list for any headlines that match the topic of the TARGET ARTICLE.
      2. If a match is found, compare them. Are they saying the same thing?
      3. If no match is found, cross-check against your general knowledge.
      
      OUTPUT FORMAT (Strict):
      SCORE: [0-100]
      SUMMARY: [1 sentence conclusion]
      MATCH_1: [Headline of matching news OR "No local match found"]
      MATCH_2: [Headline of second match OR "checked global database"]
      REASON: [Why did you give this score?]
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? "";
      
      // Default Values
      String score = "50";
      String summary = "Waiting for analysis...";
      String m1 = "Analyzing database...";
      String m2 = "Checking global records...";
      String reason = "Processing data...";

      // Robust Parsing (prevents the Red Screen crash)
      final lines = text.split('\n');
      for (var line in lines) {
        line = line.trim();
        if (line.startsWith("SCORE:")) score = line.replaceAll("SCORE:", "").trim();
        if (line.startsWith("SUMMARY:")) summary = line.replaceAll("SUMMARY:", "").trim();
        if (line.startsWith("MATCH_1:")) m1 = line.replaceAll("MATCH_1:", "").trim();
        if (line.startsWith("MATCH_2:")) m2 = line.replaceAll("MATCH_2:", "").trim();
        if (line.startsWith("REASON:")) reason = line.replaceAll("REASON:", "").trim();
      }

      return {
        "score": score,
        "summary": summary,
        "matches": [m1, m2],
        "reason": reason
      };

    } catch (e) {
      print("AI Error: $e");
      return {
        "score": "0",
        "summary": "AI Service Unavailable",
        "matches": ["System Error", "Try again"],
        "reason": "Connection failed"
      };
    }
  }
}