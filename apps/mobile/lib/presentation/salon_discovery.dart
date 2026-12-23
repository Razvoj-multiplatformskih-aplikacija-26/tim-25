import 'dart:math' as math;

import 'package:domain/domain.dart';

enum SalonSort {
  nearest('Najbliži'),
  shortestWait('Najkraće čekanje'),
  bestRated('Najbolje ocenjeni');

  const SalonSort(this.label);
  final String label;
}

class SalonDiscoveryInfo {
  const SalonDiscoveryInfo({
    required this.rating,
    required this.reviewCount,
    required this.waitMinutes,
  });

  final double rating;
  final int reviewCount;
  final int waitMinutes;

  static const demo = {
    's0': SalonDiscoveryInfo(rating: 4.8, reviewCount: 312, waitMinutes: 25),
    's1': SalonDiscoveryInfo(rating: 4.7, reviewCount: 189, waitMinutes: 5),
    's2': SalonDiscoveryInfo(rating: 4.9, reviewCount: 421, waitMinutes: 40),
    's3': SalonDiscoveryInfo(rating: 4.6, reviewCount: 97, waitMinutes: 15),
  };
}

String _searchText(String value) => value
    .toLowerCase()
    .replaceAll('š', 's')
    .replaceAll('č', 'c')
    .replaceAll('ć', 'c')
    .replaceAll('ž', 'z')
    .replaceAll('đ', 'dj');

List<Salon> discoverSalons(
  QueueSnapshot snapshot,
  String query,
  SalonSort sort, {
  GeoPoint? userLocation,
}) {
  final search = _searchText(query.trim());
  final salons = snapshot.salons
      .where(
        (salon) =>
            _searchText('${salon.name} ${salon.address}').contains(search),
      )
      .toList();
  if (sort == SalonSort.nearest) {
    if (userLocation == null) return salons;
    final distances = {
      for (final salon in salons)
        salon.id: switch (salon.location) {
          final point? => _distanceScore(userLocation, point),
          null => double.infinity,
        },
    };
    return salons..sort((a, b) {
      final comparison = distances[a.id]!.compareTo(distances[b.id]!);
      return comparison == 0 ? a.id.value.compareTo(b.id.value) : comparison;
    });
  }
  salons.sort((a, b) {
    final first = SalonDiscoveryInfo.demo[a.id.value];
    final second = SalonDiscoveryInfo.demo[b.id.value];
    if (first == null) return second == null ? a.name.compareTo(b.name) : 1;
    if (second == null) return -1;
    final comparison = sort == SalonSort.shortestWait
        ? first.waitMinutes.compareTo(second.waitMinutes)
        : second.rating.compareTo(first.rating);
    return comparison == 0 ? a.id.value.compareTo(b.id.value) : comparison;
  });
  return salons;
}

double _distanceScore(GeoPoint from, GeoPoint to) {
  const radians = math.pi / 180;
  final latitude = math.sin((to.latitude - from.latitude) * radians / 2);
  final longitude = math.sin((to.longitude - from.longitude) * radians / 2);
  // The Haversine term increases with distance, so ranking needs no conversion to km.
  return latitude * latitude +
      math.cos(from.latitude * radians) *
          math.cos(to.latitude * radians) *
          longitude *
          longitude;
}
