import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ListingMediaThumbnail extends StatelessWidget {
  final ListingMedia item;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRemove;

  const ListingMediaThumbnail({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    required this.onLongPress,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 82,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
             MediaImage(item: item),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.onSurfaceVariant.withValues(alpha: 0.26),
                        Colors.transparent,
                        colorScheme.onSurfaceVariant.withValues(alpha: 0.54),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 4,
                left: 4,
                child: ReorderableDragStartListener(
                  index: index,
                  child: Icon(
                    Icons.drag_indicator,
                    size: 16,
                    color: colorScheme.surfaceBright,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: colorScheme.surfaceBright,
                  ),
                ),
              ),
              if (item.label.isNotEmpty)
                Positioned(
                  left: 6,
                  right: 6,
                  bottom: 6,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.surfaceBright,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddListingMediaTile extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const AddListingMediaTile({
    super.key,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 82,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: 22,
              color: enabled
                  ? colorScheme.secondary
                  : colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 4),
            Text(
              '+ Add Media',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
