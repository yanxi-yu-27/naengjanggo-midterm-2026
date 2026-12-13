// 데이터 모양 — db.json의 한 항목을 화면이 쓰기 좋은 객체로 바꾼다.
// 형식이 틀린 항목은 null을 돌려준다 → 목록에서 빠질 뿐 앱이 멈추지 않는다 (Dart 3 패턴 매칭).
//
// TODO: Item / Note를 내 앱의 비즈니스 명칭으로 바꾼다 (예: Item → Product, Note → Review).
//           필드 이름은 db.json의 키와 같아야 한다.

class Item {
  const Item({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    this.tags = const [],
  });

  final int id;
  final String title;
  final String subtitle;
  final String image;
  final List<String> tags;

  /// Dart 3 패턴 예: 맵 모양이 맞으면 꺼내고(구조 분해), 아니면 null.
  static Item? fromJson(Object? json) {
    return switch (json) {
      {
        'id': int id,
        'title': String title,
        'subtitle': String subtitle,
        'image': String image,
      } =>
        Item(
          id: id,
          title: title,
          subtitle: subtitle,
          image: image,
          // 있어도 되고 없어도 되는 필드: 모양이 다르면 빈 목록
          tags: switch (json['tags']) {
            List<Object?> t => t.whereType<String>().toList(),
            _ => const [],
          },
        ),
      _ => null,
    };
  }
}

class Note {
  const Note({
    required this.id,
    required this.itemId,
    required this.text,
    required this.date,
  });

  final int id;
  final int itemId;
  final String text;
  final String date;

  static Note? fromJson(Object? json) {
    return switch (json) {
      {
        'id': int id,
        'itemId': int itemId,
        'text': String text,
        'date': String date,
      } =>
        Note(id: id, itemId: itemId, text: text, date: date),
      _ => null,
    };
  }
}

/// 미리 작성한 예시 레시피. 시간·추천 이유는 계산하지 않는다.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.time,
    required this.ingredients,
    required this.reason,
  });

  final int id;
  final String title;
  final String time;
  final List<String> ingredients;
  final String reason;

  /// 로컬 사진 경로. JSON GET 구조를 바꾸지 않으며 B/C에서 재사용한다.
  String? get imageAsset => switch (title) {
    '김치볶음밥' => 'assets/images/kimchi_fried_rice.jpg',
    '계란볶음밥' => 'assets/images/egg_fried_rice.jpg',
    '두부계란국' => 'assets/images/tofu_egg_soup.jpg',
    _ => null,
  };

  static Recipe? fromJson(Object? json) => switch (json) {
    {
      'id': int id,
      'title': String title,
      'time': String time,
      'ingredients': List<Object?> ingredients,
      'reason': String reason,
    } =>
      Recipe(
        id: id,
        title: title,
        time: time,
        ingredients: ingredients.whereType<String>().toList(),
        reason: reason,
      ),
    _ => null,
  };
}

/// 직접 입력한 재료도 앞뒤 공백이나 영문 대소문자에 관계없이 비교한다.
String ingredientKey(String name) => name.trim().toLowerCase();
