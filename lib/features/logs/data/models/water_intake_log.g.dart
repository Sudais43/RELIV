// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'water_intake_log.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WaterIntakeLogAdapter extends TypeAdapter<WaterIntakeLog> {
  @override
  final int typeId = 12;

  @override
  WaterIntakeLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WaterIntakeLog(
      id: fields[0] as String?,
      timestamp: fields[1] as DateTime,
      amount: fields[2] as int,
      isSynced: fields[3] == null ? false : fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WaterIntakeLog obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterIntakeLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
