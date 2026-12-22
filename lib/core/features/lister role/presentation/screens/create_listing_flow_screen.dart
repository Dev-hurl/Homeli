import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:homeli/core/features/auth/service/listing_service.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_step_one.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_step_two.dart';
import 'package:provider/provider.dart';

class CreateListingFlowScreen extends StatefulWidget {
  final String? listingId; // null = new listing, set = edit or resume
  const CreateListingFlowScreen({super.key, this.listingId});

  @override
  State<CreateListingFlowScreen> createState() =>
      _CreateListingFlowScreenState();
}

class _CreateListingFlowScreenState extends State<CreateListingFlowScreen> {
  ListingDraft? _draft;
  String? _loadError;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    if (widget.listingId == null) {
      _draft = ListingDraft()..markClean();
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final d = await ListingService().loadDraft(widget.listingId!);
      d.markClean();
      if (!mounted) {
        d.dispose();
        return;
      }
      setState(() => _draft = d);
    } catch (e) {
      debugPrint('Load listing failed: $e');
      if (mounted) setState(() => _loadError = listingErrorMessage(e));
    }
  }

  void _goToStep(int step) => setState(() => _step = step);

  Future<void> _handleBack() async {
    final d = _draft;
    if (d == null || d.isSaving) return;
    if (_step == 1) {
      _goToStep(0);
      return;
    }
    if (!d.isDirty) {
      context.pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. If you leave now, they will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) context.pop();
  }

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;

    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding:  EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    setState(() => _loadError = null);
                    _load();
                  },
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (draft == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ChangeNotifierProvider.value(
      value: draft,
      child: PopScope(
        canPop: false, // every back press goes through _handleBack
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: IndexedStack(
          index: _step,
          children: [
            ListingStepOneScreen(onContinue: () => _goToStep(1)),
            ListingStepTwoScreen(onBack: () => _goToStep(0)),
          ],
        ),
      ),
    );
  }
}
