import 'dart:math';
import 'package:dio/dio.dart';
import '../../constants/app_constants.dart';
import '../../utils/logger.dart';

class TollPlazaInfo {
  final String name;
  final String location;
  final double estimatedAmount;
  final String? roadName;

  TollPlazaInfo({
    required this.name,
    required this.location,
    required this.estimatedAmount,
    this.roadName,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'location': location,
    'estimated_amount': estimatedAmount,
    'road_name': roadName,
  };
}

class RouteCalculationResult {
  final double distanceKm;
  final String durationText;
  final double totalTollAmount;
  final String currency;
  final int tollCount;
  final List<TollPlazaInfo> tollPlazas;
  final List<String> tollRoads;
  final bool hasTolls;
  final bool hasOfficialPrice;

  RouteCalculationResult({
    required this.distanceKm,
    required this.durationText,
    required this.totalTollAmount,
    this.currency = 'INR',
    required this.tollCount,
    this.tollPlazas = const [],
    this.tollRoads = const [],
    required this.hasTolls,
    this.hasOfficialPrice = false,
  });

  Map<String, dynamic> toJson() => {
    'distance_km': distanceKm,
    'duration_text': durationText,
    'total_toll_amount': totalTollAmount,
    'currency': currency,
    'toll_count': tollCount,
    'toll_plazas': tollPlazas.map((e) => e.toJson()).toList(),
    'toll_roads': tollRoads,
    'has_tolls': hasTolls,
    'has_official_price': hasOfficialPrice,
  };
}

class GoogleMapsService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  /// Computes driving route distance, duration, and all toll plazas along the road.
  Future<RouteCalculationResult?> calculateRouteWithTolls({
    required Map<String, dynamic> origin,
    required Map<String, dynamic> destination,
    List<Map<String, dynamic>> intermediates = const [],
  }) async {
    try {
      // 1. Prepare waypoints for Google Routes API v2
      final originPayload = _buildWaypointPayload(origin);
      final destPayload = _buildWaypointPayload(destination);

      if (originPayload == null || destPayload == null) {
        Logger.e('GoogleMapsService: Origin or Destination payload is invalid');
        return null;
      }

      final List<Map<String, dynamic>> intermediatesPayload = [];
      for (final stop in intermediates) {
        final payload = _buildWaypointPayload(stop);
        if (payload != null) {
          intermediatesPayload.add(payload);
        }
      }

      final requestBody = <String, dynamic>{
        'origin': originPayload,
        'destination': destPayload,
        'travelMode': 'DRIVE',
        'extraComputations': ['TOLLS'],
        'routingPreference': 'TRAFFIC_UNAWARE',
      };

      if (intermediatesPayload.isNotEmpty) {
        requestBody['intermediates'] = intermediatesPayload;
      }

      // 2. Call Google Routes API v2
      final response = await _dio.post(
        'https://routes.googleapis.com/directions/v2:computeRoutes',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': AppConstants.googleMapsKey,
            'X-Goog-FieldMask':
                'routes.distanceMeters,routes.duration,routes.travelAdvisory,routes.legs.distanceMeters,routes.legs.travelAdvisory,routes.polyline',
          },
        ),
        data: requestBody,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final routes = data['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final route = routes.first;

          // Distance
          final distanceMeters = (route['distanceMeters'] as num?)?.toDouble() ?? 0.0;
          final distanceKm = double.parse((distanceMeters / 1000.0).toStringAsFixed(1));

          // Duration
          final durationRaw = route['duration']?.toString() ?? '';
          final durationText = _formatDuration(durationRaw);

          // Polyline
          final encodedPolyline = route['polyline']?['encodedPolyline']?.toString() ?? '';

          // Toll info
          final tollInfo = route['travelAdvisory']?['tollInfo'];
          double totalToll = 0.0;
          String currency = 'INR';
          bool hasOfficialPrice = false;

          if (tollInfo != null && tollInfo['estimatedPrice'] is List) {
            final prices = tollInfo['estimatedPrice'] as List;
            if (prices.isNotEmpty) {
              final firstPrice = prices.first;
              totalToll = double.tryParse(firstPrice['units']?.toString() ?? '0') ?? 0.0;
              currency = firstPrice['currencyCode']?.toString() ?? 'INR';
              if (totalToll > 0) {
                hasOfficialPrice = true;
              }
            }
          }

          // Always detect all real toll plazas along the highway corridor (even if Google has no price feed)
          List<TollPlazaInfo> plazas = [];
          if (encodedPolyline.isNotEmpty || distanceKm > 10) {
            plazas = await _findAllTollPlazasOnRoutePolyline(
              encodedPolyline: encodedPolyline,
              origin: origin,
              destination: destination,
              totalToll: totalToll,
              distanceKm: distanceKm,
            );
          }

          final bool hasTolls = plazas.isNotEmpty || totalToll > 0;

          return RouteCalculationResult(
            distanceKm: distanceKm,
            durationText: durationText,
            totalTollAmount: totalToll,
            currency: currency,
            tollCount: plazas.isNotEmpty ? plazas.length : (hasTolls ? 1 : 0),
            tollPlazas: plazas,
            tollRoads: [],
            hasTolls: hasTolls,
            hasOfficialPrice: hasOfficialPrice,
          );
        }
      }
    } catch (e) {
      Logger.e('GoogleMapsService Routes API error: $e. Falling back to Directions API...');
    }

    // Fallback to Directions API if Routes API fails
    return await _fallbackDirectionsApi(
      origin: origin,
      destination: destination,
      intermediates: intermediates,
    );
  }

  Map<String, dynamic>? _buildWaypointPayload(Map<String, dynamic> point) {
    final lat = point['lat'];
    final lng = point['lng'];
    final name = point['name']?.toString() ?? '';

    if (lat != null && lng != null && (lat != 0 || lng != 0)) {
      final doubleLat = double.tryParse(lat.toString());
      final doubleLng = double.tryParse(lng.toString());
      if (doubleLat != null && doubleLng != null && (doubleLat != 0 || doubleLng != 0)) {
        return {
          'location': {
            'latLng': {
              'latitude': doubleLat,
              'longitude': doubleLng,
            },
          },
        };
      }
    }

    if (name.isNotEmpty) {
      return {'address': name};
    }

    return null;
  }

  String _formatDuration(String rawDuration) {
    final seconds = int.tryParse(rawDuration.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (seconds <= 0) return '0 mins';

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '$minutes mins';
    }
  }

  /// Searches for ALL toll plazas that fall strictly on the road polyline (no arbitrary 6-item cap).
  Future<List<TollPlazaInfo>> _findAllTollPlazasOnRoutePolyline({
    required String encodedPolyline,
    required Map<String, dynamic> origin,
    required Map<String, dynamic> destination,
    required double totalToll,
    required double distanceKm,
  }) async {
    final List<Map<String, dynamic>> detectedPlazas = [];
    final List<Map<String, double>> seenCoordinates = [];
    final double maxDistToRoad = distanceKm > 40.0 ? 7500.0 : 2000.0;

    try {
      List<Map<String, double>> coords = [];
      if (encodedPolyline.isNotEmpty) {
        coords = _decodePolyline(encodedPolyline);
      }

      // If no polyline, fetch overview polyline from directions API
      if (coords.isEmpty) {
        final originStr = _pointToString(origin);
        final destStr = _pointToString(destination);
        if (originStr.isNotEmpty && destStr.isNotEmpty) {
          final dirRes = await _dio.get(
            'https://maps.googleapis.com/maps/api/directions/json',
            queryParameters: {
              'origin': originStr,
              'destination': destStr,
              'key': AppConstants.googleMapsKey,
            },
          );
          if (dirRes.statusCode == 200 && dirRes.data?['routes'] is List && (dirRes.data['routes'] as List).isNotEmpty) {
            final poly = dirRes.data['routes'][0]?['overview_polyline']?['points']?.toString() ?? '';
            if (poly.isNotEmpty) {
              coords = _decodePolyline(poly);
            }
          }
        }
      }

      if (coords.isEmpty) {
        if (totalToll > 0) {
          return [
            TollPlazaInfo(
              name: 'Highway Toll Plaza',
              location: 'National / State Highway',
              estimatedAmount: totalToll,
            ),
          ];
        }
        return [];
      }

      // Sample coordinates along the road every 25 km
      final List<Map<String, double>> samples = [];
      samples.add(coords.first);
      double accumDist = 0.0;
      for (int i = 1; i < coords.length; i++) {
        final d = _haversine(
          coords[i - 1]['lat']!,
          coords[i - 1]['lng']!,
          coords[i]['lat']!,
          coords[i]['lng']!,
        );
        accumDist += d;
        if (accumDist >= 25000) { // every 25 km
          samples.add(coords[i]);
          accumDist = 0.0;
        }
      }
      if (coords.length > 1 && samples.last != coords.last) {
        samples.add(coords.last);
      }

      // Query Places NearbySearch in parallel batches of 4
      for (int i = 0; i < samples.length; i += 4) {
        final batch = samples.sublist(i, min(i + 4, samples.length));
        final responses = await Future.wait(batch.map((pt) {
          return _dio.get(
            'https://maps.googleapis.com/maps/api/place/nearbysearch/json',
            queryParameters: {
              'location': '${pt['lat']},${pt['lng']}',
              'radius': 16000,
              'keyword': 'toll plaza',
              'key': AppConstants.googleMapsKey,
            },
          ).catchError((_) => Response(requestOptions: RequestOptions(path: '')));
        }));

        for (final res in responses) {
          if (res.statusCode == 200 && res.data != null && res.data['results'] is List) {
            final results = res.data['results'] as List;
            for (final item in results) {
              final rawName = item['name']?.toString() ?? '';
              final name = rawName.trim();
              final lower = name.toLowerCase();
              final vicinity = item['vicinity']?.toString() ?? item['formatted_address']?.toString() ?? '';

              // Filter out non-toll, municipal octroi, or secondary facilities
              if (!lower.contains('toll')) continue;
              if (lower.contains('police') ||
                  lower.contains('thana') ||
                  lower.contains('hospital') ||
                  lower.contains('fastag') ||
                  lower.contains('aid center') ||
                  lower.contains('canteen') ||
                  lower.contains('dhaba') ||
                  lower.contains('office') ||
                  lower.contains('mcd') ||
                  lower.contains('m.c.d') ||
                  lower.contains('octroi') ||
                  lower.contains('chungi') ||
                  lower.contains('exit')) {
                continue;
              }

              final lat = (item['geometry']?['location']?['lat'] as num?)?.toDouble();
              final lng = (item['geometry']?['location']?['lng'] as num?)?.toDouble();
              if (lat == null || lng == null) continue;

              // Ensure the toll plaza is strictly on this highway corridor
              final distToRoad = _minDistToPolyline(lat, lng, coords);
              if (distToRoad > maxDistToRoad) continue;

              // Proximity deduplication: ignore if within 6.5 km of another already detected plaza
              bool isDuplicate = false;
              for (final prev in seenCoordinates) {
                if (_haversine(lat, lng, prev['lat']!, prev['lng']!) < 6500) {
                  isDuplicate = true;
                  break;
                }
              }

              if (!isDuplicate) {
                seenCoordinates.add({'lat': lat, 'lng': lng});
                detectedPlazas.add({
                  'name': name,
                  'location': vicinity,
                  'lat': lat,
                  'lng': lng,
                  'order': _findProgressIndex(lat, lng, coords),
                });
              }
            }
          }
        }
      }

      // Sort all detected plazas in the exact driving order from start to end
      detectedPlazas.sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
    } catch (e) {
      Logger.e('GoogleMapsService Places API error: $e');
    }

    if (detectedPlazas.isEmpty) {
      if (totalToll > 0) {
        return [
          TollPlazaInfo(
            name: 'Highway Toll Plaza',
            location: 'Expressway Route',
            estimatedAmount: totalToll,
          ),
        ];
      }
      return [];
    }

    final count = detectedPlazas.length;
    final List<TollPlazaInfo> finalPlazas = [];

    if (totalToll > 0) {
      // Official total toll price is available from Google API: distribute accurately
      final baseAmount = (totalToll / count).roundToDouble();
      double runningSum = 0.0;
      for (int i = 0; i < count; i++) {
        double amt;
        if (i == count - 1) {
          amt = max(0.0, totalToll - runningSum);
        } else {
          amt = baseAmount;
          runningSum += amt;
        }
        finalPlazas.add(
          TollPlazaInfo(
            name: detectedPlazas[i]['name'] as String,
            location: detectedPlazas[i]['location'] as String,
            estimatedAmount: amt,
          ),
        );
      }
    } else {
      // Official price is not provided by Google API for this route.
      // Do NOT invent fake numbers; mark estimatedAmount as 0.0 (indicates 'As per NHAI')
      for (int i = 0; i < count; i++) {
        finalPlazas.add(
          TollPlazaInfo(
            name: detectedPlazas[i]['name'] as String,
            location: detectedPlazas[i]['location'] as String,
            estimatedAmount: 0.0,
          ),
        );
      }
    }

    return finalPlazas;
  }

  List<Map<String, double>> _decodePolyline(String encoded) {
    List<Map<String, double>> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      poly.add({'lat': lat / 1E5, 'lng': lng / 1E5});
    }
    return poly;
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000.0; // meters
    final dLat = (lat2 - lat1) * (pi / 180.0);
    final dLon = (lon2 - lon1) * (pi / 180.0);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180.0)) * cos(lat2 * (pi / 180.0)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _minDistToPolyline(double pLat, double pLng, List<Map<String, double>> polyline) {
    double minD = double.infinity;
    for (final pt in polyline) {
      final d = _haversine(pLat, pLng, pt['lat']!, pt['lng']!);
      if (d < minD) {
        minD = d;
        if (minD < 200) break;
      }
    }
    return minD;
  }

  int _findProgressIndex(double pLat, double pLng, List<Map<String, double>> polyline) {
    int bestIdx = 0;
    double bestD = double.infinity;
    for (int i = 0; i < polyline.length; i++) {
      final d = _haversine(pLat, pLng, polyline[i]['lat']!, polyline[i]['lng']!);
      if (d < bestD) {
        bestD = d;
        bestIdx = i;
      }
    }
    return bestIdx;
  }

  /// Fallback calculation using Google Directions API
  Future<RouteCalculationResult?> _fallbackDirectionsApi({
    required Map<String, dynamic> origin,
    required Map<String, dynamic> destination,
    List<Map<String, dynamic>> intermediates = const [],
  }) async {
    try {
      final originStr = _pointToString(origin);
      final destStr = _pointToString(destination);

      if (originStr.isEmpty || destStr.isEmpty) return null;

      final Map<String, dynamic> query = {
        'origin': originStr,
        'destination': destStr,
        'key': AppConstants.googleMapsKey,
      };

      if (intermediates.isNotEmpty) {
        final waypoints = intermediates
            .map((p) => _pointToString(p))
            .where((s) => s.isNotEmpty)
            .join('|');
        if (waypoints.isNotEmpty) {
          query['waypoints'] = waypoints;
        }
      }

      final response = await _dio.get(
        'https://maps.googleapis.com/maps/api/directions/json',
        queryParameters: query,
      );

      if (response.statusCode == 200 && response.data != null && response.data['status'] == 'OK') {
        final routes = response.data['routes'] as List;
        if (routes.isNotEmpty) {
          final legs = routes[0]['legs'] as List;
          double totalMeters = 0.0;
          int totalSeconds = 0;
          final List<String> tollRoads = [];

          for (final leg in legs) {
            totalMeters += (leg['distance']?['value'] as num?)?.toDouble() ?? 0.0;
            totalSeconds += (leg['duration']?['value'] as num?)?.toInt() ?? 0;

            final steps = leg['steps'] as List? ?? [];
            for (final step in steps) {
              final inst = step['html_instructions']?.toString() ?? '';
              if (inst.toLowerCase().contains('toll')) {
                final cleanInst = inst
                    .replaceAll(RegExp(r'<[^>]*>'), ' ')
                    .replaceAll(RegExp(r'\s+'), ' ')
                    .trim();
                tollRoads.add(cleanInst);
              }
            }
          }

          final distanceKm = double.parse((totalMeters / 1000.0).toStringAsFixed(1));
          final durationText = _formatDuration('${totalSeconds}s');
          final bool hasTolls = tollRoads.isNotEmpty;

          return RouteCalculationResult(
            distanceKm: distanceKm,
            durationText: durationText,
            totalTollAmount: 0.0,
            tollCount: tollRoads.length,
            tollPlazas: [],
            tollRoads: tollRoads,
            hasTolls: hasTolls,
          );
        }
      }
    } catch (e) {
      Logger.e('GoogleMapsService Directions API fallback error: $e');
    }

    return null;
  }

  String _pointToString(Map<String, dynamic> point) {
    final lat = point['lat'];
    final lng = point['lng'];
    if (lat != null && lng != null && (lat != 0 || lng != 0)) {
      return '$lat,$lng';
    }
    return point['name']?.toString() ?? '';
  }
}
