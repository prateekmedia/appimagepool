import 'package:appimagepool/src/utils/utils.dart';

class App {
  final String? name;
  final String? description;
  final String? iconUrl;
  final List? screenshotsUrl;
  final List? url;
  final List? authors;
  final String? license;
  final List? categories;

  App({
    required this.name,
    this.description,
    this.iconUrl,
    this.screenshotsUrl,
    this.categories,
    this.url,
    this.authors,
    this.license,
  });

  static App fromItem(Map<String, dynamic> item) {
    final icons = item['icons'] as List?;
    final firstIcon = icons != null && icons.isNotEmpty
        ? icons[0] as String
        : null;
    return App(
      name: (item['name'] as String?)
          ?.replaceAll('_', ' ')
          .replaceAll('-', ' '),
      description: item['description'] as String?,
      iconUrl: firstIcon != null
          ? firstIcon.startsWith('http')
                ? firstIcon
                : prefixUrl + firstIcon
          : null,
      categories: item['categories'] as List?,
      screenshotsUrl: item['screenshots'] as List?,
      url: item['links'] as List?,
      authors: item['authors'] as List?,
      license: item['license'] as String?,
    );
  }
}
