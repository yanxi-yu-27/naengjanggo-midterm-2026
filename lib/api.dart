import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models.dart';

const _apiBaseOverride = String.fromEnvironment('API_BASE');

/// json-server 주소. API_BASE를 넘기면 그 값, 아니면 실행 대상에 맞는 기본값.
String get apiBase {
  if (_apiBaseOverride.isNotEmpty) return _apiBaseOverride;
  // Android 에뮬레이터 안의 localhost는 에뮬레이터 자신 → PC는 10.0.2.2
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}

/// loading(=slow) · error · empty — 그 외 값이면 평소처럼 서버에서 가져온다.
const demoState = String.fromEnvironment('DEMO_STATE');

/// 화면에 그대로 보여 줄 수 있는 오류 문장
class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// GET {apiBase}/{path} → JSON 배열
Future<List<Object?>> _getList(String path) async {
  switch (demoState) {
    case 'loading' || 'slow':
      await Future<void>.delayed(const Duration(seconds: 3));
    case 'error':
      throw const ApiException('DEMO_STATE=error 로 일부러 낸 오류입니다.');
    case 'empty':
      return const [];
  }
  final url = '$apiBase/$path';
  final http.Response res;
  try {
    res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
  } on Exception catch (e) {
    debugPrint('[GET 실패] $url — $e');
    throw ApiException('서버에 연결하지 못했습니다.\n$apiBase\nmock_server가 켜져 있는지 확인하세요.');
  }
  if (res.statusCode != 200) {
    throw ApiException('서버 응답 오류 (HTTP ${res.statusCode})\n$url');
  }
  // 한글이 깨지지 않도록 bytes를 UTF-8로 직접 디코딩
  final decoded = jsonDecode(utf8.decode(res.bodyBytes));
  if (decoded is! List) {
    throw ApiException('$url 의 응답이 배열이 아닙니다. db.json을 확인하세요.');
  }
  return decoded;
}

/// A 목록 화면: GET /items
Future<List<Item>> fetchItems() async {
  final list = await _getList('items');
  return list.map(Item.fromJson).nonNulls.toList();
}

/// B 상세 화면 '메모' 탭: GET /notes?itemId=1 (json-server의 필터 — 여전히 GET)
Future<List<Note>> fetchNotes(int itemId) async {
  final list = await _getList('notes?itemId=$itemId');
  return list.map(Note.fromJson).nonNulls.toList();
}

/// 화면이 데이터를 받는 함수 모양 — 테스트에서는 가짜 함수를 넣는다.
typedef ItemsLoader = Future<List<Item>> Function();
typedef NotesLoader = Future<List<Note>> Function(int itemId);

/// GET /recipes — 화면에서 선택한 재료와 비교할 예시 레시피를 읽는다.
Future<List<Recipe>> fetchRecipes() async {
  final list = await _getList('recipes');
  return list.map(Recipe.fromJson).nonNulls.toList();
}

typedef RecipesLoader = Future<List<Recipe>> Function();

/// 새 재료는 POST, 기존 재료는 PATCH로 저장한다.
Future<Item> saveItem({
  int? id,
  required String title,
  required String subtitle,
}) async {
  final uri = Uri.parse(id == null ? '$apiBase/items' : '$apiBase/items/$id');
  const headers = {'Content-Type': 'application/json; charset=UTF-8'};
  final body = jsonEncode({
    'title': title,
    'subtitle': subtitle,
    if (id == null) 'image': '',
    if (id == null) 'tags': <String>[],
  });
  final http.Response response;
  try {
    final request = id == null
        ? http.post(uri, headers: headers, body: body)
        : http.patch(uri, headers: headers, body: body);
    response = await request.timeout(const Duration(seconds: 5));
  } on Exception {
    throw const ApiException('서버에 연결하지 못했습니다. 저장 여부를 목록에서 확인해 주세요.');
  }
  if (response.statusCode != (id == null ? 201 : 200)) {
    throw ApiException('저장에 실패했습니다 (HTTP ${response.statusCode}).');
  }
  try {
    final item = Item.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    if (item != null) return item;
  } on FormatException {
    // 저장 응답이 손상되면 서버 목록으로 확인할 수 있도록 안내한다.
  }
  throw const ApiException('저장 응답을 읽을 수 없습니다. 목록에서 확인해 주세요.');
}

/// 재료를 삭제한다. 이미 없는 항목도 삭제된 상태로 처리한다.
Future<void> deleteItem(int id) async {
  final http.Response response;
  try {
    response = await http
        .delete(Uri.parse('$apiBase/items/$id'))
        .timeout(const Duration(seconds: 5));
  } on Exception {
    throw const ApiException('서버에 연결하지 못했습니다. 연결을 확인하고 다시 시도해 주세요.');
  }
  if (response.statusCode != 200 &&
      response.statusCode != 204 &&
      response.statusCode != 404) {
    throw ApiException('삭제에 실패했습니다 (HTTP ${response.statusCode}).');
  }
}
