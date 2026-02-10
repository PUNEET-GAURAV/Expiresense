import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:expscanner/services/ai_service.dart';
import 'package:expscanner/ui/screens/result_screen.dart';

class AIPhotoScannerScreen extends StatefulWidget {
  final String category;
  const AIPhotoScannerScreen({super.key, required this.category});

  @override
  State<AIPhotoScannerScreen> createState() => _AIPhotoScannerScreenState();
}

class _AIPhotoScannerScreenState extends State<AIPhotoScannerScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isProcessing = false;
  String? _error;
  
  // Food/Grocery Results
  String? _detectedName;
  String? _detectedCategory;
  int? _shelfLife;
  String? _storageTip;

  // Medicine Results
  String? _medicineUsage;
  String? _medicineWarnings;
  String? _medicineSideEffects;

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
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Failed to initialize camera: $e');
    }
  }

  Future<void> _captureAndAnalyze() async {
    if (!_isInitialized || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final XFile photo = await _controller!.takePicture();
      final File imageFile = File(photo.path);

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFF10B981)),
                const SizedBox(height: 20),
                const Text('🤖 AI is analyzing...', style: TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 8),
                Text('Identifying ${widget.category}...', style: const TextStyle(color: Colors.white60)),
              ],
            ),
          ),
        );
      }

      if (widget.category == 'medicine') {
        // MEDICINE ANALYSIS
        final result = await AIService.identifyMedicineFromImage(imageFile);
        
        if (mounted) {
          Navigator.pop(context); // Close dialog
          setState(() {
            _detectedName = result['name'];
            _medicineUsage = result['usage'];
            _medicineSideEffects = result['sideEffects'];
            _medicineWarnings = result['warnings'];
            _isProcessing = false;
          });
          _showMedicineResultDialog(photo.path);
        }
      } else {
        // FOOD/GROCERY ANALYSIS
        final result = await AIService.detectFoodFromImage(imageFile);
        
        if (mounted) {
          Navigator.pop(context); // Close dialog
          setState(() {
            _detectedName = result['name'];
            _detectedCategory = result['category'];
            _shelfLife = result['shelfLife'];
            _storageTip = result['storageTip'];
            _isProcessing = false;
          });
          _showFoodResultDialog(photo.path);
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showFoodResultDialog(String imagePath) {
    _showGenericResultDialog(
      imagePath: imagePath,
      content: Column(
        children: [
          _buildDetailRow('📦 Category', _detectedCategory ?? 'grocery'),
          const Divider(color: Colors.white12),
          _buildDetailRow('📅 Shelf Life', '${_shelfLife ?? 7} days'),
          const Divider(color: Colors.white12),
          _buildDetailRow('💡 Storage Tip', _storageTip ?? 'Store in cool place'),
        ],
      ),
    );
  }

  void _showMedicineResultDialog(String imagePath) {
    _showGenericResultDialog(
      imagePath: imagePath,
      isMedicine: true,
      content: Column(
        children: [
          _buildDetailRow('💊 Usage', _medicineUsage ?? 'Consult doctor'),
          const Divider(color: Colors.white12),
          _buildDetailRow('⚠️ Warnings', _medicineWarnings ?? 'Read label'),
          const Divider(color: Colors.white12),
          _buildDetailRow('🤢 Side Effects', _medicineSideEffects ?? 'Varies'),
        ],
      ),
    );
  }

  void _showGenericResultDialog({
    required String imagePath,
    required Widget content,
    bool isMedicine = false,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            
            // AI Detection Result Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isMedicine 
                      ? [const Color(0xFFEC4899), const Color(0xFFBE185D)]
                      : [const Color(0xFF10B981), const Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    isMedicine ? Icons.medication : Icons.check_circle,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AI Identified:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Text(
                          _detectedName ?? 'Product',
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Content Details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: content,
            ),
            
            const SizedBox(height: 24),
            
            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Scan Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResultScreen(
                            imagePath: imagePath,
                            category: widget.category,
                            autoFilledName: _detectedName,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isMedicine ? const Color(0xFFEC4899) : const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Add Item'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.white60)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMedicine = widget.category == 'medicine';
    final primaryColor = isMedicine ? const Color(0xFFEC4899) : const Color(0xFF10B981);

    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(title: const Text('AI Scanner'), backgroundColor: Colors.transparent),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('AI ${isMedicine ? 'Medicine' : widget.category} Scanner', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Camera Preview
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: CameraPreview(_controller!),
          ),
          
          // Scanning Frame
          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                border: Border.all(color: primaryColor, width: 3),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isMedicine ? Icons.medication_outlined : Icons.qr_code_scanner,
                    color: primaryColor,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Point at ${isMedicine ? 'pill/bottle' : 'product'}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
              child: Column(
                children: [
                  Text(
                    isMedicine 
                        ? '🤖 AI will identify usage & side effects'
                        : '🤖 AI will detect product details',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  
                  // Capture Button
                  GestureDetector(
                    onTap: _isProcessing ? null : _captureAndAnalyze,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isProcessing ? Colors.grey : primaryColor,
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isProcessing ? Icons.hourglass_top : Icons.camera_alt,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  const Text(
                    'Tap to scan',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
