// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_step_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyStepDataAdapter extends TypeAdapter<DailyStepData> {
  @override
  final int typeId = 0;

  @override
  DailyStepData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyStepData(
      date: fields[0] as DateTime,
      stepCount: fields[1] as int,
      goal: fields[2] as int,
      goalReached: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, DailyStepData obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.stepCount)
      ..writeByte(2)
      ..write(obj.goal)
      ..writeByte(3)
      ..write(obj.goalReached);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyStepDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
