// make api calls

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

final dioClient = Dio();

class ApiService {
  static Future<Map<String,dynamic>> fetchCountriesList() async {
    try {
      final apiRes = await dioClient.get(
        "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies.json",
      );
      return jsonDecode(jsonEncode(apiRes.data));
    } catch (err) {
      debugPrint("unable to fetch countries list");
      return {};
    }
  }

  static Future<Map<String, dynamic>> fetchConversionRates() async {
    try {
      final apiRes = await dioClient.get(
        "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/eur.json",
      );
      return  jsonDecode(jsonEncode(apiRes.data));
    } catch (err) {
      debugPrint("unable to fetch currency rates: $err");
      return {};
    }
  }
}
