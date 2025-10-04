import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:logger/logger.dart';
import 'package:nextstep/utils/shareprferences.dart';

class TokenDecode {
  Logger logger = Logger();
  CustomSharePreference prefs = CustomSharePreference();

  Future<String?> getUserId() async {
    final data = await decodedToken();
    return data["userId"].toString();
  }

  Future<String?> getEmail() async {
    final data = await decodedToken();
    return data["email"]?.toString();
  }

  Future<String?> getRole() async {
    final data = await decodedToken();
    return data["role"]?.toString();
  }

  Future<String?> getName() async {
    final data = await decodedToken();
    return data["name"]?.toString();
  }

  Future<String?> getGender() async {
    final data = await decodedToken();
    return data["gender"]?.toString();
  }

  Future<String?> getClass() async {
    final data = await decodedToken();
    return data["class"]?.toString();
  }

  Future<String?> getProfile() async {
    final data = await decodedToken();
    final profile = data["profile"]?.toString();
    print("this is the gotten token $profile");
    return profile;
  }

  Future<Map<String, dynamic>> decodedToken() async {
    final token = await prefs.getPreferenceValue("token");
    final dtoken = JwtDecoder.decode(token.toString());
    return dtoken;
  }
}
