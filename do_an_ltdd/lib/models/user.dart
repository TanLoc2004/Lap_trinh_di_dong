class AppUser {
  final String uid;
  final String fullName;
  final String phone;
  final String address;
  final String date;
  final bool isPhoneVerified;
  final String avatar;

  AppUser({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.date,
    this.isPhoneVerified = false,
    required this.avatar,
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      date: map['date'] ?? '',
      isPhoneVerified: map['isPhoneVerified'] ?? false,
      avatar: map['avatar'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phone': phone,
      'address': address,
      'date': date,
      'isPhoneVerified': isPhoneVerified,
      'avatar': avatar,
    };
  }
}
