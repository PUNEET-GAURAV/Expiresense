# Google Maps Setup Instructions

To use the Google Maps feature in ExpireSensor, you need to add your own Google Maps API key.

## Step 1: Get a Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable **Maps SDK for Android** from the API Library
4. Go to **Credentials** > **Create Credentials** > **API Key**
5. Copy the API key

## Step 2: Add the API Key to Your App

1. Open the file: `android/app/src/main/AndroidManifest.xml`
2. Find this line:
   ```xml
   android:value="YOUR_GOOGLE_MAPS_API_KEY"
   ```
3. Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key

## Step 3: Rebuild the App

Run:
```bash
flutter clean
flutter pub get
flutter run
```

## Note
- The API key is free for basic usage (up to 28,000 map loads/month)
- Keep your API key private and don't share it publicly
- You can restrict the API key to your app's package name for security
