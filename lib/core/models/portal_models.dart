class ProjectItem {
  const ProjectItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.link,
  });

  final String title;
  final String description;
  final String icon;
  final String link;

  bool get isExternalPartner {
    final lower = link.toLowerCase();
    return lower.contains('urducha.com') || lower.contains('kitab.online');
  }

  factory ProjectItem.fromJson(Map<String, dynamic> json) {
    return ProjectItem(
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      icon: (json['icon'] ?? '📌').toString(),
      link: (json['link'] ?? '').toString(),
    );
  }
}

class ProjectSection {
  const ProjectSection({required this.title, required this.items});

  final String title;
  final List<ProjectItem> items;

  factory ProjectSection.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? []);
    final items = rawItems
        .map((e) => ProjectItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((item) => !item.isExternalPartner)
        .toList();
    return ProjectSection(
      title: (json['section_title'] ?? '').toString(),
      items: items,
    );
  }
}

class QuranWordEntry {
  const QuranWordEntry({
    required this.lafz,
    required this.jazar,
    required this.sarf,
    required this.nahw,
    required this.tarjuma,
    required this.hawala,
    required this.more,
  });

  final String lafz;
  final String jazar;
  final String sarf;
  final String nahw;
  final String tarjuma;
  final String hawala;
  final String more;

  factory QuranWordEntry.fromJson(Map<String, dynamic> json) {
    return QuranWordEntry(
      lafz: (json['lafz'] ?? '').toString(),
      jazar: (json['jazar'] ?? '').toString(),
      sarf: (json['sarf'] ?? '').toString(),
      nahw: (json['nahw'] ?? '').toString(),
      tarjuma: (json['tarjuma'] ?? '').toString(),
      hawala: (json['hawala'] ?? '').toString(),
      more: (json['more'] ?? '').toString(),
    );
  }
}

class ChaarLughatEntry {
  const ChaarLughatEntry({
    required this.arabic,
    required this.urdu,
    required this.persian,
    required this.english,
    required this.category,
    required this.image,
  });

  final String arabic;
  final String urdu;
  final String persian;
  final String english;
  final String category;
  final String image;

  factory ChaarLughatEntry.fromJson(Map<String, dynamic> json) {
    return ChaarLughatEntry(
      arabic: (json['Arabic'] ?? '').toString(),
      urdu: (json['Urdu'] ?? '').toString(),
      persian: (json['Persian'] ?? '').toString(),
      english: (json['English'] ?? '').toString(),
      category: (json['Category'] ?? '').toString(),
      image: (json['Image'] ?? '').toString(),
    );
  }
}

class ArabicRootEntry {
  const ArabicRootEntry({
    required this.root,
    required this.masdar,
    required this.translation,
    required this.mustamalat,
  });

  final String root;
  final String masdar;
  final String translation;
  final String mustamalat;

  factory ArabicRootEntry.fromJson(Map<String, dynamic> json) {
    return ArabicRootEntry(
      root: (json['root'] ?? '').toString(),
      masdar: (json['masdar'] ?? '').toString(),
      translation: (json['translation'] ?? '').toString(),
      mustamalat: (json['mustamalat'] ?? '').toString(),
    );
  }
}

class BookEntry {
  const BookEntry({
    required this.title,
    required this.author,
    required this.description,
    required this.price,
    required this.slug,
    required this.link,
    required this.tags,
  });

  final String title;
  final String author;
  final String description;
  final String price;
  final String slug;
  final String link;
  final List<String> tags;

  bool get isFree => price.contains('مفت') || price.trim().isEmpty;

  factory BookEntry.fromJson(Map<String, dynamic> json) {
    return BookEntry(
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      link: (json['link'] ?? '').toString(),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class PoemEntry {
  const PoemEntry({
    required this.name,
    required this.bahr,
    required this.wazn,
    required this.sinf,
    required this.topics,
    required this.poetry,
    required this.slug,
    required this.video,
  });

  final String name;
  final String bahr;
  final String wazn;
  final String sinf;
  final List<String> topics;
  final String poetry;
  final String slug;
  final String video;

  String get cleanPoetry => poetry
      .replaceAll('<br><br>', '\n\n')
      .replaceAll('<br />', '\n')
      .replaceAll('<br/>', '\n')
      .replaceAll('<br>', '\n')
      .trim();

  factory PoemEntry.fromJson(Map<String, dynamic> json) {
    return PoemEntry(
      name: (json['name'] ?? '').toString(),
      bahr: (json['bahr'] ?? '').toString(),
      wazn: (json['wazn'] ?? '').toString(),
      sinf: (json['sinf'] ?? '').toString(),
      topics: (json['topic'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      poetry: (json['poetry'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      video: (json['video'] ?? '').toString(),
    );
  }
}
