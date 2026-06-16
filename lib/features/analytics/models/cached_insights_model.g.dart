// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_insights_model.dart';

class CachedInsightsAdapter extends TypeAdapter<CachedInsights> {
  @override
  final int typeId = 24;

  @override
  CachedInsights read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedInsights(
      chatResponse: fields[0] as String,
      hasSuggestion: fields[1] == null ? false : fields[1] as bool,
      suggestionCategory: fields[2] as String? ?? 'none',
      suggestionTitle: fields[3] as String?,
      suggestionDescription: fields[4] as String?,
      suggestionItems: (fields[5] as List?)?.cast<String>() ?? [],
      suggestionMetrics: (fields[6] as Map?)?.cast<String, String>() ?? {},
      logFingerprint: fields[7] as String,
      cachedAt: fields[8] as DateTime?,
      dietDrugInteractions:
          (fields[9] as List?)?.cast<DietDrugInteraction>() ?? [],
    );
  }

  @override
  void write(BinaryWriter writer, CachedInsights obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.chatResponse)
      ..writeByte(1)
      ..write(obj.hasSuggestion)
      ..writeByte(2)
      ..write(obj.suggestionCategory)
      ..writeByte(3)
      ..write(obj.suggestionTitle)
      ..writeByte(4)
      ..write(obj.suggestionDescription)
      ..writeByte(5)
      ..write(obj.suggestionItems)
      ..writeByte(6)
      ..write(obj.suggestionMetrics)
      ..writeByte(7)
      ..write(obj.logFingerprint)
      ..writeByte(8)
      ..write(obj.cachedAt)
      ..writeByte(9)
      ..write(obj.dietDrugInteractions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedInsightsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DietDrugInteractionAdapter extends TypeAdapter<DietDrugInteraction> {
  @override
  final int typeId = 25;

  @override
  DietDrugInteraction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DietDrugInteraction(
      medication: fields[0] as String,
      foodOrActivity: fields[1] as String,
      severity: fields[2] as String,
      advice: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DietDrugInteraction obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.medication)
      ..writeByte(1)
      ..write(obj.foodOrActivity)
      ..writeByte(2)
      ..write(obj.severity)
      ..writeByte(3)
      ..write(obj.advice);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DietDrugInteractionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
