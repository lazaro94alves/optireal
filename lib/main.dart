name: optireal
description: OptiReal - Camera HD com nitidez real e cores vivas.
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  camera: ^0.11.0+2
  image_picker: ^1.1.2
  image: ^4.2.0
  gal: ^2.3.0
  google_mobile_ads: ^5.1.0
  sensors_plus: ^6.1.0
  path_provider: ^2.1.4

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

flutter:
  uses-material-design: true
name: Build OptiReal APK

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.0'
          channel: 'stable'
      - run: flutter create --org com.lazaro --project-name optireal .
      - run: |
          python3 -c '
          p = "android/app/src/main/AndroidManifest.xml"
          t = open(p).read()
          perms = """<uses-permission android:name="android.permission.CAMERA" />
              <uses-feature android:name="android.hardware.camera" android:required="false" />
              <uses-permission android:name="android.permission.INTERNET" />"""
          t = t.replace("<application", perms + "\n    <application")
          t = t.replace("android:label=\"optireal\"", "android:label=\"OptiReal\"")
          admob = """<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-3940256099942544~3347511713"/>"""
          t = t.replace("</application>", "    " + admob + "\n    </application>")
          open(p, "w").write(t)
          '
      - run: |
          sed -i 's/minSdk = flutter.minSdkVersion/minSdk = 23/g' android/app/build.gradle || true
          sed -i 's/minSdkVersion flutter.minSdkVersion/minSdkVersion 23/g' android/app/build.gradle || true
          sed -i 's/targetSdk = flutter.targetSdkVersion/targetSdk = 35/g' android/app/build.gradle || true
          sed -i 's/targetSdkVersion flutter.targetSdkVersion/targetSdkVersion 35/g' android/app/build.gradle || true
          sed -i 's/compileSdk = flutter.compileSdkVersion/compileSdk = 35/g' android/app/build.gradle || true
          sed -i 's/compileSdkVersion flutter.compileSdkVersion/compileSdkVersion 35/g' android/app/build.gradle || true
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: OptiReal-APK
          path: build/app/outputs/flutter-apk/app-release.apk
import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:gal/gal.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:path_provider/path_provider.dart';

List<CameraDescription> cameras = [];
final ValueNotifier<String> appLang = ValueNotifier<String>('pt');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sysLang = ui.PlatformDispatcher.instance.locale.languageCode;
  if (sysLang == 'pt' || sysLang == 'es') {
    appLang.value = sysLang;
  } else {
    appLang.value = 'en';
  }
  _initConsentAndAds();
  try {
    cameras = await availableCameras();
  } catch (_) {}
  runApp(const OptiRealApp());
}

void _initConsentAndAds() {
  final params = ConsentRequestParameters();
  ConsentInformation.instance.requestConsentInfoUpdate(
    params,
    () async {
      if (await ConsentInformation.instance.isConsentFormAvailable()) {
        ConsentForm.loadAndShowConsentFormIfRequired((_) {
          MobileAds.instance.initialize();
        });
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
        'open_cam': 'ABRIR CÂMERA',
        'version': 'Câmera Profissional HD • Versão 1.0',
        'creator': 'Criado por Lázaro Alves',
        'steady': 'Firme',
        'moving': 'Mantenha firme',
        'processing': 'Aplicando ótica HD sem distorção...',
        'analysis': 'ANÁLISE DE IMAGEM',
        'zoom_hint': 'Use dois dedos para dar zoom',
        'before_after': 'Antes / Depois',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal HD',
        'discard': 'DESCARTAR',
        'save_hd': 'SALVAR EM HD',
        'saving': 'SALVANDO...',
        'saved_done': 'SALVO NA GALERIA ✓',
        'new_photo': 'NOVA FOTO',
        'saved_msg': 'Foto HD salva na pasta OptiReal!',
        'ad_msg': 'Assista ao vídeo até o fim para salvar em HD.',
        'no_cam': 'Câmera indisponível neste aparelho',
      },
      'en': {
        'subtitle': 'True Sharpness & Vivid Colors',
        'open_cam': 'OPEN CAMERA',
        'version': 'Pro HD Camera • Version 1.0',
        'creator': 'Created by Lázaro Alves',
        'steady': 'Steady',
        'moving': 'Hold steady',
        'processing': 'Applying zero-distortion HD optics...',
        'analysis': 'IMAGE ANALYSIS',
        'zoom_hint': 'Pinch with two fingers to zoom',
        'before_after': 'Before / After',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal HD',
        'discard': 'DISCARD',
        'save_hd': 'SAVE IN HD',
        'saving': 'SAVING...',
        'saved_done': 'SAVED TO GALLERY ✓',
        'new_photo': 'NEW PHOTO',
        'saved_msg': 'HD photo saved to OptiReal folder!',
        'ad_msg': 'Watch the full video to save in HD.',
        'no_cam': 'Camera unavailable on this device',
      },
      'es': {
        'subtitle': 'Nitidez Real y Colores Vivos',
        'open_cam': 'ABRIR CÁMARA',
        'version': 'Cámara Profesional HD • Versión 1.0',
        'creator': 'Creado por Lázaro Alves',
        'steady': 'Firme',
        'moving': 'Mantén firme',
        'processing': 'Aplicando óptica HD sin distorsión...',
        'analysis': 'ANÁLISIS DE IMAGEN',
        'zoom_hint': 'Usa dos dedos para hacer zoom',
        'before_after': 'Antes / Después',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal HD',
        'discard': 'DESCARTAR',
        'save_hd': 'GUARDAR EN HD',
        'saving': 'GUARDANDO...',
        'saved_done': 'GUARDADO EN GALERÍA ✓',
        'new_photo': 'NUEVA FOTO',
        'saved_msg': '¡Foto HD guardada en la carpeta OptiReal!',
        'ad_msg': 'Mira el video completo para guardar en HD.',
        'no_cam': 'Cámara no disponible en este dispositivo',
      },
    };
    return data[appLang.value]?[key] ?? data['en']![key]!;
  }
}
class OptiRealApp extends StatelessWidget {
  const OptiRealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (_, __, ___) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'OptiReal',
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF101214),
            colorScheme: const ColorScheme.dark(primary: Color(0xFF00C853)),
          ),
          home: const WelcomeScreen(),
        );
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 12),
                Column(
                  children: [
                    Container(
                      width: 148,
                      height: 148,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF181A1D),
                        border: Border.all(color: Colors.white24, width: 4),
                        boxShadow: const [
                          BoxShadow(color: Colors.black87, blurRadius: 24, offset: Offset(0, 10)),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 108,
                            height: 108,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                              gradient: const RadialGradient(
                                colors: [Color(0xFF1E3A5F), Color(0xFF090D16)],
                              ),
                            ),
                            child: const Icon(Icons.camera_rounded, size: 54, color: Colors.white70),
                          ),
                          Positioned(
                            top: 16,
                            right: 18,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.white38),
                              ),
                              child: const Text('HD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'OptiReal',
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: 1.1),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      S.t('subtitle'),
                      style: const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _langBtn('pt', 'PT'),
                      _langBtn('en', 'EN'),
                      _langBtn('es', 'ES'),
                    ],
                  ),
                ),
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 6,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CameraScreen()),
                          );
                        },
                        icon: const Icon(Icons.camera_alt_rounded, size: 24),
                        label: Text(
                          S.t('open_cam'),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(S.t('version'), style: const TextStyle(fontSize: 12, color: Colors.white54)),
                    const SizedBox(height: 2),
                    Text(
                      S.t('creator'),
                      style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _langBtn(String code, String label) {
    final active = appLang.value == code;
    return GestureDetector(
      onTap: () => appLang.value = code,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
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
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _zoom = 1.0;
  double _baseZoom = 1.0;
  FlashMode _flash = FlashMode.off;
  bool _isBusy = false;
  bool _isSteady = true;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _lastMag = 9.8;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startStabilizer();
    if (cameras.isNotEmpty) {
      _initCam(0);
    }
  }

  void _startStabilizer() {
    try {
      _accelSub = accelerometerEventStream().listen((e) {
        final mag = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
        final diff = (mag - _lastMag).abs();
        _lastMag = mag;
        final steadyNow = diff < 0.85;
        if (steadyNow != _isSteady && mounted) {
          setState(() => _isSteady = steadyNow);
        }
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
    final cam = CameraController(
      cameras[index],
      ResolutionPreset.max,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await prev?.dispose();
    await cam.initialize();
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
      final pro = await Isolate.run(() => processOptiReal(raw, source));
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(originalBytes: raw, proBytes: pro),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _capture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isBusy) return;
    setState(() => _isBusy = true);
    try {
      int tries = 0;
      while (!_isSteady && tries < 4) {
        await Future.delayed(const Duration(milliseconds: 100));
        tries++;
      }
      await _controller!.setFocusMode(FocusMode.locked);
      final file = await _controller!.takePicture();
      await _controller!.setFocusMode(FocusMode.auto);
      final bytes = await file.readAsBytes();
      final isFront = cameras[_camIdx].lensDirection == CameraLensDirection.front;
      await _processPhoto(
        bytes,
        isFront ? PhotoSourceType.frontCam : PhotoSourceType.rearCam,
      );
    } catch (_) {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pickGallery() async {
    if (_isBusy) return;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    await _processPhoto(bytes, PhotoSourceType.gallery);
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
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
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
              final box = context.findRenderObject() as RenderBox;
              final off = Offset(
                d.localPosition.dx / box.size.width,
                d.localPosition.dy / box.size.height,
              );
              _controller!.setFocusPoint(off);
              _controller!.setExposurePoint(off);
            },
            child: CameraPreview(_controller!),
          ),
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: _isSteady ? const Color(0xFF00E676) : Colors.amber,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${_zoom.toStringAsFixed(1)}x • ${_isSteady ? S.t('steady') : S.t('moving')}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _flash == FlashMode.off ? Icons.flash_off_rounded : Icons.flash_on_rounded,
                    color: Colors.white,
                  ),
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
                IconButton(
                  icon: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 32),
                  onPressed: _pickGallery,
                ),
                GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white, size: 32),
                  onPressed: cameras.length > 1
                      ? () => _initCam((_camIdx + 1) % cameras.length)
                      : null,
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
                    Text(S.t('processing'), style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Uint8List processOptiReal(Uint8List rawBytes, PhotoSourceType source) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) return rawBytes;

  // Corrige orientação EXIF e desespelha apenas se vier da câmera frontal
  img.Image work = img.bakeOrientation(decoded);
  if (source == PhotoSourceType.frontCam) {
    work = img.flipHorizontal(work);
  }

  // Calibragem específica para cada lente (zero distorção geométrica)
  final double sharpAmount;
  final double vibranceAmount;
  final double shadowLift;
  final double contrastMix;

  switch (source) {
    case PhotoSourceType.rearCam:
      // Câmera traseira: nitidez máxima de cena e contraste profundo estilo Pro Max
      sharpAmount = 0.52;
      vibranceAmount = 0.24;
      shadowLift = 0.035;
      contrastMix = 0.38;
      break;
    case PhotoSourceType.frontCam:
      // Câmera frontal: suaviza ruído, ilumina rosto e protege a pele
      sharpAmount = 0.26;
      vibranceAmount = 0.16;
      shadowLift = 0.055;
      contrastMix = 0.24;
      break;
    case PhotoSourceType.gallery:
      // Galeria: equilíbrio universal sem granular retratos antigos
      sharpAmount = 0.38;
      vibranceAmount = 0.20;
      shadowLift = 0.04;
      contrastMix = 0.30;
      break;
  }

  final blurred = img.gaussianBlur(work.clone(), radius: 1);
  final w = work.width;
  final h = work.height;

  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p = work.getPixel(x, y);
      final b = blurred.getPixel(x, y);

      // 1. Nitidez óptica de contorno (Unsharp Mask controlado)
      double r = p.r + (p.r - b.r) * sharpAmount;
      double g = p.g + (p.g - b.g) * sharpAmount;
      double bl = p.b + (p.b - b.b) * sharpAmount;

      // 2. Curva tonal HDR (equilibra luzes altas e recupera sombras)
      r = _proToneCurve(r / 255.0, shadowLift, contrastMix) * 255.0;
      g = _proToneCurve(g / 255.0, shadowLift, contrastMix) * 255.0;
      bl = _proToneCurve(bl / 255.0, shadowLift, contrastMix) * 255.0;

      // 3. Vibrância inteligente com proteção natural de tons de pele
      final maxC = math.max(r, math.max(g, bl));
      final minC = math.min(r, math.min(g, bl));
      final sat = maxC == 0 ? 0.0 : (maxC - minC) / maxC;
      final skinGuard = (r > g && g > bl) ? 0.65 : 1.0;
      final boost = 1.0 + (vibranceAmount * (1.0 - sat) * skinGuard);
      final avg = (r + g + bl) / 3.0;

      r = avg + (r - avg) * boost;
      g = avg + (g - avg) * boost;
      bl = avg + (bl - avg) * boost;

      // 4. Calor dourado sutil característico de câmeras topo de linha
      r *= 1.015;
      bl *= 0.985;

      work.setPixelRgb(
        x,
        y,
        r.clamp(0, 255).toInt(),
        g.clamp(0, 255).toInt(),
        bl.clamp(0, 255).toInt(),
      );
    }
  }

  return Uint8List.fromList(img.encodeJpg(work, quality: 98));
}

double _proToneCurve(double v, double lift, double mix) {
  final c = v.clamp(0.0, 1.0);
  final lifted = c < 0.5 ? c + lift * (1.0 - (c * 2.0)) : c;
  final sCurve = lifted * lifted * (3.0 - 2.0 * lifted);
  return sCurve * mix + lifted * (1.0 - mix);
}

class ResultScreen extends StatefulWidget {
  final Uint8List originalBytes;
  final Uint8List proBytes;

  const ResultScreen({
    super.key,
    required this.originalBytes,
    required this.proBytes,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _showOriginal = false;
  bool _isSaving = false;
  bool _isSaved = false;
  RewardedAd? _rewardedAd;

  // ID oficial de teste do Google AdMob (troque pelo seu antes de publicar na Play Store)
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
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_) => _rewardedAd = null,
      ),
    );
  }

  Future<void> _savePhoto() async {
    if (_isSaving || _isSaved) return;
    setState(() => _isSaving = true);
    File? tempFile;
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/OptiReal_${DateTime.now().millisecondsSinceEpoch}.jpg';
      tempFile = File(path);
      await tempFile.writeAsBytes(widget.proBytes);
      await Gal.putImage(path, album: 'OptiReal');
      if (!mounted) return;
      setState(() => _isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.t('saved_msg')),
          backgroundColor: const Color(0xFF00C853),
        ),
      );
    } finally {
      try {
        if (tempFile != null && await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _onSaveTap() {
    if (_isSaving) return;
    if (_isSaved) {
      Navigator.pop(context);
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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(S.t('ad_msg'))),
            );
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
      canPop: !_isSaving,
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
                child: Text(
                  S.t('before_after'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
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
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _showOriginal ? S.t('original_tag') : S.t('pro_tag'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _showOriginal ? Colors.amber : const Color(0xFF00E676),
                        ),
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
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _isSaving ? null : () => Navigator.pop(context),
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSaved ? Colors.blueGrey : const Color(0xFF00C853),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _onSaveTap,
                        icon: Icon(_isSaved ? Icons.camera_alt_rounded : Icons.play_circle_fill_rounded),
                        label: Text(
                          _isSaving
                              ? S.t('saving')
                              : (_isSaved ? S.t('new_photo') : S.t('save_hd')),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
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
