import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shows a photo that is either a local file or already saved in storage.
class MediaImage extends StatelessWidget {
  final ListingMedia item;
  final BoxFit fit;
  const MediaImage({super.key, required this.item, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final file = item.file;
    if (file != null) return Image.file(file, fit: fit);
    final path = item.uploadedPath;
    if (path == null) return const SizedBox.shrink();
    final url = Supabase.instance.client.storage
        .from('listing-images')
        .getPublicUrl(path);
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, _, _) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: const Center(child: Icon(Icons.broken_image_outlined)),
      ),
    );
  }
}

/// Confirmation used by both the dashboard menu and the edit screen.
Future<bool> confirmRemoveListing(
  BuildContext context, {
  required bool isDraft,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isDraft ? 'Delete this draft?' : 'Archive this listing?'),
      content: Text(
        isDraft
            ? 'The draft and its photos will be permanently deleted. This can\'t be undone.'
            : 'It will be hidden from seekers and removed from your dashboard. Your listing data is kept, but you can\'t restore it from the app yet.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          child: Text(isDraft ? 'Delete' : 'Archive'),
        ),
      ],
    ),
  );
  return result ?? false;
}

class StepProgressBar extends StatelessWidget {
  final int filled;
  final int total;

  const StepProgressBar({super.key, required this.filled, required this.total});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: List.generate(
        total,
        (i) => Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
            decoration: BoxDecoration(
              color: i < filled
                  ? colorScheme.primary
                  : colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

class ListingStepHeader extends StatelessWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final int progressFilled;
  final int progressTotal;
  final Widget? trailing;
  final Widget? footer;
  final double bottomSpacing;

  const ListingStepHeader({
    super.key,
    required this.title,
    required this.currentStep,
    required this.totalSteps,
    required this.progressFilled,
    required this.progressTotal,
    this.trailing,
    this.footer,
    this.bottomSpacing = 20,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'STEP $currentStep OF $totalSteps: $title',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        StepProgressBar(filled: progressFilled, total: progressTotal),
        if (footer case final footer?) ...[const SizedBox(height: 8), footer],
        SizedBox(height: bottomSpacing),
      ],
    );
  }
}

class ListingMenu extends StatelessWidget {
  final bool isDraft;
  final bool onImage;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const ListingMenu({
    super.key,
    required this.isDraft,
    required this.onImage,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      onSelected: (value) => value == 'edit' ? onEdit() : onRemove(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Text(isDraft ? 'Continue editing' : 'Edit'),
        ),
        PopupMenuItem(
          value: 'remove',
          child: Text(
            isDraft ? 'Delete draft' : 'Archive',
            style: TextStyle(color: colorScheme.error),
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: onImage ? Colors.white : colorScheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.more_vert,
          size: 18,
          color: onImage ? Colors.black87 : colorScheme.onSurface,
        ),
      ),
    );
  }
}

class FlowSectionTitle extends StatelessWidget {
  final String title;
  final bool required;
  final String? subtitle;
  final Widget? trailing;

  const FlowSectionTitle({
    super.key,
    required this.title,
    this.required = false,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  children: [
                    if (required)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: colorScheme.error),
                      ),
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        if (subtitle != null) ...[
          SizedBox(height: 4),
          Text(
            subtitle!,
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class FlowFooter extends StatelessWidget {
  final Widget child;

  const FlowFooter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class ListingChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final dynamic icon;
  final bool selected;
  final VoidCallback onTap;

  const ListingChoiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? colorScheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? Colors.black : colorScheme.secondary,
              ),
            ),

            SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: selected
                          ? colorScheme.secondary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 22,
              width: 22,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: selected
                  ? Icon(Icons.check, size: 14, color: Colors.black)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class RoundAction extends StatelessWidget {
  final dynamic icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const RoundAction({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceBright,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: iconColor ?? colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

InputDecoration listingFieldDecoration(
  BuildContext context, {
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: colorScheme.surface,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}
