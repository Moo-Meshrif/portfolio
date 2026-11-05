import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:portfolio/data/models/job.dart';
import 'package:portfolio/data/models/package.dart';
import 'package:portfolio/data/models/project.dart';
import 'package:portfolio/data/models/skill_group.dart';
import 'package:portfolio/data/models/stat.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/l10n/app_locale.dart';

class PortfolioRepository {
  PortfolioRepository({required http.Client client, required String supabaseUrl, required String anonKey})
    : _client = client,
      _baseUrl = Uri.parse(supabaseUrl),
      _anonKey = anonKey;

  factory PortfolioRepository.fromEnvironment({required http.Client client}) {
    const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
    const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    if (supabaseUrl.isEmpty || anonKey.isEmpty) {
      throw StateError('SUPABASE_URL and SUPABASE_ANON_KEY must be provided at build time.');
    }
    return PortfolioRepository(client: client, supabaseUrl: supabaseUrl, anonKey: anonKey);
  }

  final http.Client _client;
  final Uri _baseUrl;
  final String _anonKey;

  Future<PortfolioContent> load(AppLocale locale) async {
    final results = await Future.wait([
      _get('portfolio_profile', single: true),
      _get('portfolio_stats'),
      _get('portfolio_projects'),
      _get('portfolio_project_images'),
      _get('portfolio_packages'),
      _get('portfolio_career'),
      _get('portfolio_skill_groups'),
    ]);

    final profile = _profile(results[0] as Map<String, dynamic>, locale);
    final imagesByProject = <String, List<String>>{};
    for (final image in results[3] as List<Map<String, dynamic>>) {
      final slug = _string(image, 'project_slug');
      (imagesByProject[slug] ??= []).add(_storageUrl(_string(image, 'storage_path')));
    }

    final career = results[5] as List<Map<String, dynamic>>;
    final jobs = <Job>[];
    Education? education;
    for (final entry in career) {
      if (_string(entry, 'kind') == 'education') {
        education = _education(entry, locale);
      } else {
        jobs.add(_job(entry, locale));
      }
    }
    if (education == null) {
      throw const FormatException('Portfolio content must include one education entry.');
    }

    return PortfolioContent(
      profile: profile,
      stats: [for (final row in results[1] as List<Map<String, dynamic>>) _stat(row, locale)],
      projects: [
        for (final row in results[2] as List<Map<String, dynamic>>)
          PortfolioProject(
            project: _project(row, locale),
            screenshotUrls: imagesByProject[_string(row, 'slug')] ?? const [],
          ),
      ],
      packages: [for (final row in results[4] as List<Map<String, dynamic>>) _package(row, locale)],
      jobs: jobs,
      education: education,
      skillGroups: [for (final row in results[6] as List<Map<String, dynamic>>) _skillGroup(row, locale)],
    );
  }

  Future<Object> _get(String table, {bool single = false}) async {
    final query = <String, String>{
      'select': '*',
      'is_published': 'eq.true',
      if (!single) 'order': 'display_order.asc',
      if (single) 'limit': '1',
    };
    final uri = _baseUrl.replace(path: '${_baseUrl.path}/rest/v1/$table', queryParameters: query);
    final response = await _client.get(uri, headers: {'apikey': _anonKey, 'Authorization': 'Bearer $_anonKey'});
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Unable to load portfolio content (${response.statusCode}).');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) throw const FormatException('Portfolio response must be a list.');
    final rows = [for (final row in decoded) _map(row)];
    if (!single) return rows;
    if (rows.length != 1) throw const FormatException('Portfolio profile must contain exactly one published row.');
    return rows.single;
  }

  PortfolioProfile _profile(Map<String, dynamic> row, AppLocale locale) => PortfolioProfile(
    monogram: _string(row, 'monogram'),
    name: _localized(row, 'name', locale),
    bio: _localized(row, 'bio', locale),
    heroAccent: _localized(row, 'hero_accent', locale),
    heroRest: _localized(row, 'hero_rest', locale),
    photoAlt: _localized(row, 'photo_alt', locale),
    footerCopyright: _localized(row, 'footer_copyright', locale),
    profileImageUrl: _storageUrl(_string(row, 'profile_image_path')),
    cvUrl: _storageUrl(_string(row, 'cv_path')),
    email: _string(row, 'email'),
    phoneDisplay: _string(row, 'phone_display'),
    phoneUrl: _string(row, 'phone_url'),
    linkedinUrl: _string(row, 'linkedin_url'),
    linkedinHandle: _string(row, 'linkedin_handle'),
    githubUrl: _string(row, 'github_url'),
  );

  Stat _stat(Map<String, dynamic> row, AppLocale locale) =>
      Stat(value: _localized(row, 'value', locale), label: _localized(row, 'label', locale));

  Project _project(Map<String, dynamic> row, AppLocale locale) => Project(
    slug: _string(row, 'slug'),
    name: _string(row, 'name'),
    tag: _localized(row, 'tag', locale),
    description: _localized(row, 'description', locale),
    stack: _strings(row, 'stack'),
    stores: _stores(row),
    playStoreUrl: row['play_store_url'] as String?,
    appStoreUrl: row['app_store_url'] as String?,
  );

  Package _package(Map<String, dynamic> row, AppLocale locale) => Package(
    name: _string(row, 'name'),
    description: _localized(row, 'description', locale),
    meta: _localized(row, 'meta', locale),
  );

  Job _job(Map<String, dynamic> row, AppLocale locale) => Job(
    dates: _localized(row, 'dates', locale),
    role: _localized(row, 'title', locale),
    company: _localized(row, 'organization', locale),
    location: _localized(row, 'location', locale),
    highlights: _localizedStrings(row, 'highlights', locale),
  );

  Education _education(Map<String, dynamic> row, AppLocale locale) => Education(
    dates: _localized(row, 'dates', locale),
    degree: _localized(row, 'title', locale),
    school: _localized(row, 'organization', locale),
    languages: _localized(row, 'languages', locale),
  );

  SkillGroup _skillGroup(Map<String, dynamic> row, AppLocale locale) => SkillGroup(
    label: _localized(row, 'label', locale),
    items: _localizedStrings(row, 'items', locale),
  );

  List<Store> _stores(Map<String, dynamic> row) {
    final stores = <Store>[];
    for (final value in _strings(row, 'stores')) {
      switch (value) {
        case 'google_play':
          stores.add(Store.googlePlay);
        case 'app_store':
          stores.add(Store.appStore);
      }
    }
    return stores;
  }

  String _localized(Map<String, dynamic> row, String field, AppLocale locale) =>
      _string(row, '${field}_${locale.code}');

  List<String> _localizedStrings(Map<String, dynamic> row, String field, AppLocale locale) =>
      _strings(row, '${field}_${locale.code}');

  String _storageUrl(String path) =>
      _baseUrl.resolve('storage/v1/object/public/portfolio/${Uri.encodeFull(path)}').toString();

  static Map<String, dynamic> _map(Object? value) {
    if (value is! Map) throw const FormatException('Portfolio row must be an object.');
    return Map<String, dynamic>.from(value);
  }

  static String _string(Map<String, dynamic> row, String field) {
    final value = row[field];
    if (value is! String || value.isEmpty) {
      throw FormatException('Portfolio field "$field" must be a non-empty string.');
    }
    return value;
  }

  static List<String> _strings(Map<String, dynamic> row, String field) {
    final value = row[field];
    if (value is! List || value.any((item) => item is! String)) {
      throw FormatException('Portfolio field "$field" must be a list of strings.');
    }
    return List<String>.from(value);
  }
}
