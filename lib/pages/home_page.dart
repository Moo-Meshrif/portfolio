import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'package:portfolio/theme/tokens.dart';
import 'package:portfolio/components/shared/section_heading.dart';
import 'package:portfolio/data/portfolio_content.dart';
import 'package:portfolio/data/portfolio_repository.dart';
import 'package:portfolio/l10n/app_locale.dart';
import 'package:portfolio/l10n/strings.dart';
import 'package:portfolio/components/sections/experience_item.dart';
import 'package:portfolio/components/sections/contact.dart';
import 'package:portfolio/components/sections/hero.dart';
import 'package:portfolio/components/sections/stats_bar.dart';
import 'package:portfolio/components/sections/package_card.dart';
import 'package:portfolio/components/sections/project_card.dart';
import 'package:portfolio/components/sections/skill_group_card.dart';
import 'package:portfolio/components/layout/back_to_top.dart';
import 'package:portfolio/components/layout/site_footer.dart';
import 'package:portfolio/components/layout/site_header.dart';

@client
class HomePage extends StatefulComponent {
  const HomePage({required this.localeCode, super.key});

  final String localeCode;

  @override
  State<HomePage> createState() => _HomePageState();

  @css
  static List<StyleRule> get styles => [
    css('.grid').styles(display: .grid, gap: .all(Layout.gridGap)),
    css('.grid--projects').styles(raw: {'grid-template-columns': 'repeat(auto-fill, minmax(min(100%, 320px), 1fr))'}),
    css('.grid--packages').styles(raw: {'grid-template-columns': 'repeat(auto-fill, minmax(min(100%, 380px), 1fr))'}),
    css('.grid--skills').styles(
      gap: .all(40.px),
      raw: {'grid-template-columns': 'repeat(auto-fit, minmax(min(100%, 340px), 1fr))'},
    ),
    css('.experience').styles(
      border: Border.only(
        bottom: BorderSide(style: .solid, color: Palette.borderRule, width: 1.px),
      ),
    ),
    css('.content-notice').styles(
      padding: .symmetric(vertical: 12.px, horizontal: Layout.gutter),
      color: Palette.textMuted,
      fontSize: 14.px,
    ),
  ];
}

class _HomePageState extends State<HomePage> {
  late final AppLocale _locale;
  late final http.Client _client;
  PortfolioContent? _content;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _locale = component.localeCode == AppLocale.ar.code ? AppLocale.ar : AppLocale.en;
    _client = http.Client();
    unawaited(_loadContent());
  }

  Future<void> _loadContent() async {
    try {
      final content = await PortfolioRepository.fromEnvironment(client: _client).load(_locale);
      if (!mounted) return;
      setState(() => _content = content);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final content = _content;
    if (content == null) {
      final message = _loadError == null ? Strings.of(_locale).contentLoading : Strings.of(_locale).contentLoadFailed;
      return main_([
        div(classes: 'content-notice container', attributes: {'role': 'status'}, [Component.text(message)]),
      ]);
    }
    return _HomePageBody(locale: _locale, content: content);
  }
}

class _HomePageBody extends StatelessComponent {
  const _HomePageBody({required this.locale, required this.content});

  final AppLocale locale;
  final PortfolioContent content;

  @override
  Component build(BuildContext context) {
    final s = Strings.of(locale);
    return Component.fragment([
      SiteHeader(locale: locale, profile: content.profile),
      main_([
        Hero(locale: locale, profile: content.profile),
        StatsBar(stats: content.stats),
        _section(
          id: 'work',
          index: '01',
          title: s.workTitle,
          subtitle: s.workSubtitle,
          gridClass: 'grid grid--projects',
          children: [
            for (final project in content.projects)
              ProjectCard(project: project.project, screenshotUrls: project.screenshotUrls, locale: locale),
          ],
        ),
        _section(
          id: 'open-source',
          index: '02',
          title: s.openSourceTitle,
          subtitle: s.openSourceSubtitle,
          gridClass: 'grid grid--packages',
          children: [for (final package in content.packages) PackageCard(package: package)],
        ),
        section(
          id: 'experience',
          classes: 'section',
          attributes: {'aria-labelledby': 'experience-heading'},
          [
            div(classes: 'container', [
              SectionHeading(id: 'experience-heading', index: '03', title: s.experienceTitle),
              div(classes: 'experience', [
                for (final job in content.jobs) ExperienceItem.job(job: job),
                ExperienceItem.education(education: content.education),
              ]),
            ]),
          ],
        ),
        _section(
          id: 'skills',
          index: '04',
          title: s.skillsTitle,
          gridClass: 'grid grid--skills',
          children: [for (final group in content.skillGroups) SkillGroupCard(group: group)],
        ),
        Contact(locale: locale, profile: content.profile),
      ]),
      SiteFooter(profile: content.profile),
      BackToTop(locale: locale),
    ]);
  }

  Component _section({
    required String id,
    required String index,
    required String title,
    required String gridClass,
    required List<Component> children,
    String? subtitle,
  }) {
    return section(
      id: id,
      classes: 'section',
      attributes: {'aria-labelledby': '$id-heading'},
      [
        div(classes: 'container', [
          SectionHeading(id: '$id-heading', index: index, title: title, subtitle: subtitle),
          div(classes: gridClass, children),
        ]),
      ],
    );
  }
}
