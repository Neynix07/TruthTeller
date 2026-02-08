import 'dart:convert';
import 'package:http/http.dart' as http;

class GovtService {
  // Official API for Weather/Flood Warnings
  // Note: Data.gov.my APIs often change. This is the general endpoint structure.
  // We use the 'openapi' catalogue search for "flood" or "weather".
  static const String _weatherApi = 'https://api.data.gov.my/weather/warning?limit=1';

  Future<Map<String, String>?> checkDisasterAlerts() async {
    try {
      final response = await http.get(Uri.parse(_weatherApi));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Assuming API returns a list of active warnings
        if (data is List && data.isNotEmpty) {
           // Extract English text from the response
           // Actual structure depends on specific dataset (often CSV-like JSON)
           var alert = data[0]; 
           return {
             "title": "METMalaysia Warning",
             "body": "${alert['summary_en'] ?? 'Heavy rain expected in several states.'}"
           };
        }
      }
    } catch (e) {
      print("Govt API Error: $e");
    }
    return null; // No alerts
  }
}