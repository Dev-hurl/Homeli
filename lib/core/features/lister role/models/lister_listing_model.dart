class ListerListing {
  final String id;
  final String? title;
  final String? classification;
  final String? address;
  final int? price;
  final String currency;
  final String pricePeriod;
  final num? bedrooms;
  final num? bathrooms;
  final bool hasDescription;
  final String status; // draft, active, paused
  final List<String> imagePaths; // in display order, first is the main photo
  final DateTime createdAt;

  const ListerListing({
    required this.id,
    required this.title,
    required this.classification,
    required this.address,
    required this.price,
    required this.currency,
    required this.pricePeriod,
    required this.bedrooms,
    required this.bathrooms,
    required this.hasDescription,
    required this.status,
    required this.imagePaths,
    required this.createdAt,
  });

  factory ListerListing.fromJson(Map<String, dynamic> json) {
    final images = ((json['listing_images'] as List?) ?? [])
        .cast<Map<String, dynamic>>()
        .toList();
    images.sort(
      (a, b) => ((a['position'] as num?) ?? 0).compareTo(
        (b['position'] as num?) ?? 0,
      ),
    );

    return ListerListing(
      id: json['id'] as String,
      title: json['title'] as String?,
      classification: json['classification'] as String?,
      address: json['address'] as String?,
      price: (json['price'] as num?)?.toInt(),
      currency: json['currency'] as String? ?? 'NGN',
      pricePeriod: json['price_period'] as String? ?? 'year',
      bedrooms: json['bedrooms'] as num?,
      bathrooms: json['bathrooms'] as num?,
      hasDescription: ((json['description'] as String?) ?? '')
          .trim()
          .isNotEmpty,
      status: json['status'] as String,
      imagePaths: images.map((i) => i['image_path'] as String).toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// What a draft still needs before it can go live
  List<String> get missingForPublish => [
    if (imagePaths.isEmpty) 'photos',
    if ((title ?? '').trim().isEmpty) 'title',
    if (!hasDescription) 'description',
    if (price == null) 'price',
    if ((address ?? '').trim().isEmpty) 'address',
    if (classification == null) 'property type',
  ];

  ListerListing withStatus(String newStatus) => ListerListing(
    id: id,
    title: title,
    classification: classification,
    address: address,
    price: price,
    currency: currency,
    pricePeriod: pricePeriod,
    bedrooms: bedrooms,
    bathrooms: bathrooms,
    hasDescription: hasDescription,
    status: newStatus,
    imagePaths: imagePaths,
    createdAt: createdAt,
  );
}
