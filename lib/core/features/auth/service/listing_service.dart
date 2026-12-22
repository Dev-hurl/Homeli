import 'package:homeli/core/features/lister%20role/models/lister_listing_model.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:homeli/core/utils/auth_error_messages.dart';

// also import your listing_draft.dart here

class ListingException implements Exception {
  final String message;
  ListingException(this.message);
}

String listingErrorMessage(Object e) {
  if (e is ListingException) return e.message;
  if (e is PostgrestException || e is StorageException) {
    return 'Couldn\'t save the listing. Please try again.';
  }
  return friendlyAuthError(e); // covers "can't reach the server" cases
}

class ListingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const _propertyTypeMap = {
    'Bungalow': 'house',
    'Storey Building': 'house',
    'Duplex': 'house',
    '2 Plots / Land': 'land',
    'Self Contain': 'apartment',
    'Penthouse': 'apartment',
  };
  static const _paymentTermMap = {
    'Annually': 'annually',
    'Bi-annually': 'bi_annually',
    'Monthly': 'monthly',
  };
  static const _windowMap = {
    'Morning Slot': 'morning',
    'Afternoon Slot': 'afternoon',
  };

  Future<String> _listerProfileId() async {
    final userId = _supabase.auth.currentUser!.id;
    final row = await _supabase
        .from('profiles')
        .select('id')
        .eq('user_id', userId)
        .eq('role', 'lister')
        .maybeSingle();
    if (row == null) {
      throw ListingException('This account has no lister profile yet.');
    }
    return row['id'] as String;
  }

  Map<String, dynamic> _row(ListingDraft d, String listerProfileId) => {
    'lister_profile_id': listerProfileId,
    'title': d.title.trim().isEmpty ? null : d.title.trim(),
    'description': d.description.trim().isEmpty ? null : d.description.trim(),
    'property_type': _propertyTypeMap[d.classification],
    'classification': d.classification,
    'listing_type': 'rent',
    'price': d.basePrice > 0 ? d.basePrice : null,
    'price_period': 'year',
    'address': d.address.trim().isEmpty ? null : d.address.trim(),
    'latitude': d.latitude,
    'longitude': d.longitude,
    'bedrooms': d.bedrooms,
    'bathrooms': d.bathrooms,
    'kitchens': d.kitchens,
    'parking_spaces': d.parking,
    'key_features': d.keyFeatures.toList(),
    'custom_amenities': d.customAmenities,
    'currency': d.currency,
    'payment_term': _paymentTermMap[d.paymentTerm] ?? 'annually',
    'service_charge': d.serviceCharge,
    'stealth_address': d.stealthAddress,
    'open_for_inspection': d.openForInspection,
    'viewing_days': d.viewingDays.toList(),
    'viewing_windows': d.viewingWindows.map((w) => _windowMap[w] ?? w).toList(),
    'updated_at': DateTime.now().toIso8601String(),
  };

  String _extension(String path) {
    final dot = path.lastIndexOf('.');
    return dot == -1 ? 'jpg' : path.substring(dot + 1).toLowerCase();
  }

  String _contentType(String ext) => switch (ext) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    'heic' => 'image/heic',
    _ => 'image/jpeg',
  };

  static const _paymentTermLabels = {
    'annually': 'Annually',
    'bi_annually': 'Bi-annually',
    'monthly': 'Monthly',
  };
  static const _windowLabels = {
    'morning': 'Morning Slot',
    'afternoon': 'Afternoon Slot',
  };

  List<String> _strings(Object? value) =>
      ((value as List?) ?? const []).cast<String>();

  Future<String> save(ListingDraft d, {required bool publish}) async {
    final profileId = await _listerProfileId();

    final String id;
    if (d.listingId == null) {
      final row = _row(d, profileId)..['status'] = 'draft';
      final inserted = await _supabase
          .from('listings')
          .insert(row)
          .select('id')
          .single();
      id = inserted['id'] as String;
      d.listingId = id;
      d.status = 'draft';
    } else {
      id = d.listingId!;
      await _supabase.from('listings').update(_row(d, profileId)).eq('id', id);
    }

    // Upload only photos that are new (saved ones already have a path)
    for (var i = 0; i < d.media.length; i++) {
      final m = d.media[i];
      final file = m.file;
      if (m.uploadedPath != null || file == null) continue;
      final ext = _extension(file.path);
      final path = '$id/${DateTime.now().microsecondsSinceEpoch}_$i.$ext';
      await _supabase.storage
          .from('listing-images')
          .upload(
            path,
            file,
            fileOptions: FileOptions(contentType: _contentType(ext)),
          );
      m.uploadedPath = path;
    }

    await _supabase.from('listing_images').delete().eq('listing_id', id);
    if (d.media.isNotEmpty) {
      await _supabase.from('listing_images').insert([
        for (var i = 0; i < d.media.length; i++)
          {
            'listing_id': id,
            'image_path': d.media[i].uploadedPath,
            'position': i,
            'is_primary': i == 0,
            'label': d.media[i].label.isEmpty ? null : d.media[i].label,
          },
      ]);
    }

    await _supabase.from('listing_amenities').delete().eq('listing_id', id);
    if (d.amenities.isNotEmpty) {
      final found = await _supabase
          .from('amenities')
          .select('id')
          .inFilter('name', d.amenities.toList());
      if (found.isNotEmpty) {
        await _supabase.from('listing_amenities').insert([
          for (final a in found) {'listing_id': id, 'amenity_id': a['id']},
        ]);
      }
    }

    // Delete files for photos removed in the form. Best effort: a failure here doesn't fail the save.
    if (d.removedPaths.isNotEmpty) {
      try {
        await _supabase.storage
            .from('listing-images')
            .remove(d.removedPaths.toList());
        d.removedPaths.clear();
      } catch (e) {
        debugPrint(
          'Could not delete removed photos (will retry on next save): $e',
        );
      }
    }

    if (publish) {
      await _supabase
          .from('listings')
          .update({
            'status': 'active',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
      d.status = 'active';
    }
    return id;
  }

  /// Loads a saved listing back into a form draft (for editing or resuming).
  Future<ListingDraft> loadDraft(String id) async {
    final profileId = await _listerProfileId();
    final row = await _supabase
        .from('listings')
        .select(
          '*, listing_images(image_path, position, label), listing_amenities(amenities(name))',
        )
        .eq('id', id)
        .eq('lister_profile_id', profileId) // only your own listings
        .single();

    final d = ListingDraft();
    d.listingId = row['id'] as String;
    d.status = row['status'] as String;
    d.title = (row['title'] as String?) ?? '';
    d.description = (row['description'] as String?) ?? '';
    d.classification = row['classification'] as String?;
    d.keyFeatures.addAll(_strings(row['key_features']));
    d.address = (row['address'] as String?) ?? '';
    d.latitude = (row['latitude'] as num?)?.toDouble();
    d.longitude = (row['longitude'] as num?)?.toDouble();
    d.stealthAddress = row['stealth_address'] as bool? ?? true;
    d.bedrooms = (row['bedrooms'] as num?)?.toInt() ?? 0;
    d.bathrooms = (row['bathrooms'] as num?)?.toDouble() ?? 0;
    d.kitchens = (row['kitchens'] as num?)?.toInt() ?? 0;
    d.parking = (row['parking_spaces'] as num?)?.toInt() ?? 0;
    d.customAmenities.addAll(_strings(row['custom_amenities']));
    d.currency = (row['currency'] as String?) ?? 'NGN';
    d.basePrice = (row['price'] as num?)?.toInt() ?? 0;
    d.paymentTerm = _paymentTermLabels[row['payment_term']] ?? 'Annually';
    d.serviceCharge = (row['service_charge'] as num?)?.toInt() ?? 0;
    d.openForInspection = row['open_for_inspection'] as bool? ?? true;
    d.viewingDays
      ..clear()
      ..addAll(_strings(row['viewing_days']));
    d.viewingWindows
      ..clear()
      ..addAll(
        _strings(row['viewing_windows']).map((w) => _windowLabels[w] ?? w),
      );

    final images = ((row['listing_images'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .toList();
    images.sort(
      (a, b) => ((a['position'] as num?) ?? 0).compareTo(
        (b['position'] as num?) ?? 0,
      ),
    );
    for (final img in images) {
      d.media.add(
        ListingMedia(
          uploadedPath: img['image_path'] as String,
          label: (img['label'] as String?) ?? '',
        ),
      );
    }

    final links = ((row['listing_amenities'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    for (final link in links) {
      final name = (link['amenities'] as Map?)?['name'] as String?;
      if (name != null) d.amenities.add(name);
    }
    return d;
  }

  /// Published listings: hide everywhere but keep the data.
  Future<void> archiveListing(String id) async {
    await _supabase
        .from('listings')
        .update({
          'status': 'archived',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  /// Drafts only. Photo files go first because the storage rule needs the listing row to still exist.
  Future<void> deleteDraft(String id) async {
    final images = await _supabase
        .from('listing_images')
        .select('image_path')
        .eq('listing_id', id);
    final paths = images.map((r) => r['image_path'] as String).toList();
    if (paths.isNotEmpty) {
      await _supabase.storage.from('listing-images').remove(paths);
    }

    final deleted = await _supabase
        .from('listings')
        .delete()
        .eq('id', id)
        .eq('status', 'draft')
        .select('id');
    if (deleted.isEmpty) {
      throw ListingException('Only drafts can be deleted permanently.');
    }
  }

  Future<List<ListerListing>> fetchMyListings() async {
    final profileId = await _listerProfileId();
    final rows = await _supabase
        .from('listings')
        .select(
          'id, title, description, classification, address, price, currency, price_period, bedrooms, bathrooms, status, created_at, listing_images(image_path, position)',
        )
        .eq('lister_profile_id', profileId)
        .neq('status', 'archived')
        .order('created_at', ascending: false);
    return rows.map(ListerListing.fromJson).toList();
  }

  Future<void> setListingStatus(String id, String status) async {
    await _supabase
        .from('listings')
        .update({
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  String imageUrl(String path) =>
      _supabase.storage.from('listing-images').getPublicUrl(path);
}
