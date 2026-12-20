import 'dart:async';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_service.dart';
import 'i18n.dart';
import 'theme.dart';
import 'widgets/critters.dart';
import 'widgets/monster.dart';
import 'widgets/pixel.dart';

enum ZxView { login, vault }

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.data, required this.prefs});
  final DataService data;
  final SharedPreferences prefs;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DataService get data => widget.data;

  String _lang = 'tr';
  ZxView _view = ZxView.login;
  bool _disableShake = false;

  Account? _user;
  Report? _report;
  List<VaultFile> _files = [];
  int _revision = 0;

  // Canavar durumu
  String? _speechOverride;
  bool _roaring = false;
  bool _monsterHungry = false;
  int _chomp = 0;
  String _roarMessage = 'monsterHungryRoar';
  int _unfedAttempts = 0;
  Timer? _hungerTimer;
  Timer? _roarTimer;
  Timer? _feedback;

  // Ekran sarsıntısı
  Timer? _shakeTimer;
  Offset _shake = Offset.zero;
  static const _quake = [
    Offset(-5, -3),
    Offset(5, 3),
    Offset(-4, 4),
    Offset(4, -4),
    Offset(-5, 2),
    Offset(5, -2),
    Offset(-3, -4),
    Offset(4, 3),
    Offset(-2, 2),
    Offset.zero,
  ];

  Map<String, String> get t => translations[_lang]!;

  @override
  void initState() {
    super.initState();
    _lang = widget.prefs.getString('zx.language') == 'en' ? 'en' : 'tr';
    _disableShake = widget.prefs.getBool('zx.disableShake') ?? false;
    _refresh();
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _roarTimer?.cancel();
    _feedback?.cancel();
    _shakeTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------- veri
  Future<void> _refresh() async {
    final request = ++_revision;
    try {
      final user = await data.session();
      final report = await data.report();
      final files = user != null ? await data.listFiles() : <VaultFile>[];
      if (request != _revision || !mounted) return;
      setState(() {
        _user = user;
        _report = report;
        _files = files;
      });
    } catch (_) {
      _alert(t['error']!);
    }
  }

  void _alert(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: ZxColors.textDark,
          content: Text(message, style: zx(14, color: ZxColors.btnPrimary)),
        ),
      );
  }

  void _setLanguage(String lang) {
    widget.prefs.setString('zx.language', lang);
    setState(() => _lang = lang);
  }

  void _setDisableShake(bool value) {
    widget.prefs.setBool('zx.disableShake', value);
    setState(() => _disableShake = value);
    if (value) _stopShake();
  }

  // ---------------------------------------------------------------- görünüm
  void _switchView(ZxView view) {
    setState(() => _view = view);
    if (view == ZxView.vault) {
      _startHungerTimer();
    } else {
      _stopHungerTimer();
    }
  }

  Future<void> _login([String? accountId]) async {
    try {
      if (accountId != null) {
        await data.login(accountId);
      } else if (await data.session() == null) {
        final chosen = await _showAccountPicker();
        if (chosen == null) return;
        await data.login(chosen);
      }
      _switchView(ZxView.vault);
      await _refresh();
    } catch (_) {
      _alert(t['error']!);
    }
  }

  Future<void> _logout() async {
    try {
      await data.logout();
      _unfedAttempts = 0;
      _switchView(ZxView.login);
      await _refresh();
    } catch (_) {
      _alert(t['error']!);
    }
  }

  // ---------------------------------------------------------------- canavar
  void _startHungerTimer() {
    _stopHungerTimer();
    _hungerTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!_roaring) _triggerHungerRoar();
    });
  }

  void _stopHungerTimer() {
    _hungerTimer?.cancel();
    _hungerTimer = null;
    _stopHungerRoar();
  }

  void _countUnfedAttempt() {
    if (_view != ZxView.vault) return;
    _unfedAttempts++;
    if (_unfedAttempts == 3) {
      _unfedAttempts = 0;
      _triggerHungerRoar('monsterComplaint');
    }
  }

  void _triggerHungerRoar([String message = 'monsterHungryRoar']) {
    if (_view != ZxView.vault) return;
    setState(() {
      _roarMessage = message;
      _roaring = true;
      _monsterHungry = true;
      _chomp++;
    });
    if (!_disableShake) _startShake();
    HapticFeedback.heavyImpact();
    _roarTimer?.cancel();
    _roarTimer = Timer(const Duration(seconds: 2), _stopHungerRoar);
  }

  void _stopHungerRoar() {
    _roarTimer?.cancel();
    _stopShake();
    if (!mounted) return;
    setState(() {
      _roaring = false;
      _monsterHungry = false;
      _speechOverride = null;
    });
  }

  void _startShake() {
    _shakeTimer?.cancel();
    final rnd = Random();
    _shakeTimer = Timer.periodic(const Duration(milliseconds: 90), (_) {
      setState(() => _shake = _quake[rnd.nextInt(_quake.length)]);
    });
  }

  void _stopShake() {
    _shakeTimer?.cancel();
    _shakeTimer = null;
    if (mounted && _shake != Offset.zero) setState(() => _shake = Offset.zero);
  }

  Future<void> _pickFile() async {
    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(type: FileType.any);
    } catch (_) {
      _alert(t['error']!);
      return;
    }
    if (file == null) {
      // Dosya seçmeden vazgeçmek canavarı kızdırır (mobil davranış).
      _countUnfedAttempt();
      return;
    }
    await _consumeFile(file.name);
  }

  Future<void> _consumeFile(String name) async {
    _feedback?.cancel();
    _startHungerTimer();
    try {
      await data.upload(name);
      _unfedAttempts = 0;
      setState(() {
        _monsterHungry = true;
        _chomp++;
        _speechOverride = 'monsterAte';
      });
      await _refresh();
    } on DataException catch (e) {
      setState(
        () => _speechOverride = e.message == 'format' ? 'invalid' : 'error',
      );
    } catch (_) {
      setState(() => _speechOverride = 'error');
    }
    _feedback = Timer(const Duration(milliseconds: 1600), () {
      if (!_roaring) _stopHungerRoar();
    });
  }

  String get _speech {
    if (_roaring) return t[_roarMessage]!;
    if (_speechOverride != null) return t[_speechOverride]!;
    return t['tap']!;
  }

  // ---------------------------------------------------------------- hesap
  Future<String?> _showAccountPicker() async {
    final accounts = await data.listAccounts();
    if (!mounted) return null;
    return showDialog<String>(
      context: context,
      barrierColor: const Color(0x99151B2C),
      builder: (context) => _AccountPicker(accounts: accounts, t: t),
    );
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _view == ZxView.login,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _switchView(ZxView.login);
      },
      child: Scaffold(
        backgroundColor: ZxColors.bgSky,
        body: Transform.translate(
          offset: _shake,
          child: Column(
            children: [
              _TopBar(
                t: t,
                loggedIn: _user != null,
                disableShake: _disableShake,
                onHome: () => _switchView(ZxView.login),
                onVault: () => _login(),
                onLogout: _logout,
                onShake: _setDisableShake,
                onLanguage: _setLanguage,
              ),
              Expanded(child: _world()),
            ],
          ),
        ),
      ),
    );
  }

  /// Yatay (landscape) yerleşim: genişlik yükseklikten büyükse.
  bool get _landscape {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height;
  }

  Widget _world() {
    return LayoutBuilder(
      builder: (context, c) {
        // Dikey: --arena: clamp(164px, 25svh, 215px)
        // Yatay: içeriğe yer açmak için daha alçak bir oyun alanı.
        final screenH = MediaQuery.sizeOf(context).height;
        // Kamera çentiği / yan sistem çubukları (yatayda) için içerik boşluğu.
        final insets = MediaQuery.paddingOf(context);
        final arena = _landscape
            ? (screenH * 0.2).clamp(76.0, 120.0)
            : (screenH * 0.25).clamp(164.0, 215.0);
        return Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                _landscape
                    ? 'assets/images/pc.png'
                    : 'assets/images/mobile.png',
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
            // Oyun alanı (playground-zone)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: arena,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _DashedTopPainter(),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.58, 1],
                        colors: [
                          Color(0x1F9AABC9),
                          Color(0x29A597A1),
                          Color(0x618FA0BF),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // İçerik: oyun alanının üstündeki bölgede kendi içinde kayar.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: arena + 14,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  12 + insets.left,
                  4,
                  12 + insets.right,
                  14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: _view == ZxView.login
                          ? KeyedSubtree(
                              key: const ValueKey('login'),
                              child: _loginView(),
                            )
                          : KeyedSubtree(
                              key: const ValueKey('vault'),
                              child: _vaultView(),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            // Yaratıklar (en üstte; boş alanlar dokunuşu alttaki içeriğe geçirir)
            Positioned.fill(
              child: CritterWorld(
                zoneHeight: arena,
                lang: _lang,
                translations: t,
              ),
            ),
          ],
        );
      },
    );
  }

  // 1. EKRAN: SERVER GİRİŞ EKRANI
  Widget _loginView() {
    final report = _report;
    final hero = SizedBox(
      height: _landscape ? 54 : 96,
      child: Center(
        child: PixelButton(
          primary: true,
          shadow: 4,
          minHeight: 46,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onPressed: () => _login(),
          child: Text(
            _user != null ? t['open']! : t['googleLogin']!,
            style: zx(17),
          ),
        ),
      ),
    );
    final connectCard = PixelBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(t['connectTitle']!),
          _cmd('%mount 0,"zx.tr"', t['cmdMountDesc']!),
          const SizedBox(height: 7),
          _cmd('%load""', t['cmdLoadDesc']!),
        ],
      ),
    );
    final mountsCard = PixelBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(t['lastMountsTitle']!),
          SizedBox(
            height: _landscape ? 64 : 96,
            child: Scrollbar(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final time in report?.connections ?? <DateTime>[])
                    Container(
                      height: 32,
                      decoration: const BoxDecoration(border: rowLine),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(formatDate(time, _lang), style: zx(14)),
                          Text(formatTime(time), style: zx(14)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  t['servedFiles']!,
                  style: zx(14, weight: FontWeight.bold),
                ),
              ),
              Text(
                '${report?.totalFiles ?? ''}',
                style: zx(14, weight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );

    if (_landscape) {
      // .server-grid { grid-template-columns: 1fr 1fr }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hero,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: connectCard),
                const SizedBox(width: 16),
                Expanded(child: mountsCard),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [hero, connectCard, const SizedBox(height: 12), mountsCard],
    );
  }

  Widget _cmd(String code, String desc) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          color: ZxColors.textDark.withValues(alpha: 0.1),
          border: const Border(
            left: BorderSide(color: ZxColors.textDark, width: 3),
          ),
        ),
        child: Text(code, style: zx(17, weight: FontWeight.bold)),
      ),
      const SizedBox(height: 2),
      Text(desc, style: zx(14)),
    ],
  );

  // 2. EKRAN: ZX VAULT
  Widget _vaultView() {
    final screenH = MediaQuery.sizeOf(context).height;
    final listHeight = _landscape
        ? (screenH * 0.24).clamp(84.0, 200.0)
        : (screenH * 0.26).clamp(116.0, 290.0);
    final account = Padding(
      padding: EdgeInsets.symmetric(vertical: _landscape ? 4 : 10),
      child: Text(
        _user != null ? '${t['demo']} · ${_user!.name}' : '',
        textAlign: TextAlign.center,
        style: zx(15),
      ),
    );
    // Dosya yiyen 8-bit canavar
    final monsterCard = PixelBox(
      color: _roaring ? ZxColors.btnHover : const Color(0xEBA597A1),
      outline: _roaring ? ZxColors.textDark : null,
      child: Row(
        children: [
          MonsterBox(
            hungry: _monsterHungry || _roaring,
            chompTrigger: _chomp,
            label: t['chooseFile']!,
            onTap: _pickFile,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  padding: _roaring
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
                      : const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                  decoration: BoxDecoration(
                    color: _roaring ? ZxColors.btnPrimary : ZxColors.bubble,
                    border: Border.all(color: ZxColors.textDark, width: 2),
                    boxShadow: _roaring
                        ? const [
                            BoxShadow(
                              color: ZxColors.textDark,
                              offset: Offset(3, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    _speech,
                    textAlign: TextAlign.center,
                    style: _roaring
                        ? zx(13).copyWith(letterSpacing: 2)
                        : zx(15),
                  ),
                ),
                const SizedBox(height: 6),
                CustomPaint(
                  painter: _DashedBorderPainter(),
                  child: Container(
                    color: ZxColors.textDark.withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(t['fileHint']!, style: zx(14)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final note = Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: ZxColors.textDark.withValues(alpha: 0.08),
        border: const Border(
          left: BorderSide(color: ZxColors.textDark, width: 3),
        ),
      ),
      child: Text(t['vaultDirectoryNote']!, style: zx(_landscape ? 13 : 14)),
    );
    // Eklenen dosyalar
    final filesCard = PixelBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(t['addedFilesTitle']!),
          Container(
            padding: const EdgeInsets.only(bottom: 5),
            decoration: const BoxDecoration(border: rowLine),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t['colFileName']!, style: zx(12)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    t['colRemaining']!,
                    textAlign: TextAlign.right,
                    style: zx(12),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: listHeight,
            child: _files.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(t['empty']!, style: zx(14)),
                  )
                : Scrollbar(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: _files.length,
                      itemBuilder: (context, i) {
                        final f = _files[i];
                        return Container(
                          constraints: const BoxConstraints(minHeight: 36),
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: const BoxDecoration(border: rowLine),
                          child: Row(
                            children: [
                              const _FloppyIcon(),
                              const SizedBox(width: 8),
                              Expanded(child: Text(f.name, style: zx(14))),
                              const SizedBox(width: 8),
                              Text(
                                '${f.days} ${t['daysSuffix']}',
                                style: zx(14),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
          if (!_landscape) ...[const SizedBox(height: 8), note],
        ],
      ),
    );

    if (_landscape) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          account,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    monsterCard,
                    const SizedBox(height: 12),
                    PixelBox(padding: const EdgeInsets.all(6), child: note),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: filesCard),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [account, monsterCard, const SizedBox(height: 12), filesCard],
    );
  }
}

// ==================================================================== üst menü
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.t,
    required this.loggedIn,
    required this.disableShake,
    required this.onHome,
    required this.onVault,
    required this.onLogout,
    required this.onShake,
    required this.onLanguage,
  });

  final Map<String, String> t;
  final bool loggedIn;
  final bool disableShake;
  final VoidCallback onHome;
  final VoidCallback onVault;
  final VoidCallback onLogout;
  final ValueChanged<bool> onShake;
  final ValueChanged<String> onLanguage;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width <= 355;
    return Container(
      color: ZxColors.topbarBg,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: ZxColors.menuLine, width: 3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onHome,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      if (!narrow)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: ZxColors.textDark,
                            border: Border.all(
                              color: ZxColors.textDark,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            'ZX',
                            style: zx(
                              15,
                              color: ZxColors.btnPrimary,
                            ).copyWith(letterSpacing: -1),
                          ),
                        ),
                      if (!narrow) const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'ZX.TR ZX Network Spectranet Server',
                          style: zx(12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _menu<String>(
                label: t['settings']!,
                icon: Icons.settings,
                width: 280,
                items: [
                  _item('server', t['menuServer']!),
                  _item('vault', t['menuVault']!),
                  PopupMenuItem<String>(
                    value: 'shake',
                    child: Row(
                      children: [
                        SizedBox(
                          width: 19,
                          height: 19,
                          child: Checkbox(
                            value: disableShake,
                            onChanged: null,
                            fillColor: WidgetStateProperty.resolveWith(
                              (s) => s.contains(WidgetState.selected)
                                  ? ZxColors.textDark
                                  : Colors.white,
                            ),
                            side: const BorderSide(
                              color: ZxColors.textDark,
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(t['disableShake']!, style: zx(15)),
                        ),
                      ],
                    ),
                  ),
                  if (loggedIn) _item('logout', t['logout']!),
                ],
                onSelected: (v) {
                  switch (v) {
                    case 'server':
                      onHome();
                    case 'vault':
                      onVault();
                    case 'shake':
                      onShake(!disableShake);
                    case 'logout':
                      onLogout();
                  }
                },
              ),
              const SizedBox(width: 6),
              _menu<String>(
                label: '${t['langLabel']} ▾',
                width: 175,
                items: [
                  _item('tr', 'Türkçe (TR)'),
                  _item('en', 'English (EN)'),
                ],
                onSelected: onLanguage,
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _item(String value, String text) => PopupMenuItem(
    value: value,
    height: 44,
    child: Text(text, style: zx(15)),
  );

  Widget _menu<T>({
    required String label,
    IconData? icon,
    required double width,
    required List<PopupMenuEntry<T>> items,
    required ValueChanged<T> onSelected,
  }) {
    return Builder(
      builder: (context) {
        return PixelButton(
          onPressed: () async {
            final box = context.findRenderObject() as RenderBox;
            final overlay =
                Overlay.of(context).context.findRenderObject() as RenderBox;
            final pos = box.localToGlobal(
              Offset(0, box.size.height + 4),
              ancestor: overlay,
            );
            final result = await showMenu<T>(
              context: context,
              color: ZxColors.panelBg,
              elevation: 0,
              menuPadding: EdgeInsets.zero,
              constraints: BoxConstraints(
                minWidth: min(width, overlay.size.width - 24),
                maxWidth: min(width, overlay.size.width - 24),
              ),
              shape: const _PixelMenuBorder(),
              position: RelativeRect.fromLTRB(
                overlay.size.width - 10,
                pos.dy,
                10,
                overlay.size.height - pos.dy,
              ),
              items: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    const PopupMenuDivider(
                      height: 2,
                      color: ZxColors.rowLine,
                      thickness: 2,
                    ),
                  items[i],
                ],
              ],
            );
            if (result != null) onSelected(result);
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: ZxColors.textDark),
                const SizedBox(width: 4),
              ],
              Text(label, style: zx(14), softWrap: false),
            ],
          ),
        );
      },
    );
  }
}

/// Dropdown menüsü için 3px piksel çerçeve + gölge.
class _PixelMenuBorder extends ShapeBorder {
  const _PixelMenuBorder();

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(3);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect.deflate(3));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final p = Paint()..color = ZxColors.textDark;
    canvas.drawRect(
      rect
          .shift(const Offset(3, 3))
          .intersect(
            Rect.fromLTRB(
              rect.left + 3,
              rect.bottom,
              rect.right + 3,
              rect.bottom + 3,
            ),
          ),
      p,
    );
    canvas.drawRect(
      Rect.fromLTRB(rect.right, rect.top + 3, rect.right + 3, rect.bottom + 3),
      p,
    );
    canvas.drawRect(
      rect.deflate(1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ZxColors.textDark,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

// ==================================================================== hesap seçici
class _AccountPicker extends StatelessWidget {
  const _AccountPicker({required this.accounts, required this.t});
  final List<Account> accounts;
  final Map<String, String> t;

  @override
  Widget build(BuildContext context) {
    const avatarColors = [Color(0xFF3F557B), Color(0xFF954E40)];
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFDADCE0))),
                ),
                child: Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (r) => const SweepGradient(
                        startAngle: 0,
                        endAngle: 2 * pi,
                        transform: GradientRotation(-pi * 3 / 4),
                        colors: [
                          Color(0xFFEA4335),
                          Color(0xFFEA4335),
                          Color(0xFF4285F4),
                          Color(0xFF4285F4),
                          Color(0xFF34A853),
                          Color(0xFF34A853),
                          Color(0xFFFBBC05),
                          Color(0xFFFBBC05),
                          Color(0xFFEA4335),
                        ],
                        stops: [0, .25, .25, .51, .51, .77, .77, .91, .91],
                      ).createShader(r),
                      child: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t['googleLogin']!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF202124),
                        ),
                      ),
                    ),
                    Container(
                      color: const Color(0xFFFFDFCB),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      child: Text(
                        'DEMO',
                        style: zx(12, color: const Color(0xFF683514)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                t['pickAccount']!,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF202124),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                t['pickNote']!,
                style: const TextStyle(fontSize: 14, color: Color(0xFF505661)),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < accounts.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: Color(0xFFDADCE0)),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.of(context).pop(accounts[i].id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor:
                              avatarColors[i % avatarColors.length],
                          child: Text(
                            accounts[i].initials,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                accounts[i].name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Color(0xFF202124),
                                ),
                              ),
                              Text(
                                accounts[i].email,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF505661),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Divider(height: 1, color: Color(0xFFDADCE0)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1559B7),
                  ),
                  child: Text(
                    t['cancel']!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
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

// ==================================================================== çizimler
class _FloppyIcon extends StatelessWidget {
  const _FloppyIcon();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(16, 16), painter: _FloppyPainter());
}

class _FloppyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = false;
    void r(double x, double y, double w, double h, Color c) {
      p.color = c;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), p);
    }

    r(1, 1, 14, 14, ZxColors.textDark);
    r(4, 1, 8, 5, ZxColors.bubble);
    r(9, 2, 2, 3, ZxColors.textDark);
    r(3, 9, 10, 5, ZxColors.btnPrimary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// `border-top: 3px dashed`
class _DashedTopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = ZxColors.textDark;
    for (double x = 0; x < size.width; x += 18) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 9, 3), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// `border: 2px dashed`
class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = ZxColors.textDark;
    const d = 6.0, s = 2.0;
    for (double x = 0; x < size.width; x += d * 2) {
      final w = min(d, size.width - x);
      canvas.drawRect(Rect.fromLTWH(x, 0, w, s), p);
      canvas.drawRect(Rect.fromLTWH(x, size.height - s, w, s), p);
    }
    for (double y = 0; y < size.height; y += d * 2) {
      final h = min(d, size.height - y);
      canvas.drawRect(Rect.fromLTWH(0, y, s, h), p);
      canvas.drawRect(Rect.fromLTWH(size.width - s, y, s, h), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
