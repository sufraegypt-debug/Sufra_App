import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../../core/network/api_exception.dart';
import '../models/pricing.dart';

/// Customisation pricing authority via POST /pricing/calculate (§7.3).
class PricingRepository {
  PricingRepository(this._api);

  final ApiClient _api;

  Future<PricingResult> calculate({
    required String productId,
    required Map<String, double> quantities,
    required List<Map<String, String>> selectedOptions,
    required double clientSuppliedPriceEgp,
    CancelToken? cancelToken,
  }) async {
    final data = await _api.post<dynamic>(
      ApiEndpoints.pricingCalculate,
      data: {
        'productId': productId,
        'quantities': quantities,
        'selectedOptions': selectedOptions,
        'clientSuppliedPriceEgp': clientSuppliedPriceEgp,
      },
      cancelToken: cancelToken,
    );
    if (data is! Map<String, dynamic>) {
      throw const ApiParseException('Expected a pricing object.');
    }
    return PricingResult.fromJson(data);
  }
}
