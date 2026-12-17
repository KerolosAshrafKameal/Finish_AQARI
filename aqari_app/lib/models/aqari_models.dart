import 'dart:typed_data';
import '../state/aqari_app_state.dart';
import '../widgets/aqari_property_image.dart';

class AqariUnit {
  final int unitId;
  final int sellerId;
  final int? projectId;
  final int locationId;
  final String title;
  final String titleAr;
  final String unitType;
  final String purpose;
  final double areaSqm;
  final int bedrooms;
  final int bathrooms;
  final String finishing;
  final String handoverLabel;
  final double listedPrice;
  final double? predictedPrice;
  final String status;
  final String governorate;
  final String city;
  final String district;
  final String developerName;
  final String projectName;
  final String imageUrl;
  final List<String> galleryUrls;
  final double downPayment;
  final double monthlyInstallment;
  final int durationMonths;
  final String sellerType;
  final DateTime? createdAt;

  const AqariUnit({
    required this.unitId,
    required this.sellerId,
    this.projectId,
    required this.locationId,
    required this.title,
    required this.titleAr,
    required this.unitType,
    required this.purpose,
    required this.areaSqm,
    required this.bedrooms,
    required this.bathrooms,
    required this.finishing,
    required this.handoverLabel,
    required this.listedPrice,
    this.predictedPrice,
    required this.status,
    required this.governorate,
    required this.city,
    required this.district,
    required this.developerName,
    required this.projectName,
    required this.imageUrl,
    this.galleryUrls = const [],
    this.downPayment = 0,
    this.monthlyInstallment = 0,
    this.durationMonths = 72,
    this.sellerType = 'developer',
    this.createdAt,
  });

  double get pricePerSqm => areaSqm > 0 ? listedPrice / areaSqm : 0;

  double get listedPriceMillions => listedPrice / 1000000.0;

  bool get isOffPlan => handoverLabel.toLowerCase().contains('off-plan') ||
      handoverLabel.toLowerCase().contains('202') ||
      handoverLabel.contains('تحت الإنشاء');

  String get localizedTitle => AqariAppState.instance.isArabic && titleAr.isNotEmpty
      ? titleAr
      : title;

  String get locationLabel => district.isNotEmpty ? '$district, $city' : city;

  String get formattedPriceEgp {
    final whole = listedPrice.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < whole.length; i++) {
      final revIndex = whole.length - i;
      if (i > 0 && revIndex % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    return buf.toString();
  }

  String get shortMillionsLabel => '${listedPriceMillions.toStringAsFixed(1)}M';

  AqariUnit copyWith({
    int? unitId,
    int? sellerId,
    int? projectId,
    int? locationId,
    String? title,
    String? titleAr,
    String? unitType,
    String? purpose,
    double? areaSqm,
    int? bedrooms,
    int? bathrooms,
    String? finishing,
    String? handoverLabel,
    double? listedPrice,
    double? predictedPrice,
    String? status,
    String? governorate,
    String? city,
    String? district,
    String? developerName,
    String? projectName,
    String? imageUrl,
    List<String>? galleryUrls,
    double? downPayment,
    double? monthlyInstallment,
    int? durationMonths,
    String? sellerType,
    DateTime? createdAt,
  }) {
    return AqariUnit(
      unitId: unitId ?? this.unitId,
      sellerId: sellerId ?? this.sellerId,
      projectId: projectId ?? this.projectId,
      locationId: locationId ?? this.locationId,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      unitType: unitType ?? this.unitType,
      purpose: purpose ?? this.purpose,
      areaSqm: areaSqm ?? this.areaSqm,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      finishing: finishing ?? this.finishing,
      handoverLabel: handoverLabel ?? this.handoverLabel,
      listedPrice: listedPrice ?? this.listedPrice,
      predictedPrice: predictedPrice ?? this.predictedPrice,
      status: status ?? this.status,
      governorate: governorate ?? this.governorate,
      city: city ?? this.city,
      district: district ?? this.district,
      developerName: developerName ?? this.developerName,
      projectName: projectName ?? this.projectName,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryUrls: galleryUrls ?? this.galleryUrls,
      downPayment: downPayment ?? this.downPayment,
      monthlyInstallment: monthlyInstallment ?? this.monthlyInstallment,
      durationMonths: durationMonths ?? this.durationMonths,
      sellerType: sellerType ?? this.sellerType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String cleanLocPart(String? raw) {
    final s = raw?.trim() ?? '';
    if (s.isEmpty || s.toUpperCase() == 'N/A' || s.toLowerCase() == 'null') {
      return '';
    }
    return s;
  }

  static String unitTypeAr(String unitType) {
    switch (unitType.toLowerCase().trim()) {
      case 'apartment':
        return 'شقة';
      case 'villa':
        return 'فيلا';
      case 'penthouse':
        return 'بنتهاوس';
      case 'townhouse':
        return 'تاون هاوس';
      case 'twin house':
        return 'توين هاوس';
      case 'duplex':
        return 'دوبلكس';
      case 'chalet':
        return 'شاليه';
      case 'residential land':
        return 'أرض سكنية';
      case 'room':
      case 'studio':
        return 'استوديو';
      case 'ivilla':
        return 'آي فيلا';
      default:
        return unitType;
    }
  }

  static String translateLocationAr(String raw) {
    const locMap = <String, String>{
      'cairo': 'القاهرة',
      'giza': 'الجيزة',
      'alexandria': 'الإسكندرية',
      'matrouh': 'مطروح',
      'matruh': 'مطروح',
      'red sea': 'البحر الأحمر',
      'suez': 'السويس',
      'new cairo': 'القاهرة الجديدة',
      'shorouk city': 'مدينة الشروق',
      'obour city': 'مدينة العبور',
      'badr city': 'مدينة بدر',
      'mostakbal city': 'مدينة المستقبل',
      'madinaty': 'مدينتي',
      'heliopolis': 'مصر الجديدة',
      'new heliopolis': 'هليوبوليس الجديدة',
      'maadi': 'المعادي',
      'sheraton': 'شيراتون',
      'new administrative capital': 'العاصمة الإدارية الجديدة',
      'new capital city': 'العاصمة الإدارية الجديدة',
      '6th of october': 'السادس من أكتوبر',
      'hadayek october': 'حدائق أكتوبر',
      'sheikh zayed': 'الشيخ زايد',
      'north coast': 'الساحل الشمالي',
      'ain sukhna': 'العين السخنة',
      'sahl hasheesh': 'سهل حشيش',
      'saba pasha': 'سابا باشا',
      'el gouna': 'الجونة',
      'hurghada': 'الغردقة',
    };
    return locMap[raw.toLowerCase().trim()] ?? raw;
  }

  factory AqariUnit.fromSupabaseJson(Map<String, dynamic> row) {
    final loc = row['locations'] is Map<String, dynamic>
        ? row['locations'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final proj = row['projects'] is Map<String, dynamic>
        ? row['projects'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final plans = row['payment_plans'] is List
        ? (row['payment_plans'] as List).cast<Map<String, dynamic>>()
        : const <Map<String, dynamic>>[];
    final preds = row['price_predictions'] is List
        ? (row['price_predictions'] as List).cast<Map<String, dynamic>>()
        : const <Map<String, dynamic>>[];
    final imgs = row['unit_images'] is List
        ? (row['unit_images'] as List)
            .map((e) => (e as Map<String, dynamic>)['image_url']?.toString() ?? '')
            .where((u) => u.isNotEmpty)
            .toList()
        : const <String>[];

    final unitId = (row['unit_id'] as num?)?.toInt() ?? 1;
    final unitType = cleanLocPart(row['unit_type']?.toString());
    final resolvedType = unitType.isNotEmpty ? unitType : 'Apartment';
    final cityStr = cleanLocPart(loc['city']?.toString());
    final govStr = cleanLocPart(loc['governorate']?.toString());
    final distStr = cleanLocPart(loc['district']?.toString());
    final effectiveCity = cityStr.isNotEmpty
        ? cityStr
        : (govStr.isNotEmpty ? govStr : 'Cairo');
    final locDisplay = distStr.isNotEmpty ? distStr : effectiveCity;
    final locDisplayAr = translateLocationAr(locDisplay);

    final rawTitle = cleanLocPart(row['title']?.toString());
    final rawTitleAr = cleanLocPart(row['title_ar']?.toString());
    final titleStr =
        rawTitle.isNotEmpty ? rawTitle : '$resolvedType in $locDisplay';
    final titleArStr = rawTitleAr.isNotEmpty
        ? rawTitleAr
        : '${unitTypeAr(resolvedType)} في $locDisplayAr';

    final defaultImg = AqariPropertyImage.specMatchedAsset(
      unitId: unitId,
      unitType: resolvedType,
      title: titleStr,
      city: effectiveCity,
      governorate: govStr.isNotEmpty ? govStr : 'Cairo',
    );

    final rawBaths = (row['bathrooms'] as num?)?.toInt();
    final resolvedBaths =
        rawBaths ?? (resolvedType == 'Residential Land' ? 0 : 1);

    return AqariUnit(
      unitId: unitId,
      sellerId: (row['seller_id'] as num?)?.toInt() ?? 1,
      projectId: (row['project_id'] as num?)?.toInt(),
      locationId: (row['location_id'] as num?)?.toInt() ?? 1,
      title: titleStr,
      titleAr: titleArStr,
      unitType: resolvedType,
      purpose: cleanLocPart(row['purpose']?.toString()).isNotEmpty
          ? row['purpose'].toString()
          : 'For Sale',
      areaSqm: (row['area_sqm'] as num?)?.toDouble() ?? 150,
      bedrooms: (row['bedrooms'] as num?)?.toInt() ?? 2,
      bathrooms: resolvedBaths,
      finishing: cleanLocPart(row['finishing']?.toString()).isNotEmpty
          ? row['finishing'].toString()
          : 'Ultra Super Lux',
      handoverLabel: cleanLocPart(row['handover_label']?.toString()).isNotEmpty
          ? row['handover_label'].toString()
          : 'Ready to Move',
      listedPrice: (row['listed_price'] as num?)?.toDouble() ?? 0,
      predictedPrice: preds.isNotEmpty
          ? (preds.first['predicted_price'] as num?)?.toDouble()
          : null,
      status: cleanLocPart(row['status']?.toString()).isNotEmpty
          ? row['status'].toString()
          : 'available',
      governorate: govStr.isNotEmpty ? govStr : 'Cairo',
      city: effectiveCity,
      district: distStr,
      projectName: cleanLocPart(proj['name']?.toString()).isNotEmpty
          ? proj['name'].toString()
          : locDisplay,
      developerName: cleanLocPart(proj['name']?.toString()).isNotEmpty
          ? proj['name'].toString()
          : 'AQARI Verified Seller',
      imageUrl: imgs.isNotEmpty ? imgs.first : defaultImg,
      galleryUrls: imgs.isNotEmpty ? imgs : [defaultImg],
      downPayment: plans.isNotEmpty
          ? (plans.first['down_payment'] as num?)?.toDouble() ?? 0
          : 0,
      monthlyInstallment: plans.isNotEmpty
          ? (plans.first['monthly_installment'] as num?)?.toDouble() ?? 0
          : 0,
      durationMonths: plans.isNotEmpty
          ? (plans.first['duration_months'] as num?)?.toInt() ?? 72
          : 72,
      createdAt: DateTime.tryParse(row['created_at']?.toString() ?? ''),
    );
  }

  // Removed legacy Unsplash repeat helper; AqariPropertyImage.specMatchedAsset handles unit-specific photos.
}

class AqariViewingRequest {
  final int viewingId;
  final int unitId;
  final String unitTitle;
  final String unitTitleAr;
  final String locationLabel;
  final String requesterName;
  final String preferredDate;
  final String preferredSlot;
  final String notes;
  final String status; // 'pending' | 'approved' | 'rescheduled' | 'declined'

  const AqariViewingRequest({
    required this.viewingId,
    required this.unitId,
    required this.unitTitle,
    required this.unitTitleAr,
    required this.locationLabel,
    required this.requesterName,
    required this.preferredDate,
    required this.preferredSlot,
    this.notes = '',
    this.status = 'pending',
  });

  String get localizedUnitTitle =>
      AqariAppState.instance.isArabic && unitTitleAr.isNotEmpty
          ? unitTitleAr
          : unitTitle;

  AqariViewingRequest copyWith({String? status, String? preferredDate, String? preferredSlot}) {
    return AqariViewingRequest(
      viewingId: viewingId,
      unitId: unitId,
      unitTitle: unitTitle,
      unitTitleAr: unitTitleAr,
      locationLabel: locationLabel,
      requesterName: requesterName,
      preferredDate: preferredDate ?? this.preferredDate,
      preferredSlot: preferredSlot ?? this.preferredSlot,
      notes: notes,
      status: status ?? this.status,
    );
  }

  factory AqariViewingRequest.fromSupabaseJson(Map<String, dynamic> row) {
    final unit = row['units'] is Map<String, dynamic>
        ? row['units'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return AqariViewingRequest(
      viewingId: (row['viewing_id'] as num?)?.toInt() ?? 0,
      unitId: (row['unit_id'] as num?)?.toInt() ?? 1,
      unitTitle: unit['title']?.toString() ?? 'Scheduled Property',
      unitTitleAr: unit['title_ar']?.toString() ?? 'معاينة عقار مجدولة',
      locationLabel: 'New Cairo, Cairo',
      requesterName: AqariAppState.instance.currentUserName,
      preferredDate: row['preferred_date']?.toString() ?? '2026-12-15',
      preferredSlot: row['preferred_slot']?.toString() ?? '10:00 AM',
      notes: row['notes']?.toString() ?? '',
      status: row['status']?.toString() ?? 'pending',
    );
  }
}

class AqariPurchaseRequest {
  final int requestId;
  final int unitId;
  final int sellerId;
  final String unitTitle;
  final String unitTitleAr;
  final String sellerCapacity;
  final double listedPrice;
  final double buyerRate;
  final double sellerRate;
  final String status; // 'initiated' | 'payment_submitted' | 'verified' | 'completed' | 'cancelled'
  final String? transferRef;
  final String createdAt;

  const AqariPurchaseRequest({
    required this.requestId,
    required this.unitId,
    required this.sellerId,
    required this.unitTitle,
    required this.unitTitleAr,
    required this.sellerCapacity,
    required this.listedPrice,
    this.buyerRate = 2.0,
    this.sellerRate = 2.5,
    this.status = 'initiated',
    this.transferRef,
    this.createdAt = '',
  });

  double get buyerCommissionAmount => listedPrice * (buyerRate / 100.0);
  double get sellerCommissionAmount => listedPrice * (sellerRate / 100.0);
  double get buyerTotal => listedPrice + buyerCommissionAmount;
  double get sellerNet => listedPrice - sellerCommissionAmount;

  String get localizedUnitTitle =>
      AqariAppState.instance.isArabic && unitTitleAr.isNotEmpty
          ? unitTitleAr
          : unitTitle;

  AqariPurchaseRequest copyWith({String? status, String? transferRef}) {
    return AqariPurchaseRequest(
      requestId: requestId,
      unitId: unitId,
      sellerId: sellerId,
      unitTitle: unitTitle,
      unitTitleAr: unitTitleAr,
      sellerCapacity: sellerCapacity,
      listedPrice: listedPrice,
      buyerRate: buyerRate,
      sellerRate: sellerRate,
      status: status ?? this.status,
      transferRef: transferRef ?? this.transferRef,
      createdAt: createdAt,
    );
  }

  factory AqariPurchaseRequest.fromSupabaseJson(Map<String, dynamic> row) {
    final unit = row['units'] is Map<String, dynamic>
        ? row['units'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final comms = row['commissions'] is List && (row['commissions'] as List).isNotEmpty
        ? (row['commissions'] as List).first as Map<String, dynamic>
        : (row['commissions'] is Map<String, dynamic>
            ? row['commissions'] as Map<String, dynamic>
            : const <String, dynamic>{});
    final payments = row['payments'] is List && (row['payments'] as List).isNotEmpty
        ? (row['payments'] as List).first as Map<String, dynamic>
        : const <String, dynamic>{};
    return AqariPurchaseRequest(
      requestId: (row['request_id'] as num?)?.toInt() ?? 0,
      unitId: (row['unit_id'] as num?)?.toInt() ?? 1,
      sellerId: (row['seller_id'] as num?)?.toInt() ?? 1,
      unitTitle: unit['title']?.toString() ?? 'Property Purchase',
      unitTitleAr: unit['title_ar']?.toString() ?? 'طلب شراء عقار',
      sellerCapacity: row['seller_capacity']?.toString() ?? 'Owner',
      listedPrice: (row['listed_price'] as num?)?.toDouble() ?? 15000000,
      buyerRate: (comms['buyer_rate'] as num?)?.toDouble() ?? 2.0,
      sellerRate: (comms['seller_rate'] as num?)?.toDouble() ?? 2.5,
      status: row['status']?.toString() ?? 'initiated',
      transferRef: payments['transfer_ref']?.toString(),
      createdAt: row['created_at']?.toString() ?? '',
    );
  }
}

class AqariNotificationItem {
  final int notificationId;
  final String title;
  final String titleAr;
  final String body;
  final String bodyAr;
  final String category;
  final bool isRead;
  final String timeLabel;

  const AqariNotificationItem({
    required this.notificationId,
    required this.title,
    required this.titleAr,
    required this.body,
    required this.bodyAr,
    required this.category,
    this.isRead = false,
    this.timeLabel = 'Just now',
  });

  String get localizedTitle =>
      AqariAppState.instance.isArabic && titleAr.isNotEmpty ? titleAr : title;

  String get localizedBody =>
      AqariAppState.instance.isArabic && bodyAr.isNotEmpty ? bodyAr : body;

  AqariNotificationItem copyWith({bool? isRead}) {
    return AqariNotificationItem(
      notificationId: notificationId,
      title: title,
      titleAr: titleAr,
      body: body,
      bodyAr: bodyAr,
      category: category,
      isRead: isRead ?? this.isRead,
      timeLabel: timeLabel,
    );
  }

  factory AqariNotificationItem.fromSupabaseJson(Map<String, dynamic> row) {
    return AqariNotificationItem(
      notificationId: (row['notification_id'] as num?)?.toInt() ?? 0,
      title: row['title']?.toString() ?? '',
      titleAr: row['title_ar']?.toString() ?? '',
      body: row['body']?.toString() ?? '',
      bodyAr: row['body_ar']?.toString() ?? '',
      category: row['category']?.toString() ?? 'general',
      isRead: row['is_read'] == true,
      timeLabel: 'Today',
    );
  }
}

class AqariSavedCalculation {
  final String id;
  final String kind;
  final String title;
  final String titleAr;
  final String summary;
  final String summaryAr;
  final String primaryValue;

  const AqariSavedCalculation({
    required this.id,
    required this.kind,
    required this.title,
    required this.titleAr,
    required this.summary,
    required this.summaryAr,
    required this.primaryValue,
  });
}

class PickedPropertyPhoto {
  final String name;
  final Uint8List? bytes;
  final String? url;
  final int sizeBytes;
  double progress;
  bool completed;

  PickedPropertyPhoto({
    required this.name,
    this.bytes,
    this.url,
    this.sizeBytes = 0,
    this.progress = 1.0,
    this.completed = true,
  });
}

class OwnerListingDraft {
  int? editingUnitId;
  String sellerCapacity = 'Direct Owner';
  String unitType = 'Villa';
  String purpose = 'For Sale';
  int locationId = 1;
  String governorate = 'Cairo';
  String city = 'New Cairo';
  String district = 'Golden Square';
  double? latitude;
  double? longitude;
  String title = '';
  String titleAr = '';
  String description = '';
  double areaSqm = 320;
  int bedrooms = 4;
  int bathrooms = 4;
  String finishing = 'Ultra Super Lux';
  String furnishing = 'Unfurnished';
  List<String> amenities = ['Private Garden', 'Dedicated Parking'];
  String handoverLabel = 'Ready to Move';
  int paymentMode = 0; // 0: Cash Only, 1: Installments
  double listedPrice = 18500000;
  double downPayment = 3700000;
  double monthlyInstallment = 205000;
  int durationMonths = 72;
  List<PickedPropertyPhoto> pickedPhotos = [];
  int coverPhotoIndex = 0;
  List<String> imageUrls = [];

  void reset() {
    editingUnitId = null;
    sellerCapacity = 'Direct Owner';
    unitType = 'Villa';
    purpose = 'For Sale';
    locationId = 1;
    governorate = 'Cairo';
    city = 'New Cairo';
    district = 'Golden Square';
    latitude = null;
    longitude = null;
    title = '';
    titleAr = '';
    description = '';
    areaSqm = 320;
    bedrooms = 4;
    bathrooms = 4;
    finishing = 'Ultra Super Lux';
    furnishing = 'Unfurnished';
    amenities = ['Private Garden', 'Dedicated Parking'];
    handoverLabel = 'Ready to Move';
    paymentMode = 0;
    listedPrice = 18500000;
    downPayment = 3700000;
    monthlyInstallment = 205000;
    durationMonths = 72;
    pickedPhotos = [];
    coverPhotoIndex = 0;
    imageUrls = [];
  }

  void loadFromUnit(AqariUnit unit) {
    editingUnitId = unit.unitId;
    sellerCapacity =
        unit.projectName.trim().isNotEmpty ? unit.projectName : 'Direct Owner';
    unitType = unit.unitType;
    purpose = unit.purpose;
    locationId = unit.locationId;
    governorate = unit.governorate.isNotEmpty ? unit.governorate : 'Cairo';
    city = unit.city.isNotEmpty ? unit.city : 'New Cairo';
    district = unit.district.isNotEmpty ? unit.district : 'Golden Square';
    title = unit.title;
    titleAr = unit.titleAr;
    areaSqm = unit.areaSqm > 0 ? unit.areaSqm : 120;
    bedrooms = unit.bedrooms;
    bathrooms = unit.bathrooms;
    finishing = unit.finishing.isNotEmpty ? unit.finishing : 'Ultra Super Lux';
    handoverLabel =
        unit.handoverLabel.isNotEmpty ? unit.handoverLabel : 'Ready to Move';
    listedPrice = unit.listedPrice > 0 ? unit.listedPrice : 5000000;
    downPayment = unit.downPayment;
    monthlyInstallment = unit.monthlyInstallment;
    durationMonths = unit.durationMonths > 0 ? unit.durationMonths : 60;
    paymentMode = unit.monthlyInstallment > 0 ? 1 : 0;
    pickedPhotos = [];
    coverPhotoIndex = 0;
    imageUrls = List<String>.from(unit.galleryUrls);
  }
}
