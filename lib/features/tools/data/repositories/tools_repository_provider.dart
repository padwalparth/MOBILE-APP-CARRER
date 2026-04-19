import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tools_firestore_repository.dart';

final toolsFirestoreRepositoryProvider = Provider<ToolsFirestoreRepository>((ref) {
  return ToolsFirestoreRepository(FirebaseFirestore.instance);
});
