import 'package:portfolio/data/models/job.dart';
import 'package:portfolio/data/models/package.dart';
import 'package:portfolio/data/models/project.dart';
import 'package:portfolio/data/models/skill_group.dart';
import 'package:portfolio/data/models/stat.dart';

class PortfolioContent {
  const PortfolioContent({
    required this.profile,
    required this.stats,
    required this.projects,
    required this.packages,
    required this.jobs,
    required this.education,
    required this.skillGroups,
  });

  final PortfolioProfile profile;
  final List<Stat> stats;
  final List<PortfolioProject> projects;
  final List<Package> packages;
  final List<Job> jobs;
  final Education education;
  final List<SkillGroup> skillGroups;
}

class PortfolioProfile {
  const PortfolioProfile({
    required this.monogram,
    required this.name,
    required this.bio,
    required this.heroAccent,
    required this.heroRest,
    required this.photoAlt,
    required this.footerCopyright,
    required this.profileImageUrl,
    required this.cvUrl,
    required this.email,
    required this.phoneDisplay,
    required this.phoneUrl,
    required this.linkedinUrl,
    required this.linkedinHandle,
    required this.githubUrl,
  });

  final String monogram;
  final String name;
  final String bio;
  final String heroAccent;
  final String heroRest;
  final String photoAlt;
  final String footerCopyright;
  final String profileImageUrl;
  final String cvUrl;
  final String email;
  final String phoneDisplay;
  final String phoneUrl;
  final String linkedinUrl;
  final String linkedinHandle;
  final String githubUrl;

  String get emailUrl => 'mailto:$email';
}

class PortfolioProject {
  const PortfolioProject({required this.project, required this.screenshotUrls});

  final Project project;
  final List<String> screenshotUrls;
}
