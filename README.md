# 🚀 Expiresense: Smart Expiry Tracker & Food Rescue 🍎

**Expiresense** (formerly ExpiryGuard) is a powerful, AI-driven Flutter application designed to eliminate food waste in your home and community. It helps you track product expiry dates with precision and provides a seamless way to donate surplus food to local NGOs.

---

## ✨ Key Features

### 🔍 Specialized Scanning
*   **Smart Barcode Scanner**: Instantly identifies products using the Open Food Facts API. Fetches name, brand, and quantity automatically.
*   **Precision Expiry OCR**: A dedicated high-resolution camera with a "Yellow Focus Box" designed specifically to read tiny expiry dates on labels.
*   **Temporal Intelligence**: Automatically distinguishes between "Manufacturing Date" and "Expiry Date" on product labels.

### 📊 Waste Analytics Dashboard
*   **Financial Insights**: Track the money lost to expired products.
*   **Environmental Impact**: Visualize your CO2 footprint saved by reducing waste.
*   **Usage Trends**: Monitor your consumption habits with beautiful, interactive charts.

### 🤝 Food Donation Dashboard (Ranchi, Jharkhand)
*   **Direct Donation**: List your surplus food items for donation in seconds.
*   **Verified NGO Network**: Connected with local partners in Ranchi, including:
    *   *Sunmargam Foundation*
    *   *Jharkhand Swabhiman*
    *   *Paradise Ranchi*
*   **Live Map Fetch**: Real-time synchronization with Google Maps to find the nearest active NGOs in the Jharkhand region.

---

## 🛠️ Tech Stack

*   **Framework**: Flutter (Dart)
*   **AI/ML**: Google ML Kit (Barcode Scanning & Text Recognition)
*   **Backend**: Firebase (Authentication & Cloud Sync)
*   **Database**: SQLite (Offline-first local storage)
*   **API**: Open Food Facts (Product Metadata)

---

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (3.0.0+)
*   Android Studio / VS Code
*   Firebase Project Setup

### Installation

1.  **Clone the Repository**:
    ```bash
    git clone https://github.com/alexaman000r/Expiresense.git
    ```

2.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Setup Firebase**:
    *   Place your `google-services.json` in `android/app/`.

4.  **Run the App**:
    ```bash
    flutter run
    ```

---

## 🌍 Community & Impact

Expiresense is more than just a tracker; it's a movement to build a zero-waste community, starting with the **Ranchi** region. Every item saved or donated contributes to a more sustainable future.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---
*Created with ❤️ for a greener planet.*
