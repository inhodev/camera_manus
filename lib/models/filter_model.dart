class FilterModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final double intensity;
  final double grain;
  final double vignette;
  final double sharpness;
  final double colorTemperature;

  FilterModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.intensity = 1.0,
    this.grain = 0.5,
    this.vignette = 0.3,
    this.sharpness = 0.5,
    this.colorTemperature = 0.0,
  });

  FilterModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? intensity,
    double? grain,
    double? vignette,
    double? sharpness,
    double? colorTemperature,
  }) {
    return FilterModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      intensity: intensity ?? this.intensity,
      grain: grain ?? this.grain,
      vignette: vignette ?? this.vignette,
      sharpness: sharpness ?? this.sharpness,
      colorTemperature: colorTemperature ?? this.colorTemperature,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'intensity': intensity,
      'grain': grain,
      'vignette': vignette,
      'sharpness': sharpness,
      'colorTemperature': colorTemperature,
    };
  }

  factory FilterModel.fromJson(Map<String, dynamic> json) {
    return FilterModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      intensity: (json['intensity'] ?? 1.0).toDouble(),
      grain: (json['grain'] ?? 0.5).toDouble(),
      vignette: (json['vignette'] ?? 0.3).toDouble(),
      sharpness: (json['sharpness'] ?? 0.5).toDouble(),
      colorTemperature: (json['colorTemperature'] ?? 0.0).toDouble(),
    );
  }
}
