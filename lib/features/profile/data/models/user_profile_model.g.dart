// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 4;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      name: fields[0] as String,
      age: fields[1] as int,
      gender: fields[2] as String,
      weightKg: fields[3] as double,
      heightCm: fields[4] as double,
      allergies: (fields[5] as List).cast<String>(),
      conditions: (fields[6] as List).cast<String>(),
      ethnicity: fields[7] as String?,
      activityLevel: fields[8] as String,
      sleepWindow: fields[9] as String?,
      mealTimings: (fields[10] as List?)?.cast<String>(),
      stressLevel: fields[11] as String?,
      isSynced: fields[12] == null ? false : fields[12] as bool,
      healthGoal: fields[13] as String?,
      targetWeightKg: fields[14] as double?,
      bmi: fields[15] as double?,
      email: fields[16] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.age)
      ..writeByte(2)
      ..write(obj.gender)
      ..writeByte(3)
      ..write(obj.weightKg)
      ..writeByte(4)
      ..write(obj.heightCm)
      ..writeByte(5)
      ..write(obj.allergies)
      ..writeByte(6)
      ..write(obj.conditions)
      ..writeByte(7)
      ..write(obj.ethnicity)
      ..writeByte(8)
      ..write(obj.activityLevel)
      ..writeByte(9)
      ..write(obj.sleepWindow)
      ..writeByte(10)
      ..write(obj.mealTimings)
      ..writeByte(11)
      ..write(obj.stressLevel)
      ..writeByte(12)
      ..write(obj.isSynced)
      ..writeByte(13)
      ..write(obj.healthGoal)
      ..writeByte(14)
      ..write(obj.targetWeightKg)
      ..writeByte(15)
      ..write(obj.bmi ?? obj.computedBmi)
      ..writeByte(16)
      ..write(obj.email);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
