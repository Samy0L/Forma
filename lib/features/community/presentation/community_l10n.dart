import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/community.dart';

/// „08:12”.
String chatTime(AppLocalizations l10n, DateTime moment) => DateFormat.Hm(l10n.localeName).format(moment);

/// „Cluj-Napoca”; în București, „București · Sectorul 3”.
String zoneName(AppLocalizations l10n, CommunityZone zone) {
  final district = zone.district;
  return district == null ? zone.city : l10n.communityZoneName(zone.city, district);
}

/// Numele pastilei: grupul zonei poartă numele ei („Cluj-Napoca”, „Sectorul 3”).
String groupName(AppLocalizations l10n, CommunityZone zone, CommunityGroup group) => switch (group.kind) {
  GroupKind.general => zone.name,
  GroupKind.beginners => l10n.communityGroupBeginners,
  GroupKind.home => l10n.communityGroupHome,
};

/// „Mara a terminat Corp întreg A” / „Ai terminat Corp întreg A”.
String activityTitle(AppLocalizations l10n, ActivityPost post) => post.mine
    ? l10n.communityYouFinished(post.workoutTitle)
    : l10n.communityFinished(post.author.firstName, post.workoutTitle);

/// „6 exerciții · 2 recorduri noi”; fără recorduri, doar exercițiile.
String activitySubtitle(AppLocalizations l10n, {required int exercises, required int records}) =>
    [l10n.communityExerciseCount(exercises), if (records > 0) l10n.communityRecordCount(records)].join(' · ');

/// De ce n-a plecat mesajul (sub bara de scriere).
String sendFailureText(AppLocalizations l10n, ChatSendException e) => switch (e.failure) {
  ChatSendFailure.rateLimited => switch (e.retryAt) {
    final at? => l10n.communitySendRateLimited(chatTime(l10n, at)),
    null => l10n.communitySendRejected,
  },
  ChatSendFailure.linksNotAllowed => l10n.communitySendLinks,
  ChatSendFailure.duplicate => l10n.communitySendDuplicate,
  ChatSendFailure.network => l10n.communitySendNetwork,
  ChatSendFailure.rejected => l10n.communitySendRejected,
};

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.spam => l10n.communityReportSpam,
  ReportReason.harassment => l10n.communityReportHarassment,
  ReportReason.inappropriate => l10n.communityReportInappropriate,
  ReportReason.dangerousAdvice => l10n.communityReportDangerous,
  ReportReason.other => l10n.communityReportOther,
};

/// Regulile grupului, în ordinea din foaie.
List<String> communityRules(AppLocalizations l10n) => [
  l10n.communityRuleRespect,
  l10n.communityRuleNoSpam,
  l10n.communityRulePrivacy,
  l10n.communityRuleHealth,
  l10n.communityRuleReport,
];

/// „128 de membri”; null (zonele mici, fără numărul exact de la server): „sub 10 membri”.
String memberCount(AppLocalizations l10n, int? members) => members == null
    ? l10n.communityMembersUnder(CommunityZone.fewMembers)
    : l10n.communityMemberCount(members);

/// „Cluj · 128 membri · zonă aproximativă” (sub comutator, cu două comunități).
String zoneMeta(AppLocalizations l10n, CommunityZone zone) {
  final county = zone.county;
  final members = memberCount(l10n, zone.members);
  return county == null || county.isEmpty
      ? l10n.communityZoneMetaNoCounty(members)
      : l10n.communityZoneMeta(county, members);
}
