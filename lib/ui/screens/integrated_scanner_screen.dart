import 'dart:io';
import 'package:expscanner/services/ai_service.dart';
import 'package:expscanner/utils/date_parser_util.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:expscanner/services/barcode_service.dart';
import 'package:expscanner/ui/screens/result_screen.dart';
import 'package:expscanner/ui/screens/product_form_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:expscanner/utils/performance_utils.dart';

/// INTEGRATED BARCODE SCANNER
/// Flow: Scan Barcode → Get Product Name → Navigate to Form
class IntegratedScannerScreen extends StatefulWidget {
  final String category;
  const IntegratedScannerScreen({super.key, required this.category});

  @override
  State<IntegratedScannerScreen> createState() => _IntegratedScannerScreenState();
}

class _IntegratedScannerScreenState extends State<IntegratedScannerScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isScanning = false;
  
  // Scanners
  late BarcodeScanner _barcodeScanner;
  late TextRecognizer _textRecognizer;
  
  // State management
  String? _error;
  bool _barcodeDetected = false;
  String? _productName;
  String? _productBarcode;
  bool _isLoadingProductInfo = false;
  
  // Scanner mode: 'barcode' or 'date'
  String _scanMode = 'barcode'; // 'barcode' or 'date'

  // Date scanning state
  bool _dateDetected = false;
  DateTime? _detectedDate;
  
  // Performance optimization
  late Debouncer _scanDebouncer;
  int _frameSkipCounter = 0;

  @override
  void initState() {
    super.initState();
    _barcodeScanner = BarcodeScanner();
    _textRecognizer = TextRecognizer();
    _scanDebouncer = Debouncer(milliseconds: 500);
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
      ResolutionPreset.veryHigh, // Higher resolution for better detection
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
        _startImageStream();
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Failed to initialize camera: $e');
    }
  }

  void _startImageStream() {
    _controller!.startImageStream((image) async {
      // Skip frames for better performance (process every 3rd frame)
      _frameSkipCounter++;
      if (_frameSkipCounter % 3 != 0) return;
      
      if (_isScanning || _isLoadingProductInfo) return;
      _isScanning = true;

      try {
        final inputImage = _processCameraImage(image);
        
        if (_scanMode == 'barcode') {
          // STEP 1: SCAN BARCODE (improved with better barcode handling)
          await _scanBarcode(inputImage);
        } else {
          // STEP 2: SCAN DATE (after barcode detected)
          await _scanDate(inputImage);
        }
      } catch (e) {
        debugPrint('Scanning error: $e');
      }
      
      _isScanning = false;
    });
  }

  Future<void> _scanBarcode(InputImage inputImage) async {
    final barcodes = await _barcodeScanner.processImage(inputImage);
    
    if (barcodes.isNotEmpty && !_barcodeDetected) {
      // Try to get the most likely barcode (prefer EAN/UPC for products)
      Barcode? bestBarcode;
      
      for (final barcode in barcodes) {
        // Just take the first valid barcode for now to avoid build errors with specific types
        if (barcode.displayValue != null) {
          bestBarcode = barcode;
          break;
        }
      }
      
      final barcodeValue = bestBarcode?.displayValue ?? barcodes.first.displayValue;
      if (barcodeValue != null && barcodeValue.isNotEmpty) {
        debugPrint('✅ Barcode detected: $barcodeValue (Type: ${bestBarcode?.type})');
        await _handleBarcodeDetected(barcodeValue);
      }
    }
  }

  Future<void> _scanDate(InputImage inputImage) async {
    try {
      final recognizedText = await _textRecognizer.processImage(inputImage);
      final text = recognizedText.text;
      
      if (text.isNotEmpty) {
        // Parse date from stream text - Only stop if high confidence date found
        final result = DateParserUtil.parseExpiryDate(text);
        
        if (result.date != null && result.confidence >= 0.7) {
          debugPrint('✅ Date detected via stream: ${result.matchedText} (${result.confidence})');
          
          // Stop scanning
          await _controller?.stopImageStream();
          _isScanning = false;
          
          if (mounted) {
            // Navigate directly to Form with valid date
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ProductFormScreen(
                  category: widget.category,
                  autoFilledName: _productName,
                  barcode: _productBarcode,
                  initialExpiryDate: result.date,
                  initialPrice: result.mrp,
                ),
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error in _scanDate stream: $e');
    }
  }

  Future<void> _handleBarcodeDetected(String barcode) async {
    setState(() {
      _barcodeDetected = true;
      _isLoadingProductInfo = true;
      _productBarcode = barcode;
    });

    // Stop barcode scanning
    await _controller?.stopImageStream();

    // Fetch product info from API
    final productInfo = await BarcodeService.fetchProductInfo(barcode);
    
    if (mounted) {
      setState(() {
        _productName = productInfo?['name'];
        _isLoadingProductInfo = false;
      });
      
      // Show message and keep scanner screen open with option to scan date
      if (productInfo != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Product: ${productInfo['name']}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ℹ️ Barcode scanned. You can enter name manually.'),
            backgroundColor: Colors.blue,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      
      // Keep scanner screen open - user will tap "Scan Expiry Date" button
      // This is shown in the overlay
    }
  }

  InputImage _processCameraImage(CameraImage image) {
    final bytes = Uint8List.fromList(
      image.planes.fold<List<int>>([], (List<int> previousValue, element) => previousValue..addAll(element.bytes)),
    );

    final imageRotation = InputImageRotation.rotation0deg;
    final imageFormat = InputImageFormat.nv21;
    final planeTemplate = image.planes.first;

    final inputImageData = InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: imageRotation,
      format: imageFormat,
      bytesPerRow: planeTemplate.bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: inputImageData);
  }

  void _skipBarcode() async {
    await _controller?.stopImageStream();
    setState(() {
      _barcodeDetected = true;
      _scanMode = 'date';
    });
    _startImageStream();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _barcodeScanner.close();
    _textRecognizer.close();
    _scanDebouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          _scanMode == 'barcode' ? '1. Scan Barcode' : '2. Scan Expiry Date',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Camera Preview
          _isInitialized 
            ? SizedBox.expand(child: CameraPreview(_controller!))
            : const Center(child: CircularProgressIndicator()),
          
          // Scanning Guide Overlay
          if (_scanMode == 'barcode')
            _buildBarcodeOverlay()
          else
            _buildDateOverlay(),
          
          // Loading Overlay
          if (_isLoadingProductInfo)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Fetching product info...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          
          // Bottom Action Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
              child: _scanMode == 'barcode'
                ? ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductFormScreen(
                            category: widget.category,
                            autoFilledName: _productName,
                            barcode: _productBarcode,
                          ),
                        ),
                      );
                    }, // Using inline for simplicity or correct method
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white24,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Skip Barcode → Scan Date Directly'),
                  )
                : const SizedBox.shrink(),
            ),
          ),
          
          // Square Button (Bottom Right) - NEW!
          if (_scanMode == 'barcode')
            Positioned(
              bottom: 24,
              right: 24, // Bottom right corner
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    // Switch to date mode directly
                    setState(() {
                      _scanMode = 'date';
                      _barcodeDetected = false; 
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16), // Square look
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calendar_month_outlined, color: Colors.blue, size: 28),
                        const SizedBox(height: 2),
                        const Text(
                          'Expiry',
                          style: TextStyle(
                            color: Colors.blue, 
                            fontSize: 10, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _performAIScan() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    setState(() {
      _isLoadingProductInfo = true;
    });

    try {
      // 1. Stop stream to take high-res picture
      if (_isScanning) {
        await _controller!.stopImageStream();
        _isScanning = false;
      }

      // 2. Take picture
      final XFile file = await _controller!.takePicture();
      final File imageFile = File(file.path);

      // 3. Call AI
      final result = await AIService.extractExpiryFromImage(imageFile);

      if (mounted) {
        if (result['expiryDate'] != null) {
          // Success!
          final dateStr = result['expiryDate'];
          final price = result['price'];
          
          // Parse date string to DateTime
           DateTime? expiry;
           try {
             expiry = DateTime.parse(dateStr);
           } catch (e) {
             print('Error parsing AI date: $e');
           }

           if (expiry != null) {
             // Navigate to Form with pre-filled data
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductFormScreen(
                    category: widget.category,
                    autoFilledName: _productName,
                    barcode: _productBarcode,
                    initialExpiryDate: expiry,
                    initialPrice: price is num ? price.toDouble() : null,
                  ),
                ),
              );
              return;
           }
        }
        
        // Failed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI could not find exact date. Trying to restart scan...')),
        );
        
        // Restart stream
        _startImageStream();
      }
    } catch (e) {
      print('Error in AI scan: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
         _startImageStream();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProductInfo = false;
        });
      }
    }
  }

  Widget _buildBarcodeOverlay() {
    if (_barcodeDetected && !_isLoadingProductInfo) {
      // Show product info and button to scan date
      return Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.greenAccent, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 16),
              
              // Product Name or Barcode
              Text(
                _productName ?? 'Barcode Scanned',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              if (_productName != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Product Found ✓',
                    style: TextStyle(color: Colors.greenAccent, fontSize: 14),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 8),
                const Text(
                  'You can enter name manually',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
              
              const SizedBox(height: 32),
              
              // Big Button to Scan Expiry Date
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _scanMode = 'date';
                  });
                  _startImageStream();
                },
                icon: const Icon(Icons.camera_alt, size: 28),
                label: const Text(
                  'Scan Expiry Date Now',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Skip button
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductFormScreen(
                        category: widget.category,
                        autoFilledName: _productName,
                        barcode: _productBarcode,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Skip → Enter Details Manually',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Original barcode scanning overlay
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 300,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.greenAccent, width: 3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Icon(Icons.qr_code_scanner, color: Colors.white, size: 64),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '📱 Align barcode within the frame',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateOverlay() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Product Status Card
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _productName != null ? Colors.green : Colors.orange,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  _productName != null ? Icons.check_circle : Icons.edit,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  _productName ?? 'Product Name: Enter Manually Later',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_productName == null) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'You can type the name on next screen',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          
          // Date Scanning Frame
          Container(
            width: 320,
            height: 140,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.yellowAccent, width: 3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Icon(Icons.calendar_today, color: Colors.white54, size: 48),
            ),
          ),
          const SizedBox(height: 24),
          
          // Instructions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Text(
                  '📅 Step 2: Scan Expiry Date',
                  style: TextStyle(
                    color: Colors.yellowAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
 Text(
                  'Point camera at expiry date on product',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  'Supports: DD/MM/YYYY, 25.12.2024, 25 DEC 25, etc.',
                  style: TextStyle(color: Colors.white60, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // AI Scan Button
          ElevatedButton.icon(
            onPressed: _performAIScan,
            icon: const Icon(Icons.auto_awesome, color: Colors.white),
            label: const Text('Try AI Scan (For Dotted/Faint Text)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurpleAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: const BorderSide(color: Colors.white30, width: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
