class DigitalPoster {
  final String id;
  final String name;
  final String image;

  DigitalPoster({
    required this.id,
    required this.name,
    required this.image,
  });

  factory DigitalPoster.fromJson(Map<String, dynamic> json) {
    return DigitalPoster(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
    );
  }
}
