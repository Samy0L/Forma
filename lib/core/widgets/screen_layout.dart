import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icon_button.dart';

/// Scheletul ecranelor fără tab bar (onboarding, Plan): fundalul paletei, `SafeArea`,
/// conținut care derulează pe ecrane mici și acțiunile jos.
///
/// Acțiunile ([footer]) stau la baza ecranului când conținutul încape (ca `margin-top:auto`
/// din design) și urmează după conținut când nu încape.
class ScreenLayout extends StatelessWidget {
  const ScreenLayout({
    super.key,
    required this.children,
    this.footer,
    this.horizontalPadding = AppSpacing.pageOnboarding,
    this.topPadding = AppSpacing.s8,
    this.footerGap = AppSpacing.s16,
    this.controller,
  });

  final List<Widget> children;
  final Widget? footer;

  /// 24 în onboarding, 20 în Forță și Plan (ca în design).
  final double horizontalPadding;

  /// Sub zona de sus a sistemului. În design zona de sus are 56, din care ~47 sunt bara de stare.
  final double topPadding;

  /// Spațiul minim dintre conținut și [footer].
  final double footerGap;

  /// Pentru ecranele care derulează singure (Azi: până la „Anulează” după „Sari peste”).
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final h = horizontalPadding;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: p.background,
        child: SafeArea(
          minimum: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: CustomScrollView(
            controller: controller,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(h, topPadding, h, 0),
                sliver: SliverList.list(children: children),
              ),
              if (footer != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(h, footerGap, h, 0),
                    // Coloana exterioară împinge acțiunile jos chiar dacă [footer] e o coloană
                    // care s-ar întinde pe toată înălțimea.
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [footer!],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Antet cu „Înapoi”, titlu centrat 15/600 și o acțiune opțională la dreapta
/// (Echipament „Echipamentul tău”, Plan „Planul tău”).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.backLabel,
    this.trailing,
  });

  final String title;

  /// `false` în ecranele din taburi: locul butonului rămâne gol, ca titlul să stea centrat.
  final bool showBack;

  /// Implicit: `Navigator.maybePop`.
  final VoidCallback? onBack;

  /// Implicit: „Înapoi”.
  final String? backLabel;

  /// Ex. butonul „Generează alt plan”. Fără el, locul rămâne gol ca titlul să stea centrat.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBack)
          AppBackButton(onPressed: onBack, semanticLabel: backLabel)
        else
          const SizedBox(width: AppSizes.control),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyStrong.withColor(context.palette.text),
            ),
          ),
        ),
        trailing ?? const SizedBox(width: AppSizes.control),
      ],
    );
  }
}

/// Titlul de ecran (Archivo 38, MAJUSCULE) cu paragraful de sub el (15/22 `ink2`, la 6 px).
class ScreenTitle extends StatelessWidget {
  const ScreenTitle({super.key, required this.title, this.lead, this.badge});

  final String title;
  final String? lead;

  /// Element lângă titlu, la 10 px (ex. pastila „Opțional” din Poze).
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final heading = Semantics(
      header: true,
      child: Text(title.toUpperCase(), style: AppTypography.displayScreen.withColor(p.text)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (badge == null)
          heading
        else
          Wrap(
            spacing: AppSpacing.s10,
            runSpacing: AppSpacing.s6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [heading, badge!],
          ),
        if (lead != null) ...[
          const SizedBox(height: AppSpacing.s6),
          Text(lead!, style: AppTypography.body.withColor(p.text2)),
        ],
      ],
    );
  }
}

/// Eticheta unei secțiuni: 13/600, MAJUSCULE, ls 0.06em, `ink3`
/// („Cât de des te-ai antrenat până acum”).
///
/// Pentru cititorul de ecran: titlu de secțiune (navigare pe titluri), citit cu literele lui, nu cu
/// majusculele afișate. [semantics] `false` când grupul de sub el are deja aceeași etichetă (altfel
/// s-ar citi de două ori).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.semantics = true});

  final String text;
  final bool semantics;

  @override
  Widget build(BuildContext context) {
    final label = Text(text.toUpperCase(), style: AppTypography.eyebrow.withColor(context.palette.text3));
    if (!semantics) return ExcludeSemantics(child: label);
    return Semantics(header: true, label: text, excludeSemantics: true, child: label);
  }
}
