import 'dart:convert';

import 'package:cambiami/core/error/exceptions.dart';
import 'package:cambiami/features/rates/data/models/rate_model.dart';
import 'package:http/http.dart' as http;

/// Única lectura remota del módulo: la vista `rates_latest` por PostgREST.
///
/// No conoce Supabase ni RLS: recibe la URL base y la clave publicable
/// (ADR 0005) por constructor, y traduce errores a [AppException].
class RatesRemoteDataSource {
  RatesRemoteDataSource({
    required this._client,
    required String baseUrl,
    required String publishableKey,
  }) : _uri =
           Uri.parse('${_withoutTrailingSlash(baseUrl)}/rest/v1/rates_latest')
               .replace(
                 queryParameters: <String, String>{
                   'select': _select,
                   'order': _order,
                 },
               ),
       _headers = <String, String>{
         'apikey': publishableKey,
         'Authorization': 'Bearer $publishableKey',
         'Accept': 'application/json',
       };

  final http.Client _client;
  final Uri _uri;
  final Map<String, String> _headers;

  static const String _select =
      'currency_code,currency_name,symbol,decimals,type,rate_value,'
      'source_code,source_name,source_url,official,'
      'effective_from,published_at,fetched_at,change_pct';
  static const String _order = 'official.desc,currency_code.asc,type.asc';

  /// Devuelve solo filas válidas: `RateModel.fromJson` descarta las que tienen
  /// `rate_value <= 0` (REQ-CAT-007).
  Future<List<RateModel>> fetchLatestRates() async {
    late http.Response response;
    try {
      response = await _client.get(_uri, headers: _headers);
    } on http.ClientException catch (error) {
      throw NetworkException(error.message);
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ServerException(response.statusCode);
    }
    if (response.statusCode >= 500) {
      throw NetworkException('HTTP ${response.statusCode}');
    }
    if (response.statusCode != 200) {
      throw ServerException(response.statusCode);
    }

    late Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      throw ParseException('body', error.message);
    }
    if (decoded is! List<dynamic>) {
      throw const ParseException('rows');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(RateModel.fromJson)
        .whereType<RateModel>()
        .toList();
  }

  static String _withoutTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}
