import 'package:flutter/foundation.dart';

/// Incrémenté à chaque modification de la bibliothèque,
/// pour que les écrans concernés se rechargent.
final ValueNotifier<int> libraryChanged = ValueNotifier<int>(0);