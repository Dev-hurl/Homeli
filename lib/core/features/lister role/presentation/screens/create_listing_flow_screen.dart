import 'package:material_ui/material_ui.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_step_one.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_step_two.dart';
import 'package:provider/provider.dart';

class CreateListingFlowScreen extends StatefulWidget {
  const CreateListingFlowScreen({super.key});

  @override
  State<CreateListingFlowScreen> createState() =>
      _CreateListingFlowScreenState();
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
      child: ListenableBuilder(
        listenable: _draft,
        builder: (context, child) => PopScope(
          canPop: _step == 0 && !_draft.isSaving,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || _draft.isSaving) return;
            _goToStep(0); // system back on step 2 returns to step 1
          },
          child: child!,
        ),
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
