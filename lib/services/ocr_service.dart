import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/material.dart';

class OcrService {
  // Use Latin script for better English/number recognition (expiry dates)
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> extractTextFromImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      // Return all detected text
      final fullText = recognizedText.text;
      
      if (fullText.isEmpty) {
        debugPrint('❌ No text detected in image');
        return '';
      }
      
      debugPrint('✅ Extracted text: $fullText');
      return fullText;
    } catch (e) {
      debugPrint('❌ Error extracting text: $e');
      rethrow;
    }
  }

  Future<List<TextBlock>> extractTextBlocks(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      debugPrint('📝 Detected ${recognizedText.blocks.length} text blocks');
      
      return recognizedText.blocks;
    } catch (e) {
      debugPrint('❌ Error extracting text blocks: $e');
      return [];
    }
  }

  /// Extract only lines that might contain dates
  Future<List<String>> extractPotentialDates(String imagePath) async {
    try {
      final blocks = await extractTextBlocks(imagePath);
      final dateLines = <String>[];
      
      for (final block in blocks) {
        for (final line in block.lines) {
          final text = line.text;
          // Check if line contains date-related keywords or numbers
          if (_looksLikeDate(text)) {
            dateLines.add(text);
            debugPrint('📅 Potential date found: $text');
          }
        }
      }
      
      return dateLines;
    } catch (e) {
      debugPrint('❌ Error extracting potential dates: $e');
      return [];
    }
  }

  bool _looksLikeDate(String text) {
    // Check for common date patterns
    final patterns = [
      RegExp(r'\d{1,2}[/-]\d{1,2}[/-]\d{2,4}'), // DD/MM/YYYY or MM/DD/YYYY
      RegExp(r'\d{2,4}[/-]\d{1,2}[/-]\d{1,2}'), // YYYY/MM/DD
      RegExp(r'(exp|expiry|best before|use by|mfg|mfd)', caseSensitive: false),
      RegExp(r'(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)', caseSensitive: false),
      RegExp(r'\d{2}\s*(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)\s*\d{2,4}', caseSensitive: false),
    ];
    
    return patterns.any((pattern) => pattern.hasMatch(text));
  }

  void dispose() {
    _textRecognizer.close();
  }
}
