import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:homeli/core/features/auth/service/listing_service.dart';
import 'package:homeli/core/features/lister%20role/models/lister_listing_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyListingsProvider extends ChangeNotifier {
  final ListingService _service = ListingService();
  StreamSubscription<AuthState>? _authSub;

  List<ListerListing> listings = [];
  bool isLoading = false;
  bool hasLoaded = false;
  String? error;
  String? _loadedForUser;

  MyListingsProvider() {
    // Wipe the list on sign-out so the next account never sees the previous one's listings
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut) clear();
    });
  }

  Future<void> ensureLoaded() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null || _loadedForUser == userId) return;
    await load();
  }

  Future<void> load({bool silent = false}) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (!silent) {
      isLoading = true;
      error = null;
      notifyListeners();
    }
    try {
      listings = await _service.fetchMyListings();
      hasLoaded = true;
      error = null;
      _loadedForUser = userId;
    } catch (e) {
      debugPrint('Load listings failed: $e');
      error = listingErrorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }

  /// Switches the screen immediately, then saves. Reverts if the save fails.
  Future<void> setStatus(String id, String status) async {
    final index = listings.indexWhere((l) => l.id == id);
    if (index == -1) return;
    final previous = listings[index];
    listings[index] = previous.withStatus(status);
    notifyListeners();
    try {
      await _service.setListingStatus(id, status);
    } catch (e) {
      listings[index] = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> remove(ListerListing l) async {
    if (l.status == 'draft') {
      await _service.deleteDraft(l.id);
    } else {
      await _service.archiveListing(l.id);
    }
    listings.removeWhere((x) => x.id == l.id);
    notifyListeners();
  }

  void clear() {
    listings = [];
    isLoading = false;
    hasLoaded = false;
    error = null;
    _loadedForUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
