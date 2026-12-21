import 'package:material_ui/material_ui.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_media_widgets.dart';
import 'package:homeli/core/widgets/custom_text_form_field.dart';
import 'package:hugeicons/hugeicons.dart';

class ListingPropertyVisuals extends StatelessWidget {
  final ListingDraft draft;
  final VoidCallback onPick;
  final VoidCallback onReplaceMain;
  final void Function(int index) onRename;

  const ListingPropertyVisuals({
    super.key,
    required this.draft,
    required this.onPick,
    required this.onReplaceMain,
    required this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final thumbs = draft.media.length > 1
        ? draft.media.sublist(1)
        : <ListingMedia>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Property Visuals',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${draft.media.length} / ${ListingDraft.maxMedia}\nUploaded',
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (draft.media.isEmpty)
          GestureDetector(
            onTap: onPick,
            child: Container(
              width: 200, //TODO: fix later
              height: 200,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedCamera01,
                    size: 32,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add photos to get started',
                    style: textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 240,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(draft.media.first.file, fit: BoxFit.cover),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Row(
                      children: [
                        RoundAction(
                          icon: Icons.photo_camera_outlined,
                          onTap: onReplaceMain,
                        ),
                        const SizedBox(width: 8),
                        RoundAction(
                          icon: Icons.delete_outline,
                          iconColor: colorScheme.error,
                          onTap: () => draft.removeMedia(0),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 14,
                            color: colorScheme.surfaceBright,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Main showcase preview',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.surfaceBright,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          height: 96,
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            buildDefaultDragHandles: false,
            itemCount: thumbs.length,
            onReorderItem: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex -= 1;
              draft.reorder(oldIndex + 1, newIndex + 1);
            },
            itemBuilder: (context, relativeIndex) {
              final index = relativeIndex + 1;
              final item = draft.media[index];
              return Padding(
                key: ValueKey(item.file.path),
                padding: const EdgeInsets.only(right: 8),
                child: ListingMediaThumbnail(
                  item: item,
                  index: relativeIndex,
                  onTap: () => draft.makeMain(index),
                  onLongPress: () => onRename(index),
                  onRemove: () => draft.removeMedia(index),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: AddListingMediaTile(
            enabled: draft.media.length < ListingDraft.maxMedia,
            onTap: onPick,
          ),
        ),
      ],
    );
  }
}

class ListingIdentityDetails extends StatelessWidget {
  final ListingDraft draft;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController addressController;
  final bool mapExpanded;
  final ValueChanged<bool> onMapExpandedChanged;
  final VoidCallback onDescriptionReset;
  final ValueChanged<String> onSnack;

  const ListingIdentityDetails({
    super.key,
    required this.draft,
    required this.titleController,
    required this.descriptionController,
    required this.addressController,
    required this.mapExpanded,
    required this.onMapExpandedChanged,
    required this.onDescriptionReset,
    required this.onSnack,
  });

  static const _classifications = [
    ('Bungalow', 'Single level', Icons.home_outlined),
    ('Storey Building', 'Multi-tier', Icons.apartment),
    ('Duplex', 'Contemporary dual', Icons.other_houses_outlined),
    ('2 Plots / Land', 'Titled land', Icons.landscape_outlined),
    ('Self Contain', 'Studio ensuite', Icons.single_bed_outlined),
    ('Penthouse', 'Panoramic view', Icons.domain),
  ];

  static const _featureOptions = [
    'Fully Ensuite',
    'POP Ceilings',
    'All Tiled Floors',
    'Running Water / Borehole',
    '5 Mins Drive from Express',
    'Prepaid Meter',
    '24/7 Security Patrol',
    'Ample Parking Space',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final overWords = draft.wordCount > 500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        FlowSectionTitle(
          title: 'Listing Title',
          required: true,
          trailing: Text(
            '${draft.title.length} / 80',
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        CustomTextFormField(
          controller: titleController,
          hintText: 'e.g. Luxury 4-Bedroom Duplex in Lekki',
          maxLength: 80,
          showCounter: false,
          decoration: listingFieldDecoration(context),
          onChanged: (v) => draft.update(() => draft.title = v),
        ),
        const SizedBox(height: 24),
        FlowSectionTitle(
          title: 'Property Description & Story',
          required: true,
          trailing: Text(
            '${draft.wordCount} / 500 words',
            style: textTheme.labelSmall?.copyWith(
              color: overWords
                  ? colorScheme.error
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ListingDescriptionField(
          controller: descriptionController,
          draft: draft,
          onSnack: onSnack,
          onReset: onDescriptionReset,
        ),
        const SizedBox(height: 24),
        const FlowSectionTitle(
          title: 'Property Classification / Type',
          required: true,
          subtitle: 'Select dominant architectural archetype',
        ),
        const SizedBox(height: 12),
        ListingClassificationGrid(draft: draft),
        const SizedBox(height: 24),
        const FlowSectionTitle(
          title: 'Key Property Features',
          subtitle: 'Select verified structural and living amenities',
        ),
        const SizedBox(height: 12),
        ListingChoiceChipWrap(
          values: _featureOptions,
          selectedValues: draft.keyFeatures,
          onChanged: (feature) => draft.update(
            () => draft.keyFeatures.contains(feature)
                ? draft.keyFeatures.remove(feature)
                : draft.keyFeatures.add(feature),
          ),
        ),
        const SizedBox(height: 24),
        const FlowSectionTitle(
          title: 'Location & Address',
          required: true,
          subtitle: 'Pin precise GPS coordinates for tour guidance',
        ),
        const SizedBox(height: 12),
        CustomTextFormField(
          controller: addressController,
          hintText: 'Street, area, city',
          decoration: listingFieldDecoration(
            context,
            hint: 'Street, area, city',
            prefixIcon: Icon(Icons.location_on, color: colorScheme.primary),
            suffixIcon: IconButton(
              icon: const Icon(Icons.my_location),
              onPressed: () => onSnack('Location lookup is not connected yet.'),
            ),
          ),
          onChanged: (v) => draft.address = v,
        ),
        const SizedBox(height: 12),
        ListingMapPreview(
          draft: draft,
          expanded: mapExpanded,
          onExpandedChanged: onMapExpandedChanged,
        ),
      ],
    );
  }
}

class ListingDescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final ListingDraft draft;
  final ValueChanged<String> onSnack;
  final VoidCallback onReset;

  const ListingDescriptionField({
    super.key,
    required this.controller,
    required this.draft,
    required this.onSnack,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          CustomTextFormField(
            controller: controller,
            hintText: 'Describe the space, the light, the neighborhood...',
            maxLines: 6,
            minLines: 5,
            decoration: const InputDecoration(
              hintText: 'Describe the space, the light, the neighborhood...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14),
            ),
            onChanged: (v) => draft.update(() => draft.description = v),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
               /* FilledButton.icon(
                  onPressed: () =>
                      onSnack('AI polish needs a backend proxy. Coming later.'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text(
                    'AI Polish Description',
                    style: TextStyle(fontSize: 12),
                  ),
                ),*/
                const Spacer(),
                TextButton.icon(
                  onPressed: onReset,
                  icon: Icon(Icons.refresh, size: 16),
                  label: Text('Reset', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ListingClassificationGrid extends StatelessWidget {
  final ListingDraft draft;
  const ListingClassificationGrid({super.key, required this.draft});

  static const _items = ListingIdentityDetails._classifications;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.5,
      ),
      itemBuilder: (context, i) {
        final (label, sub, icon) = _items[i];
        return ListingChoiceCard(
          title: label,
          subtitle: sub,
          icon: icon,
          selected: draft.classification == label,
          onTap: () => draft.update(() => draft.classification = label),
        );
      },
    );
  }
}

class ListingChoiceChipWrap extends StatelessWidget {
  final Iterable<String> values;
  final Set<String> selectedValues;
  final ValueChanged<String> onChanged;

  const ListingChoiceChipWrap({
    super.key,
    required this.values,
    required this.selectedValues,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map((value) {
        final selected = selectedValues.contains(value);
        return GestureDetector(
          onTap: () => onChanged(value),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? colorScheme.secondary : colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.secondary.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HugeIcon(
                  icon: selected
                      ? HugeIcons.strokeRoundedCheck
                      : HugeIcons.strokeRoundedAdd01,
                  size: 18,
                  color: selected
                      ? colorScheme.surface
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colorScheme.surface
                        : colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class ListingMapPreview extends StatelessWidget {
  final ListingDraft draft;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  const ListingMapPreview({
    super.key,
    required this.draft,
    required this.expanded,
    required this.onExpandedChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.map_outlined,
                    size: 18,
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Map Preview',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        draft.latitude == null
                            ? 'Coordinates not set'
                            : '${draft.latitude!.toStringAsFixed(4)}, ${draft.longitude!.toStringAsFixed(4)}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => onExpandedChanged(!expanded),
                  icon: Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                  label: const Text('Toggle', style: TextStyle(fontSize: 12)),
                  iconAlignment: IconAlignment.end,
                ),
              ],
            ),
          ),
          if (expanded)
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/map-placeholder.png',
                    fit: BoxFit.cover,
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Verified Zone',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.surfaceBright,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.surfaceBright,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.home,
                            size: 18,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stealth Address Protection',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Hide exact house number until tour is confirmed',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: draft.stealthAddress,
                  activeThumbColor: colorScheme.primary,
                  onChanged: (v) =>
                      draft.update(() => draft.stealthAddress = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
