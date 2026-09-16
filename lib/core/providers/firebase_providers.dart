import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Single Firestore instance shared by every repository so tests can override
/// it in one place.
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
