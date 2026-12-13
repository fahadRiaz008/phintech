import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'animated_widgets.dart';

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
  Hadith('طَلَبُ الْعِلْمِ فَرِيضَةٌ عَلَى كُلِّ مُسْلِمٍ',
      'علم حاصل کرنا ہر مسلمان پر فرض ہے', 'ابن ماجہ'),
  Hadith('إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ',
      'اعمال کا دارومدار نیتوں پر ہے', 'صحیح بخاری'),
  Hadith('خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      'تم میں بہترین وہ ہے جو قرآن سیکھے اور سکھائے', 'صحیح بخاری'),
  Hadith(
      'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ طَرِيقًا إِلَى الْجَنَّةِ',
      'جو علم کی تلاش میں راستہ چلے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے',
      'صحیح مسلم'),
  Hadith('الطُّهُورُ شَطْرُ الْإِيمَانِ',
      'پاکیزگی ایمان کا نصف حصہ ہے', 'صحیح مسلم'),
  Hadith('الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ',
      'مسلمان وہ ہے جس کی زبان اور ہاتھ سے دوسرے مسلمان محفوظ رہیں',
      'صحیح بخاری'),
  Hadith(
      'لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      'تم میں سے کوئی مومن نہیں ہو سکتا جب تک اپنے بھائی کے لیے وہی پسند نہ کرے جو اپنے لیے پسند کرتا ہے',
      'صحیح بخاری'),
  Hadith(
      'إِنَّ اللَّهَ يُحِبُّ إِذَا عَمِلَ أَحَدُكُمْ عَمَلًا أَنْ يُتْقِنَهُ',
      'اللہ پسند کرتا ہے کہ جب تم میں سے کوئی کام کرے تو اسے عمدگی سے کرے',
      'بیہقی'),
  Hadith('الدِّينُ النَّصِيحَةُ', 'دین خیر خواہی کا نام ہے', 'صحیح مسلم'),
  Hadith(
      'مَنْ غَدَا إِلَى الْمَسْجِدِ أَوْ رَاحَ أَعَدَّ اللَّهُ لَهُ فِي الْجَنَّةِ نُزُلًا',
      'جو صبح یا شام مسجد جائے، اللہ جنت میں اس کی مہمانی تیار کرتا ہے',
      'صحیح بخاری'),
  Hadith('أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
      'اللہ کو سب سے پسند عمل وہ ہے جو ہمیشہ کیا جائے خواہ تھوڑا ہو',
      'صحیح بخاری'),
  Hadith('الْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ',
      'اچھی بات کہنا بھی صدقہ ہے', 'صحیح بخاری'),
  Hadith('إِنَّمَا بُعِثْتُ لِأُتَمِّمَ مَكَارِمَ الْأَخْلَاقِ',
      'میں اخلاق کی خوبیوں کو مکمل کرنے کے لیے بھیجا گیا ہوں',
      'مسند احمد'),
  Hadith(
      'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      'جو اللہ اور آخرت کے دن پر ایمان رکھتا ہے وہ اچھی بات کہے یا خاموش رہے',
      'صحیح بخاری'),
  Hadith('الصَّلَاةُ عِمَادُ الدِّينِ', 'نماز دین کا ستون ہے', 'بیہقی'),
  Hadith('بَلِّغُوا عَنِّي وَلَوْ آيَةً',
      'میری طرف سے پہنچا دو خواہ ایک ہی آیت ہو', 'صحیح بخاری'),
  Hadith(
      'مَنْ يَسَّرَ عَلَى مُعْسِرٍ يَسَّرَ اللَّهُ عَلَيْهِ فِي الدُّنْيَا وَالْآخِرَةِ',
      'جو کسی تنگ دست پر آسانی کرے، اللہ دنیا و آخرت میں اس پر آسانی کرے گا',
      'صحیح مسلم'),
  Hadith('إِنَّ اللَّهَ رَفِيقٌ يُحِبُّ الرِّفْقَ فِي الْأَمْرِ كُلِّهِ',
      'اللہ نرمی والا ہے اور ہر کام میں نرمی کو پسند کرتا ہے',
      'صحیح بخاری'),
  Hadith('الْمَرْءُ مَعَ مَنْ أَحَبَّ',
      'آدمی اسی کے ساتھ ہوگا جس سے وہ محبت کرتا ہے', 'صحیح بخاری'),
  Hadith(
      'لَا تَحَاسَدُوا وَلَا تَبَاغَضُوا وَكُونُوا عِبَادَ اللَّهِ إِخْوَانًا',
      'حسد نہ کرو، بغض نہ رکھو، اور اللہ کے بندے بھائی بھائی بن کر رہو',
      'صحیح مسلم'),
  Hadith('أَفْشُوا السَّلَامَ بَيْنَكُمْ',
      'آپس میں سلام کو عام کرو', 'صحیح مسلم'),
  Hadith('مَنْ صَلَّى الْبَرْدَيْنِ دَخَلَ الْجَنَّةَ',
      'جس نے فجر اور عصر کی نماز پڑھی وہ جنت میں داخل ہوگا',
      'صحیح بخاری'),
  Hadith(
      'مَنْ خَرَجَ فِي طَلَبِ الْعِلْمِ فَهُوَ فِي سَبِيلِ اللَّهِ حَتَّى يَرْجِعَ',
      'جو علم کی تلاش میں نکلے وہ واپسی تک اللہ کے راستے میں ہے',
      'ترمذی'),
  Hadith(
      'إِنَّ أَحَبَّكُمْ إِلَيَّ وَأَقْرَبَكُمْ مِنِّي مَجْلِسًا يَوْمَ الْقِيَامَةِ أَحَاسِنُكُمْ أَخْلَاقًا',
      'قیامت کے دن میرے سب سے قریب وہ ہوگا جس کے اخلاق سب سے اچھے ہوں گے',
      'ترمذی'),
  Hadith('لَا ضَرَرَ وَلَا ضِرَارَ',
      'نہ نقصان پہنچاؤ اور نہ نقصان اٹھاؤ', 'ابن ماجہ'),
  Hadith('الْيَدُ الْعُلْيَا خَيْرٌ مِنَ الْيَدِ السُّفْلَى',
      'اوپر والا ہاتھ (دینے والا) نیچے والے ہاتھ (لینے والے) سے بہتر ہے',
      'صحیح بخاری'),
  Hadith('مَنْ لَمْ يَشْكُرِ النَّاسَ لَمْ يَشْكُرِ اللَّهَ',
      'جس نے لوگوں کا شکریہ ادا نہ کیا اس نے اللہ کا شکر بھی ادا نہ کیا',
      'ترمذی'),
  Hadith('الصِّدْقُ يَهْدِي إِلَى الْبِرِّ',
      'سچائی نیکی کی طرف رہنمائی کرتی ہے', 'صحیح بخاری'),
  Hadith(
      'نِعْمَتَانِ مَغْبُونٌ فِيهِمَا كَثِيرٌ مِنَ النَّاسِ: الصِّحَّةُ وَالْفَرَاغُ',
      'دو نعمتیں ایسی ہیں جن میں بہت سے لوگ خسارے میں ہیں: صحت اور فراغت',
      'صحیح بخاری'),
  Hadith('أَكْمَلُ الْمُؤْمِنِينَ إِيمَانًا أَحْسَنُهُمْ خُلُقًا',
      'مومنوں میں کامل ایمان والا وہ ہے جس کے اخلاق سب سے اچھے ہوں',
      'ترمذی'),
];

/// Today's hadith — rotates daily through [kDailyAhadith].
Hadith hadithOfTheDay([DateTime? date]) {
  final now = date ?? DateTime.now();
  final dayOfYear =
      now.difference(DateTime(now.year)).inDays;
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
                child: Icon(Icons.auto_awesome_rounded,
                    color: _gold, size: 13),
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
