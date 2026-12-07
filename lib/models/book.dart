class Book {
  final String key;
  final String title;
  final List<String> authors;
  final int? year;
  final int? coverId;

  const Book({required this.key, required this.title,
      this.authors = const [], this.year, this.coverId});

  factory Book.fromSearchJson(Map<String, dynamic> j) => Book(
        key: j['key'] as String,
        title: (j['title'] ?? 'Untitled') as String,
        authors: List<String>.from(j['author_name'] ?? const []),
        year: j['first_publish_year'] as int?,
        coverId: j['cover_i'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'key': key, 'title': title, 'authors': authors,
        'year': year, 'coverId': coverId,
      };

  factory Book.fromJson(Map<String, dynamic> j) => Book(
        key: j['key'], title: j['title'],
        authors: List<String>.from(j['authors']),
        year: j['year'], coverId: j['coverId'],
      );

  String? coverUrl([String size = 'M']) => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';
}