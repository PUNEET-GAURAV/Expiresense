# 🔥 Firebase Setup Walkthrough

You are right at the beginning! Here is exactly what to do from that "Welcome to Firebase" screen.

## Phase 1: Create the Project
1.  **Click the big "Create a project" button** (or "Get started with a Firebase project").
2.  **Enter a Project Name**: Type `ExpireSensor`.
3.  **Google Analytics**: You can turn this **OFF** for now (simplifies setup).
4.  Click **"Create project"**.
5.  Wait a moment, then click **"Continue"**.

## Phase 2: Connect Android
You will now see the Project Overview page.
1.  Click the **Android Icon** (looks like a little robot head) in the center of the screen to "Add an app".
2.  **Android package name**: Paste this EXACTLY:
    ```
    com.example.expscanner
    ```
    *(Leave "App nickname" and "Debug signing certificate SHA-1" blank for a second—actually, let's add the SHA-1 NOW to save time).*
3.  **Debug signing certificate SHA-1**: Paste the key I generated for you:
    ```
    5E:6C:30:01:63:1E:03:58:15:02:BF:45:14:86:E0:CD:DB:F5:E8:14
    ```
4.  Click **"Register app"**.

## Phase 3: The Config File (Crucial)
1.  Click **"Download google-services.json"**.
2.  **Save/Move this file** to your project folder on your computer at this path:
    `C:\expscanner\android\app\google-services.json`
    *(Overwrite the existing file if asked)*.
3.  Click **Next** -> **Next** -> **Continue to console**.

## Phase 4: Enable Google Login
1.  On the left sidebar, click **Build** -> **Authentication**.
2.  Click **"Get started"**.
3.  Select **"Google"** from the "Sign-in method" list.
4.  **Enable** the toggle switch.
5.  **Support email**: Select your email address from the dropdown.
6.  Click **"Save"**.

✅ **DONE!** Restart your app, and it will work.
