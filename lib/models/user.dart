class AppUser {
  final String id;
  final String authId;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final double? latitude;
  final double? longitude;
  final int searchRadiusKm;
  final int karmaCredits;

  AppUser({
    this.id = '',
    this.authId = '',
    this.displayName = '',
    this.avatarUrl,
    this.bio,
    this.latitude,
    this.longitude,
    this.searchRadiusKm = 50,
    this.karmaCredits = 100,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] ?? '',
        authId: json['auth_id'] ?? '',
        displayName: json['display_name'] ?? '',
        avatarUrl: json['avatar_url'],
        bio: json['bio'],
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        searchRadiusKm: json['search_radius_km'] ?? 50,
        karmaCredits: json['karma_credits'] ?? 100,
      );

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'auth_id': authId,
        'display_name': displayName,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (bio != null) 'bio': bio,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'search_radius_km': searchRadiusKm,
        'karma_credits': karmaCredits,
      };
}
