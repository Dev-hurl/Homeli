import 'package:homeli/core/features/lister%20role/models/lister_listing_model.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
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

  /// Saves the draft. With publish: true, the listing goes live as the final step.
  Future<String> save(ListingDraft d, {required bool publish}) async {
    final profileId = await _listerProfileId();

    // 1. Create or update the listing row (always as a draft first)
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
    } else {
      id = d.listingId!;
      await _supabase.from('listings').update(_row(d, profileId)).eq('id', id);
    }

    // 2. Upload photos that aren't in storage yet
    for (var i = 0; i < d.media.length; i++) {
      final m = d.media[i];
      if (m.uploadedPath != null) continue;
      final ext = _extension(m.file.path);
      final path = '$id/${DateTime.now().microsecondsSinceEpoch}_$i.$ext';
      await _supabase.storage
          .from('listing-images')
          .upload(
            path,
            m.file,
            fileOptions: FileOptions(contentType: _contentType(ext)),
          );
      m.uploadedPath =
          path; // remembered immediately, so a retry won't re-upload it
    }

    // 3. Rewrite the photo rows to match the current order and labels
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

    // 4. Rewrite the preset amenity links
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

    // 5. Only now make it visible to seekers
    if (publish) {
      await _supabase
          .from('listings')
          .update({
            'status': 'active',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    }
    return id;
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
