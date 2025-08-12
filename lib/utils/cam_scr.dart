import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import 'dart:io';

class CameraScreen extends StatefulWidget {
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late List<CameraDescription> cameras;
  late CameraController controller;
  XFile? imageFile;

  @override
  void initState() {
    super.initState();
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    cameras = await availableCameras();
    controller = CameraController(cameras[0], ResolutionPreset.medium);
    await controller.initialize();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> uploadImage(File imageFile) async {
  // Replace with your backend URL and endpoint
  final uri = Uri.parse('http://172.31.92.25:5000/pose');

  // Create a multipart request
  var request = http.MultipartRequest('POST', uri);

  // Attach the image file to the request, using the key your backend expects (e.g., 'image')
  request.files.add(
    await http.MultipartFile.fromPath(
      'image',               // Key name for the file (check your backend)
      imageFile.path,
      filename: imageFile.path.split('/').last,
    ),
  );

  try {
    // Send the request
    var response = await request.send();

    if (response.statusCode == 200) {
      print('Image uploaded successfully!');
      // Optional: Read and print the response body
      var respStr = await response.stream.bytesToString();
      print('Response from server: $respStr');
    } else {
      print('Image upload failed with status: ${response.statusCode}');
    }
  } catch (e) {
    print('Error uploading image: $e');
  }
}


  Future<void> takePicture() async {
  if (!controller.value.isInitialized) return;

  try {
    // Capture the image
    XFile file = await controller.takePicture();

    // Show the captured image in the UI
    setState(() {
      imageFile = file;
    });

    // Upload the image to your backend server
    await uploadImage(File(file.path));

  } catch (e) {
    print('Error taking picture: $e');
  }
}


  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      appBar: AppBar(title: Text('Capture Image')),
      body: Column(
        children: [
          AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: CameraPreview(controller)),
          ElevatedButton(
              onPressed: takePicture,
              child: const Text('Capture Image')),
          if (imageFile != null) Image.file(File(imageFile!.path)),
        ],
      ),
    );
  }
}
