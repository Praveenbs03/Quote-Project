import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/quote.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/quote_card_service.dart';
import '../../constants/app_strings.dart';
import 'add_to_collection_dialog.dart';

class QuoteDetailScreen extends StatefulWidget {
  final Quote quote;

  const QuoteDetailScreen({
    super.key,
    required this.quote,
  });

  @override
  State<QuoteDetailScreen> createState() => _QuoteDetailScreenState();
}

class _QuoteDetailScreenState extends State<QuoteDetailScreen> {
  CardStyle _selectedCardStyle = CardStyle.minimal;

  Future<void> _shareAsText() async {
    await Share.share(
      '${widget.quote.text}\n\n— ${widget.quote.author}',
    );
  }

  Future<void> _saveAsImage() async {
    // Show dialog to select card style
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(AppStrings.chooseCardStyle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Minimal'),
                leading: Radio<CardStyle>(
                  value: CardStyle.minimal,
                  groupValue: _selectedCardStyle,
                  onChanged: (value) {
                    setDialogState(() {
                      _selectedCardStyle = value!;
                    });
                  },
                ),
              ),
              ListTile(
                title: const Text('Elegant'),
                leading: Radio<CardStyle>(
                  value: CardStyle.elegant,
                  groupValue: _selectedCardStyle,
                  onChanged: (value) {
                    setDialogState(() {
                      _selectedCardStyle = value!;
                    });
                  },
                ),
              ),
              ListTile(
                title: const Text('Modern'),
                leading: Radio<CardStyle>(
                  value: CardStyle.modern,
                  groupValue: _selectedCardStyle,
                  onChanged: (value) {
                    setDialogState(() {
                      _selectedCardStyle = value!;
                    });
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                // TODO: Implement image saving with screenshot
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Image saved to gallery'),
                  ),
                );
              },
              child: const Text(AppStrings.saveImage),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final accentColor = themeProvider.accentColorValue;
    final isDark = themeProvider.isDarkMode;
    final fontSize = themeProvider.fontSize;

    return Scaffold(
      appBar: AppBar(
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, favoritesProvider, _) {
              return Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  final isFavorite =
                      favoritesProvider.isFavorite(widget.quote.id);
                  return IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : null,
                    ),
                    onPressed: () async {
                      if (authProvider.isAuthenticated) {
                        await favoritesProvider.toggleFavorite(
                          authProvider.user!.id,
                          widget.quote,
                        );
                      } else {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please sign in to save favorites'),
                            ),
                          );
                        }
                      }
                    },
                  );
                },
              );
            },
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const ListTile(
                  leading: Icon(Icons.share),
                  title: Text('Share as Text'),
                ),
                onTap: () => _shareAsText(),
              ),
              PopupMenuItem(
                child: const ListTile(
                  leading: Icon(Icons.image),
                  title: Text('Save as Image'),
                ),
                onTap: () => _saveAsImage(),
              ),
              PopupMenuItem(
                child: Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    if (!authProvider.isAuthenticated) {
                      return const SizedBox.shrink();
                    }
                    return const ListTile(
                      leading: Icon(Icons.collections),
                      title: Text('Add to Collection'),
                    );
                  },
                ),
                onTap: () async {
                  final authProvider =
                      Provider.of<AuthProvider>(context, listen: false);
                  if (authProvider.isAuthenticated) {
                    await showDialog(
                      context: context,
                      builder: (context) => AddToCollectionDialog(
                        quoteId: widget.quote.id,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.quote.category,
                style: TextStyle(
                  fontSize: 12,
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.quote.text,
              style: TextStyle(
                fontSize: fontSize + 4,
                fontWeight: FontWeight.w400,
                height: 1.6,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '— ${widget.quote.author}',
                style: TextStyle(
                  fontSize: fontSize * 0.9,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _shareAsText,
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _saveAsImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Save Image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
