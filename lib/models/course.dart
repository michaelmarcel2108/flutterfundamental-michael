/// Tahap 3: Model Dart Course (fromJson / toJson)
/// Merepresentasikan data course dari REST API / Supabase database secara type-safe.
class Course {
  final int? id;
  final String code;
  final String title;
  final int credits;
  final String status;

  const Course({
    this.id,
    required this.code,
    required this.title,
    required this.credits,
    this.status = 'planned',
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawCredits = json['credits'];
    return Course(
      id: rawId is num ? rawId.toInt() : int.tryParse('${rawId ?? ''}'),
      code: json['code'] as String,
      title: json['title'] as String,
      credits: rawCredits is num
          ? rawCredits.toInt()
          : int.parse(rawCredits.toString()),
      status: (json['status'] as String?) ?? 'planned',
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'credits': credits,
        'status': status,
      };

  Course copyWith({
    int? id,
    String? code,
    String? title,
    int? credits,
    String? status,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      credits: credits ?? this.credits,
      status: status ?? this.status,
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'done':
        return 'Selesai';
      case 'active':
        return 'Aktif';
      default:
        return 'Rencana';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Course && runtimeType == other.runtimeType && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() =>
      'Course(id: $id, code: $code, title: $title, credits: $credits, status: $status)';
}
