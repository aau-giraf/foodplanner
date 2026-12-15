class Pictogram {
  final int id;
  final String name;
  final int imageId;
  final List<String> tags;

  const  Pictogram({
    this.id = 0,
    this.name = '',
    this.imageId = 0,
    this.tags = const <String>[],
  });

  List<String> get getTags {
    return tags;
  }

  factory Pictogram.fromJson(Map<String,dynamic> json){
    return Pictogram(
      id: json['id'] != null ? json['id'] as int : 0,
      name: json['name'] != null ? json['name'] as String : '',
      imageId: json['imageId'] != null ? json['imageId'] as int : 0,
      tags: List<String>.from(json['tags'] ?? const<String>[]),
    );
  }
  Map<String, dynamic> toJson(){
    return {
      'id' : id,
      'name' : name,
      'imageId' : imageId,
      'tags' : tags,
    };
  }
}