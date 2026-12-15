import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../models/aqari_models.dart';

/// Displays the real uploaded photo, base64/network image, or spec-matched
/// Egyptian real-estate asset for a property unit (distinct per property & specs).
class AqariPropertyImage extends StatelessWidget {
  final AqariUnit? unit;
  final int? unitId;
  final String? unitType;
  final String? title;
  final String? imageUrl;
  final String? imageUrlOverride;
  final Uint8List? memoryBytes;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AqariPropertyImage({
    super.key,
    this.unit,
    this.unitId,
    this.unitType,
    this.title,
    this.imageUrl,
    this.imageUrlOverride,
    this.memoryBytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  static String specMatchedAsset({
    required int unitId,
    required String unitType,
    String title = '',
    String city = '',
    String governorate = '',
    List<String> amenities = const [],
  }) {
    final lowerType = unitType.toLowerCase();
    final lowerTitle = title.toLowerCase();
    final lowerLoc = '$city $governorate'.toLowerCase();
    final hasPool = amenities.any((a) => a.toLowerCase().contains('pool') || a.contains('سباحة')) ||
        lowerTitle.contains('pool') ||
        lowerTitle.contains('sanctuary') ||
        lowerTitle.contains('مسبح') ||
        lowerTitle.contains('سباحة');

    if (lowerType.contains('chalet') ||
        lowerLoc.contains('coast') ||
        lowerLoc.contains('gouna') ||
        lowerLoc.contains('marassi') ||
        lowerLoc.contains('matruh') ||
        lowerLoc.contains('matrouh') ||
        lowerLoc.contains('red sea') ||
        lowerLoc.contains('sahl') ||
        lowerLoc.contains('sukhna') ||
        lowerLoc.contains('alamein')) {
      const coastalPool = [
        'assets/images/prop_villa_pool.jpg',
        'assets/images/prop_marina_chalet.jpg',
        'assets/images/prop_penthouse.jpg',
      ];
      return coastalPool[unitId.abs() % coastalPool.length];
    }
    if (lowerType.contains('penthouse')) {
      const penthousePool = [
        'assets/images/prop_penthouse.jpg',
        'assets/images/prop_capital_duplex.jpg',
        'assets/images/prop_interior.jpg',
      ];
      return penthousePool[unitId.abs() % penthousePool.length];
    }
    if (lowerType.contains('townhouse') || lowerType.contains('twin')) {
      const townPool = [
        'assets/images/prop_townhouse.jpg',
        'assets/images/prop_villa_garden.jpg',
        'assets/images/prop_capital_duplex.jpg',
      ];
      return townPool[unitId.abs() % townPool.length];
    }
    if (lowerType.contains('duplex') || lowerType.contains('ivilla')) {
      const duplexPool = [
        'assets/images/prop_capital_duplex.jpg',
        'assets/images/prop_penthouse.jpg',
        'assets/images/prop_interior.jpg',
      ];
      return duplexPool[unitId.abs() % duplexPool.length];
    }
    if (lowerType.contains('apartment') ||
        lowerType.contains('studio') ||
        lowerType.contains('room') ||
        lowerType.contains('office') ||
        lowerType.contains('commercial')) {
      if (lowerLoc.contains('capital') || lowerLoc.contains('العاصمة')) {
        return unitId.isEven
            ? 'assets/images/prop_capital_duplex.jpg'
            : 'assets/images/prop_apartment.jpg';
      }
      const aptPool = [
        'assets/images/prop_apartment.jpg',
        'assets/images/prop_interior.jpg',
        'assets/images/prop_capital_duplex.jpg',
      ];
      return aptPool[unitId.abs() % aptPool.length];
    }
    if (lowerType.contains('villa')) {
      if (hasPool) return 'assets/images/prop_villa_pool.jpg';
      const villaPool = [
        'assets/images/prop_villa_garden.jpg',
        'assets/images/prop_villa_pool.jpg',
        'assets/images/prop_townhouse.jpg',
        'assets/images/prop_penthouse.jpg',
      ];
      return villaPool[unitId.abs() % villaPool.length];
    }
    const rotation = [
      'assets/images/prop_villa_garden.jpg',
      'assets/images/prop_apartment.jpg',
      'assets/images/prop_penthouse.jpg',
      'assets/images/prop_marina_chalet.jpg',
      'assets/images/prop_capital_duplex.jpg',
      'assets/images/prop_townhouse.jpg',
      'assets/images/prop_interior.jpg',
    ];
    return rotation[(unitId.abs() + lowerType.hashCode.abs()) % rotation.length];
  }

  static Uint8List? tryDecodeDataUri(String raw) {
    if (!raw.startsWith('data:image/')) return null;
    final comma = raw.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(raw.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (memoryBytes != null) {
      return Image.memory(
        memoryBytes!,
        width: width,
        height: height,
        fit: fit,
      );
    }

    final src = (imageUrlOverride ?? imageUrl ?? unit?.imageUrl ?? '').trim();
    final effectiveId = unit?.unitId ?? unitId ?? (title ?? '').hashCode;
    final effectiveType = unit?.unitType ?? unitType ?? 'Apartment';
    final effectiveTitle = unit?.title ?? title ?? '';
    final fallbackAsset = specMatchedAsset(
      unitId: effectiveId,
      unitType: effectiveType,
      title: effectiveTitle,
      city: unit?.city ?? '',
      governorate: unit?.governorate ?? '',
    );

    if (src.isEmpty || src == 'assets/images/villa_hero.png') {
      return Image.asset(
        fallbackAsset,
        width: width,
        height: height,
        fit: fit,
      );
    }

    final dataBytes = tryDecodeDataUri(src);
    if (dataBytes != null) {
      return Image.memory(
        dataBytes,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Image.asset(
          fallbackAsset,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }

    if (src.startsWith('assets/')) {
      return Image.asset(
        src,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Image.asset(
          fallbackAsset,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }

    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => Image.asset(
        fallbackAsset,
        width: width,
        height: height,
        fit: fit,
      ),
    );
  }
}
