import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/services/user_hive_scope.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../../ai/data/models/health_assistant_response.dart';
import '../../../ai/data/services/health_assistant_service.dart';
import '../../../ocr/presentation/screens/camera_screen.dart';
import '../../data/models/prescription_record_model.dart';
import '../../data/repositories/prescription_repository.dart';

class PrescriptionsTab extends StatelessWidget {
  const PrescriptionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final box = UserHive.box<PrescriptionRecord>('prescription_records');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, _, _) {
        final records = box.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return Scaffold(
          backgroundColor: palette.background,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _scanRecord(context),
            icon: const Icon(Icons.document_scanner_outlined),
            label: const Text('Scan'),
            backgroundColor: palette.primary,
          ),
          body: records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 64,
                        color: palette.textTertiary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No prescriptions or reports yet',
                        style: AppTheme.subHeader(context: context),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Scan a prescription or lab report to store it here',
                        style: AppTheme.body(context: context)
                            .copyWith(color: palette.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return FadeInUp(
                      delay: Duration(milliseconds: 50 * index),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  palette.primary.withValues(alpha: 0.12),
                              child: Icon(
                                record.recordType == 'report'
                                    ? Icons.biotech_outlined
                                    : Icons.medication_outlined,
                                color: palette.primary,
                              ),
                            ),
                            title: Text(
                              record.title,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              record.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: record.isSynced
                                ? Icon(Icons.cloud_done, color: palette.success, size: 20)
                                : Icon(Icons.cloud_off, color: palette.warning, size: 20),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _scanRecord(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CameraScreen(saveToRecords: true)),
    );
  }
}

/// Saves OCR results from camera flow into prescription records.
Future<void> savePrescriptionFromOcr(
  HealthAssistantResponse response, {
  String recordType = 'prescription',
}) async {
  final metrics = response.suggestionData?.metrics ?? {};
  final record = PrescriptionRecord(
    id: const Uuid().v4(),
    title: response.suggestionData?.title.isNotEmpty == true
        ? response.suggestionData!.title
        : metrics['medicationName'] ?? 'Medical Record',
    summary: response.chatResponse,
    recordType: recordType,
    ocrText: response.chatResponse,
    extractedFields: metrics,
  );

  final repo = PrescriptionRepository();
  await repo.saveLocally(record);

  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    await repo.sync(record, user.uid);
  }
}
