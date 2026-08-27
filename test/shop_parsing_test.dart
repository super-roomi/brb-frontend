import 'package:flutter_test/flutter_test.dart';
import 'package:barber_mobile/api/models.dart';

// A shop card must never crash the whole list because one endpoint omitted a
// numeric field. Regression for the ShopCard "Null is not a subtype of int"
// runtime error.
void main() {
  final full = {
    'id': 's', 'name': 'n', 'description': 'd', 'address': 'a',
    'imageUrl': null, 'city': {'id': 'c', 'name': 'City'},
    'ratingAvg': 5, 'ratingCount': 2, 'isFeatured': false,
    'tierRank': 100, 'referralDiscount': 2500,
  };

  test('ShopSummary tolerates missing/null rating fields', () {
    for (final missing in ['ratingCount', 'ratingAvg', 'tierRank', 'referralDiscount']) {
      final json = Map<String, dynamic>.from(full)..[missing] = null;
      final shop = ShopSummary.fromJson(json);
      expect(shop.ratingCount, isNotNull);
      expect(shop.ratingAvg, isNotNull);
    }
  });

  test('ShopDetail tolerates missing rating fields', () {
    final json = {
      'id': 's', 'name': 'n', 'description': 'd', 'address': 'a', 'phone': 'p',
      'imageUrl': null, 'city': {'id': 'c', 'name': 'City'},
      'utcOffsetMinutes': 180, 'latitude': null, 'longitude': null,
      'social': <String, dynamic>{}, 'services': <dynamic>[], 'barbers': <dynamic>[],
      'openingHours': <dynamic>[],
      // ratingAvg / ratingCount deliberately absent.
    };
    final shop = ShopDetail.fromJson(json);
    expect(shop.ratingCount, 0);
    expect(shop.ratingAvg, 0);
  });
}
