// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_print_job.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DocumentPrintJobAdapter extends TypeAdapter<DocumentPrintJob> {
  @override
  final int typeId = 3;

  @override
  DocumentPrintJob read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DocumentPrintJob(
      id: fields[0] as String,
      fileName: fields[1] as String,
      copies: fields[2] as int,
      isColored: fields[3] as bool,
      isPortrait: fields[4] as bool,
      totalPrice: fields[5] as int,
      filePath: fields[6] as String,
      addedAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DocumentPrintJob obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.copies)
      ..writeByte(3)
      ..write(obj.isColored)
      ..writeByte(4)
      ..write(obj.isPortrait)
      ..writeByte(5)
      ..write(obj.totalPrice)
      ..writeByte(6)
      ..write(obj.filePath)
      ..writeByte(7)
      ..write(obj.addedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentPrintJobAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
