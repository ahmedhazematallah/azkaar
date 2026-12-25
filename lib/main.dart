import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:ui';
import 'data/azkar_data.dart' as data;
import 'data/azkar_data.dart' show Zikr;
import 'data/progress.dart';

void main() {
  runApp(const ScrollAzkaarApp());
}

class ScrollAzkaarApp extends StatelessWidget {
  const ScrollAzkaarApp({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scroll Azkaar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF064D3B),
          brightness: Brightness.dark,
        ),
      ),
      home: AzkarFeedPage(now: now),
    );
  }
}

enum AzkarFont {
  naskh('Noto Naskh Arabic', 2.0),
  kufi('Noto Kufi Arabic', 2.15);

  const AzkarFont(this.family, this.lineHeight);

  final String family;
  final double lineHeight;
}

class AzkarFeedPage extends StatefulWidget {
  const AzkarFeedPage({super.key, this.now = DateTime.now});

  /// The clock, replaceable in tests.
  final DateTime Function() now;

  @override
  State<AzkarFeedPage> createState() => _AzkarFeedPageState();
}

class _AzkarFeedPageState extends State<AzkarFeedPage>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  AzkarFont _font = AzkarFont.naskh;
  double _baseFontSize = 26.0;
  bool _showCounter = false; // Default OFF as requested
  String _language = 'Arabic';
  late bool _isMorning;
  
  late AzkarProgress _saved;
  bool _isLoaded = false;
  ListProgress get _progress => _isMorning ? _saved.morning : _saved.evening;

  bool _isScrollingToStart = false;
  int _resetVersion = 0;
  bool _showTextSizeButtons = false;

  List<Zikr> get _filteredAzkar {
    return data.azkarList.where((z) {
      if (z.timeOfDay == data.TimeOfDay.both) return true;
      if (_isMorning && z.timeOfDay == data.TimeOfDay.morning) return true;
      if (!_isMorning && z.timeOfDay == data.TimeOfDay.evening) return true;
      return false;
    }).toList();
  }

  final Map<String, Map<String, String>> _translations = {
    'Arabic': {
      'text_size': 'حجم الخط',
      'smaller_text': 'تصغير الخط',
      'smaller': 'تصغير',
      'larger_text': 'تكبير الخط',
      'larger': 'تكبير',
      'font': 'خط الأذكار',
      'settings': 'الإعدادات',
      'enable_counter': 'تفعيل العداد',
      'counter_desc': 'إذا تم إيقافه، سيتم اعتبار الذكر مكتملاً بمجرد التمرير',
      'language': 'اللغة',
      'back_to_start': 'العودة للبداية',
      'done': 'تم الانتهاء من هذا الذكر',
      'app_title': 'Scroll Azkaar',
      'about': 'حول التطبيق',
      'version': 'الإصدار',
      'about_desc': 'تطبيق أذكار المسلم اليومية',
      'developer': 'المطور',
    },
    'English': {
      'text_size': 'Text size',
      'smaller_text': 'Smaller text',
      'smaller': 'Smaller',
      'larger_text': 'Larger text',
      'larger': 'Larger',
      'font': 'Azkar font',
      'settings': 'Settings',
      'enable_counter': 'Enable Counter',
      'counter_desc': 'If disabled, zikr is marked done by scrolling',
      'language': 'Language',
      'back_to_start': 'Back to Start',
      'done': 'Zikr Completed',
      'app_title': 'Scroll Azkaar',
      'about': 'About',
      'version': 'Version',
      'about_desc': 'Daily Muslim Azkar App',
      'developer': 'Developer',
    },
    'French': {
      'text_size': 'Taille du texte',
      'smaller_text': 'Réduire le texte',
      'smaller': 'Réduire',
      'larger_text': 'Agrandir le texte',
      'larger': 'Agrandir',
      'font': 'Police des invocations',
      'settings': 'Paramètres',
      'enable_counter': 'Activer le compteur',
      'counter_desc': 'Si désactivé, le zikr est marqué comme terminé par défilement',
      'language': 'Langue',
      'back_to_start': 'Retour au début',
      'done': 'Zikr terminé',
      'app_title': 'Scroll Azkaar',
      'about': 'À propos',
      'version': 'Version',
      'about_desc': 'Application quotidienne d\'Azkar musulman',
      'developer': 'Développeur',
    },
    'German': {
      'text_size': 'Textgröße',
      'smaller_text': 'Text verkleinern',
      'smaller': 'Kleiner',
      'larger_text': 'Text vergrößern',
      'larger': 'Größer',
      'font': 'Schriftart der Adhkar',
      'settings': 'Einstellungen',
      'enable_counter': 'Zähler aktivieren',
      'counter_desc': 'Wenn deaktiviert, wird Zikr durch Scrollen als erledigt markiert',
      'language': 'Sprache',
      'back_to_start': 'Zurück zum Anfang',
      'done': 'Zikr abgeschlossen',
      'app_title': 'Scroll Azkaar',
      'about': 'Über',
      'version': 'Version',
      'about_desc': 'Tägliche muslimische Azkar-App',
      'developer': 'Entwickler',
    },
    'Japanese': {
      'text_size': '文字サイズ',
      'smaller_text': '文字を小さくする',
      'smaller': '小さく',
      'larger_text': '文字を大きくする',
      'larger': '大きく',
      'font': 'アズカールのフォント',
      'settings': '設定',
      'enable_counter': 'カウンターを有効にする',
      'counter_desc': '無効な場合、スクロールで完了と見なされます',
      'language': '言語',
      'back_to_start': '最初に戻る',
      'done': '完了しました',
      'app_title': 'Scroll Azkaar',
      'about': 'について',
      'version': 'バージョン',
      'about_desc': '毎日のイスラム教のアズカールアプリ',
      'developer': '開発者',
    },
    'Chinese': {
      'text_size': '文字大小',
      'smaller_text': '缩小文字',
      'smaller': '缩小',
      'larger_text': '放大文字',
      'larger': '放大',
      'font': '祈祷文字体',
      'settings': '设置',
      'enable_counter': '启用计数器',
      'counter_desc': '如果禁用，滑动将被视为完成',
      'language': '语言',
      'back_to_start': '回到开始',
      'done': '已完成',
      'app_title': 'Scroll Azkaar',
      'about': '关于',
      'version': '版本',
      'about_desc': '每日穆斯林阿兹卡尔应用',
      'developer': '开发者',
    },
  };

  @override
  void initState() {
    super.initState();
    final now = widget.now();
    _isMorning = isMorningAt(now);
    _saved = AzkarProgress(periodKey(now));
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
    _pageController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.removeListener(_handleScroll);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _startNewPeriodIfNeeded();
  }

  /// Switches list and starts fresh once morning or evening has changed.
  void _startNewPeriodIfNeeded() {
    final now = widget.now();
    if (periodKey(now) == _saved.period) return;
    setState(() {
      _isMorning = isMorningAt(now);
      _saved = AzkarProgress(periodKey(now));
      _resetVersion++;
    });
    _goToPage(0);
    _saveProgress();
  }

  void _goToPage(int page) {
    if (_pageController.hasClients) _pageController.jumpToPage(page);
  }

  void _handleScroll() {
    if (_isScrollingToStart) return;
    final currentPage = _pageController.page?.round() ?? 0;
    final isNewlyDone = !_showCounter && !_progress.done.contains(currentPage);
    if (currentPage == _progress.page && !isNewlyDone) return;
    setState(() {
      if (currentPage != _progress.page) _showTextSizeButtons = false;
      _progress.page = currentPage;
      if (isNewlyDone) _progress.done.add(currentPage);
    });
    _saveProgress();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final family = prefs.getString('font_family');
    setState(() {
      _font = AzkarFont.values.firstWhere(
        (font) => font.family == family,
        orElse: () => AzkarFont.naskh,
      );
      _baseFontSize = prefs.getDouble('font_size') ?? 26.0;
      _showCounter = prefs.getBool('show_counter') ?? false;
      _language = prefs.getString('language') ?? 'Arabic';
      _saved = AzkarProgress.decode(prefs.getString('progress'), _saved.period);
      _isLoaded = true;
    });
    // Return to where the reader stopped.
    final lastPage = _filteredAzkar.length - 1;
    if (_progress.page > 0) _goToPage(_progress.page.clamp(0, lastPage));
  }

  Future<void> _saveProgress() async {
    if (!_isLoaded) return;
    final progress = _saved.encode();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('progress', progress);
  }

  Future<void> _saveFont(AzkarFont font) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('font_family', font.family);
  }

  Future<void> _saveFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', size);
  }

  Future<void> _saveCounterSetting(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_counter', value);
  }

  Future<void> _saveLanguageSetting(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', value);
  }

  static const double _minFontSize = 18;
  static const double _maxFontSize = 40;

  void _changeFontSize(double change) {
    final size = (_baseFontSize + change).clamp(_minFontSize, _maxFontSize);
    setState(() => _baseFontSize = size);
    _saveFontSize(size);
  }

  void _scrollToStart() {
    setState(() {
      _isScrollingToStart = true;
      _progress.clear();
      _resetVersion++;
    });
    _saveProgress();
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOutExpo,
    ).then((_) {
      if (mounted) {
        setState(() {
          _isScrollingToStart = false;
          // Mark the first page as done if counter is off
          if (!_showCounter) {
            _progress.done.add(0);
          }
        });
        _saveProgress();
      }
    });
  }

  void _markAsDone(int index) {
    setState(() {
      _progress.done.add(index);
    });
    _saveProgress();
  }

  void _incrementCount(int index, int target) {
    final count = (_progress.counts[index] ?? 0) + 1;
    if (count > target) return;
    setState(() {
      _progress.counts[index] = count;
      if (count == target) _progress.done.add(index);
    });
    _saveProgress();
  }

  void _toggleTimeOfDay() {
    setState(() {
      _isMorning = !_isMorning;
      _resetVersion++;
    });
    _goToPage(0);
  }

  String t(String key) => _translations[_language]?[key] ?? key;

  void _openMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.paddingOf(context).bottom),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.8),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const SizedBox(height: 10),
                      ExpansionTile(
                        leading: const Icon(Icons.settings, color: Color(0xFFC5A358)),
                        title: Text(t('settings'), style: TextStyle(fontFamily: _font.family, color: Colors.white, fontSize: 18)),
                        iconColor: const Color(0xFFC5A358),
                        collapsedIconColor: Colors.white70,
                        children: [
                          SwitchListTile(
                            title: Text(t('enable_counter'), style: TextStyle(fontFamily: _font.family, color: Colors.white)),
                            subtitle: Text(t('counter_desc'), style: TextStyle(fontFamily: _font.family, color: Colors.white54, fontSize: 12)),
                            value: _showCounter,
                            activeColor: const Color(0xFFC5A358),
                            onChanged: (val) {
                              setModalState(() => _showCounter = val);
                              setState(() => _showCounter = val);
                              _saveCounterSetting(val);
                              if (!val) {
                                 _markAsDone(_pageController.page?.round() ?? 0);
                              }
                            },
                          ),
                          ListTile(
                            title: Text(t('language'), style: TextStyle(fontFamily: _font.family, color: Colors.white)),
                            trailing: DropdownButton<String>(
                              value: _language,
                              dropdownColor: Colors.black87,
                              underline: Container(),
                              items: _translations.keys.map((String lang) {
                                return DropdownMenuItem<String>(
                                  value: lang,
                                  child: Text(lang, style: const TextStyle(color: Colors.white, fontSize: 14)),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setModalState(() => _language = newValue);
                                  setState(() => _language = newValue);
                                  _saveLanguageSetting(newValue);
                                }
                              },
                            ),
                          ),
                          const Divider(color: Colors.white12),
                          ListTile(
                            leading: const Icon(Icons.font_download_outlined, color: Color(0xFFC5A358)),
                            title: Text(t('font'), style: TextStyle(fontFamily: _font.family)),
                          ),
                          for (final font in AzkarFont.values)
                            RadioListTile<AzkarFont>(
                              value: font,
                              groupValue: _font,
                              activeColor: const Color(0xFFC5A358),
                              title: Text(font.family),
                              subtitle: Text(
                                'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontFamily: font.family,
                                  fontSize: 21,
                                  height: font.lineHeight,
                                  color: Colors.white,
                                ),
                              ),
                              onChanged: (value) {
                                if (value == null || value == _font) return;
                                setState(() => _font = value);
                                setModalState(() {});
                                _saveFont(value);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: const Icon(Icons.info_outline, color: Color(0xFFC5A358)),
                        title: Text(t('about'), style: TextStyle(fontFamily: _font.family, color: Colors.white, fontSize: 18)),
                        onTap: () {
                          Navigator.pop(context);
                          _openAbout();
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAbout() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF064D3B), Color(0xFF0A7D60)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF064D3B).withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mosque_rounded,
                        color: Color(0xFFC5A358),
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      t('app_title'),
                      style: TextStyle(
                        fontFamily: _font.family,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t('about_desc'),
                      style: TextStyle(
                        fontFamily: _font.family,
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${t('version')}: ',
                            style: TextStyle(
                              fontFamily: _font.family,
                              fontSize: 16,
                              color: Colors.white54,
                            ),
                          ),
                          Text(
                            packageInfo.version,
                            style: TextStyle(
                              fontFamily: _font.family,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFC5A358),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        '✕',
                        style: TextStyle(
                          fontFamily: _font.family,
                          fontSize: 20,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _getCompletionPercentage() {
    int total = _filteredAzkar.length;
    int completed = _progress.done.length;
    return total > 0 ? (completed / total) : 0;
  }

  static const double _headerHeight = 66;
  static const double _footerHeight = 64;

  @override
  Widget build(BuildContext context) {
    final completion = _getCompletionPercentage();
    final azkar = _filteredAzkar;
    final safeArea = MediaQuery.paddingOf(context);
    final controlInsets = EdgeInsets.only(
      left: 20 + safeArea.left,
      right: 20 + safeArea.right,
    );

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: azkar.length,
            itemBuilder: (context, index) {
              return AzkarCard(
                key: ValueKey('zikr_${index}_$_resetVersion'),
                zikr: azkar[index],
                font: _font,
                fontSize: _baseFontSize,
                index: index + 1,
                total: azkar.length,
                // Keep the card clear of the title, buttons and system bars.
                margin: safeArea +
                    const EdgeInsets.fromLTRB(24, _headerHeight, 24, _footerHeight),
                showCounter: _showCounter,
                count: _progress.counts[index] ?? 0,
                onIncrement: () => _incrementCount(index, azkar[index].count),
                onScrollToStart: index == azkar.length - 1 ? _scrollToStart : null,
                backToStartLabel: t('back_to_start'),
                doneMessage: t('done'),
                categoryLabel: _isMorning ? 'أذكار الصباح' : 'أذكار المساء',
              );
            },
          ),
          Positioned(
            top: safeArea.top + 8,
            left: 0,
            right: 0,
            child: Padding(
              padding: controlInsets,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _toggleTimeOfDay,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOutCubic,
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: _isMorning
                              ? [const Color(0xFFF5C842), const Color(0xFFE8A317)]
                              : [const Color(0xFF1A237E), const Color(0xFF283593)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _isMorning
                                ? const Color(0xFFF5C842).withOpacity(0.5)
                                : const Color(0xFF1A237E).withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, anim) => RotationTransition(
                          turns: Tween(begin: 0.5, end: 1.0).animate(anim),
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Icon(
                          _isMorning ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                          key: ValueKey(_isMorning),
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ).animate().scale().fadeIn(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SizedBox(
                        height: 50,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            t('app_title'),
                            style: TextStyle(
                              fontFamily: _font.family,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: const [
                                Shadow(
                                  blurRadius: 10.0,
                                  color: Colors.black54,
                                  offset: Offset(2.0, 2.0),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.5, end: 0),
                  ),
                  IconButton(
                    onPressed: _openMenu,
                    icon: const Icon(Icons.menu_rounded, color: Colors.white70, size: 28),
                  ).animate().fadeIn(),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: safeArea.bottom + 8,
            child: Padding(
              padding: controlInsets,
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 15,
                        sections: [
                          PieChartSectionData(
                            color: const Color(0xFFC5A358),
                            value: completion * 100,
                            title: '',
                            radius: 8,
                          ),
                          PieChartSectionData(
                            color: Colors.white12,
                            value: (1 - completion) * 100,
                            title: '',
                            radius: 8,
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 1.seconds).slideX(begin: -1, end: 0),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            if (_showTextSizeButtons) ...[
                              _TextSizeButton(
                                label: t('smaller'),
                                font: _font,
                                tooltip: t('smaller_text'),
                                onPressed: _baseFontSize > _minFontSize
                                    ? () => _changeFontSize(-2)
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              _TextSizeButton(
                                label: t('larger'),
                                font: _font,
                                tooltip: t('larger_text'),
                                onPressed: _baseFontSize < _maxFontSize
                                    ? () => _changeFontSize(2)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                            ],
                            _TextSizeButton(
                              label: 'خط',
                              font: _font,
                              tooltip: t('text_size'),
                              isSelected: _showTextSizeButtons,
                              onPressed: () => setState(
                                () => _showTextSizeButtons = !_showTextSizeButtons,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 1.seconds).slideX(begin: 1, end: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A glass button with a short text label; faded when disabled.
class _TextSizeButton extends StatelessWidget {
  const _TextSizeButton({
    required this.label,
    required this.font,
    required this.tooltip,
    required this.onPressed,
    this.isSelected = false,
  });

  final String label;
  final AzkarFont font;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isSelected;

  static const _gold = Color(0xFFC5A358);

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.square(48),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
          backgroundColor: isSelected ? Colors.white30 : Colors.white12,
          side: BorderSide(color: isSelected ? _gold : Colors.white24),
        ),
        child: Text(
          label,
          semanticsLabel: tooltip,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: font.family,
            fontSize: 16,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: onPressed == null ? Colors.white30 : _gold,
          ),
        ),
      ),
    );
  }
}

class AzkarCard extends StatelessWidget {
  final Zikr zikr;
  final AzkarFont font;
  final double fontSize;
  final int index;
  final int total;
  final EdgeInsets margin;
  final bool showCounter;
  final int count;
  final VoidCallback onIncrement;
  final VoidCallback? onScrollToStart;
  final String backToStartLabel;
  final String doneMessage;
  final String categoryLabel;

  const AzkarCard({
    super.key,
    required this.zikr,
    required this.font,
    required this.fontSize,
    required this.index,
    required this.total,
    required this.margin,
    required this.showCounter,
    required this.count,
    required this.onIncrement,
    this.onScrollToStart,
    required this.backToStartLabel,
    required this.doneMessage,
    required this.categoryLabel,
  });

  /// Keeps lines readable on tablets.
  static const double _maxWidth = 640;

  void _increment(BuildContext context) {
    if (count >= zikr.count) return;
    onIncrement();
    if (count + 1 == zikr.count) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(doneMessage, textAlign: TextAlign.center),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Short and wide (a phone on its side): controls go beside the text.
          final sideBySide = constraints.maxHeight < 360 &&
              constraints.maxWidth > constraints.maxHeight * 1.4;
          final compact = constraints.maxHeight < 520;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: sideBySide ? double.infinity : _maxWidth,
              ),
              child: _buildCard(context, compact: compact, sideBySide: sideBySide),
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
  }

  Widget _buildCard(
    BuildContext context, {
    required bool compact,
    required bool sideBySide,
  }) {
    final radius = BorderRadius.circular(compact ? 24 : 32);
    final description = zikr.description == null
        ? null
        : MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Text(
              zikr.description!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: font.family,
                fontSize: 14,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
          );
    final controls = [
      if (sideBySide && description != null) description,
      if (showCounter) _buildCounter(context, compact ? 76 : 100),
      if (onScrollToStart != null) _buildBackToStart(),
    ];
    final gap = SizedBox(height: compact ? 8 : 20);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 20, vertical: 12)
              : const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (index > 1)
                _buildScrollHint(isTop: true, spacing: compact ? 6 : 16),
              // Labels grow less than the zikr so they never crowd it out.
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: _buildTitleRow(),
              ),
              SizedBox(height: compact ? 4 : 24),
              Flexible(
                child: sideBySide
                    ? Row(
                        children: [
                          Expanded(child: _buildText()),
                          const SizedBox(width: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                spacing: 8,
                                children: controls,
                              ),
                            ),
                          ),
                        ],
                      )
                    : _buildText(),
              ),
              if (!sideBySide && description != null) ...[gap, description],
              if (!sideBySide) ...[
                SizedBox(height: compact ? 0 : 20),
                for (final control in controls) ...[gap, control],
              ],
              if (index < total)
                _buildScrollHint(isTop: false, spacing: compact ? 6 : 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleRow() {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$index / $total',
            style: TextStyle(
              fontFamily: font.family,
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          categoryLabel,
          style: TextStyle(
            fontFamily: font.family,
            color: const Color(0xFFC5A358),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildText() {
    return SingleChildScrollView(
      child: Text(
        zikr.text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: font.family,
          fontSize: fontSize,
          color: Colors.white,
          height: font.lineHeight,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
    );
  }

  Widget _buildCounter(BuildContext context, double size) {
    return GestureDetector(
      onTap: () => _increment(context),
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF064D3B), Color(0xFF0A7D60)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF064D3B).withOpacity(0.5),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '/ ${zikr.count}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate(target: count == zikr.count ? 1 : 0)
     .shimmer(duration: 1200.ms, color: Colors.white24)
     .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 200.ms, curve: Curves.easeOut);
  }

  Widget _buildBackToStart() {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: TextButton.icon(
        onPressed: onScrollToStart,
        icon: const Icon(Icons.keyboard_double_arrow_up, color: Color(0xFFC5A358)),
        label: Text(
          backToStartLabel,
          style: TextStyle(fontFamily: font.family, color: const Color(0xFFC5A358), fontSize: 18),
        ),
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.5, end: 0);
  }

  Widget _buildScrollHint({required bool isTop, required double spacing}) {
    final distance = isTop ? 3.0 : -3.0;
    return Container(
      width: 40,
      height: 4,
      margin: isTop ? EdgeInsets.only(bottom: spacing) : EdgeInsets.only(top: spacing),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(2),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true))
     .moveY(begin: -distance, end: distance, duration: 1200.ms, curve: Curves.easeInOut);
  }
}
