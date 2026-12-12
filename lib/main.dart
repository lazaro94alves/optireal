import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:saver_gallery/saver_gallery.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

List<CameraDescription> cameras = [];
final ValueNotifier<String> appLang = ValueNotifier<String>('en');
final ValueNotifier<String> savedApiKey = ValueNotifier<String>('');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sysLang = ui.PlatformDispatcher.instance.locale.languageCode;
  const supported = ['pt', 'en', 'es', 'fr', 'de', 'it', 'hi', 'ar', 'ru', 'ja', 'ko'];
  appLang.value = supported.contains(sysLang) ? sysLang : 'en';

  final prefs = await SharedPreferences.getInstance();
  savedApiKey.value = prefs.getString('user_gemini_key') ?? '';

  _initConsentAndAds();
  try {
    cameras = await availableCameras();
  } catch (_) {}
  runApp(const OptiRealApp());
}

void _initConsentAndAds() {
  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      if (await ConsentInformation.instance.isConsentFormAvailable()) {
        ConsentForm.loadAndShowConsentFormIfRequired((_) => MobileAds.instance.initialize());
      } else {
        MobileAds.instance.initialize();
      }
    },
    (_) => MobileAds.instance.initialize(),
  );
}
class S {
  static String t(String key) {
    const data = {
      'pt': {
        'subtitle': 'Nitidez Real & Cores Vivas',
        'auth_ai': 'AUTORIZAR MINHA IA GRÁTIS',
        'ai_ready': 'IA GRÁTIS CONECTADA ✓',
        'open_cam': 'ABRIR CÂMERA',
        'need_ai': 'Ative sua IA grátis acima para liberar a câmera',
        'step_title': 'Como Ativar sua IA Grátis (1 Única Vez)',
        'step1': 'Toque no botão azul abaixo para abrir a página oficial do Google.',
        'step2': 'Toque em "Criar chave de API" e depois toque no ícone de Copiar (dois quadradinhos) ao lado do código que começa com AIza...',
        'step3': 'Volte para o OptiReal: o aplicativo detecta e ativa sozinho — ou toque no botão verde abaixo!',
        'open_google': '1. ABRIR PÁGINA DO GOOGLE IA',
        'paste_btn': '2. COLAR E ATIVAR AGORA',
        'bad_key': 'Chave incompleta! Volte ao Google e toque no ícone de Copiar ao lado do código inteiro (AIza...).',
        'key_saved': 'IA autorizada e salva para sempre!',
        'no_net': 'Conecte-se à internet para usar o OptiReal.',
        'ai_err': 'Chave de IA inválida. Toque em "IA GRÁTIS CONECTADA" na tela inicial para colar novamente.',
        'version': 'Câmera Profissional HD • Versão 1.0',
        'creator': 'Criado por Lázaro Alves',
        'steady': 'Firme',
        'moving': 'Mantenha firme',
        'processing': 'IA analisando luz e aplicando acabamento HD profissional...',
        'analysis': 'ANÁLISE DE IMAGEM',
        'zoom_hint': 'Use dois dedos para dar zoom',
        'before_after': 'Antes / Depois',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal HD',
        'discard': 'DESCARTAR',
        'save_hd': 'SALVAR EM HD',
        'saving': 'SALVANDO...',
        'new_photo': 'NOVA FOTO',
        'saved_msg': 'Foto HD salva na pasta OptiReal!',
        'ad_msg': 'Assista ao vídeo até o fim para salvar em HD.',
        'no_cam': 'Câmera indisponível neste aparelho',
        'ai_prompt': 'Analise esta foto para dar mais cor, nitidez, claridade e aspecto de câmera profissional (estilo iPhone 18 Pro Max) sem distorcer nada. Responda APENAS um JSON puro neste formato exato: {"blackCut": 14, "whiteCut": 242, "shadowLift": 0.28, "contrast": 1.20, "saturation": 1.24, "sharpness": 0.60, "warmth": 4} usando valores entre: blackCut (0 a 30), whiteCut (225 a 255), shadowLift (0.0 a 0.45), contrast (1.05 a 1.35), saturation (1.05 a 1.38), sharpness (0.25 a 0.85), warmth (-10 a 15).',
      },
      'en': {
        'subtitle': 'True Sharpness & Vivid Colors',
        'auth_ai': 'AUTHORIZE MY FREE AI',
        'ai_ready': 'FREE AI CONNECTED ✓',
        'open_cam': 'OPEN CAMERA',
        'need_ai': 'Activate your free AI above to unlock the camera',
        'step_title': 'How to Activate Your Free AI (One-Time)',
        'step1': 'Tap the blue button below to open the official Google page.',
        'step2': 'Tap "Create API key" and then tap the Copy icon (two squares) next to the code starting with AIza...',
        'step3': 'Come back to OptiReal: it detects and activates automatically — or tap the green button below!',
        'open_google': '1. OPEN GOOGLE AI PAGE',
        'paste_btn': '2. PASTE & ACTIVATE NOW',
        'bad_key': 'Incomplete key! Go back to Google and tap the Copy icon next to the full code (AIza...).',
        'key_saved': 'AI authorized and saved forever!',
        'no_net': 'Connect to the internet to use OptiReal.',
        'ai_err': 'Invalid AI key. Tap "FREE AI CONNECTED" on the home screen to paste it again.',
        'version': 'Pro HD Camera • Version 1.0',
        'creator': 'Created by Lázaro Alves',
        'steady': 'Steady',
        'moving': 'Hold steady',
        'processing': 'AI analyzing light and applying pro HD finish...',
        'analysis': 'IMAGE ANALYSIS',
        'zoom_hint': 'Pinch with two fingers to zoom',
        'before_after': 'Before / After',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal HD',
        'discard': 'DISCARD',
        'save_hd': 'SAVE IN HD',
        'saving': 'SAVING...',
        'new_photo': 'NEW PHOTO',
        'saved_msg': 'HD photo saved to OptiReal folder!',
        'ad_msg': 'Watch the full video to save in HD.',
        'no_cam': 'Camera unavailable on this device',
        'ai_prompt': 'Analyze this photo to give more color, sharpness, clarity, and professional camera look (iPhone 18 Pro Max style) without distorting anything. Reply ONLY raw JSON in this exact format: {"blackCut": 14, "whiteCut": 242, "shadowLift": 0.28, "contrast": 1.20, "saturation": 1.24, "sharpness": 0.60, "warmth": 4} using values within: blackCut (0 to 30), whiteCut (225 to 255), shadowLift (0.0 to 0.45), contrast (1.05 to 1.35), saturation (1.05 to 1.38), sharpness (0.25 to 0.85), warmth (-10 to 15).',
      },
      'es': {
        'subtitle': 'Nitidez Real y Colores Vivos',
        'auth_ai': 'AUTORIZAR MI IA GRATIS',
        'ai_ready': 'IA GRATIS CONECTADA ✓',
        'open_cam': 'ABRIR CÁMARA',
        'need_ai': 'Activa tu IA gratis arriba para liberar la cámara',
        'step_title': 'Cómo Activar tu IA Gratis (Una Sola Vez)',
        'step1': 'Toca el botón azul de abajo para abrir la página oficial de Google.',
        'step2': 'Toca "Crear clave de API" y luego toca el ícono de Copiar (dos cuadros) junto al código que empieza con AIza...',
        'step3': 'Vuelve a OptiReal: ¡la detecta y activa sola — o toca el botón verde de abajo!',
        'open_google': '1. ABRIR PÁGINA DE GOOGLE IA',
        'paste_btn': '2. PEGAR Y ACTIVAR AHORA',
        'bad_key': '¡Clave incompleta! Vuelve a Google y toca el ícono de Copiar junto al código completo (AIza...).',
        'key_saved': '¡IA autorizada y guardada para siempre!',
        'no_net': 'Conéctate a internet para usar OptiReal.',
        'ai_err': 'Clave de IA inválida. Toca "IA GRATIS CONECTADA" en el inicio para pegarla de nuevo.',
        'version': 'Cámara Profesional HD • Versión 1.0',
        'creator': 'Creado por Lázaro Alves',
        'steady': 'Firme',
        'moving': 'Mantén firme',
        'processing': 'IA analizando luz y aplicando acabado HD profesional...',
        'analysis': 'ANÁLISIS DE IMAGEN',
        'zoom_hint': 'Usa dos dedos para hacer zoom',
        'before_after': 'Antes / Después',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal HD',
        'discard': 'DESCARTAR',
        'save_hd': 'GUARDAR EN HD',
        'saving': 'GUARDANDO...',
        'new_photo': 'NUEVA FOTO',
        'saved_msg': '¡Foto HD guardada en la carpeta OptiReal!',
        'ad_msg': 'Mira el video completo para guardar en HD.',
        'no_cam': 'Cámara no disponible en este dispositivo',
        'ai_prompt': 'Analiza esta foto para dar más color, nitidez, claridad y aspecto profesional (estilo iPhone 18 Pro Max) sin distorsionar nada. Responde SOLO JSON puro en este formato exacto: {"blackCut": 14, "whiteCut": 242, "shadowLift": 0.28, "contrast": 1.20, "saturation": 1.24, "sharpness": 0.60, "warmth": 4} usando valores entre: blackCut (0 a 30), whiteCut (225 to 255), shadowLift (0.0 a 0.45), contrast (1.05 to 1.35), saturation (1.05 to 1.38), sharpness (0.25 to 0.85), warmth (-10 to 15).',
      },
    };
    return data[appLang.value]?[key] ?? data['en']![key]!;
  }
}

class OptiRealApp extends StatelessWidget {
  const OptiRealApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OptiReal',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101214),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF00C853)),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with WidgetsBindingObserver {
  String _modalError = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && savedApiKey.value.isEmpty) {
      _pasteAndActivate(silentIfEmpty: true);
    }
  }

  String? _extractCleanKey(String raw) {
    final aiza = RegExp(r'AIza[0-9A-Za-z_-]{25,60}').firstMatch(raw);
    if (aiza != null) return aiza.group(0);
    final trimmed = raw.trim();
    if (trimmed.length >= 25 && !trimmed.contains(' ') && !trimmed.contains('\n')) {
      return trimmed;
    }
    return null;
  }

  Future<void> _pasteAndActivate({bool silentIfEmpty = false, StateSetter? setModalState}) async {
    try {
      final clip = await Clipboard.getData(Clipboard.kTextPlain);
      final rawText = clip?.text ?? '';
      if (rawText.trim().isEmpty) {
        if (!silentIfEmpty && setModalState != null) {
          setModalState(() => _modalError = S.t('bad_key'));
        }
        return;
      }

      final cleanKey = _extractCleanKey(rawText);
      if (cleanKey == null) {
        if (!silentIfEmpty && setModalState != null) {
          setModalState(() => _modalError = S.t('bad_key'));
        }
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_gemini_key', cleanKey);
      savedApiKey.value = cleanKey;
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('key_saved')), backgroundColor: const Color(0xFF00C853)),
      );
    } catch (_) {}
  }

  Future<bool> _hasInternet() async {
    try {
      final host = 'clients3' '.google.com';
      final res = await http.get(Uri.https(host, '/generate_204')).timeout(const Duration(seconds: 4));
      return res.statusCode == 204 || res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void _openAuthDialog() {
    _modalError = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181B20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(S.t('step_title'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _stepRow('1', S.t('step1')),
              const SizedBox(height: 10),
              _stepRow('2', S.t('step2')),
              const SizedBox(height: 10),
              _stepRow('3', S.t('step3')),
              if (_modalError.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.redAccent)),
                  child: Text(_modalError, style: const TextStyle(color: Colors.redAccent, fontSize: 12.5, fontWeight: FontWeight.bold)),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A73E8), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: () {
                    final studioUri = Uri.https('aistudio' '.google.com', '/apikey');
                    launchUrl(studioUri, mode: LaunchMode.externalApplication);
                  },
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(S.t('open_google'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C853), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: () => _pasteAndActivate(silentIfEmpty: false, setModalState: setModalState),
                  icon: const Icon(Icons.content_paste_go_rounded),
                  label: Text(S.t('paste_btn'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepRow(String num, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(radius: 12, backgroundColor: const Color(0xFF1A73E8), child: Text(num, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white))),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5, color: Colors.white70, height: 1.4))),
      ],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (_, __, ___) {
        return ValueListenableBuilder<String>(
          valueListenable: savedApiKey,
          builder: (_, apiKey, __) {
            final isReady = apiKey.isNotEmpty;
            return Scaffold(
              body: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.35),
                    radius: 1.1,
                    colors: [Color(0xFF282C30), Color(0xFF0E1012)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(height: 8),
                        Column(
                          children: [
                            Container(
                              width: 146,
                              height: 146,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24, width: 3),
                                boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 24, offset: Offset(0, 10))],
                              ),
                              child: ClipOval(child: Image.asset('lib/image_25bf24c1.jpg', fit: BoxFit.cover)),
                            ),
                            const SizedBox(height: 20),
                            const Text('OptiReal', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                            const SizedBox(height: 6),
                            Text(S.t('subtitle'), style: const TextStyle(fontSize: 15, color: Colors.white70)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(30)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [_langBtn('pt', 'Português'), _langBtn('en', 'English'), _langBtn('es', 'Español')],
                          ),
                        ),
                        Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isReady ? const Color(0xFF1F2937) : const Color(0xFF1A73E8),
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: isReady ? const Color(0xFF00E676) : Colors.amber, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: _openAuthDialog,
                                icon: Icon(isReady ? Icons.verified_rounded : Icons.auto_awesome_rounded, color: isReady ? const Color(0xFF00E676) : Colors.amber),
                                label: Text(isReady ? S.t('ai_ready') : S.t('auth_ai'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isReady ? const Color(0xFF00C853) : Colors.white12,
                                  foregroundColor: isReady ? Colors.white : Colors.white38,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                                onPressed: () async {
                                  if (!isReady) {
                                    _openAuthDialog();
                                    return;
                                  }
                                  if (!await _hasInternet()) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: Colors.redAccent));
                                    return;
                                  }
                                  if (!context.mounted) return;
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CameraScreen()));
                                },
                                icon: Icon(isReady ? Icons.camera_alt_rounded : Icons.lock_rounded, size: 24),
                                label: Text(S.t('open_cam'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                              ),
                            ),
                            if (!isReady) ...[
                              const SizedBox(height: 8),
                              Text(S.t('need_ai'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.amber)),
                            ],
                            const SizedBox(height: 14),
                            Text(S.t('version'), style: const TextStyle(fontSize: 12, color: Colors.white54)),
                            const SizedBox(height: 2),
                            Text(S.t('creator'), style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _langBtn(String code, String label) {
    final active = appLang.value == code;
    return GestureDetector(
      onTap: () => appLang.value = code,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: active ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(24)),
        child: Text(label, style: TextStyle(color: active ? Colors.black : Colors.white70, fontWeight: FontWeight.bold, fontSize: 12.5)),
      ),
    );
  }
}

enum PhotoSourceType { rearCam, frontCam, gallery }

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  int _camIdx = 0;
  double _minZoom = 1.0, _maxZoom = 1.0, _zoom = 1.0, _baseZoom = 1.0;
  FlashMode _flash = FlashMode.off;
  bool _isBusy = false, _isSteady = true;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _lastMag = 9.8;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startStabilizer();
    if (cameras.isNotEmpty) _initCam(0);
  }

  void _startStabilizer() {
    try {
      _accelSub = accelerometerEventStream().listen((e) {
        final mag = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
        final steadyNow = (mag - _lastMag).abs() < 0.85;
        _lastMag = mag;
        if (steadyNow != _isSteady && mounted) setState(() => _isSteady = steadyNow);
      }, onError: (_) {});
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCam(_camIdx);
    }
  }

  Future<void> _initCam(int index) async {
    final prev = _controller;
    await prev?.dispose();
    CameraController cam = CameraController(cameras[index], ResolutionPreset.veryHigh, enableAudio: false);
    try {
      await cam.initialize();
    } catch (_) {
      await cam.dispose();
      cam = CameraController(cameras[index], ResolutionPreset.high, enableAudio: false);
      await cam.initialize();
    }
    _minZoom = await cam.getMinZoomLevel();
    _maxZoom = await cam.getMaxZoomLevel();
    _zoom = _minZoom;
    if (!mounted) return;
    setState(() {
      _controller = cam;
      _camIdx = index;
    });
  }

  Future<void> _processPhoto(Uint8List raw, PhotoSourceType source) async {
    setState(() => _isBusy = true);
    try {
      final pro = await enhanceWithUserAI(raw, source);
      if (!mounted) return;
      if (pro == null) {
        setState(() => _isBusy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${S.t('ai_err')}$lastAiError'), backgroundColor: Colors.redAccent),
        );
        return;
      }
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(originalBytes: raw, proBytes: pro)),
      );
    } catch (_) {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _capture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isBusy) return;
    setState(() => _isBusy = true);
    try {
      int tries = 0;
      while (!_isSteady && tries < 3) {
        await Future.delayed(const Duration(milliseconds: 80));
        tries++;
      }
      final file = await _controller!.takePicture();
      final bytes = await file.readAsBytes();
      final isFront = cameras[_camIdx].lensDirection == CameraLensDirection.front;
      await _processPhoto(bytes, isFront ? PhotoSourceType.frontCam : PhotoSourceType.rearCam);
    } catch (_) {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pickGallery() async {
    if (_isBusy) return;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    await _processPhoto(await picked.readAsBytes(), PhotoSourceType.gallery);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _accelSub?.cancel();
    _controller?.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(body: Center(child: Text(S.t('no_cam'))));
    }
    final size = MediaQuery.of(context).size;
    final ratio = _controller!.value.aspectRatio;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: GestureDetector(
              onScaleStart: (_) => _baseZoom = _zoom,
              onScaleUpdate: (d) async {
                final next = (_baseZoom * d.scale).clamp(_minZoom, _maxZoom);
                if (next != _zoom) {
                  _zoom = next;
                  await _controller!.setZoomLevel(next);
                  setState(() {});
                }
              },
              onTapDown: (d) {
                final off = Offset(d.localPosition.dx / size.width, d.localPosition.dy / (size.width * ratio));
                if (off.dx >= 0 && off.dx <= 1 && off.dy >= 0 && off.dy <= 1) {
                  _controller!.setFocusPoint(off);
                  _controller!.setExposurePoint(off);
                }
              },
              child: AspectRatio(aspectRatio: 1 / ratio, child: CameraPreview(_controller!)),
            ),
          ),
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 10, color: _isSteady ? const Color(0xFF00E676) : Colors.amber),
                      const SizedBox(width: 6),
                      Text('${_zoom.toStringAsFixed(1)}x • ${_isSteady ? S.t('steady') : S.t('moving')}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(_flash == FlashMode.off ? Icons.flash_off_rounded : Icons.flash_on_rounded, color: Colors.white),
                  onPressed: () async {
                    final next = _flash == FlashMode.off ? FlashMode.torch : FlashMode.off;
                    await _controller!.setFlashMode(next);
                    setState(() => _flash = next);
                  },
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 36,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(icon: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 32), onPressed: _pickGallery),
                GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                    child: Container(margin: const EdgeInsets.all(5), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white, size: 32),
                  onPressed: cameras.length > 1 ? () => _initCam((_camIdx + 1) % cameras.length) : null,
                ),
              ],
            ),
          ),
          if (_isBusy)
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF00C853)),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(S.t('processing'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
String lastAiError = '';

Future<Uint8List?> enhanceWithUserAI(Uint8List rawBytes, PhotoSourceType source) async {
  lastAiError = '';
  final key = savedApiKey.value.trim();
  if (key.isEmpty) return null;

  final prep = await compute(_prepareThumbIsolate, {'bytes': rawBytes, 'isSelfie': source == PhotoSourceType.frontCam});
  if (prep == null) return null;
  final Uint8List thumbBytes = prep;

  double blackCut = 14, whiteCut = 242, shadowLift = 0.28, contrast = 1.20, saturation = 1.24, sharpness = 0.60, warmth = 4;

  final baseUrl = 'https://' 'https://googleapis.com' '/v1beta/';
  List<String> modelsToTry = ['models/gemini-2.5-flash', 'models/gemini-2.0-flash'];

  try {
    final listResp = await http.get(Uri.parse('${baseUrl}models?key=$key')).timeout(const Duration(seconds: 12));
    if (listResp.statusCode == 400 || listResp.statusCode == 403) {
      lastAiError = ' (${listResp.statusCode})';
      return null;
    }
    if (listResp.statusCode == 200) {
      final listJson = jsonDecode(listResp.body);
      final list = listJson['models'] as List?;
      if (list != null) {
        final discovered = <String>[];
        for (final m in list) {
          final name = m['name']?.toString() ?? '';
          final methods = (m['supportedGenerationMethods'] as List?)?.map((e) => e.toString()).toList() ?? [];
          if (name.contains('flash') && methods.contains('generateContent')) {
            discovered.add(name);
          }
        }
        if (discovered.isNotEmpty) modelsToTry = discovered;
      }
    }
  } catch (_) {}

  for (final modelName in modelsToTry) {
    try {
      final resp = await http.post(
        Uri.parse('$baseUrl$modelName:generateContent?key=$key'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': S.t('ai_prompt')},
                {'inline_data': {'mime_type': 'image/jpeg', 'data': base64Encode(thumbBytes)}}
              ]
            }
          ],
        }),
      ).timeout(const Duration(seconds: 25));

      if (resp.statusCode == 200) {
        final json = jsonDecode(resp.body);
        final txt = json['candidates']?[0]?['content']?['parts']?[0]?['text']?.toString() ?? '';
        final match = RegExp(r'\{[\s\S]*\}').firstMatch(txt);
        if (match != null) {
          final cfg = jsonDecode(match.group(0)!);
          blackCut = (cfg['blackCut'] as num?)?.toDouble().clamp(0, 30) ?? blackCut;
          whiteCut = (cfg['whiteCut'] as num?)?.toDouble().clamp(225, 255) ?? whiteCut;
          shadowLift = (cfg['shadowLift'] as num?)?.toDouble().clamp(0.0, 0.45) ?? shadowLift;
          contrast = (cfg['contrast'] as num?)?.toDouble().clamp(1.05, 1.35) ?? contrast;
          saturation = (cfg['saturation'] as num?)?.toDouble().clamp(1.05, 1.38) ?? saturation;
          sharpness = (cfg['sharpness'] as num?)?.toDouble().clamp(0.25, 0.85) ?? sharpness;
          warmth = (cfg['warmth'] as num?)?.toDouble().clamp(-10, 15) ?? warmth;
        }
        break;
      }
    } catch (_) {}
  }

  return compute(_applyProOpticsIsolate, {
    'bytes': rawBytes,
    'isSelfie': source == PhotoSourceType.frontCam,
    'bCut': blackCut,
    'wCut': whiteCut,
    'sLift': shadowLift,
    'cont': contrast,
    'sat': saturation,
    'sharp': sharpness,
    'warm': warmth,
  });
}

Uint8List? _prepareThumbIsolate(Map<String, dynamic> args) {
  final decoded = img.decodeImage(args['bytes'] as Uint8List);
  if (decoded == null) return null;
  img.Image full = img.bakeOrientation(decoded);
  if (args['isSelfie'] == true) full = img.flipHorizontal(full);
  final thumb = full.width >= full.height ? img.copyResize(full, width: 640) : img.copyResize(full, height: 640);
  return Uint8List.fromList(img.encodeJpg(thumb, quality: 80));
}

Uint8List _applyProOpticsIsolate(Map<String, dynamic> args) {
  final decoded = img.decodeImage(args['bytes'] as Uint8List)!;
  img.Image src = img.bakeOrientation(decoded);
  final bool isSelfie = args['isSelfie'] == true;
  if (isSelfie) src = img.flipHorizontal(src);
  final double bCut = args['bCut'], wCut = args['wCut'], sLift = args['sLift'];
  final double cont = args['cont'], sat = args['sat'], sharp = args['sharp'], warm = args['warm'];
  final w = src.width, h = src.height;
  final blur = img.gaussianBlur(src.clone(), radius: 1);
  final out = img.Image(width: w, height: h);
  final span = (wCut - bCut).clamp(180.0, 255.0);
  final detailGain = isSelfie ? sharp * 0.65 : sharp;
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p = src.getPixel(x, y);
      final b = blur.getPixel(x, y);
      double r = ((p.r - bCut) * 255.0 / span).clamp(0.0, 255.0);
      double g = ((p.g - bCut) * 255.0 / span).clamp(0.0, 255.0);
      double bl = ((p.b - bCut) * 255.0 / span).clamp(0.0, 255.0);
      r = (r + (p.r - b.r) * detailGain + warm).clamp(0.0, 255.0);
      g = (g + (p.g - b.g) * detailGain + warm * 0.35).clamp(0.0, 255.0);
      bl = (bl + (p.b - b.b) * detailGain - warm * 0.6).clamp(0.0, 255.0);
      final lum = (0.299 * r + 0.587 * g + 0.114 * bl) / 255.0;
      final lift = 1.0 + sLift * math.pow(1.0 - lum, 2.2);
      r = (((r * lift - 128.0) * cont) + 128.0).clamp(0.0, 255.0);
      g = (((g * lift - 128.0) * cont) + 128.0).clamp(0.0, 255.0);
      bl = (((bl * lift - 128.0) * cont) + 128.0).clamp(0.0, 255.0);
      final gray = 0.299 * r + 0.587 * g + 0.114 * bl;
      out.setPixelRgba(x, y, (gray + (r - gray) * sat).clamp(0, 255).toInt(), (gray + (g - gray) * sat).clamp(0, 255).toInt(), (gray + (bl - gray) * sat).clamp(0, 255).toInt(), 255);
    }
  }
  return Uint8List.fromList(img.encodeJpg(out, quality: 96));
}

class ResultScreen extends StatefulWidget {
  final Uint8List originalBytes;
  final Uint8List proBytes;
  const ResultScreen({super.key, required this.originalBytes, required this.proBytes});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _showOriginal = false, _isSaving = false, _isSaved = false;
  RewardedAd? _rewardedAd;
  final String _rewardedId = 'ca-app-pub-3940256099942544/5224354917';

  @override
  void initState() {
    super.initState();
    _loadRewarded();
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) => _rewardedAd = ad, onAdFailedToLoad: (_) => _rewardedAd = null),
    );
  }

  void _backToCamera() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CameraScreen()));
  }

  Future<void> _savePhoto() async {
    if (_isSaving || _isSaved) return;
    setState(() => _isSaving = true);
    try {
      await SaverGallery.saveImage(
        widget.proBytes,
        fileName: 'OptiReal_${DateTime.now().millisecondsSinceEpoch}.jpg',
        androidRelativePath: 'Pictures/OptiReal',
        skipIfExists: false,
      );
      if (!mounted) return;
      setState(() => _isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('saved_msg')), backgroundColor: const Color(0xFF00C853)),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _onSaveTap() {
    if (_isSaving) return;
    if (_isSaved) {
      _backToCamera();
      return;
    }
    if (_rewardedAd != null) {
      bool earned = false;
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadRewarded();
          if (earned) {
            _savePhoto();
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('ad_msg'))));
          }
        },
        onAdFailedToShowFullScreenContent: (ad, _) {
          ad.dispose();
          _loadRewarded();
          _savePhoto();
        },
      );
      _rewardedAd!.show(onUserEarnedReward: (_, __) => earned = true);
    } else {
      _savePhoto();
    }
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSaving) _backToCamera();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: const Color(0xFF101214),
          automaticallyImplyLeading: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('analysis'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              Text(S.t('zoom_hint'), style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ],
          ),
          actions: [
            GestureDetector(
              onTapDown: (_) => setState(() => _showOriginal = true),
              onTapUp: (_) => setState(() => _showOriginal = false),
              onTapCancel: () => setState(() => _showOriginal = false),
              child: Container(
                margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: _showOriginal ? Colors.amber.withValues(alpha: 0.25) : Colors.white12,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _showOriginal ? Colors.amber : Colors.white24),
                ),
                alignment: Alignment.center,
                child: Text(S.t('before_after'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 6.0,
                    child: Center(
                      child: Image.memory(
                        _showOriginal ? widget.originalBytes : widget.proBytes,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        _showOriginal ? S.t('original_tag') : S.t('pro_tag'),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _showOriginal ? Colors.amber : const Color(0xFF00E676)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              color: const Color(0xFF101214),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        onPressed: _isSaving ? null : _backToCamera,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(S.t('discard'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: _isSaved ? Colors.blueGrey : const Color(0xFF00C853), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        onPressed: _onSaveTap,
                        icon: Icon(_isSaved ? Icons.camera_alt_rounded : Icons.play_circle_fill_rounded),
                        label: Text(_isSaving ? S.t('saving') : (_isSaved ? S.t('new_photo') : S.t('save_hd')), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
