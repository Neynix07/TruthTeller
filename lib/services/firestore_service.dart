import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference _db = FirebaseFirestore.instance.collection('verifications');

  // 1. Check if we already verified this link
  Future<Map<String, dynamic>?> checkCache(String url) async {
    try {
      // We use the URL as a unique ID (encoded to be safe)
      String docId = _encodeUrl(url);
      
      DocumentSnapshot doc = await _db.doc(docId).get();
      
      if (doc.exists) {
        print("🔥 FOUND IN FIREBASE CACHE!");
        return doc.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print("Cache check error: $e");
    }
    return null; // Not found
  }

  // 2. Save a new verification result
  Future<void> saveResult(String url, Map<String, dynamic> result) async {
    try {
      String docId = _encodeUrl(url);
      
      // Calculate Expiry Date (24 Hours from now)
      DateTime expiry = DateTime.now().add(Duration(hours: 24));

      await _db.doc(docId).set({
        'score': result['score'],
        'summary': result['summary'],
        'matches': result['matches'],
        'timestamp': FieldValue.serverTimestamp(),
        'expireAt': Timestamp.fromDate(expiry), // TTL Field for auto-delete
      });
      
      print("✅ Saved to Firebase!");
    } catch (e) {
      print("Save error: $e");
    }
  }

  // Helper: Makes URL safe to use as a Document ID
  String _encodeUrl(String url) {
    return url.hashCode.toString(); 
  }
}