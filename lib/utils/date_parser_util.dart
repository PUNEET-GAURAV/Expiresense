import 'package:intl/intl.dart';

class DateParserResult {
  final DateTime? date;
  final double confidence;
  final String matchedText;

  DateParserResult({
    this.date,
    required this.confidence,
    required this.matchedText,
  });
}

class DateParserUtil {
  // Common expiry keywords in multiple languages
  static const List<String> expiryKeywords = [
    'exp', 'expiry', 'expires', 'expiration', 'expire',
    'best before', 'best by', 'use by', 'use before',
    'bb', 'mfg', 'mfd', 'manufactured',
    'valid until', 'valid till', 'validity',
  ];

  // Date format patterns
  static final List<RegExp> datePatterns = [
    // DD/MM/YYYY, DD.MM.YYYY, DD-MM-YYYY
    RegExp(r'\b(\d{1,2})[\/\-\.\s](\d{1,2})[\/\-\.\s](\d{4})\b'),
    // DD/MM/YY, DD.MM.YY, DD-MM-YY
    RegExp(r'\b(\d{1,2})[\/\-\.\s](\d{1,2})[\/\-\.\s](\d{2})\b'),
    // MM/YYYY (Month/Year)
    RegExp(r'\b(\d{1,2})[\/\-\.\s](\d{4})\b'),
    // MM/YY (Month/Year)
    RegExp(r'\b(\d{1,2})[\/\-\.\s](\d{2})\b'),
    // DDMMYY or DDMMYYYY (Raw numbers)
    RegExp(r'\b(\d{6,8})\b'),
    // Common Month Name Formats
    RegExp(r'\b(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s\-\.]*(\d{1,2})?[\s\-\.,]*(\d{2,4})\b', caseSensitive: false),
    RegExp(r'\b(\d{1,2})[\s\-\.]*(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s\-\.]*(\d{2,4})\b', caseSensitive: false),
  ];

  static final Map<String, int> monthMap = {
    'jan': 1, 'january': 1,
    'feb': 2, 'february': 2,
    'mar': 3, 'march': 3,
    'apr': 4, 'april': 4,
    'may': 5,
    'jun': 6, 'june': 6,
    'jul': 7, 'july': 7,
    'aug': 8, 'august': 8,
    'sep': 9, 'september': 9,
    'oct': 10, 'october': 10,
    'nov': 11, 'november': 11,
    'dec': 12, 'december': 12,
  };

  static String _cleanOcrText(String text) {
    // Correct common OCR character misreads in what should be numeric/date parts
    return text
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1')
        .replaceAll('S', '5')
        .replaceAll('s', '5')
        .replaceAll('B', '8')
        .replaceAll('Z', '2')
        .replaceAll('z', '2');
  }

  static DateParserResult parseExpiryDate(String text) {
    // 1. Try with original text
    var result = _parse(text);
    
    // 2. Try with cleaned text (OCR fixes)
    var cleanedResult = _parse(_cleanOcrText(text));
    
    // Combine and find best candidates
    List<DateParserResult> allCandidates = [];
    if (result.date != null) allCandidates.add(result);
    if (cleanedResult.date != null) allCandidates.add(cleanedResult);

    if (allCandidates.isEmpty) {
      return DateParserResult(confidence: 0.0, matchedText: '');
    }

    // Sort by confidence
    allCandidates.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    // Heuristic: If we have multiple dates, the Expiry date is almost always the LATER one.
    // Except if one explicitly has an EXP keyword.
    DateTime? bestDate = allCandidates.first.date;
    double bestConfidence = allCandidates.first.confidence;
    String bestText = allCandidates.first.matchedText;

    // Look for all dates in the text to compare
    List<DateTime> foundDates = _findAllDates(text);
    if (foundDates.length > 1) {
      foundDates.sort(); // Sort chronological
      // If the latest date is reasonable, it's likely the expiry even if confidence was lower on its match
      final latest = foundDates.last;
      final now = DateTime.now();
      if (latest.isAfter(now)) {
        bestDate = latest;
        bestConfidence = 0.9; // High confidence for latest future date
      }
    }

    return DateParserResult(
      date: bestDate,
      confidence: bestConfidence,
      matchedText: bestText,
    );
  }

  static List<DateTime> _findAllDates(String text) {
    final lowerText = text.toLowerCase();
    List<DateTime> dates = [];
    
    for (final pattern in datePatterns) {
      final matches = pattern.allMatches(lowerText);
      for (final match in matches) {
        final d = _parseMatch(match, lowerText, false);
        if (d != null && d.date != null) {
          dates.add(d.date!);
        }
      }
    }
    return dates;
  }

  static DateParserResult _parse(String text) {
    final lowerText = text.toLowerCase();
    final lines = lowerText.split('\n');
    
    List<DateParserResult> candidates = [];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      
      // Check if line contains expiry keywords
      bool hasExpiryKeyword = expiryKeywords.any((keyword) => line.contains(keyword));
      
      // Try each date pattern
      bool foundStandardMatch = false;
      for (final pattern in datePatterns) {
        final matches = pattern.allMatches(line);
        
        for (final match in matches) {
          final result = _parseMatch(match, line, hasExpiryKeyword);
          if (result != null && result.date != null) {
            candidates.add(result);
            foundStandardMatch = true;
          }
        }
      }

      // If no standard date found, try relative dates on this line
      if (!foundStandardMatch) {
        final relativeDate = _parseRelativeDate(line);
        if (relativeDate != null) {
          candidates.add(DateParserResult(
            date: relativeDate,
            confidence: hasExpiryKeyword ? 0.75 : 0.6,
            matchedText: line,
          ));
        }
      }
    }

    // Sort by confidence and return best match
    if (candidates.isEmpty) {
      return DateParserResult(confidence: 0.0, matchedText: '');
    }

    candidates.sort((a, b) => b.confidence.compareTo(a.confidence));
    return candidates.first;
  }

  static DateParserResult? _parseMatch(Match match, String line, bool hasKeyword) {
    try {
      DateTime? date;
      double confidence = hasKeyword ? 0.8 : 0.5;
      final matchedText = match.group(0) ?? '';

      // Date parsing logic
      if (match.groupCount >= 3) {
        // Cases with 3 groups (Day, Month, Year)
        final g1 = match.group(1);
        final g2 = match.group(2);
        final g3 = match.group(3);
        
        if (g1 != null && g2 != null && g3 != null) {
          int? day, month, year;
          
          // Check if g1 or g2 is a month name
          if (monthMap.containsKey(g1.toLowerCase().substring(0, 3))) {
            month = monthMap[g1.toLowerCase().substring(0, 3)];
            day = int.tryParse(g2);
            year = int.tryParse(g3);
          } else if (monthMap.containsKey(g2.toLowerCase().substring(0, 3))) {
            month = monthMap[g2.toLowerCase().substring(0, 3)];
            day = int.tryParse(g1);
            year = int.tryParse(g3);
          } else {
            // Numeric DD/MM/YYYY
            day = int.tryParse(g1);
            month = int.tryParse(g2);
            year = int.tryParse(g3);
          }

          if (day != null && month != null && year != null) {
            if (year < 100) year += 2000;
            if (month <= 12 && day <= 31) {
              date = DateTime(year, month, day);
            }
          }
        }
      } else if (match.groupCount == 1) {
        // Raw numbers like 25122025
        final val = match.group(0)!;
        if (val.length == 6) {
          final d = int.tryParse(val.substring(0, 2));
          final m = int.tryParse(val.substring(2, 4));
          final y = int.tryParse(val.substring(4, 6));
          if (d != null && m != null && y != null && m <= 12 && d <= 31) {
            date = DateTime(2000 + y, m, d);
          }
        } else if (val.length == 8) {
          final d = int.tryParse(val.substring(0, 2));
          final m = int.tryParse(val.substring(2, 4));
          final y = int.tryParse(val.substring(4, 8));
          if (d != null && m != null && y != null && m <= 12 && d <= 31) {
            date = DateTime(y, m, d);
          }
        }
      } else if (match.groupCount == 2) {
        // Cases like MM/YYYY or Month YYYY
        final g1 = match.group(1)!;
        final g2 = match.group(2)!;
        int? month, year;
        
        if (monthMap.containsKey(g1.toLowerCase().substring(0, 3))) {
          month = monthMap[g1.toLowerCase().substring(0, 3)];
          year = int.tryParse(g2);
        } else {
          month = int.tryParse(g1);
          year = int.tryParse(g2);
        }

        if (month != null && year != null && month <= 12) {
          if (year < 100) year += 2000;
          date = DateTime(year, month + 1, 0); // Last day of month
        }
      }

      // pattern 3-4: MM/YYYY etc... (existing logic)
      
      // Handle Relative Date Patterns (e.g., "Best before 6 months" or "40 days")
      if (date == null) {
        date = _parseRelativeDate(line);
        if (date != null) confidence = 0.75;
      }

      // Handle month name patterns
      if (date == null && matchedText.contains(RegExp(r'jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec', caseSensitive: false))) {
        date = _parseMonthNameDate(matchedText);
      }

      // Validate date is in reasonable range
      if (date != null) {
        final now = DateTime.now();
        final maxDate = now.add(const Duration(days: 365 * 10)); // 10 years in future
        
        if (date.isBefore(now.subtract(const Duration(days: 365))) || date.isAfter(maxDate)) {
          return null; // Date too far in past or future
        }

        // Boost confidence if date is in near future (typical for products)
        if (date.isAfter(now) && date.isBefore(now.add(const Duration(days: 365 * 3)))) {
          confidence = (confidence * 1.1).clamp(0.0, 1.0);
        }

        return DateParserResult(
          date: date,
          confidence: confidence,
          matchedText: matchedText,
        );
      }
    } catch (e) {
      return null;
    }

    return null;
  }

  static DateTime? _parseRelativeDate(String text) {
    final lowerText = text.toLowerCase();
    
    // Look for patterns like "40 days", "6 months", "1 year"
    final regex = RegExp(r'(\d+)\s*(day|month|year)s?');
    final match = regex.firstMatch(lowerText);
    
    if (match != null) {
      final value = int.tryParse(match.group(1)!);
      final unit = match.group(2);
      
      if (value != null && unit != null) {
        final now = DateTime.now();
        if (unit.contains('day')) {
          return now.add(Duration(days: value));
        } else if (unit.contains('month')) {
          // Approximate month as 30 days
          return now.add(Duration(days: value * 30));
        } else if (unit.contains('year')) {
          return now.add(Duration(days: value * 365));
        }
      }
    }
    return null;
  }

  static DateTime? _parseMonthNameDate(String text) {
    final lowerText = text.toLowerCase();
    
    for (final entry in monthMap.entries) {
      if (lowerText.contains(entry.key)) {
        final yearMatch = RegExp(r'\d{4}').firstMatch(text);
        final dayMatch = RegExp(r'\b(\d{1,2})\b').firstMatch(text);
        
        if (yearMatch != null) {
          final year = int.parse(yearMatch.group(0)!);
          final day = dayMatch != null ? int.parse(dayMatch.group(0)!) : 1;
          
          try {
            return DateTime(year, entry.value, day);
          } catch (e) {
            return null;
          }
        }
      }
    }
    
    return null;
  }

  // Extract product name from text (heuristic approach)
  static String extractProductName(String text) {
    final lines = text.split('\n').where((line) => line.trim().isNotEmpty).toList();
    
    if (lines.isEmpty) return 'Unknown Product';
    
    // Usually product name is in first few lines and is longer
    for (final line in lines.take(5)) {
      final trimmed = line.trim();
      // Look for lines with reasonable length and not containing dates
      if (trimmed.length > 3 && trimmed.length < 50 && !_containsDate(trimmed)) {
        return trimmed;
      }
    }
    
    return lines.first.trim();
  }

  static bool _containsDate(String text) {
    return datePatterns.any((pattern) => pattern.hasMatch(text));
  }
}
