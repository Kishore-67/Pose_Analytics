import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../utils/take_pic.dart';

class CameraScreen extends StatefulWidget {
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  XFile? imageFile;
  File? uploadedFile;
  bool isLoading = false;

  List<Offset> keypoints = [];

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        uploadedFile = File(pickedFile.path);
        imageFile = null;
      });
      Navigator.pop(context);
    }
  }

  Future<void> submitImage() async {
    final fileToUpload =
        imageFile != null ? File(imageFile!.path) : uploadedFile;
    if (fileToUpload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or capture an image first')),
      );
      return;
    }

    setState(() {
      isLoading = true;
      keypoints.clear();
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://pose-analytics-backend.onrender.com/pose'),
      );
      request.fields['filePath'] = fileToUpload.path;
      request.files
          .add(await http.MultipartFile.fromPath('image', fileToUpload.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['keypoints'] != null) {
          setState(() {
            keypoints = (data['keypoints'] as List)
                .map((kp) => Offset(
                      (kp['x'] as num).toDouble(),
                      (kp['y'] as num).toDouble(),
                    ))
                .toList();
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Image uploaded successfully!')),
        );

        setState(() {
          imageFile = null;
          uploadedFile = null;
        });
      }
       else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: ${response.statusCode}')),
        );
      }
    } 
    catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: $e')),
      );
    } 
    finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final cameras = await availableCameras();
                    if (cameras.isNotEmpty) {
                      final XFile? photo = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CameraPreviewScreen(camera: cameras[0]),
                        ),
                      );

                      if (photo != null) {
                        setState(() {
                          imageFile = photo;
                          uploadedFile = null;
                        });
                      }
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error opening camera: $e')),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  await pickImage();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pose Analytics')),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            if (imageFile != null)
              Image.file(File(imageFile!.path), height: 250)
            else if (uploadedFile != null)
              Image.file(uploadedFile!, height: 250)
            else
              const Text('No image selected'),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: showImageSourceOptions,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Select Image'),
            ),
            const SizedBox(height: 10),

            ElevatedButton(
              onPressed:
                  (imageFile != null || uploadedFile != null) && !isLoading
                      ? submitImage
                      : null,
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit'),
            ),

            const SizedBox(height: 20),

            // Modern skeleton container
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        "Skeleton based on keypoints",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    // Skeleton drawing area
                    AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                        child: Container(
                          color: Colors.black,
                          child: CustomPaint(
                            painter: SkeletonPainter(keypoints),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonPainter extends CustomPainter {
  final List<Offset> keypoints;

  SkeletonPainter(this.keypoints);

  final List<List<int>> connections = [
    [0, 1], [1, 3], [0, 2], [2, 4],
    [5, 6], [5, 7], [7, 9], [6, 8], [8, 10],
    [5, 11], [6, 12],
    [11, 12], [11, 13], [13, 15], [12, 14], [14, 16]
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (keypoints.isEmpty) return;

    final pointPaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2;

    // Find bounds of keypoints
    double minX = keypoints.map((p) => p.dx).reduce((a, b) => a < b ? a : b);
    double maxX = keypoints.map((p) => p.dx).reduce((a, b) => a > b ? a : b);
    double minY = keypoints.map((p) => p.dy).reduce((a, b) => a < b ? a : b);
    double maxY = keypoints.map((p) => p.dy).reduce((a, b) => a > b ? a : b);

    double scaleX = size.width / (maxX - minX);
    double scaleY = size.height / (maxY - minY);
    double scale = scaleX < scaleY ? scaleX : scaleY;

    double offsetX = (size.width - (maxX - minX) * scale) / 2;
    double offsetY = (size.height - (maxY - minY) * scale) / 2;

    Offset transform(Offset p) {
      return Offset(
        (p.dx - minX) * scale + offsetX,
        (p.dy - minY) * scale + offsetY,
      );
    }

    // Draw connections
    for (var connection in connections) {
      if (connection[0] < keypoints.length && connection[1] < keypoints.length) {
        final start = transform(keypoints[connection[0]]);
        final end = transform(keypoints[connection[1]]);
        canvas.drawLine(start, end, linePaint);
      }
    }

    // Draw points
    for (var p in keypoints) {
      final tp = transform(p);
      canvas.drawCircle(tp, 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
