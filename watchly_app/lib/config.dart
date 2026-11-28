import 'package:flutter/foundation.dart';

/// Adresse du backend Spring Boot.
String get baseUrl {
  if (kIsWeb) return 'http://localhost:8080';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080'; // l'émulateur Android voit ton PC via 10.0.2.2
  }
  return 'http://localhost:8080';
}
/// URL d'une affiche TMDB.
String? imageUrl(String? path, {String size = 'w342'}) =>
    path == null ? null : 'https://image.tmdb.org/t/p/$size$path';