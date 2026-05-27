# 🍳 Dish Discovery – Recipe Finder App

A sleek, responsive Flutter application designed to help users search, discover, and view detailed international culinary recipes. This project integrates directly with a real-time external REST API to fetch comprehensive recipe details dynamically.

## 🚀 Key Features
* **Live API Integration:** Fetches accurate, real-time data from the official `TheMealDB` REST API.
* **Smart Search:** Instant lookup for recipes by keyword or ingredient (e.g., *chicken*, *chocolate*, *pizza*).
* **State Management:** Fully implemented utilizing `StatefulWidget` to handle asynchronous network requests, loading states (`CircularProgressIndicator`), and error edge cases.
* **Rich UI/UX:** Features a dynamic list view (`ListView.builder`) with remote images (`Image.network`), categorizations, and smooth navigation to full recipe cards.
* **Comprehensive Detail Screen:** Displays precise ingredient breakdowns with visual check-markers and chronological instructions.

## 🛠️ Architecture & Development Note
Due to an missing local Flutter SDK installation environment on the primary machine, this project was successfully developed, compiled, and verified utilizing **FlutLab.io** (a robust, cloud-based Integrated Development Environment for Flutter). 
All dependencies, packages (including `http`), and network constraints were accurately handled within the cloud workspace.

## 📦 Technical Stack & Packages
* **Framework:** Flutter (Dart)
* **Networking:** `http: ^1.2.0` (for handling asynchronous REST API queries)
* **Data Serialization:** `dart:convert` (for parsing structured JSON responses)

---
*Developed as a structured software engineering assignment.*