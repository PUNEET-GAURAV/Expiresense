import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:expscanner/services/barcode_service.dart';
import 'package:expscanner/ui/screens/result_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class BarcodeScannerScreen extends StatefulWidget {
  final String category;
  const BarcodeScannerScreen({super.key, required this.category});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isScanning = false;
  final BarcodeScanner _barcodeScanner = BarcodeScanner();
  String? _error;
  String? _detectedProductName;
  String? _detectedBarcode;
  bool _isFetchingInfo = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (status.isDenied) {
      if (mounted) setState(() => _error = 'Camera permission denied');
      return;
    }

    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      if (mounted) setState(() => _error = 'No cameras found');
      return;
    }

    _controller = CameraController(
      cameras.first,
      ResolutionPreset.veryHigh, // ⬆️ UPGRADED: Better resolution for accurate scanning
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21, // Optimal for Android ML Kit
    );

    try {
      await _controller!.initialize();
      // Set focus mode to continuous for better barcode detection
      await _controller!.setFocusMode(FocusMode.auto);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _startImageStream();
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Failed to initialize camera: $e');
    }
  }

  void _startImageStream() {
    _controller!.startImageStream((image) async {
      if (_isScanning) return;
      _isScanning = true;

      try {
        final inputImage = _processCameraImage(image);
        final barcodes = await _barcodeScanner.processImage(inputImage);

        if (barcodes.isNotEmpty && mounted) {
          final barcodeValue = barcodes.first.displayValue;
          if (barcodeValue != null) {
            _handleBarcodeDetected(barcodeValue);
            return;
          }
        }
      } catch (e) {
        debugPrint('Barcode scanning error: $e');
      }
      _isScanning = false;
    });
  }

  InputImage _processCameraImage(CameraImage image) {
    final bytes = Uint8List.fromList(
      image.planes.fold(<int>[], (List<int> previousValue, element) => previousValue..addAll(element.bytes)),
    );

    final imageRotation = InputImageRotation.rotation0deg; // Simplified for MVP
    final imageFormat = InputImageFormat.nv21; // Android default

    final planeTemplate = image.planes.first;

    final inputImageData = InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: imageRotation,
      format: imageFormat,
      bytesPerRow: planeTemplate.bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: inputImageData);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _barcodeScanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(body: Center(child: Text(_error!)));
    }

    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Barcode', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          _isInitialized 
            ? CameraPreview(_controller!) 
            : const Center(child: CircularProgressIndicator()),
          
          // Scanning HUD - LARGER for easier alignment
          Center(
            child: Container(
              width: 320, // ⬆️ LARGER scanning area (was 280)
              height: 220, // ⬆️ TALLER for vertical barcodes (was 200)
              decoration: BoxDecoration(
                border: Border.all(color: Colors.greenAccent, width: 3), // Green = barcode
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Animated scanning line
                  Center(
                    child: Container(
                      width: 280,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.greenAccent,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  // Corner markers for better alignment
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.greenAccent, width: 4),
                          left: BorderSide(color: Colors.greenAccent, width: 4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.greenAccent, width: 4),
                          right: BorderSide(color: Colors.greenAccent, width: 4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.greenAccent, width: 4),
                          left: BorderSide(color: Colors.greenAccent, width: 4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.greenAccent, width: 4),
                          right: BorderSide(color: Colors.greenAccent, width: 4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.qr_code_scanner, color: Colors.white, size: 56),
                  SizedBox(height: 16),
                  Text(
                    'Position the barcode within the frame',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Hold steady for automatic detection',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleBarcodeDetected(String barcode) async {
    if (_isFetchingInfo) return;
    
    setState(() {
      _isFetchingInfo = true;
    });

    // Stop stream to prevent multiple hits
    await _controller?.stopImageStream();

    final productInfo = await BarcodeService.fetchProductInfo(barcode);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            imagePath: '', // No local image yet, will use stock if available or prompt
            category: widget.category,
            autoFilledName: productInfo?['name'],
          ),
        ),
      );
    }
  }
}
