import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../../core/network/api_exception.dart';
import '../models/cart.dart';

/// Guest and authenticated cart calls (§7.4).
class CartRepository {
  CartRepository(this._api);

  final ApiClient _api;

  Future<Cart> fetchCart() async {
    final data = await _api.get<dynamic>(ApiEndpoints.cart);
    if (data is! Map<String, dynamic>) {
      throw const ApiParseException('Expected a cart object.');
    }
    return Cart.fromJson(data);
  }

  Future<Cart> addToCart({
    required String productId,
    int quantity = 1,
    List<Map<String, dynamic>> customizationData = const [],
  }) async {
    final data = await _api.post<dynamic>(
      ApiEndpoints.cartItems,
      data: {
        'productId': productId,
        'quantity': quantity,
        'customizationData': customizationData,
      },
    );
    if (data is! Map<String, dynamic>) {
      throw const ApiParseException('Expected a cart object.');
    }
    return Cart.fromJson(data);
  }
}
