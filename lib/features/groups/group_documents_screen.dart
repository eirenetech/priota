import 'package:flutter/material.dart';
import 'package:priota/core/api/models.dart';

// STUB: replaced by the real screen.
class GroupDocumentsScreen extends StatelessWidget {
  const GroupDocumentsScreen({super.key, required this.slug, this.initial});
  final String slug;
  final Group? initial;
  @override
  Widget build(BuildContext context) => const Scaffold();
}

class GroupDocumentScreen extends StatelessWidget {
  const GroupDocumentScreen({
    super.key,
    required this.slug,
    required this.documentId,
  });
  final String slug;
  final int documentId;
  @override
  Widget build(BuildContext context) => const Scaffold();
}
