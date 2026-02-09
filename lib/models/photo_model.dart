class PhotoModel {
  final String id;
  final String originalUrl;
  final List<PhotoVariation> variations;
  final DateTime capturedAt;
  final String? location;
  final String? notes;

  PhotoModel({
    required this.id,
    required this.originalUrl,
    required this.variations,
    required this.capturedAt,
    this.location,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalUrl': originalUrl,
      'variations': variations.map((v) => v.toJson()).toList(),
      'capturedAt': capturedAt.toIso8601String(),
      'location': location,
      'notes': notes,
    };
  }

  factory PhotoModel.fromJson(Map<String, dynamic> json) {
    return PhotoModel(
      id: json['id'] ?? '',
      originalUrl: json['originalUrl'] ?? '',
      variations: (json['variations'] as List?)
              ?.map((v) => PhotoVariation.fromJson(v))
              .toList() ??
          [],
      capturedAt: DateTime.parse(json['capturedAt'] ?? DateTime.now().toIso8601String()),
      location: json['location'],
      notes: json['notes'],
    );
  }
}

class PhotoVariation {
  final String id;
  final String filterId;
  final String filterName;
  final String ratio;
  final String imageUrl;
  final double confidence;

  PhotoVariation({
    required this.id,
    required this.filterId,
    required this.filterName,
    required this.ratio,
    required this.imageUrl,
    required this.confidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filterId': filterId,
      'filterName': filterName,
      'ratio': ratio,
      'imageUrl': imageUrl,
      'confidence': confidence,
    };
  }

  factory PhotoVariation.fromJson(Map<String, dynamic> json) {
    return PhotoVariation(
      id: json['id'] ?? '',
      filterId: json['filterId'] ?? '',
      filterName: json['filterName'] ?? '',
      ratio: json['ratio'] ?? '1:1',
      imageUrl: json['imageUrl'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }
}
