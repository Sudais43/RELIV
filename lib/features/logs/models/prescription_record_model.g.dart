// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prescription_record_model.dart';

class PrescriptionRecordAdapter extends TypeAdapter<PrescriptionRecord> {
  @override
  final int typeId = 20;

  @override
  PrescriptionRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PrescriptionRecord(
      id: fields[0] as String,
      title: fields[1] as String,
      summary: fields[2] as String,
      recordType: fields[3] as String? ?? 'prescription',
      imagePath: fields[4] as String?,
      ocrText: fields[5] as String?,
      extractedFields: (fields[6] as Map?)?.cast<String, String>() ?? {},
      createdAt: fields[7] as DateTime?,
      isSynced: fields[8] == null ? false : fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PrescriptionRecord obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.summary)
      ..writeByte(3)
      ..write(obj.recordType)
      ..writeByte(4)
      ..write(obj.imagePath)
      ..writeByte(5)
      ..write(obj.ocrText)
      ..writeByte(6)
      ..write(obj.extractedFields)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrescriptionRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
