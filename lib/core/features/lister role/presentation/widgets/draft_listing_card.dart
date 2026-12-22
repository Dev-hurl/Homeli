import 'package:material_ui/material_ui.dart';
import 'package:homeli/core/features/lister%20role/models/lister_listing_model.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:hugeicons/hugeicons.dart';

class DraftListingCard extends StatelessWidget {
  final ListerListing listing;
  final String? imageUrl;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const DraftListingCard({
    super.key,
    required this.listing,
    required this.imageUrl,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final missing = listing.missingForPublish;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.secondary.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _imageOrPlaceholder(
                      context,
                      imageUrl,
                      width: 100,
                      height: 100,
                    ),
                  ),
                ),
                SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Draft',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.surface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        listing.title ?? 'Untitled listing',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.secondary,
                        ),
                      ),
                      Text(
                        missing.isEmpty
                            ? 'Ready to publish'
                            : 'Missing: ${missing.join(', ')}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                ListingMenu(
                  isDraft: true,
                  onImage: false,
                  onEdit: onEdit,
                  onRemove: onRemove,
                ),
              ],
            ),
            SizedBox(height: 10),
            InkWell(
              onTap: onEdit,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedEdit02,
                      size: 16,
                      strokeWidth: 2,
                      color: colorScheme.onSurface,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Finish listing to publish',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _imageOrPlaceholder(
  BuildContext context,
  String? url, {
  required double width,
  required double height,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  final placeholder = Container(
    width: width,
    height: height,
    color: colorScheme.surfaceContainerHigh,
    child: Icon(Icons.image_outlined, color: colorScheme.onSurfaceVariant),
  );
  if (url == null) return placeholder;
  return Image.network(
    url,
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => placeholder,
    loadingBuilder: (context, child, progress) =>
        progress == null ? child : placeholder,
  );
}
