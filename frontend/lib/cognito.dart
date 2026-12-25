import 'dart:convert';
import 'package:http/http.dart' as http;

const region = 'ap-southeast-2';
const clientId = String.fromEnvironment('CLIENT_ID');
const apiUrl = String.fromEnvironment('API_URL');

String? idToken; // kept in memory only

class AuthError implements Exception {
  AuthError(this.type, this.message);
  final String type;
  final String message;
}

Future<Map<String, dynamic>> _call(
    String action, Map<String, dynamic> body) async {
  final res = await http.post(
    Uri.https('cognito-idp.$region.amazonaws.com', '/'),
    headers: {
      'Content-Type': 'application/x-amz-json-1.1',
      'X-Amz-Target': 'AWSCognitoIdentityProviderService.$action',
    },
    body: jsonEncode({'ClientId': clientId, ...body}),
  );
  final data = jsonDecode(res.body) as Map<String, dynamic>;
  if (res.statusCode != 200) {
    throw AuthError('${data['__type']}', '${data['message']}');
  }
  return data;
}

Future<void> signUp(String email, String password) =>
    _call('SignUp', {'Username': email, 'Password': password});

Future<void> confirm(String email, String code) => _call(
    'ConfirmSignUp', {'Username': email, 'ConfirmationCode': code});

Future<void> resendCode(String email) =>
    _call('ResendConfirmationCode', {'Username': email});

Future<void> signIn(String email, String password) async {
  final data = await _call('InitiateAuth', {
    'AuthFlow': 'USER_PASSWORD_AUTH',
    'AuthParameters': {'USERNAME': email, 'PASSWORD': password},
  });
  final token = data['AuthenticationResult']['IdToken'] as String;
  // Prove the protected API accepts this user.
  final me = await http.get(Uri.parse('$apiUrl/me'),
      headers: {'Authorization': 'Bearer $token'});
  if (me.statusCode != 200) {
    throw AuthError('Api', 'API check failed (${me.statusCode})');
  }
  idToken = token;
}

Future<String> askAssistant(String question) async {
  final res = await http.post(Uri.parse('$apiUrl/chat'),
      headers: {'Authorization': 'Bearer $idToken'},
      body: jsonEncode({'question': question}));
  if (res.statusCode == 401) return 'Your session expired. Please log in again.';
  if (res.statusCode != 200) return 'Something went wrong (${res.statusCode}).';
  final data = jsonDecode(utf8.decode(res.bodyBytes));
  final sources = (data['sources'] as List).join(', ');
  return sources.isEmpty
      ? '${data['answer']}'
      : '${data['answer']}\n\nSources: $sources';
}

Future<List<dynamic>> history() async {
  final res = await http.get(Uri.parse('$apiUrl/history'),
      headers: {'Authorization': 'Bearer $idToken'});
  if (res.statusCode != 200) throw AuthError('Api', 'History unavailable');
  return jsonDecode(utf8.decode(res.bodyBytes))['items'] as List;
}
