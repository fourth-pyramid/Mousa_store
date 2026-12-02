class PolicySectionModel {
  const PolicySectionModel({
    required this.heading,
    required this.body,
    required this.points,
  });

  factory PolicySectionModel.fromJson(Map<String, dynamic> json) =>
      PolicySectionModel(
        heading: json['heading']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        points: (json['points'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList(),
      );

  final String heading;
  final String body;
  final List<String> points;
}

class PolicyPageModel {
  const PolicyPageModel({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.sections,
    this.updatedAt,
  });

  factory PolicyPageModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return PolicyPageModel(
      slug: payload['slug']?.toString() ?? '',
      title: payload['title']?.toString() ?? '',
      subtitle: payload['subtitle']?.toString() ?? '',
      updatedAt: payload['updated_at']?.toString(),
      sections: (payload['sections'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PolicySectionModel.fromJson)
          .toList(),
    );
  }

  final String slug;
  final String title;
  final String subtitle;
  final String? updatedAt;
  final List<PolicySectionModel> sections;
}

class PolicyNotFoundException implements Exception {
  const PolicyNotFoundException([this.message = 'Policy page not found']);

  final String message;

  @override
  String toString() => message;
}
