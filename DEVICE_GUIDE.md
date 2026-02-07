# 📱 Final Step: Fix SDK and Connect Device

The app code is ready! You have one final setup step in Android Studio to fix the "Unable to locate SDK" error.

---

## 🦾 **CRITICAL STEP: Fix the "Unable to Locate SDK" Error**

The reason you see "Unable to locate Android SDK" is because a small component called **"Command-line Tools"** is missing.

**Do this right now:**
1.  Open **Android Studio**.
2.  On the Welcome screen, click **"More Actions"** -> **"SDK Manager"** (or go to **Settings** -> **Languages & Frameworks** -> **Android SDK**).
3.  Click the **"SDK Tools"** tab (middle tab).
4.  Find **"Android SDK Command-line Tools (latest)"** and **Check the box**.
5.  Click **"Apply"** at the bottom.
6.  Wait for it to download and click **"Finish"**.

**Once done, run this command to accept licenses:**
```cmd
C:\FlutterSDK\flutter\bin\flutter.bat doctor --android-licenses
```

---

---

## 📲 **Step 2: Connect a Real Android Phone (Easiest)**

1.  **Plug your phone** into your PC using a good USB cable.
2.  **Enable Developer Options**:
    *   Go to phone **Settings** -> **About Phone**.
    *   Tap **"Build Number"** 7 times until it says "You are now a developer".
3.  **Enable USB Debugging**:
    *   Go to phone **Settings** -> **System** -> **Developer Options**.
    *   Turn on **USB Debugging**.
4.  **Accept the Prompt**:
    *   Look at your phone screen. A box will pop up saying "Allow USB Debugging?".
    *   Check "Always allow" and tap **OK**.

---

## 💻 **Step 3: OR Start an Emulator (Virtual Phone)**

1.  Open **Android Studio**.
2.  On the Welcome screen, click **"More Actions"** -> **"Virtual Device Manager"**.
3.  If you see a device list, click the **"Play" (Triangle) button** to start one.
4.  If the list is empty, click **"Create Device"** and follow the steps to download a phone image (e.g., Pixel 7).

---

## ✅ **Step 4: Verify and Run**

Once your phone is connected or emulator is running, run these:

1.  **Check if Flutter sees it**:
    ```cmd
    C:\FlutterSDK\flutter\bin\flutter.bat devices
    ```
    *(You should see your phone name in the list)*

2.  **Run the App**:
    ```cmd
    C:\FlutterSDK\flutter\bin\flutter.bat run
    ```

---

## 🆘 **If it still says "Unable to locate Android SDK":**
It means you need to install the **Command-line Tools** in Android Studio:
1.  Open **Android Studio**.
2.  **Settings** -> **Languages & Frameworks** -> **Android SDK**.
3.  Click the **"SDK Tools"** tab.
4.  Check **"Android SDK Command-line Tools (latest)"**.
5.  Click **Apply** and wait for it to install.
