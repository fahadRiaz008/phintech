import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'animated_widgets.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

import 'glass_polish.dart' show compactMobile;

/// One hadith: Arabic text, Urdu translation and source.
class Hadith {
  final String arabic;
  final String urdu;
  final String source;

  const Hadith(this.arabic, this.urdu, this.source);
}

/// Thirty short, well-known ahadith (education, character,
/// prayer, kindness) shown one per day on the dashboards.
const List<Hadith> kDailyAhadith = [
  Hadith(
    'طَلَبُ الْعِلْمِ فَرِيضَةٌ عَلَى كُلِّ مُسْلِمٍ',
    'علم حاصل کرنا ہر مسلمان پر فرض ہے',
    'ابن ماجہ',
  ),
  Hadith(
    'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ',
    'اعمال کا دارومدار نیتوں پر ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
    'تم میں بہترین وہ ہے جو قرآن سیکھے اور سکھائے',
    'صحیح بخاری',
  ),
  Hadith(
    'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ طَرِيقًا إِلَى الْجَنَّةِ',
    'جو علم کی تلاش میں راستہ چلے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے',
    'صحیح مسلم',
  ),
  Hadith(
    'الطُّهُورُ شَطْرُ الْإِيمَانِ',
    'پاکیزگی ایمان کا نصف حصہ ہے',
    'صحیح مسلم',
  ),
  Hadith(
    'الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ',
    'مسلمان وہ ہے جس کی زبان اور ہاتھ سے دوسرے مسلمان محفوظ رہیں',
    'صحیح بخاری',
  ),
  Hadith(
    'لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
    'تم میں سے کوئی مومن نہیں ہو سکتا جب تک اپنے بھائی کے لیے وہی پسند نہ کرے جو اپنے لیے پسند کرتا ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'إِنَّ اللَّهَ يُحِبُّ إِذَا عَمِلَ أَحَدُكُمْ عَمَلًا أَنْ يُتْقِنَهُ',
    'اللہ پسند کرتا ہے کہ جب تم میں سے کوئی کام کرے تو اسے عمدگی سے کرے',
    'بیہقی',
  ),
  Hadith('الدِّينُ النَّصِيحَةُ', 'دین خیر خواہی کا نام ہے', 'صحیح مسلم'),
  Hadith(
    'مَنْ غَدَا إِلَى الْمَسْجِدِ أَوْ رَاحَ أَعَدَّ اللَّهُ لَهُ فِي الْجَنَّةِ نُزُلًا',
    'جو صبح یا شام مسجد جائے، اللہ جنت میں اس کی مہمانی تیار کرتا ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
    'اللہ کو سب سے پسند عمل وہ ہے جو ہمیشہ کیا جائے خواہ تھوڑا ہو',
    'صحیح بخاری',
  ),
  Hadith(
    'الْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ',
    'اچھی بات کہنا بھی صدقہ ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'إِنَّمَا بُعِثْتُ لِأُتَمِّمَ مَكَارِمَ الْأَخْلَاقِ',
    'میں اخلاق کی خوبیوں کو مکمل کرنے کے لیے بھیجا گیا ہوں',
    'مسند احمد',
  ),
  Hadith(
    'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
    'جو اللہ اور آخرت کے دن پر ایمان رکھتا ہے وہ اچھی بات کہے یا خاموش رہے',
    'صحیح بخاری',
  ),
  Hadith('الصَّلَاةُ عِمَادُ الدِّينِ', 'نماز دین کا ستون ہے', 'بیہقی'),
  Hadith(
    'بَلِّغُوا عَنِّي وَلَوْ آيَةً',
    'میری طرف سے پہنچا دو خواہ ایک ہی آیت ہو',
    'صحیح بخاری',
  ),
  Hadith(
    'مَنْ يَسَّرَ عَلَى مُعْسِرٍ يَسَّرَ اللَّهُ عَلَيْهِ فِي الدُّنْيَا وَالْآخِرَةِ',
    'جو کسی تنگ دست پر آسانی کرے، اللہ دنیا و آخرت میں اس پر آسانی کرے گا',
    'صحیح مسلم',
  ),
  Hadith(
    'إِنَّ اللَّهَ رَفِيقٌ يُحِبُّ الرِّفْقَ فِي الْأَمْرِ كُلِّهِ',
    'اللہ نرمی والا ہے اور ہر کام میں نرمی کو پسند کرتا ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'الْمَرْءُ مَعَ مَنْ أَحَبَّ',
    'آدمی اسی کے ساتھ ہوگا جس سے وہ محبت کرتا ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'لَا تَحَاسَدُوا وَلَا تَبَاغَضُوا وَكُونُوا عِبَادَ اللَّهِ إِخْوَانًا',
    'حسد نہ کرو، بغض نہ رکھو، اور اللہ کے بندے بھائی بھائی بن کر رہو',
    'صحیح مسلم',
  ),
  Hadith(
    'أَفْشُوا السَّلَامَ بَيْنَكُمْ',
    'آپس میں سلام کو عام کرو',
    'صحیح مسلم',
  ),
  Hadith(
    'مَنْ صَلَّى الْبَرْدَيْنِ دَخَلَ الْجَنَّةَ',
    'جس نے فجر اور عصر کی نماز پڑھی وہ جنت میں داخل ہوگا',
    'صحیح بخاری',
  ),
  Hadith(
    'مَنْ خَرَجَ فِي طَلَبِ الْعِلْمِ فَهُوَ فِي سَبِيلِ اللَّهِ حَتَّى يَرْجِعَ',
    'جو علم کی تلاش میں نکلے وہ واپسی تک اللہ کے راستے میں ہے',
    'ترمذی',
  ),
  Hadith(
    'إِنَّ أَحَبَّكُمْ إِلَيَّ وَأَقْرَبَكُمْ مِنِّي مَجْلِسًا يَوْمَ الْقِيَامَةِ أَحَاسِنُكُمْ أَخْلَاقًا',
    'قیامت کے دن میرے سب سے قریب وہ ہوگا جس کے اخلاق سب سے اچھے ہوں گے',
    'ترمذی',
  ),
  Hadith(
    'لَا ضَرَرَ وَلَا ضِرَارَ',
    'نہ نقصان پہنچاؤ اور نہ نقصان اٹھاؤ',
    'ابن ماجہ',
  ),
  Hadith(
    'الْيَدُ الْعُلْيَا خَيْرٌ مِنَ الْيَدِ السُّفْلَى',
    'اوپر والا ہاتھ (دینے والا) نیچے والے ہاتھ (لینے والے) سے بہتر ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'مَنْ لَمْ يَشْكُرِ النَّاسَ لَمْ يَشْكُرِ اللَّهَ',
    'جس نے لوگوں کا شکریہ ادا نہ کیا اس نے اللہ کا شکر بھی ادا نہ کیا',
    'ترمذی',
  ),
  Hadith(
    'الصِّدْقُ يَهْدِي إِلَى الْبِرِّ',
    'سچائی نیکی کی طرف رہنمائی کرتی ہے',
    'صحیح بخاری',
  ),
  Hadith(
    'نِعْمَتَانِ مَغْبُونٌ فِيهِمَا كَثِيرٌ مِنَ النَّاسِ: الصِّحَّةُ وَالْفَرَاغُ',
    'دو نعمتیں ایسی ہیں جن میں بہت سے لوگ خسارے میں ہیں: صحت اور فراغت',
    'صحیح بخاری',
  ),
  Hadith(
    'أَكْمَلُ الْمُؤْمِنِينَ إِيمَانًا أَحْسَنُهُمْ خُلُقًا',
    'مومنوں میں کامل ایمان والا وہ ہے جس کے اخلاق سب سے اچھے ہوں',
    'ترمذی',
  ),
];

/// Today's hadith — rotates daily through [kDailyAhadith].
Hadith hadithOfTheDay([DateTime? date]) {
  final now = date ?? DateTime.now();
  final dayOfYear = now.difference(DateTime(now.year)).inDays;
  return kDailyAhadith[dayOfYear % kDailyAhadith.length];
}

/// Elegant hadith strip for the dashboard welcome banner:
/// a fine gold divider, the Arabic in Amiri calligraphy, the
/// Urdu translation in Nastaliq, and the source — fading in.
class DailyHadithStrip extends StatelessWidget {
  const DailyHadithStrip({super.key});

  static const _gold = Color(0xFFFFE3A3);

  @override
  Widget build(BuildContext context) {
    final hadith = hadithOfTheDay();
    return FadeSlideIn(
      delay: const Duration(milliseconds: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.0),
                        _gold.withOpacity(0.75),
                      ],
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.auto_awesome_rounded, color: _gold, size: 13),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _gold.withOpacity(0.75),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            hadith.arabic,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.amiri(
              color: _gold,
              fontSize: 19,
              height: 1.55,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            hadith.urdu,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.notoNastaliqUrdu(
              color: Colors.white.withOpacity(0.95),
              fontSize: 12,
              height: 1.9,
            ),
          ),
          Text(
            '— ${hadith.source}',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoNastaliqUrdu(
              color: Colors.white.withOpacity(0.70),
              fontSize: 10,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

/// One small glass stat pill shown in the banner corner.
class BannerStat {
  final IconData icon;
  final String label;

  const BannerStat(this.icon, this.label);
}

/// The dashboard welcome banner, rebuilt around the daily hadith:
/// the whole card is the hadith, centred in gold calligraphy with
/// the Urdu translation beneath, over a slowly flowing "liquid"
/// gradient with drifting glass orbs. The school logo sits in
/// one top corner and live count pills in the other.
class HadithBannerCard extends StatefulWidget {
  final List<BannerStat> stats;

  /// Overrides today's hadith (used by tests).
  final Hadith? hadith;

  const HadithBannerCard({super.key, required this.stats, this.hadith});

  @override
  State<HadithBannerCard> createState() => _HadithBannerCardState();
}

class _HadithBannerCardState extends State<HadithBannerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flow;

  @override
  void initState() {
    super.initState();
    _flow = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  static const _gold = Color(0xFFFFE3A3);

  @override
  Widget build(BuildContext context) {
    // Mobile (<600): no count/date pills, smaller logo, tighter
    // padding — the hadith gets the full card. >=600 unchanged.
    final compact = compactMobile(context);
    final hadith = widget.hadith ?? hadithOfTheDay();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        // Hairline in dark mode so the deep teal card separates
        // from the page background; light mode unchanged.
        border: AppColors.dark
            ? Border.all(color: Colors.white.withOpacity(0.10))
            : null,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E7C86).withOpacity(0.32),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: AnimatedBuilder(
          animation: _flow,
          builder: (context, child) {
            final t = 0.5 + 0.5 * math.sin(_flow.value * 2 * math.pi);
            // Liquid gradient: deep teal flowing into teal
            // and blue-teal, slowly breathing back and forth.
            final topLeft = Color.lerp(
              const Color(0xFF155E75),
              const Color(0xFF0E7C86),
              t,
            )!;
            final bottomRight = Color.lerp(
              const Color(0xFF0B6E7A),
              const Color(0xFF0369A1),
              t,
            )!;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1 + t * 0.8, -1),
                  end: Alignment(1, 1 - t * 0.8),
                  colors: [topLeft, bottomRight],
                ),
              ),
              child: child,
            );
          },
          child: Stack(
            children: [
              // Drifting glass orbs
              Positioned(
                top: -55,
                right: -25,
                child: GentleFloat(child: _orb(150, 0.10)),
              ),
              Positioned(
                bottom: -70,
                left: -35,
                child: GentleFloat(child: _orb(170, 0.08)),
              ),
              Positioned(
                top: 60,
                left: -50,
                child: GentleFloat(child: _orb(110, 0.06)),
              ),
              // Embedded side designs so wide (web) cards never
              // look empty at the edges: drifting calligraphy
              // watermarks, rings and star dots.
              const Positioned.fill(
                child: RepaintBoundary(child: _BannerSideDesigns()),
              ),
              // Short cards (landscape phone, short window): the
              // logo/padding shrink and the count pills drop out
              // (same as mobile) so the column never overflows
              // and the hadith keeps the space. Normal heights
              // render exactly as before.
              LayoutBuilder(
                builder: (context, cardConstraints) {
                  final short = cardConstraints.maxHeight < 150;
                  final veryShort = cardConstraints.maxHeight < 105;
                  final logoSize = veryShort
                      ? 32.0
                      : (short ? 38.0 : (compact ? 44.0 : 52.0));
                  return Padding(
                    padding: veryShort
                        ? const EdgeInsets.fromLTRB(10, 8, 10, 8)
                        : short
                        ? const EdgeInsets.fromLTRB(12, 10, 12, 10)
                        : compact
                        ? const EdgeInsets.fromLTRB(14, 12, 14, 12)
                        : const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      children: [
                        // Corners: logo one side, live counts the other
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GentleFloat(
                              child: Container(
                                width: logoSize,
                                height: logoSize,
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.18),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/phintech_logo.jpeg',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.school_rounded,
                                        color: const Color(0xFF0E7C86),
                                        size: compact ? 24 : 28,
                                      ),
                                ),
                              ),
                            ),
                            if (!compact && !short) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final stat in widget.stats)
                                      _statPill(stat),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        // The hadith, centred
                        Expanded(
                          child: Center(
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 120),
                              child: LayoutBuilder(
                                builder: (context, constraints) => FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: SizedBox(
                                    width: constraints.maxWidth,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.14,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: _gold.withOpacity(0.45),
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.auto_awesome_rounded,
                                                color: _gold,
                                                size: 12,
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Lesson of the Day',
                                                style: TextStyle(
                                                  color: _gold,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 1.2,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        ShaderMask(
                                          shaderCallback: (bounds) =>
                                              const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Color(0xFFFFF6D8),
                                                  Color(0xFFFFE3A3),
                                                  Color(0xFFF5C15D),
                                                  Color(0xFFE8A33D),
                                                ],
                                              ).createShader(bounds),
                                          child: Text(
                                            hadith.arabic,
                                            textAlign: TextAlign.center,
                                            textDirection: TextDirection.rtl,
                                            style: GoogleFonts.amiri(
                                              color: Colors.white,
                                              fontSize: 25,
                                              height: 1.6,
                                              fontWeight: FontWeight.w700,
                                              shadows: [
                                                Shadow(
                                                  color: Colors.black
                                                      .withOpacity(0.18),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          hadith.urdu,
                                          textAlign: TextAlign.center,
                                          textDirection: TextDirection.rtl,
                                          style: GoogleFonts.notoNastaliqUrdu(
                                            color: Colors.white.withOpacity(
                                              0.96,
                                            ),
                                            fontSize: 13,
                                            height: 2.0,
                                          ),
                                        ),
                                        Text(
                                          '— ${hadith.source}',
                                          textAlign: TextAlign.center,
                                          textDirection: TextDirection.rtl,
                                          style: GoogleFonts.notoNastaliqUrdu(
                                            color: _gold.withOpacity(0.85),
                                            fontSize: 10.5,
                                            height: 1.8,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orb(double size, double opacity) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
        border: Border.all(color: Colors.white.withOpacity(opacity + 0.05)),
      ),
    );
  }

  Widget _statPill(BannerStat stat) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stat.icon, color: Colors.white, size: 12),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              stat.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Decorative embedded designs for the hadith banner sides:
/// large translucent Arabic calligraphy words (ilm, noor, kitaab,
/// hikmah), concentric rings and twinkling star dots. Richer on
/// wide web cards, subtle on mobile.
///
/// Smoothness: each piece is painted ONCE and moved with a
/// compositor Transform (no relayout/repaint per frame), wrapped
/// in a RepaintBoundary, drifting on sine paths.
class _BannerSideDesigns extends StatelessWidget {
  const _BannerSideDesigns();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 700;
        return Stack(
          children: [
            Positioned(
              left: wide ? 26 : -18,
              bottom: -14,
              child: _Drift(
                phase: 0.0,
                child: _watermark('عِلْم', wide ? 92 : 64, 0.13),
              ),
            ),
            Positioned(
              right: wide ? 30 : -14,
              top: 30,
              child: _Drift(
                phase: 0.35,
                child: _watermark('نُور', wide ? 84 : 58, 0.12),
              ),
            ),
            if (wide) ...[
              Positioned(
                left: 150,
                top: 14,
                child: _Drift(
                  phase: 0.55,
                  child: _watermark('كِتَاب', 54, 0.09),
                ),
              ),
              Positioned(
                right: 158,
                bottom: 4,
                child: _Drift(
                  phase: 0.8,
                  child: _watermark('حِكْمَة', 50, 0.09),
                ),
              ),
              Positioned(
                left: 108,
                bottom: 24,
                child: _Drift(phase: 0.2, child: _rings(74)),
              ),
              Positioned(
                right: 104,
                top: 20,
                child: _Drift(phase: 0.65, child: _rings(64)),
              ),
            ],
            for (final dot in _dots(wide))
              Positioned(
                left: dot.fromRight ? null : dot.dx,
                right: dot.fromRight ? dot.dx : null,
                top: dot.dy,
                child: _Drift(
                  phase: dot.phase,
                  twinkle: true,
                  child: Icon(
                    Icons.star_rounded,
                    size: dot.size,
                    color: const Color(0xFFFFE3A3),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _watermark(String word, double size, double opacity) {
    return Text(
      word,
      textDirection: TextDirection.rtl,
      style: GoogleFonts.amiri(
        color: Colors.white.withOpacity(opacity),
        fontSize: size,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _rings(double size) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Center(
        child: Container(
          height: size * 0.62,
          width: size * 0.62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFFFE3A3).withOpacity(0.18),
            ),
          ),
          child: Center(
            child: Container(
              height: size * 0.28,
              width: size * 0.28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<({double dx, double dy, double size, bool fromRight, double phase})>
  _dots(bool wide) {
    const base = [
      (dx: 18.0, dy: 96.0, size: 11.0, fromRight: false, phase: 0.1),
      (dx: 22.0, dy: 150.0, size: 8.0, fromRight: true, phase: 0.45),
      (dx: 30.0, dy: 200.0, size: 9.0, fromRight: false, phase: 0.7),
    ];
    if (!wide) return base;
    return const [
      (dx: 18.0, dy: 96.0, size: 12.0, fromRight: false, phase: 0.05),
      (dx: 120.0, dy: 60.0, size: 9.0, fromRight: false, phase: 0.3),
      (dx: 210.0, dy: 150.0, size: 10.0, fromRight: false, phase: 0.55),
      (dx: 70.0, dy: 210.0, size: 9.0, fromRight: false, phase: 0.8),
      (dx: 260.0, dy: 40.0, size: 8.0, fromRight: false, phase: 0.15),
      (dx: 18.0, dy: 110.0, size: 11.0, fromRight: true, phase: 0.4),
      (dx: 130.0, dy: 190.0, size: 9.0, fromRight: true, phase: 0.65),
      (dx: 220.0, dy: 70.0, size: 10.0, fromRight: true, phase: 0.9),
      (dx: 80.0, dy: 30.0, size: 8.0, fromRight: true, phase: 0.25),
      (dx: 270.0, dy: 170.0, size: 9.0, fromRight: true, phase: 0.5),
    ];
  }
}

/// Moves a pre-painted child on a slow sine path using only a
/// compositor Transform — the child itself never rebuilds or
/// repaints, so the drift stays perfectly smooth.
class _Drift extends StatefulWidget {
  final Widget child;
  final double phase;
  final bool twinkle;

  const _Drift({
    required this.child,
    required this.phase,
    this.twinkle = false,
  });

  @override
  State<_Drift> createState() => _DriftState();
}

class _DriftState extends State<_Drift> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final angle = (_controller.value + widget.phase) * 2 * math.pi;
          final dx = math.sin(angle) * 7;
          final dy = math.cos(angle) * 9;
          Widget result = Transform.translate(
            offset: Offset(dx, dy),
            child: child,
          );
          if (widget.twinkle) {
            result = Opacity(
              opacity: 0.30 + 0.35 * (0.5 + 0.5 * math.sin(angle * 2)),
              child: result,
            );
          }
          return result;
        },
      ),
    );
  }
}

/// Today's date like "Sun, 13 Dec 2026" for banner pills.
String todayDateLabel([DateTime? date]) {
  final now = date ?? DateTime.now();
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${days[now.weekday - 1]}, ${now.day} '
      '${months[now.month - 1]} ${now.year}';
}
