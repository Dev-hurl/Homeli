import 'package:material_ui/material_ui.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Frequently Asked Questions'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('FAQ content goes here.'),
      ),
    );
  }
}