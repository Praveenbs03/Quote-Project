import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/collections_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../constants/app_strings.dart';

class AddToCollectionDialog extends StatefulWidget {
  final String quoteId;

  const AddToCollectionDialog({
    super.key,
    required this.quoteId,
  });

  @override
  State<AddToCollectionDialog> createState() => _AddToCollectionDialogState();
}

class _AddToCollectionDialogState extends State<AddToCollectionDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCollections();
    });
  }

  Future<void> _loadCollections() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isAuthenticated) {
      final collectionsProvider =
          Provider.of<CollectionsProvider>(context, listen: false);
      await collectionsProvider.loadCollections(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final accentColor = themeProvider.accentColorValue;

    return AlertDialog(
      title: const Text(AppStrings.addToCollection),
      content: Consumer<CollectionsProvider>(
        builder: (context, collectionsProvider, _) {
          if (collectionsProvider.isLoading) {
            return const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (collectionsProvider.collections.isEmpty) {
            return const SizedBox(
              height: 200,
              child: Center(
                child: Text('No collections available'),
              ),
            );
          }

          return SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: collectionsProvider.collections.length,
              itemBuilder: (context, index) {
                final collection = collectionsProvider.collections[index];
                final isInCollection = collection.quoteIds.contains(widget.quoteId);

                return ListTile(
                  leading: Icon(
                    isInCollection ? Icons.check_circle : Icons.circle_outlined,
                    color: isInCollection ? accentColor : Colors.grey,
                  ),
                  title: Text(collection.name),
                  subtitle: Text('${collection.quoteIds.length} quotes'),
                  onTap: () async {
                    if (isInCollection) {
                      await collectionsProvider.removeQuoteFromCollection(
                        collection.id,
                        widget.quoteId,
                      );
                    } else {
                      await collectionsProvider.addQuoteToCollection(
                        collection.id,
                        widget.quoteId,
                      );
                    }
                    if (mounted) {
                      Navigator.pop(context);
                    }
                  },
                );
              },
            ),
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
      ],
    );
  }
}
