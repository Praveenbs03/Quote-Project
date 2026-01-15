import 'dart:io';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import '../models/quote.dart';

enum CardStyle {
  minimal,
  elegant,
  modern,
}

class QuoteCardService {
  static Widget buildQuoteCard(
    Quote quote,
    CardStyle style,
    BuildContext context,
    Color accentColor,
    double fontSize,
    bool isDarkMode,
  ) {
    switch (style) {
      case CardStyle.minimal:
        return _buildMinimalCard(quote, context, accentColor, fontSize, isDarkMode);
      case CardStyle.elegant:
        return _buildElegantCard(quote, context, accentColor, fontSize, isDarkMode);
      case CardStyle.modern:
        return _buildModernCard(quote, context, accentColor, fontSize, isDarkMode);
    }
  }

  static Widget _buildMinimalCard(
    Quote quote,
    BuildContext context,
    Color accentColor,
    double fontSize,
    bool isDarkMode,
  ) {
    return Container(
      width: 400,
      height: 600,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: Text(
                quote.text,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w300,
                  color: isDarkMode ? Colors.white : Colors.black87,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: 60,
            height: 2,
            color: accentColor,
          ),
          const SizedBox(height: 20),
          Text(
            '— ${quote.author}',
            style: TextStyle(
              fontSize: fontSize * 0.7,
              fontWeight: FontWeight.w400,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static Widget _buildElegantCard(
    Quote quote,
    BuildContext context,
    Color accentColor,
    double fontSize,
    bool isDarkMode,
  ) {
    return Container(
      width: 400,
      height: 600,
      padding: const EdgeInsets.all(50),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [Colors.grey[850]!, Colors.grey[900]!]
              : [Colors.white, Colors.grey[50]!],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.format_quote,
            size: 60,
            color: accentColor.withOpacity(0.5),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Center(
              child: Text(
                quote.text,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w400,
                  color: isDarkMode ? Colors.white : Colors.black87,
                  height: 1.7,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.left,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              quote.author,
              style: TextStyle(
                fontSize: fontSize * 0.75,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildModernCard(
    Quote quote,
    BuildContext context,
    Color accentColor,
    double fontSize,
    bool isDarkMode,
  ) {
    return Container(
      width: 400,
      height: 600,
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 30,
            right: 30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      quote.text,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    quote.author,
                    style: TextStyle(
                      fontSize: fontSize * 0.7,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Future<String?> saveQuoteCardImage(
    ScreenshotController controller,
    Quote quote,
  ) async {
    try {
      final image = await controller.capture();
      if (image == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/quote_${quote.id}_$timestamp.png';
      final file = File(filePath);
      await file.writeAsBytes(image);

      // Save to gallery
      await ImageGallerySaver.saveImage(
        image,
        name: 'quote_${quote.id}_$timestamp',
      );

      return filePath;
    } catch (e) {
      return null;
    }
  }
}
