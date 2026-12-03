# Geolocator

Accessing device location in Flutter: configuring Android, handling the permission flow, and reading the current GPS position.

## Table of Contents

- [Step 0 -- Setup](#step-0----setup)
- [Step 1 -- Location Services Setup (Android)](#step-1----location-services-setup-android)
- [Step 2 -- Geolocator App](#step-2----geolocator-app)
- [FAQ](#faq)

---

<a id="step-0----setup"></a>
<details>
<summary><strong>Step 0 -- Setup</strong></summary>

We build this app live in class, one step at a time, rather than copying finished files in. Start from the blank project in `.start/`, or create your own with:

```bash
flutter create week_09_geolocator
```

Location services need a package and some Android configuration before they will run. That is Step 1 below, so do it first.

The finished version is in `.complete/` so you have something to check against, since we are not saving a separate copy after each step.

</details>

---

<a id="step-1----location-services-setup-android"></a>
<details>
<summary><strong>Step 1 -- Location Services Setup (Android)</strong></summary>

To use location services in your Flutter app, you need to configure the Android project.

**1. Add the geolocator package:**

```bash
flutter pub add geolocator
```

**2. Update the Android manifest:**

Open `android/app/src/main/AndroidManifest.xml` and add the following permissions just inside the closing `</manifest>` tag:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

- `ACCESS_FINE_LOCATION` uses GPS for precise coordinates
- `ACCESS_COARSE_LOCATION` uses network/cell towers for approximate position

**3. Additional setup that may be needed:**

- Update `minSdkVersion` to `23` in `android/app/build.gradle`
- Update the Kotlin version in `android/settings.gradle` if you get build errors (check the version on line 22)

**4. Rebuild the app:**

After changing the manifest or gradle files, you must **stop and fully restart** the app. Hot reload does not pick up manifest or build configuration changes.

When your app requests location, Android will show a permission dialog: "Allow [app] to access this device's approximate location?" with "While using the app," "Only this time," or "Don't allow."

After granting permission, the app can retrieve the device's latitude and longitude.

For more information on Android location permissions, see: https://developer.android.com/training/location/permissions

</details>

---

<a id="step-2----geolocator-app"></a>
<details>
<summary><strong>Step 2 -- Geolocator App</strong></summary>

The geolocator app demonstrates a complete permission flow before accessing the device's GPS.

The key method is `_determinePosition()`, which follows this flow:

1. **Check if location services are enabled** at the OS level:
   ```dart
   serviceEnabled = await Geolocator.isLocationServiceEnabled();
   ```

2. **Check current permission status:**
   ```dart
   permission = await Geolocator.checkPermission();
   ```

3. **Request permission** if currently denied:
   ```dart
   permission = await Geolocator.requestPermission();
   ```

4. **Handle permanently denied** (`LocationPermission.deniedForever`). If the user previously denied and checked "Don't ask again," the app cannot show the system dialog again. The user must enable location in device Settings manually.

5. **Get the position** once permissions are confirmed:
   ```dart
   return await Geolocator.getCurrentPosition(
       desiredAccuracy: LocationAccuracy.best);
   ```

The `Position` object contains `latitude`, `longitude`, `altitude`, `speed`, `accuracy`, and a `timestamp`.

**Emulator note:** On the emulator, GPS location may not be set by default. Open the emulator's Extended Controls (the three-dot menu) and set a GPS location manually under "Location."

</details>

---

<a id="faq"></a>
<details>
<summary><strong>FAQ</strong></summary>

**Q: The location permission dialog does not appear.**
A: The user may have previously denied permanently. On the emulator, go to Settings and manually enable location permission for the app. Also verify the manifest permissions are correct and the app was fully restarted.

**Q: `Geolocator.getCurrentPosition()` hangs or takes forever.**
A: On the emulator, location data may not be configured. Open the emulator's Extended Controls (three-dot menu) and manually set a GPS location under "Location."

**Q: I get a `MissingPluginException` for the geolocator.**
A: Stop the app completely and restart it. Plugin registration happens at build time, not during hot reload.

**Q: The geolocator build fails with a Kotlin version error.**
A: Open `android/settings.gradle` and update the Kotlin version on line 22. Check the geolocator package docs for the minimum required version.

</details>
