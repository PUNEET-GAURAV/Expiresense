import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class AIService {
  // Using free Gemini 1.5 Flash API - REAL-TIME & ACCURATE!
  static const String _geminiApiKey = 'AIzaSyBFw3E5O_qvv-T1HWI33IiL1t7RMsGjGlU'; // Free tier
  static const String _geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';
  // Using Gemini 1.5 Flash for vision - faster and more accurate
  static const String _geminiVisionUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  // AI-powered food/vegetable detection from image
  static Future<Map<String, dynamic>> detectFoodFromImage(File imageFile) async {
    try {
      print('🔄 Starting food detection...');
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      print('📤 Sending request to Gemini API...');
      final response = await http.post(
        Uri.parse('$_geminiVisionUrl?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': '''Analyze this food/grocery image and provide:
1. Product name (be specific - e.g., "Fresh Tomatoes" not just "vegetable")
2. Category (grocery, medicine, cosmetics, other)
3. Estimated shelf life in days
4. Storage tips

Respond in JSON format:
{"name": "...", "category": "...", "shelfLife": X, "storageTip": "..."}
Only respond with the JSON, nothing else.'''
                },
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Image
                  }
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.3,
            'maxOutputTokens': 256,
          }
        }),
      ).timeout(const Duration(seconds: 15));

      print('📥 Received response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        
        print('✅ AI Response: $text');
        
        // Parse JSON from response
        final jsonMatch = RegExp(r'\{[^}]+\}').firstMatch(text);
        if (jsonMatch != null) {
          final parsed = jsonDecode(jsonMatch.group(0)!);
          return {
            'success': true,
            'name': parsed['name'] ?? 'Unknown Product',
            'category': parsed['category'] ?? 'grocery',
            'shelfLife': parsed['shelfLife'] ?? 7,
            'storageTip': parsed['storageTip'] ?? 'Store in a cool, dry place',
          };
        }
      } else {
        print('❌ API Error: ${response.statusCode} - ${response.body}');
      }
      
      return _getFallbackDetection();
    } catch (e) {
      print('❌ Exception in food detection: $e');
      return _getFallbackDetection();
    }
  }

  // AI-powered medicine identification
  static Future<Map<String, dynamic>> identifyMedicineFromImage(File imageFile) async {
    try {
      print('🔄 Starting medicine identification...');
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      print('📤 Sending request to Gemini API for medicine...');
      final response = await http.post(
        Uri.parse('$_geminiVisionUrl?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': '''Analyze this medicine image (pill, bottle, strip) and provide:
1. Medicine Name (be specific, e.g. "Paracetamol 500mg")
2. Primary Use (What is it used for? e.g. "Pain relief, fever reducer")
3. Common Side Effects (Short list)
4. Important Warnings (e.g. "Take with food", "Do not drive")

Respond in JSON format:
{"name": "...", "usage": "...", "sideEffects": "...", "warnings": "..."}
Only respond with the JSON, nothing else.'''
                },
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Image
                  }
                }
              ]
            }
          ],
          'generationConfig': {
             'temperature': 0.1,
             'maxOutputTokens': 256,
          }
        }),
      ).timeout(const Duration(seconds: 15));

      print('📥 Received medicine response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        
        print('✅ Medicine AI Response: $text');
        
        final jsonMatch = RegExp(r'\{[^}]+\}').firstMatch(text);
        if (jsonMatch != null) {
          final parsed = jsonDecode(jsonMatch.group(0)!);
          return {
            'success': true,
            'name': parsed['name'] ?? 'Unknown Medicine',
            'usage': parsed['usage'] ?? 'Consult a doctor',
            'sideEffects': parsed['sideEffects'] ?? 'Consult a doctor',
            'warnings': parsed['warnings'] ?? 'Read label carefully',
          };
        }
      } else {
        print('❌ Medicine API Error: ${response.statusCode} - ${response.body}');
      }
      return _getFallbackMedicineDetection('Response Status: ${response.statusCode}');
    } catch (e) {
      print('❌ Exception in medicine identification: $e');
      return _getFallbackMedicineDetection('Error: $e');
    }
  }

  // AI-powered expiry date extraction for difficult text
  static Future<Map<String, dynamic>> extractExpiryFromImage(File imageFile) async {
    try {
      print('🔄 Starting AI expiry extraction...');
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      const prompt = '''
      Analyze this image of a product label/can/bottle.
      Find the EXPIRY DATE (Exp, Use By, Best Before, BB, etc) and the PRICE/MRP.
      
      The text might be DOT-MATRIX printed or faint. Look carefully for patterns like DD/MM/YY or DD.MM.YY.
      If year is 2 digits (e.g. 24), assume 2024.
      
      Respond STRICTLY in JSON:
      {"expiryDate": "YYYY-MM-DD", "price": 0.0}
      
      If date is not found, return null for expiryDate.
      If price is not found, return null for price.
      ''';

      final response = await http.post(
        Uri.parse('$_geminiVisionUrl?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Image
                  }
                }
              ]
            }
          ],
          'generationConfig': {
             'temperature': 0.1, // Low temperature for factual extraction
             'maxOutputTokens': 100,
          }
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        
        // Clean markdown
        final jsonText = text.replaceAll('```json', '').replaceAll('```', '').trim();
        return jsonDecode(jsonText);
      } else {
        print('❌ AI Error: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('❌ Error in AI expiry extraction: $e');
      return {};
    }
  }


  static Map<String, dynamic> _getFallbackMedicineDetection([String? error]) {
    return {
      'success': false,
      'name': 'Medicine',
      'usage': error ?? 'Could not identify. Please consult a doctor.',
      'sideEffects': 'Unknown',
      'warnings': 'Always read the label.',
    };
  }



  static Map<String, dynamic> _getFallbackDetection() {
    return {
      'success': false,
      'name': 'Product',
      'category': 'grocery',
      'shelfLife': 7,
      'storageTip': 'Store in a cool, dry place',
    };
  }

  // Get recipe suggestions for expiring items

  static Future<String> getRecipeSuggestions(List<String> expiringItems) async {
    if (expiringItems.isEmpty) {
      return "No items expiring soon. Your kitchen is well managed!";
    }

    final prompt = '''
You are a helpful chef assistant. The user has these items expiring soon: ${expiringItems.join(', ')}.

Suggest 3 simple, delicious recipes they can make using these ingredients. For each recipe:
1. Recipe name
2. Brief description (1 line)
3. Key ingredients needed
4. Cooking time

Keep it short and practical. Use emojis to make it engaging.
''';

    return await _callGeminiAPI(prompt);
  }

  // Get food waste reduction tips
  static Future<String> getFoodWasteTips(List<String> items) async {
    final prompt = '''
You are an expert in reducing food waste. The user has these food items: ${items.isEmpty ? 'various groceries' : items.join(', ')}.

Provide 4 practical tips to reduce food waste:
1. Storage tips
2. Meal planning advice
3. Creative ways to use leftovers
4. Preservation methods

Keep tips short, actionable, and use emojis.
''';

    return await _callGeminiAPI(prompt);
  }

  // Smart kitchen assistant - answer any kitchen question
  static Future<String> askKitchenAssistant(String question) async {
    final prompt = '''
You are a smart kitchen assistant with expertise in cooking, food storage, nutrition, and kitchen management.

User's question: $question

Provide a helpful, concise answer. Use bullet points if needed. Include emojis for a friendly tone.
''';

    return await _callGeminiAPI(prompt);
  }

  // Get meal plan based on available items
  static Future<String> getMealPlan(List<String> availableItems, int days) async {
    final prompt = '''
You are a meal planning expert. Create a ${days}-day meal plan using these available items: ${availableItems.isEmpty ? 'common pantry items' : availableItems.join(', ')}.

For each day, suggest:
- Breakfast
- Lunch  
- Dinner

Make meals simple and practical. Focus on using items that expire first. Use emojis.
''';

    return await _callGeminiAPI(prompt);
  }

  // Get nutrition info
  static Future<String> getNutritionInfo(String foodItem) async {
    final prompt = '''
Provide brief nutrition information for: $foodItem

Include:
- Calories (approximate)
- Key nutrients
- Health benefits
- Best storage tips

Keep it short and informative. Use emojis.
''';

    return await _callGeminiAPI(prompt);
  }

  // Get substitution suggestions
  static Future<String> getSubstitutions(String ingredient) async {
    final prompt = '''
Suggest 3 substitutes for: $ingredient

For each substitute:
- Name
- Ratio/amount
- Best use case

Keep it practical. Use emojis.
''';

    return await _callGeminiAPI(prompt);
  }

  static Future<String> _callGeminiAPI(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('$_geminiUrl?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 1024,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        return text ?? 'Unable to generate response. Please try again.';
      } else {
        // Fallback response
        return _getFallbackResponse(prompt);
      }
    } catch (e) {
      return _getFallbackResponse(prompt);
    }
  }

  static String _getFallbackResponse(String prompt) {
    if (prompt.contains('recipe')) {
      return '''
🍳 **Quick Recipe Suggestions**

1. **Stir Fry Medley**
   - Use any expiring vegetables
   - Add soy sauce & garlic
   - Ready in 15 minutes!

2. **Veggie Soup**
   - Combine all vegetables
   - Add broth and spices
   - Simmer for 30 minutes

3. **Mixed Salad**
   - Fresh vegetables with dressing
   - Add nuts for crunch
   - Perfect for any meal!

💡 Tip: Check your fridge and use older items first!
''';
    } else if (prompt.contains('waste')) {
      return '''
♻️ **Food Waste Reduction Tips**

1. 📦 **Store Properly** - Keep fruits separate from vegetables

2. 📋 **Plan Meals** - Cook what you have before buying more

3. 🥤 **Smoothies** - Blend ripe fruits into healthy drinks

4. ❄️ **Freeze It** - Freeze items before they expire

5. 🍲 **Soup Day** - Make soup from leftover vegetables

💡 Small changes = Big impact!
''';
    } else {
      return '''
👨‍🍳 **Kitchen Assistant Ready!**

I can help you with:
- 🍳 Recipe suggestions
- 📦 Storage tips  
- 🥗 Meal planning
- 🔄 Ingredient substitutes
- 📊 Nutrition info

Just ask me anything about your kitchen!
''';
    }
  }
}
