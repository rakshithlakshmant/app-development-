class HealthRecord {
  final String id;
  final String patientId;
  final String title;
  final String category; // 'Prescription', 'Lab Report', 'Medical Document', 'Doctor Note', 'Vaccination Record', 'Other'
  final DateTime recordDate;
  final String providerName; // e.g. "Apex Diagnostic Centre", "Dr. Rajesh Gupta"
  final String summaryNotes;
  final String fileType; // 'PDF', 'JPEG', 'PNG', 'DOC'
  final String simulatedFileSize; // e.g. "1.2 MB", "450 KB"

  HealthRecord({
    required this.id,
    required this.patientId,
    required this.title,
    required this.category,
    required this.recordDate,
    required this.providerName,
    required this.summaryNotes,
    this.fileType = 'PDF',
    this.simulatedFileSize = '1.2 MB',
  });

  HealthRecord copyWith({
    String? id,
    String? patientId,
    String? title,
    String? category,
    DateTime? recordDate,
    String? providerName,
    String? summaryNotes,
    String? fileType,
    String? simulatedFileSize,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      title: title ?? this.title,
      category: category ?? this.category,
      recordDate: recordDate ?? this.recordDate,
      providerName: providerName ?? this.providerName,
      summaryNotes: summaryNotes ?? this.summaryNotes,
      fileType: fileType ?? this.fileType,
      simulatedFileSize: simulatedFileSize ?? this.simulatedFileSize,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'title': title,
        'category': category,
        'recordDate': recordDate.toIso8601String(),
        'providerName': providerName,
        'summaryNotes': summaryNotes,
        'fileType': fileType,
        'simulatedFileSize': simulatedFileSize,
      };

  factory HealthRecord.fromJson(Map<String, dynamic> json) => HealthRecord(
        id: json['id'] as String,
        patientId: json['patientId'] as String? ?? 'user_default',
        title: json['title'] as String,
        category: json['category'] as String? ?? 'Medical Document',
        recordDate: DateTime.tryParse(json['recordDate'] ?? '') ?? DateTime.now(),
        providerName: json['providerName'] as String? ?? 'Healthcare Provider',
        summaryNotes: json['summaryNotes'] as String? ?? '',
        fileType: json['fileType'] as String? ?? 'PDF',
        simulatedFileSize: json['simulatedFileSize'] as String? ?? '1.0 MB',
      );
}
