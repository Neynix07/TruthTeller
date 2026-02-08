# TruthStream 🔍📰

**TruthStream** is a smart news aggregator application built with **Flutter**. It combines real-time global news feeds with **AI-powered verification** (Google Gemini) to help users distinguish between factual reporting, clickbait, and misinformation.

The app features a "Read Once, Remember Forever" caching system using **Firebase Firestore**, ensuring that once a news article is verified by one user, the result is instantly available to everyone else without consuming additional AI quota.

## 🚀 Key Features

* **Global News Feed:** Aggregates real-time news from major sources (Astro Awani, The Star, Sin Chew, etc.) using RSS.
* **AI Verification:** Uses **Google Gemini 1.5 Flash** to cross-check news articles against other sources and calculate a "Reliability Score."
* **Smart Search:** AI-enhanced search expands user queries (e.g., "crypto" → "Cryptocurrency OR Bitcoin OR Blockchain") to find relevant topics, not just keyword matches.
* **Cloud Caching:** Integrated with **Firebase Firestore** to cache AI results. Verified results load instantly for subsequent users.
* **Auto-Cleanup:** Firebase TTL automatically deletes cached results older than 24 hours to ensure data freshness.
* **Cross-Platform UI:**
    * **Mobile (Android/iOS):** Embedded WebView for seamless reading inside the app.
    * **Desktop/Web:** Smart fallback to the system browser (since WebView is not supported on Windows/Web).

## 🛠 Tech Stack

* **Framework:** Flutter (Dart)
* **AI Engine:** Google Gemini API (1.5 Flash)
* **Database:** Firebase Firestore (with TTL enabled)
* **News Source:** RSS Feeds (via CORS Proxies)

---

## ⚙️ Setup & Installation Guide

Follow these steps to set up the project from scratch on a new machine.

### 1. Prerequisites
Ensure you have the following installed:
* [Flutter SDK](https://docs.flutter.dev/get-started/install)
* [Git](https://git-scm.com/downloads)
* A code editor (VS Code or Android Studio)
* A **Google Gemini API Key** ([Get it here](https://aistudio.google.com/app/apikey))
* A **Firebase Project** (for Firestore)

### 2. Clone the Repository
Open your terminal and run:
```bash
git clone [https://github.com/Papermint155/TurthTeller.git](https://github.com/Papermint155/TurthTeller.git)
cd TurthTeller
```

3. Install Dependencies
Download the required Flutter libraries:

Bash
```
flutter pub get
```
4. Configure API Keys (Important!)
Note: The api_keys.dart file is ignored by Git for security. You must create it manually.

  1.Navigate to lib/services/.
  
  2.Create a new file named api_keys.dart.
  
  3.Paste the following code into it:

Dart
```
class ApiKeys {
  // Replace with your actual Gemini API Key
  static const String geminiApiKey = "YOUR_GEMINI_API_KEY_HERE";
}
```

5. Configure Firebase
Option A (Manual - Easiest for Hackathons):

  -Go to your Firebase Console.
  
  -Download google-services.json (for Android) and place it in android/app/.
  
  -For Web/Windows, ensure your lib/main.dart contains the FirebaseOptions config block.

Option B (CLI - Recommended):

 - Run flutterfire configure in your terminal and follow the prompts.

6. Run the App
-Connect your device or start an emulator, then run:

For Windows / Edge:
Bash 
```
flutter run -d edge
```

For andoird
bash
```
flutter run -d android
```

## 📂 Project Structure
bash
```
lib/
├── models/
│   └── article_model.dart       # News data structure
├── screens/
│   ├── home_screen.dart         # Main feed & Smart Search
│   └── article_detail_screen.dart # AI Verification & Reading Mode
├── services/
│   ├── api_keys.dart            # API Keys (GitIgnored)
│   ├── gemini_service.dart      # AI Logic (Verification & Search Expansion)
│   ├── news_service.dart        # RSS Fetching & Spam Filtering
│   └── firestore_service.dart   # Caching & TTL Logic
└── main.dart                    # App Entry Point & Firebase Init
```


## 🤝 Contributing
Fork the repository.

Create your feature branch (git checkout -b feature/AmazingFeature).

Commit your changes (git commit -m 'Add some AmazingFeature').

Push to the branch (git push origin feature/AmazingFeature).

Open a Pull Request.

## 📄 License
Distributed under the MIT License. See LICENSE for more information.

