// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'memory_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MemoryTypeAdapter extends TypeAdapter<MemoryType> {
  @override
  final int typeId = 0;

  @override
  MemoryType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return MemoryType.voice;
      case 1:
        return MemoryType.text;
      case 2:
        return MemoryType.photo;
      case 3:
        return MemoryType.task;
      default:
        return MemoryType.text;
    }
  }

  @override
  void write(BinaryWriter writer, MemoryType obj) {
    switch (obj) {
      case MemoryType.voice:
        writer.writeByte(0);
        break;
      case MemoryType.text:
        writer.writeByte(1);
        break;
      case MemoryType.photo:
        writer.writeByte(2);
        break;
      case MemoryType.task:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemoryTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MemoryModelAdapter extends TypeAdapter<MemoryModel> {
  @override
  final int typeId = 1;

  @override
  MemoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MemoryModel(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      content: fields[2] as String,
      type: fields[3] as MemoryType,
      linkedTaskId: fields[4] as String?,
      mood: fields[5] as String?,
      audioPath: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MemoryModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.linkedTaskId)
      ..writeByte(5)
      ..write(obj.mood)
      ..writeByte(6)
      ..write(obj.audioPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
