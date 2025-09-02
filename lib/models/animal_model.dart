class Animal {
  final String id;
  final String name;
  final String scientificName;
  final String description;
  final String category;
  final String image;
  final List<String>? facts;
  final String? habitat;
  final String? diet;
  final String? lifespan;
  final bool isFavorite;

  Animal({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.description,
    required this.category,
    required this.image,
    this.facts,
    this.habitat,
    this.diet,
    this.lifespan,
    this.isFavorite = false,
  });

  // Create a copy of the animal with modified properties
  Animal copyWith({
    String? id,
    String? name,
    String? scientificName,
    String? description,
    String? category,
    String? image,
    List<String>? facts,
    String? habitat,
    String? diet,
    String? lifespan,
    bool? isFavorite,
  }) {
    return Animal(
      id: id ?? this.id,
      name: name ?? this.name,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      category: category ?? this.category,
      image: image ?? this.image,
      facts: facts ?? this.facts,
      habitat: habitat ?? this.habitat,
      diet: diet ?? this.diet,
      lifespan: lifespan ?? this.lifespan,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  // Convert from JSON
  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'],
      name: json['name'],
      scientificName: json['scientificName'],
      description: json['description'],
      category: json['category'],
      image: json['image'],
      facts: json['facts'] != null ? List<String>.from(json['facts']) : null,
      habitat: json['habitat'],
      diet: json['diet'],
      lifespan: json['lifespan'],
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'scientificName': scientificName,
      'description': description,
      'category': category,
      'image': image,
      'facts': facts,
      'habitat': habitat,
      'diet': diet,
      'lifespan': lifespan,
      'isFavorite': isFavorite,
    };
  }
}
