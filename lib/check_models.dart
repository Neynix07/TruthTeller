import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_keys.dart'; 

void main() async {
  final apiKey = ApiKeys.geminiApiKey;
  print("🔍 Asking Google for your available models...");
  
  final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey');
  
  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("\n✅ SUCCESS! These are the ONLY models you can use:\n");
      
      var found = false;
      for (var model in data['models']) {
        // We only want models that generate text
        if (model['supportedGenerationMethods'].contains('generateContent')) {
          String name = model['name'].toString().replaceFirst('models/', '');
          print("• '$name'");
          found = true;
        }
      }
      if (!found) print("No text-generation models found. Your key might be restricted.");
      
    } else {
      print("\n❌ ERROR: ${response.statusCode}");
      print(response.body);
    }
  } catch (e) {
    print("\n❌ CONNECTION ERROR: $e");
  }
}