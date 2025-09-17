import 'package:hive/hive.dart';
part 'document_print_job.g.dart';

@HiveType(typeId: 3) // Use a different typeId than your Product model
class DocumentPrintJob {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String fileName;

  @HiveField(2)
  final int copies;

  @HiveField(3)
  final bool isColored;

  @HiveField(4)
  final bool isPortrait;

  @HiveField(5)
  final int totalPrice;

  @HiveField(6)
  final String filePath;

  @HiveField(7)
  final DateTime addedAt;

  DocumentPrintJob({
    required this.id,
    required this.fileName,
    required this.copies,
    required this.isColored,
    required this.isPortrait,
    required this.totalPrice,
    required this.filePath,
    required this.addedAt,
  });

  // Convert to Map for easier serialization if needed
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fileName': fileName,
      'copies': copies,
      'isColored': isColored,
      'isPortrait': isPortrait,
      'totalPrice': totalPrice,
      'filePath': filePath,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  // Create from Map
  factory DocumentPrintJob.fromMap(Map<String, dynamic> map) {
    return DocumentPrintJob(
      id: map['id'],
      fileName: map['fileName'],
      copies: map['copies'],
      isColored: map['isColored'],
      isPortrait: map['isPortrait'],
      totalPrice: map['totalPrice'],
      filePath: map['filePath'],
      addedAt: DateTime.parse(map['addedAt']),
    );
  }
}