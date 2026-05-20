class Event {
  final String id;
  final String companyId;
  final String title;
  final String? description;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isAllDay;
  final String visibility; // public | private
  final String? createdByName;

  Event({
    required this.id,
    required this.companyId,
    required this.title,
    this.description,
    required this.startDate,
    this.endDate,
    this.isAllDay = false,
    this.visibility = 'public',
    this.createdByName,
  });

  bool get isPrivate => visibility == 'private';

  factory Event.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      try {
        final s = v.toString();
        return DateTime.parse(s.endsWith('Z') ? s : '${s}Z').toLocal();
      } catch (_) {
        return DateTime.now();
      }
    }

    return Event(
      id: json['id']?.toString() ?? '',
      companyId: json['company_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      startDate: parseDate(json['start_date']),
      endDate: json['end_date'] == null ? null : parseDate(json['end_date']),
      isAllDay: (json['is_all_day'] == true),
      visibility: json['visibility']?.toString() ?? 'public',
      createdByName: json['created_by_name']?.toString(),
    );
  }

  Map<String, dynamic> toCreatePayload() {
    return {
      'title': title,
      'description': description,
      'start_date': startDate.toUtc().toIso8601String(),
      'end_date': endDate?.toUtc().toIso8601String(),
      'is_all_day': isAllDay,
      'visibility': visibility,
    };
  }
}

