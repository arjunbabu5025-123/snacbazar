import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

class FirstPage extends StatefulWidget {
  const FirstPage({super.key});

  @override
  State<FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<FirstPage> {
  final TextEditingController _controller = TextEditingController();

  void _navigateToNextPage() {
    String text = _controller.text.trim();
    if (text.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FaceRecognitionScreen(text: text),
        ),
      );
    } else {
      // Optional: show a warning
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter Ip Address")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Enter Text")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: "Type something",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _navigateToNextPage,
              child: Text("Go to Next Page"),
            ),
          ],
        ),
      ),
    );
  }
}

class FaceRecognitionScreen extends StatefulWidget {
  final String text;

  const FaceRecognitionScreen({super.key, required this.text});
  @override
  _FaceRecognitionScreenState createState() => _FaceRecognitionScreenState();
}

class _FaceRecognitionScreenState extends State<FaceRecognitionScreen> {
  CameraController? _controller;
  Timer? _timer;
  int _attemptCount = 0;
  final int maxAttempts = 5;

  bool _faceRecognized = false;
  Map<String, dynamic>? _employeeData;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _checkCameraPermission() async {
    if (!await Permission.camera.request().isGranted) {
      throw Exception("Camera permission denied");
    }
  }

  Future<void> _initCamera() async {
    try {
      await _checkCameraPermission();
      final cameras = await availableCameras();
      final front = cameras
          .firstWhere((cam) => cam.lensDirection == CameraLensDirection.front);
      _controller = CameraController(front, ResolutionPreset.medium);
      await _controller!.initialize();
      setState(() {});
      _startRecognitionLoop();
    } catch (e) {
      print("Camera init failed: $e");
    }
  }

  void _startRecognitionLoop() {
    _attemptCount = 0;
    _timer = Timer.periodic(Duration(seconds: 1), (_) async {
      if (_attemptCount >= maxAttempts) {
        _timer?.cancel();
        print("Face not recognized in $maxAttempts attempts.");
        return;
      }

      _attemptCount++;
      if (_controller == null || !_controller!.value.isInitialized) return;

      await _controller!.takePicture().then((file) async {
        File imageFile = File(file.path);
        bool recognized = await _sendToServer(imageFile);
        if (recognized) {
          _timer?.cancel();
          _controller?.dispose();
          setState(() {
            _faceRecognized = true;
          });
        }
        setState(() {});
      });
    });
  }

  Future<bool> _sendToServer(File file) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('http://${widget.text}:5000/recognize-face'),
      );
      request.files.add(await http.MultipartFile.fromPath('image', file.path));
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final data = json.decode(responseBody);
      if (data['status'] == 'success') {
        await fetchEmployeeDetails(data['employee_id']);
        return true;
      }
      return false;
    } catch (e) {
      print("Error sending to server: $e");
      return false;
    }
  }

  Future<void> fetchEmployeeDetails(String empId) async {
    try {
      final response = await http.get(
        Uri.parse('http://${widget.text}/API2/emp.php?employee_id=$empId'),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _employeeData = data['data'];
        });
      } else {
        print("Failed to load employee data.");
      }
    } catch (e) {
      print("Error fetching employee data: $e");
    }
  }

  void _resetForNext() {
    setState(() {
      _faceRecognized = false;
      _employeeData = null;
    });
    _initCamera(); // Restart camera
  }

  @override
  void dispose() {
    _controller?.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_faceRecognized && _employeeData != null) {
      return Scaffold(
        appBar: AppBar(title: Text("Employee Verified")),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Name: ${_employeeData!['name']}",
                  style: TextStyle(fontSize: 20)),
              Text("ID: ${_employeeData!['employee_id']}"),
              Text("Position: ${_employeeData!['position']}"),
              Text("Department: ${_employeeData!['department']}"),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _resetForNext,
                child: Text("Next Employee"),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(_controller!),
          Positioned(
            bottom: 30,
            left: 20,
            child: Text(
              'Attempts: $_attemptCount/$maxAttempts',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}
