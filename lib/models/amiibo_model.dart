class Amiibo {
  final String amiiboSeries;
  final String character;
  final String gameSeries;
  final String head;
  final String image;
  final String name;
  final String tail;
  final String type;

  Amiibo({
    required this.amiiboSeries,
    required this.character,
    required this.gameSeries,
    required this.head,
    required this.image,
    required this.name,
    required this.tail,
    required this.type,
  });

  factory Amiibo.fromJson(Map<String, dynamic> json) {
    return Amiibo(
      amiiboSeries: json['amiiboSeries'] ?? 'Unknown',
      character: json['character'] ?? 'Unknown',
      gameSeries: json['gameSeries'] ?? 'Unknown',
      head: json['head'] ?? '000',
      image: json['image'] ?? 'https://via.placeholder.com/150',
      name: json['name'] ?? 'Unknown',
      tail: json['tail'] ?? '000',
      type: json['type'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amiiboSeries': amiiboSeries,
      'character': character,
      'gameSeries': gameSeries,
      'head': head,
      'image': image,
      'name': name,
      'tail': tail,
      'type': type,
    };
  }
}