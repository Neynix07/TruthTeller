import 'package:cloud_firestore/cloud_firestore.dart';

class VerificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> verifyVideo(String videoUrl) async {
    // 1. Check Firebase (Cache) to save compute/cost
    final query = await _db.collection('verifications').where('url', isEqualTo: videoUrl).get();
    
    if (query.docs.isNotEmpty) {
      return query.docs.first.data();
    }

    // 2. If not found, call AI Verification (SynthID)
    // NOTE: Real SynthID API requires specific GCP setup. We verify logic here.
    final result = await _mockSynthIDCheck(videoUrl);

    // 3. Save result to Firebase
    await _db.collection('verifications').add(result);
    
    return result;
  }

  Future<Map<String, dynamic>> _mockSynthIDCheck(String url) async {
    await Future.delayed(Duration(seconds: 2)); // Simulate API delay
    // Logic: In real life, send URL to Python backend hosting SynthID model
    bool isAiGenerated = url.contains("fake"); // Dummy logic for demo
    
    return {
      'url': url,
      'is_ai': isAiGenerated,
      'confidence': isAiGenerated ? 0.98 : 0.12,
      'verified_at': DateTime.now().toIso8601String(),
      'synth_id_version': '1.0'
    };
  }
}