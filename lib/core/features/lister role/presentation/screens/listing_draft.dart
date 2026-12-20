import 'dart:io';

import 'package:flutter/foundation.dart';

class ListingMedia {
  final File file;
  String label;
  String? uploadedPath;
  ListingMedia({required this.file, this.label = '', this.uploadedPath});
}

String formatMoney(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String currencySymbol(String currency) => currency == 'USD' ? '\$' : '₦';

class ListingDraft extends ChangeNotifier {

  bool isSaving = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
  
  static const int maxMedia = 15;
  String? listingId;

  // Step 1
  final List<ListingMedia> media = [];
  String title = '';
  String description = '';
  String? classification;
  final Set<String> keyFeatures = {};
  String address = '';
  double? latitude;
  double? longitude;
  bool stealthAddress = true;

  // Step 2
  int bedrooms = 1;
  double bathrooms = 1;
  int kitchens = 1;
  int parking = 0;
  final Set<String> amenities = {};
  final List<String> customAmenities = [];
  String currency = 'NGN';
  int basePrice = 0;
  String paymentTerm = 'Annually';
  int serviceCharge = 0;
  bool openForInspection = true;
  final Set<String> viewingDays = {'Mon', 'Wed', 'Sat'};
  final Set<String> viewingWindows = {'Morning Slot'};
  DateTime? lastSavedAt;

  // Derived values (match the mockup's math)
  int get wordCount => description.trim().isEmpty
      ? 0
      : description.trim().split(RegExp(r'\s+')).length;
  int get monthlyEquivalent => basePrice ~/ 12;
  int get cautionFee => (basePrice * 0.10).round();
  int get agentFee => (basePrice * 0.10).round();
  int get totalMoveIn => basePrice + cautionFee + serviceCharge + agentFee;
  int get listerPayout => basePrice + cautionFee;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void addMedia(List<File> files) =>
      update(() => media.addAll(files.map((f) => ListingMedia(file: f))));
  void replaceMain(File file) => update(() {
    if (media.isEmpty) {
      media.add(ListingMedia(file: file));
    } else {
      media[0] = ListingMedia(file: file, label: media[0].label);
    }
  });
  void removeMedia(int index) => update(() => media.removeAt(index));
  void makeMain(int index) => update(() {
    final item = media.removeAt(index);
    media.insert(0, item);
  });
  void reorder(int oldIndex, int newIndex) => update(() {
    final item = media.removeAt(oldIndex);
    media.insert(newIndex, item);
  });
  void setLabel(int index, String label) =>
      update(() => media[index].label = label);
}
