class AppModel {
  final String id;
  final String name;
  final String description;
  final String shortDescription;
  final String version;
  final String developer;
  final String size;
  final String iconPath;
  final String downloadUrl;
  final List<String> screenshots;
  final String category;
  final double rating;
  final int downloads;
  final DateTime lastUpdated;
  final String? developerProfileUrl;

  AppModel({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.version,
    required this.developer,
    required this.size,
    required this.iconPath,
    required this.downloadUrl,
    required this.screenshots,
    required this.category,
    this.rating = 5.0,
    this.downloads = 0,
    DateTime? lastUpdated,
    this.developerProfileUrl,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  // Factory for creating Zairok App
  factory AppModel.zairok() {
    return AppModel(
      id: 'zairok_app',
      name: 'ZAIROK',
      description:
          '''ZAIROK is a powerful and feature-rich application designed to enhance your mobile experience.

Key Features:
• Modern and intuitive user interface
• Fast and responsive performance
• Secure and private
• Regular updates with new features
• Built with love by Aarush Lohit

ZAIROK represents the next generation of mobile applications, combining cutting-edge technology with user-friendly design. Whether you're a power user or a casual user, ZAIROK has something for everyone.

Experience the difference with ZAIROK - your companion for daily digital tasks.''',
      shortDescription: 'A powerful app by Aarush Lohit',
      version: '1.0.3',
      developer: 'Aarush Lohit',
      size: '66 MB',
      iconPath: 'assets/icons/zairok_icon.png',
      downloadUrl:
          'https://github.com/aarushlohit/ZairokApp/releases/download/Release/zairokapp.apk',
      screenshots: [
        'assets/screenshots/1.png',
        'assets/screenshots/2.png',
        'assets/screenshots/3.png',
      ],
      category: 'Utilities',
      rating: 5.0,
      downloads: 100,
      lastUpdated: DateTime(2026, 2, 1),
      developerProfileUrl: 'https://avatars.githubusercontent.com/u/141929019?v=4',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'shortDescription': shortDescription,
      'version': version,
      'developer': developer,
      'size': size,
      'iconPath': iconPath,
      'downloadUrl': downloadUrl,
      'screenshots': screenshots,
      'category': category,
      'rating': rating,
      'downloads': downloads,
      'lastUpdated': lastUpdated.toIso8601String(),
      'developerProfileUrl': developerProfileUrl,
    };
  }

  factory AppModel.fromJson(Map<String, dynamic> json) {
    return AppModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      shortDescription: json['shortDescription'] as String,
      version: json['version'] as String,
      developer: json['developer'] as String,
      size: json['size'] as String,
      iconPath: json['iconPath'] as String,
      downloadUrl: json['downloadUrl'] as String,
      screenshots: List<String>.from(json['screenshots'] as List),
      category: json['category'] as String,
      rating: (json['rating'] as num).toDouble(),
      downloads: json['downloads'] as int,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      developerProfileUrl: json['developerProfileUrl'] as String?,
    );
  }
}

// App Repository - holds all available apps
class AppRepository {
  static List<AppModel> getAllApps() {
    return [
      AppModel.zairok(),
      // Add more apps here in the future
    ];
  }

  static AppModel? getAppById(String id) {
    try {
      return getAllApps().firstWhere((app) => app.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<AppModel> searchApps(String query) {
    if (query.isEmpty) return getAllApps();

    final lowercaseQuery = query.toLowerCase();
    return getAllApps().where((app) {
      return app.name.toLowerCase().contains(lowercaseQuery) ||
          app.description.toLowerCase().contains(lowercaseQuery) ||
          app.developer.toLowerCase().contains(lowercaseQuery) ||
          app.category.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  static List<AppModel> getAppsByCategory(String category) {
    return getAllApps().where((app) => app.category == category).toList();
  }
}
