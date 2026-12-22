import 'dart:io';
import 'package:flutter/foundation.dart';

class ListingMedia {
  final File? file; // null for photos that are already saved in storage
  String label;
  String? uploadedPath; // set once the photo is in storage
  ListingMedia({this.file, this.label = '', this.uploadedPath});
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
  static const int maxMedia = 15;

  String? listingId; // set after the first save, or when editing
  String status = 'draft';
  bool isSaving = false;
  bool _disposed = false;
  String _cleanSnapshot = '';

  // Step 1
  final List<ListingMedia> media = [];
  final List<String> removedPaths = []; // saved photos removed in the form, deleted from storage on save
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

  bool get isLive => listingId != null && status != 'draft';

  int get wordCount => description.trim().isEmpty ? 0 : description.trim().split(RegExp(r'\s+')).length;
  int get monthlyEquivalent => basePrice ~/ 12;
  int get cautionFee => (basePrice * 0.10).round();
  int get agentFee => (basePrice * 0.10).round();
  int get totalMoveIn => basePrice + cautionFee + serviceCharge + agentFee;
  int get listerPayout => basePrice + cautionFee;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void addMedia(List<File> files) => update(() => media.addAll(files.map((f) => ListingMedia(file: f))));

  void replaceMain(File file) => update(() {
        if (media.isEmpty) {
          media.add(ListingMedia(file: file));
        } else {
          final old = media[0].uploadedPath;
          if (old != null) removedPaths.add(old);
          media[0] = ListingMedia(file: file, label: media[0].label);
        }
      });

  void removeMedia(int index) => update(() {
        final removed = media.removeAt(index);
        final path = removed.uploadedPath;
        if (path != null) removedPaths.add(path);
      });

  void makeMain(int index) => update(() {
        final item = media.removeAt(index);
        media.insert(0, item);
      });

  void reorder(int oldIndex, int newIndex) => update(() {
        final item = media.removeAt(oldIndex);
        media.insert(newIndex, item);
      });

  void setLabel(int index, String label) => update(() => media[index].label = label);

  // --- Unsaved-changes check ---
  String _snapshot() => [
        title,
        description,
        classification,
        (keyFeatures.toList()..sort()).join('|'),
        address,
        latitude,
        longitude,
        stealthAddress,
        bedrooms,
        bathrooms,
        kitchens,
        parking,
        (amenities.toList()..sort()).join('|'),
        customAmenities.join('|'),
        currency,
        basePrice,
        paymentTerm,
        serviceCharge,
        openForInspection,
        (viewingDays.toList()..sort()).join('|'),
        (viewingWindows.toList()..sort()).join('|'),
        media.map((m) => '${m.uploadedPath ?? m.file?.path}:${m.label}').join('|'),
      ].join('~');

  void markClean() => _cleanSnapshot = _snapshot();
  bool get isDirty => _snapshot() != _cleanSnapshot;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}