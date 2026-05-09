class Character {
  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.image,
  });

  final int id;
  final String name;
  final String status;
  final String image;

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown',
      status: json['status'] as String? ?? 'Unknown',
      image: json['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'status': status, 'image': image};
  }
}
