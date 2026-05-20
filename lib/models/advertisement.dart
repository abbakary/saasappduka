class Advertisement {
  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final String mediaType; // 'image' or 'video'
  final String? linkUrl;
  final String target;
  final List<String> placements;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  Advertisement({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.mediaType,
    this.linkUrl,
    required this.target,
    required this.placements,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory Advertisement.fromJson(Map<String, dynamic> json) {
    return Advertisement(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['image_url'],
      mediaType: json['media_type'] ?? 'image',
      linkUrl: json['link_url'],
      target: json['target'] ?? 'all',
      placements: List<String>.from(json['placements'] ?? []),
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'image_url': imageUrl,
      'media_type': mediaType,
      'link_url': linkUrl,
      'target': target,
      'placements': placements,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
    };
  }
}
