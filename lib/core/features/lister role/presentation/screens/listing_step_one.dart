import 'dart:io';

import 'package:flutter/material.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ListingStepOneScreen extends StatefulWidget {
  final VoidCallback onContinue;
  const ListingStepOneScreen({super.key, required this.onContinue});

  @override
  State<ListingStepOneScreen> createState() => _ListingStepOneScreenState();
}

class _ListingStepOneScreenState extends State<ListingStepOneScreen> {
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

  final _picker = ImagePicker();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  bool _mapExpanded = true;

  ListingDraft get _draft => context.read<ListingDraft>();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickMedia() async {
    final draft = _draft;
    final remaining = ListingDraft.maxMedia - draft.media.length;
    if (remaining <= 0) return;
    // Not using pickMultiImage's `limit` param: it throws if limit < 2.
    final picked = await _picker.pickMultiImage(imageQuality: 85);
    if (picked.isEmpty || !mounted) return;
    draft.addMedia(picked.take(remaining).map((x) => File(x.path)).toList());
    if (picked.length > remaining)
      _snack('Only $remaining more photos fit. Extras were skipped.');
  }

  Future<void> _replaceMain() async {
    final draft = _draft;
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    draft.replaceMain(File(picked.path));
  }

  Future<void> _renameLabel(int index) async {
    final draft = _draft;
    final controller = TextEditingController(text: draft.media[index].label);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Room label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: 'e.g. Living, Master Suite',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) draft.setLabel(index, result);
  }

  void _saveDraft() {
    // TODO: persist to Supabase with status = 'draft'
    _draft.update(() => _draft.lastSavedAt = DateTime.now());
    _snack('Draft saved (on this device only for now).');
  }

  void _onContinue() {
    final d = _draft;
    final missing = <String>[
      if (d.media.isEmpty) 'at least one photo',
      if (d.title.trim().isEmpty) 'a title',
      if (d.description.trim().isEmpty) 'a description',
      if (d.wordCount > 500) 'a shorter description (max 500 words)',
      if (d.classification == null) 'a property type',
      if (d.address.trim().isEmpty) 'an address',
    ];
    if (missing.isNotEmpty) {
      _snack('Still needed: ${missing.join(', ')}.');
      return;
    }
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final draft = context.watch<ListingDraft>();
    final thumbs = draft.media.length > 1
        ? draft.media.sublist(1)
        : <ListingMedia>[];
    final overWords = draft.wordCount > 500;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'STEP 1 OF 2: MEDIA, IDENTITY & LOCATION',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '50% Complete',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const StepProgressBar(filled: 1, total: 2),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.edit_note,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'All fields are live editable',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Step 2: Specs & Pricing',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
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
                      onTap: _pickMedia,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 32,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add photos to get started',
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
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
                            Image.file(
                              draft.media.first.file,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Row(
                                children: [
                                  RoundAction(
                                    icon: Icons.photo_camera_outlined,
                                    onTap: _replaceMain,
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
                                    const Icon(
                                      Icons.visibility_outlined,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Main showcase preview',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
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
                      onReorder: (oldIndex, newIndex) {
                        if (newIndex > oldIndex) newIndex -= 1;
                        draft.reorder(
                          oldIndex + 1,
                          newIndex + 1,
                        ); // +1: index 0 is the main image
                      },
                      footer: _AddMediaTile(
                        enabled: draft.media.length < ListingDraft.maxMedia,
                        onTap: _pickMedia,
                      ),
                      itemBuilder: (context, i) {
                        final item = thumbs[i];
                        return Padding(
                          key: ObjectKey(item),
                          padding: const EdgeInsets.only(right: 8),
                          child: _Thumb(
                            item: item,
                            index: i,
                            onTap: () => draft.makeMain(i + 1),
                            onLongPress: () => _renameLabel(i + 1),
                            onRemove: () => draft.removeMedia(i + 1),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Drag cards to reorder. Tap one to make it the main photo, long-press to label it. Supports JPG and PNG.',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                  TextField(
                    controller: _titleController,
                    maxLength: 80,
                    buildCounter: (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    decoration: listingFieldDecoration(
                      context,
                      hint: 'e.g. Luxury 4-Bedroom Duplex in Lekki',
                    ),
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
                  Container(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _descriptionController,
                          maxLines: 6,
                          minLines: 5,
                          decoration: const InputDecoration(
                            hintText: 'Describe the space, the light, the neighborhood...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(14),
                          ),
                          onChanged: (v) =>
                              draft.update(() => draft.description = v),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              FilledButton.icon(
                                onPressed: () => _snack(
                                  'AI polish needs a backend proxy. Coming later.',
                                ),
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
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () {
                                  _descriptionController.clear();
                                  draft.update(() => draft.description = '');
                                },
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text(
                                  'Reset',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const FlowSectionTitle(
                    title: 'Property Classification / Type',
                    required: true,
                    subtitle: 'Select dominant architectural archetype',
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _classifications.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.5,
                        ),
                    itemBuilder: (context, i) {
                      final (label, sub, icon) = _classifications[i];
                      final selected = draft.classification == label;
                      return GestureDetector(
                        onTap: () =>
                            draft.update(() => draft.classification = label),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? colorScheme.primary
                                  : Colors.transparent,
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
                                  color: selected
                                      ? Colors.black
                                      : colorScheme.secondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      sub,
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
                                    ? const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: Colors.black,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const FlowSectionTitle(
                    title: 'Key Property Features',
                    subtitle: 'Select verified structural and living amenities',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _featureOptions.map((feature) {
                      final selected = draft.keyFeatures.contains(feature);
                      return GestureDetector(
                        onTap: () => draft.update(
                          () => selected
                              ? draft.keyFeatures.remove(feature)
                              : draft.keyFeatures.add(feature),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? colorScheme.secondary
                                : colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_circle_outline
                                    : Icons.add_circle_outline,
                                size: 18,
                                color: selected
                                    ? colorScheme.onSecondary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                feature,
                                style: textTheme.labelLarge?.copyWith(
                                  color: selected
                                      ? colorScheme.onSecondary
                                      : colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const FlowSectionTitle(
                    title: 'Location & Address',
                    required: true,
                    subtitle: 'Pin precise GPS coordinates for tour guidance',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressController,
                    decoration: listingFieldDecoration(
                      context,
                      hint: 'Street, area, city',
                      prefixIcon: Icon(
                        Icons.location_on,
                        color: colorScheme.primary,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.my_location),
                        onPressed: () =>
                            _snack('Location lookup is not connected yet.'),
                      ),
                    ),
                    onChanged: (v) => draft.address = v,
                  ),
                  const SizedBox(height: 12),
                  Container(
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
                                onPressed: () => setState(
                                  () => _mapExpanded = !_mapExpanded,
                                ),
                                icon: Icon(
                                  _mapExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Toggle',
                                  style: TextStyle(fontSize: 12),
                                ),
                                iconAlignment: IconAlignment.end,
                              ),
                            ],
                          ),
                        ),
                        if (_mapExpanded)
                          SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  'assets/images/map_placeholder.png',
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
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          'Verified Zone',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: Colors.white,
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
                                            color: Colors.white,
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
                                onChanged: (v) => draft.update(
                                  () => draft.stealthAddress = v,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            FlowFooter(
              child: Row(
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _saveDraft,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    icon: const Icon(Icons.bookmark_border, size: 18),
                    label: const Text('Save Draft'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.secondary,
                        foregroundColor: colorScheme.onSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'Continue to Specs & Pricing',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final ListingMedia item;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRemove;
  const _Thumb({
    required this.item,
    required this.index,
    required this.onTap,
    required this.onLongPress,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
              Image.file(item.file, fit: BoxFit.cover),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black26,
                        Colors.transparent,
                        Colors.black54,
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
                  child: const Icon(
                    Icons.drag_indicator,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onRemove,
                  child: const Icon(Icons.close, size: 16, color: Colors.white),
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
                      color: Colors.white,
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

class _AddMediaTile extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;
  const _AddMediaTile({required this.enabled, required this.onTap});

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
            const SizedBox(height: 4),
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
