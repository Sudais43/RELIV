import 'package:hive/hive.dart';

import '../../../features/exercise/data/models/exercise_model.dart' as exercise_catalog;

/// Backward-compatible adapter for older persisted exercise entries.
///
/// Some devices already persisted `exercise_catalog.Exercise` with typeId 52.
/// The current adapter uses typeId 20, so we keep this legacy adapter to read
/// existing rows without data loss.
class LegacyExerciseAdapterV52 extends TypeAdapter<exercise_catalog.Exercise> {
  @override
  final int typeId = 52;

  @override
  exercise_catalog.Exercise read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return exercise_catalog.Exercise(
      id: (fields[0] ?? '').toString(),
      name: (fields[1] ?? '').toString(),
      met: (fields[2] as num?)?.toDouble() ?? 1.0,
      category: (fields[3] ?? 'general').toString(),
      keywords: ((fields[4] as List?) ?? const <dynamic>[])
          .map((e) => e.toString())
          .toList(growable: false),
      isEstimated: fields[5] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, exercise_catalog.Exercise obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.met)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.keywords)
      ..writeByte(5)
      ..write(obj.isEstimated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegacyExerciseAdapterV52 &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}