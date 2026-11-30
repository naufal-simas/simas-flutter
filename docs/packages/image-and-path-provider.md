# image & path_provider Usage Guides

## image v4.13.1 Usage Guide

How to use image for KYC photo processing:

```dart
import 'package:image/image.dart' as img;
import 'dart:io';

// 1. Read the image from a file path
final File file = File(imagePath);
final img.Image? image = img.decodeImage(file.readAsBytesSync());

if (image != null) {
  // 2. Resize if needed (to optimize storage)
  final img.Image resized = img.copyResize(image, width: 800);

  // 3. Compress as JPEG
  final List<int> jpgBytes = img.encodeJpg(resized, quality: 85);

  // 4. Save back to a file
  File(outputPath).writeAsBytesSync(jpgBytes);
}
```

**Important notes:**
- Use `encodeJpg()` with `quality: 80-90` to balance quality and size
- `copyResize()` is useful for making thumbnails or optimizing before upload
- To rotate/flip (e.g. if the photo is upside down), use `img.copyRotate()` or `img.flipHorizontal()`

## path_provider v2.1.6 Usage Guide

Package for accessing device directories (temporary, documents, application support) for file storage.

```dart
import 'package:path_provider/path_provider.dart';
import 'dart:io';

// 1. Get the temporary directory (cleared on app restart)
// Suitable for: temporary photos, cache
final tempDir = await getTemporaryDirectory();

// 2. Get the documents directory (persistent, user-accessible)
// Suitable for: files that must persist and can be exported
final docsDir = await getApplicationDocumentsDirectory();

// 3. Get the app support directory (persistent, hidden from the user)
// Suitable for: database, config files
final supportDir = await getApplicationSupportDirectory();

// Example: Save a photo to temporary with a timestamp
final timestamp = DateTime.now().millisecondsSinceEpoch;
final filePath = '${tempDir.path}/photo_$timestamp.jpg';
File(filePath).writeAsBytesSync(jpgBytes);
```

**Common usage:**
- `getTemporaryDirectory()` - Temporary files (cached KTP photos before upload)
- `getApplicationDocumentsDirectory()` - Persistent files that can be exported
- `getApplicationSupportDirectory()` - App-internal files (database, logs)
