class Collection {
  final String id;
  final String userId;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String> quoteIds;

  Collection({
    required this.id,
    required this.userId,
    required this.name,
    this.createdAt,
    this.updatedAt,
    this.quoteIds = const [],
  });

  factory Collection.fromJson(Map<String, dynamic> json) {
    return Collection(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      quoteIds: json['quote_ids'] != null
          ? List<String>.from(json['quote_ids'] as List)
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'quote_ids': quoteIds,
    };
  }

  Collection copyWith({
    String? id,
    String? userId,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? quoteIds,
  }) {
    return Collection(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      quoteIds: quoteIds ?? this.quoteIds,
    );
  }
}
