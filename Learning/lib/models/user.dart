// lib/models/user.dart
class User {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? phone;
  final DateTime? joinedDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.phone,
    this.joinedDate,
  });

  Null get favorites => null;

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    String? phone,
    DateTime? joinedDate,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}

// Mock user for demonstration
final mockUser = User(
  id: '1',
  name: 'Kyrllios sameh',
  email: 'Kero@onfinty.com',
  avatarUrl: 'https://scontent.fcai19-4.fna.fbcdn.net/v/t39.30808-6/586936954_1907055436897356_1645948081939548942_n.jpg?_nc_cat=103&ccb=1-7&_nc_sid=6ee11a&_nc_eui2=AeE_NB_mt4l8wWHUcSgpGm3XQOfEpl5BkahA58SmXkGRqNP4ss45P_J05NF5KK32SKE5wSDCDmHWWrcqGhv9vUhF&_nc_ohc=0YaW29wfIX8Q7kNvwEHe8K9&_nc_oc=AdmwGXn7R6R8SEeUXlJA7lqdFmGJGHHW8aWCdncJIzWHdwfaco0m286V3k1iD7loXSg&_nc_zt=23&_nc_ht=scontent.fcai19-4.fna&_nc_gid=NosKaVnQSa6nageTMfjoDA&oh=00_AfjniFSYyZuDumLCMc0KMO69hfpwt_5ECPs1kR6JvnleLQ&oe=692D73F6',
  phone: '+1 (555) 123-4567',
  joinedDate: DateTime(2025, 1, 15),
);