import 'dart:convert';
import 'package:http/http.dart' as http;

class CountryService {
  static List<String>? _cache;

  Future<List<String>> fetchCountryNames() async {
    if (_cache != null && _cache!.isNotEmpty) return _cache!;
    final uri = Uri.parse('https://restcountries.com/v3.1/all?fields=name');
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to fetch countries');
    final List data = json.decode(res.body) as List;
    _cache = data.map((e) => (e['name']?['common'] as String?) ?? '').where((s) => s.isNotEmpty).toList()..sort();
    return _cache!;
  }
}
