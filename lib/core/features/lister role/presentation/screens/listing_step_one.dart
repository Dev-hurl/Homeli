import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:homeli/core/features/auth/service/listing_service.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_step_one_widgets.dart';
import 'package:homeli/core/features/lister%20role/providers/my_listing_provider.dart';
import 'package:homeli/core/routing/app_router.dart';
import 'package:homeli/core/widgets/custom_text_form_field.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ListingStepOneScreen extends StatefulWidget {
  final VoidCallback onContinue;

  const ListingStepOneScreen({super.key, required this.onContinue});

  @override
  State<ListingStepOneScreen> createState() => _ListingStepOneScreenState();
}

class _ListingStepOneScreenState extends State<ListingStepOneScreen> {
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

    final picked = await _picker.pickMultiImage(imageQuality: 85);
    if (picked.isEmpty || !mounted) return;

    draft.addMedia(
      picked.take(remaining).map((file) => File(file.path)).toList(),
    );
    if (picked.length > remaining) {
      _snack('Only $remaining more photos fit. Extras were skipped.');
    }
  }

  Future<void> _replaceMain() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    _draft.replaceMain(File(picked.path));
  }

  Future<void> _renameLabel(int index) async {
    final draft = _draft;
    final controller = TextEditingController(text: draft.media[index].label);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Room label'),
        content: CustomTextFormField(
          controller: controller,
          hintText: 'e.g. Living, Master Suite',
          autofocus: true,
          maxLength: 20,
          showCounter: false,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) draft.setLabel(index, result);
  }

  Future<void> _saveDraft() async {
    final draft = _draft;
    if (draft.isSaving) return;
    if (draft.title.trim().isEmpty && draft.media.isEmpty) {
      _snack('Add a title or a photo first.');
      return;
    }
    draft.update(() => draft.isSaving = true);
    try {
      await ListingService().save(draft, publish: false);
      draft.update(() {
        draft.lastSavedAt = DateTime.now();
        draft.isSaving = false;
      });
      await context.read<MyListingsProvider>().load(silent: true);
      if (!mounted) return;
      context.go(AppRouter.listerHome);
    } catch (e) {
      debugPrint('Save draft failed: $e');
      if (mounted) _snack(listingErrorMessage(e));
    } finally {
      if (mounted && draft.isSaving) {
        draft.update(() => draft.isSaving = false);
      }
    }
  }

  void _onContinue() {
    final draft = _draft;
    final missing = <String>[
      if (draft.media.isEmpty) 'at least one photo',
      if (draft.description.trim().isEmpty) 'a description',
      if (draft.wordCount > 500) 'a shorter description (max 500 words)',
      if (draft.classification == null) 'a property type',
      if (draft.address.trim().isEmpty) 'an address',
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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _ListingStepHeader(
              colorScheme: colorScheme,
              textTheme: textTheme,
            ),
            ListingPropertyVisuals(
              draft: draft,
              onPick: _pickMedia,
              onReplaceMain: _replaceMain,
              onRename: _renameLabel,
            ),
            ListingIdentityDetails(
              draft: draft,
              titleController: _titleController,
              descriptionController: _descriptionController,
              addressController: _addressController,
              mapExpanded: _mapExpanded,
              onMapExpandedChanged: (expanded) =>
                  setState(() => _mapExpanded = expanded),
              onDescriptionReset: () {
                _descriptionController.clear();
                draft.update(() => draft.description = '');
              },
              onSnack: _snack,
            ),
            FlowFooter(
              child: Row(
                children: [
                  FilledButton.tonalIcon(
                    onPressed: draft.isSaving ? null : _saveDraft,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedBookmark01,
                      color: colorScheme.surfaceBright,
                      size: 18,
                    ),
                    label: Text(
                      'Save Draft',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.surface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        foregroundColor: colorScheme.onSecondary,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'Continue to Specs & Pricing',
                              style: textTheme.labelMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedArrowRight02,
                            size: 16,
                          ),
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

class _ListingStepHeader extends StatelessWidget {
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _ListingStepHeader({
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
      ],
    );
  }
}
