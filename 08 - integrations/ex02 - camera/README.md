# Camera

Accessing the device camera in Flutter: configuring Android, showing a live preview, taking a photo, and listing saved photos.

## Table of Contents

- [Step 0 -- Setup](#step-0----setup)
- [Step 1 -- Camera Setup (Android)](#step-1----camera-setup-android)
- [Step 2 -- Camera App](#step-2----camera-app)
- [Step 3 -- Photos Page](#step-3----photos-page)
- [FAQ](#faq)

---

<a id="step-0----setup"></a>
<details>
<summary><strong>Step 0 -- Setup</strong></summary>

We build this app live in class, one step at a time, rather than copying finished files in. Start from the blank project in `.start/`, or create your own with:

```bash
flutter create week_09_camera
```

The camera needs a package and some Android configuration before it will run. That is Step 1 below, so do it first.

The finished version is in `.complete/` so you have something to check against, since we are not saving a separate copy after each step. It also includes `full_main.dart`, the Flutter team's complete camera example (flash, zoom, focus, video). That file is reference only and is not part of the app we build here.

</details>

---

<a id="step-1----camera-setup-android"></a>
<details>
<summary><strong>Step 1 -- Camera Setup (Android)</strong></summary>

To use the camera in your Flutter app, you need to configure the Android project.

**1. Add the camera package:**

```bash
flutter pub add camera path_provider
```

**2. Update `minSdkVersion`:**

Open `android/app/build.gradle` and set `minSdkVersion` to at least `21`:

```groovy
defaultConfig {
    minSdkVersion 21
    // ...
}
```

This is required because the `camera` plugin uses Android's Camera2 API, which was introduced in API level 21.

**3. Permissions:**

The camera plugin handles runtime permission requests automatically. When your app first accesses the camera, Android will show two permission dialogs:

- "Allow [app] to take pictures and record video?" (camera access)
- "Allow [app] to record audio?" (microphone access)

The user can choose "While using the app," "Only this time," or "Don't allow."

**Emulator note:** The camera preview from the emulator is a simulated environment and will look glitchy/low quality. For the best results, test on an attached physical device. The emulator will still show the permission dialogs and basic functionality.

</details>

---

<a id="step-2----camera-app"></a>
<details>
<summary><strong>Step 2 -- Camera App</strong></summary>

The camera app has three key parts:

**`main.dart`** -- initializes the camera list before the app starts:

```dart
late List<CameraDescription> _cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _cameras = await availableCameras();
  runApp(CameraApp(description: _cameras[0]));
}
```

`WidgetsFlutterBinding.ensureInitialized()` must be called before any async work in `main()`. The camera plugin needs platform channels ready before querying hardware.

**`camera_page.dart`** -- the main camera screen:

- **`CameraController`** manages the camera hardware. Takes a `CameraDescription` and a `ResolutionPreset`.
- **`controller.initialize()`** is async. The build method checks `controller.value.isInitialized` and returns an empty container until the camera is ready.
- **`CameraPreview(controller)`** renders the live camera feed.
- **`takePicture()`** captures a photo and returns an `XFile`. Photos are saved to the app's cache directory.
- **`controller.dispose()`** in `dispose()` releases the camera hardware.

```dart
Future<XFile?> takePicture() async {
  if (controller.value.isTakingPicture) {
    return null;  // prevent double-tap
  }
  try {
    final XFile file = await controller.takePicture();
    return file;
  } on CameraException catch (e) {
    print(e);
    return null;
  }
}
```

</details>

---

<a id="step-3----photos-page"></a>
<details>
<summary><strong>Step 3 -- Photos Page</strong></summary>

The photos page lists images saved by the camera to the app's cache directory.

```dart
import 'package:path_provider/path_provider.dart';

// In initState:
getApplicationCacheDirectory().then((dir) {
  setState(() {
    photosDir = dir.path;
    dir.listSync().toList().forEach((e) {
      if (e.path.endsWith('jpg')) photosList.add(e.path);
    });
  });
});
```

- **`path_provider`** gives access to platform-specific directories.
- **`getApplicationCacheDirectory()`** returns the app's cache folder where the camera plugin saves photos by default.
- **`Image.file(File(path))`** loads an image from the local filesystem.

The page uses a `ListView.builder` to display each photo as a `ListTile` with a thumbnail and file path.

</details>

---

<a id="faq"></a>
<details>
<summary><strong>FAQ</strong></summary>

**Q: The camera preview looks garbled on the emulator.**
A: This is expected. The emulator simulates a camera with a virtual scene. Test on a physical device for accurate preview and photo quality.

**Q: I get a `MissingPluginException` for the camera.**
A: Stop the app completely and restart it. Plugin registration happens at build time, not during hot reload.

**Q: The permission dialogs do not appear.**
A: The user may have previously denied permanently. On the emulator, go to Settings and manually enable the camera and microphone permissions for the app, then fully restart it.

</details>
