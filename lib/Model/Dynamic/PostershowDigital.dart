class PosterResponse {
  final String status;
  final List<Poster> data;

  PosterResponse({
    required this.status,
    required this.data,
  });

  factory PosterResponse.fromJson(Map<String, dynamic> json) {
    return PosterResponse(
      status: json['status'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => Poster.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class Poster {
  final String id;
  final String categoryId;
  final String name;
  final String image;
  final String date;
  final String position;

  Poster({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.image,
    required this.date,
    required this.position,
  });

  factory Poster.fromJson(Map<String, dynamic> json) {
    return Poster(
      id: json['id'] ?? '',
      categoryId: json['category_id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      date: json['Date'] ?? '',
      position: json['position'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'image': image,
      'Date': date,
      'position': position,
    };
  }
}
