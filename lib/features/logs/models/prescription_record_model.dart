import 'package:hive/hive.dart';

part 'prescription_record_model.g.dart';

@HiveType(typeId: 23)
class PrescriptionRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String summary;

  @HiveField(3)
  final String recordType; // prescription | report | lab

  @HiveField(4)
  final String? imagePath;

  @HiveField(5)
  final String? ocrText;

  @HiveField(6)
  final Map<String, String> extractedFields;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8, defaultValue: false)
  bool isSynced;

  PrescriptionRecord({
    required this.id,
    required this.title,
    required this.summary,
    this.recordType = 'prescription',
    this.imagePath,
    this.ocrText,
    this.extractedFields = const {},
    DateTime? createdAt,
    this.isSynced = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'recordType': recordType,
      'imagePath': imagePath,
      'ocrText': ocrText,
      'extractedFields': extractedFields,
      'createdAt': createdAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory PrescriptionRecord.fromMap(Map<String, dynamic> map) {
    return PrescriptionRecord(
      id: map['id'] as String,
      title: map['title'] as String? ?? 'Medical Record',
      summary: map['summary'] as String? ?? '',
      recordType: map['recordType'] as String? ?? 'prescription',
      imagePath: map['imagePath'] as String?,
      ocrText: map['ocrText'] as String?,
      extractedFields: Map<String, String>.from(
        (map['extractedFields'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            ) ??
            {},
      ),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isSynced: map['isSynced'] == true,
    );
  }
}
