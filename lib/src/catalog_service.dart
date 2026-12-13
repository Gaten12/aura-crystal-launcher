import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'config.dart';
import 'models.dart';

class CatalogResult {
  final Catalog catalog;

  /// False when the website couldn't be reached and a saved copy was used.
  final bool fresh;
  const CatalogResult(this.catalog, this.fresh);
}

/// Loads the game list: website first, then the last saved copy,
/// then the copy bundled with the app.
class CatalogService {
  Future<File> _cacheFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}catalog.json');
  }

  Future<CatalogResult> load() async {
    try {
      final res = await http
          .get(AppConfig.catalogUri)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final body = utf8.decode(res.bodyBytes);
        final catalog = Catalog.fromJson(jsonDecode(body) as Map<String, dynamic>);
        try {
          await (await _cacheFile()).writeAsString(body, flush: true);
        } catch (_) {
          // Saving the copy is optional.
        }
        return CatalogResult(catalog, true);
      }
    } catch (_) {
      // Fall through to the saved copy.
    }

    try {
      final f = await _cacheFile();
      if (await f.exists()) {
        final catalog =
            Catalog.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
        return CatalogResult(catalog, false);
      }
    } catch (_) {}

    final bundled = await rootBundle.loadString('assets/catalog.json');
    return CatalogResult(
        Catalog.fromJson(jsonDecode(bundled) as Map<String, dynamic>), false);
  }
}
