import 'package:dio/dio.dart';
import 'package:flutter_bloc_template/data/data_source/remote/dto/user/user_response_dto.dart';
import 'package:injectable/injectable.dart';

import '../dto/api_response.dart';

@lazySingleton
class UserService {
  final Dio _dio;

  UserService(this._dio);

  Future<ApiResponse<UserResponseDto>> fetchProfile() async {
    final response = await _dio.get('/profile');
    return ApiResponse<UserResponseDto>.fromJson(
      response.data as Map<String, dynamic>,
      (json) => UserResponseDto.fromJson(json as Map<String, dynamic>),
    );
  }
}
