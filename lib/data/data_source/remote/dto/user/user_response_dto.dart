class UserResponseDto {
  String? id;
  String? fullName;
  String? email;
  String? avatar;
  String? bio;
  String? phoneNumber;
  DateTime? birthday;
  String? location;
  String? role;

  UserResponseDto({
    this.id,
    this.fullName,
    this.email,
    this.avatar,
    this.bio,
    this.phoneNumber,
    this.birthday,
    this.location,
    this.role,
  });

  factory UserResponseDto.fromJson(Map<String, dynamic> json) {
    return UserResponseDto(
      id: json['id'] as String?,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      birthday: json['birthday'] == null
          ? null
          : DateTime.tryParse(json['birthday'] as String),
      location: json['location'] as String?,
      role: json['role'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'avatar': avatar,
      'bio': bio,
      'phoneNumber': phoneNumber,
      'birthday': birthday?.toIso8601String(),
      'location': location,
      'role': role,
    };
  }
}
