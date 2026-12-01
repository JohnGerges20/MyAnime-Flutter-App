
class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final int? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data["attributes"] is Map
        ? data["attributes"] as Map<String, dynamic>
        : <String, dynamic>{};

    final posterImage = attributes["posterImage"] is Map
        ? attributes["posterImage"] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawDescription = attributes["description"];
    final rawRating = attributes["averageRating"];
    final rawEpisodes = attributes["episodeCount"];

    return Anime(
      id: data["id"]?.toString() ?? "",
      name: attributes["canonicalTitle"]?.toString() ?? "Unknown title",
      desc: rawDescription is String && rawDescription.trim().isNotEmpty
          ? rawDescription
          : "No description",
      image: posterImage["medium"]?.toString() ?? "",
      rating: rawRating?.toString() ?? "N/A",
      episodeCount: rawEpisodes is num ? rawEpisodes.toInt() : null,
    );
  }
}
