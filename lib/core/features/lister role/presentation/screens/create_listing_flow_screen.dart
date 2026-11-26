import 'package:flutter/material.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_step_one.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_step_two.dart';
import 'package:provider/provider.dart';

class CreateListingFlowScreen extends StatefulWidget {
  const CreateListingFlowScreen({super.key});

  @override
  State<CreateListingFlowScreen> createState() => _CreateListingFlowScreenState();
}

class _CreateListingFlowScreenState extends State<CreateListingFlowScreen> {
  final ListingDraft _draft = ListingDraft();
  int _step = 0;

  void _goToStep(int step) => setState(() => _step = step);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _draft,
      child: PopScope(
        canPop: _step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _goToStep(0); // system back on step 2 returns to step 1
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