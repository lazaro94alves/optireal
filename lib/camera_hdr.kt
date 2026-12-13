import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;

const MethodChannel hdrChannel = MethodChannel('com.lazaro.optireal/hdr');
final ValueNotifier<String> appLang = ValueNotifier<String>('en');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sysLang = ui.PlatformDispatcher.instance.locale.languageCode;
  const supported = ['pt', 'en', 'es', 'fr', 'de', 'it', 'hi', 'ar', 'ru', 'ja', 'ko'];
  appLang.value = supported.contains(sysLang) ? sysLang : 'en';

  _initConsentAndAds();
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
        'subtitle': 'Hardware HDR & IA Neural Real',
        'open_cam': 'CÂMERA HDR PRO',
        'open_gal': 'MELHORAR DA GALERIA',
        'no_net': 'Conecte-se à internet para usar o OptiReal.',
        'version': 'Câmera Profissional HD • Versão 1.0',
        'creator': 'Criado por Lázaro Alves',
        'processing': 'Processando Hardware HDR + IA Neural 4K...',
        'analysis': 'ANÁLISE DE IMAGEM',
        'zoom_hint': 'Use dois dedos para dar zoom',
        'before_after': 'Antes / Depois',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal Neural HDR',
        'style_nat': 'Natural Pro',
        'style_vib': 'Vibrante',
        'style_nit': 'Noturno',
        'intensity': 'Intensidade',
        'discard': 'DESCARTAR',
        'save_hd': 'SALVAR EM HD',
        'saving': 'SALVANDO...',
        'new_photo': 'NOVA FOTO',
        'saved_msg': 'Foto HD salva na pasta OptiReal!',
        'ad_msg': 'Assista ao vídeo até o fim para salvar em HD.',
      },
      'en': {
        'subtitle': 'Hardware HDR & Real Neural AI',
        'open_cam': 'HDR PRO CAMERA',
        'open_gal': 'ENHANCE FROM GALLERY',
        'no_net': 'Connect to the internet to use OptiReal.',
        'version': 'Pro HD Camera • Version 1.0',
        'creator': 'Created by Lázaro Alves',
        'processing': 'Processing Hardware HDR + 4K Neural AI...',
        'analysis': 'IMAGE ANALYSIS',
        'zoom_hint': 'Pinch with two fingers to zoom',
        'before_after': 'Before / After',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal Neural HDR',
        'style_nat': 'Natural Pro',
        'style_vib': 'Vibrant',
        'style_nit': 'Night Mode',
        'intensity': 'Intensity',
        'discard': 'DISCARD',
        'save_hd': 'SAVE IN HD',
        'saving': 'SAVING...',
        'new_photo': 'NEW PHOTO',
        'saved_msg': 'HD photo saved to OptiReal folder!',
        'ad_msg': 'Watch the full video to save in HD.',
      },
      'es': {
        'subtitle': 'Hardware HDR e IA Neural Real',
        'open_cam': 'CÁMARA HDR PRO',
        'open_gal': 'MEJORAR DE GALERÍA',
        'no_net': 'Conéctate a internet para usar OptiReal.',
        'version': 'Cámara Profesional HD • Versión 1.0',
        'creator': 'Creado por Lázaro Alves',
        'processing': 'Procesando Hardware HDR + IA Neural 4K...',
        'analysis': 'ANÁLISIS DE IMAGEN',
        'zoom_hint': 'Usa dos dedos para hacer zoom',
        'before_after': 'Antes / Después',
        'original_tag': 'Original',
        'pro_tag': 'OptiReal Neural HDR',
        'style_nat': 'Natural Pro',
        'style_vib': 'Vibrante',
        'style_nit': 'Nocturno',
        'intensity': 'Intensidad',
        'discard': 'DESCARTAR',
        'save_hd': 'GUARDAR EN HD',
        'saving': 'GUARDANDO...',
        'new_photo': 'NUEVA FOTO',
        'saved_msg': '¡Foto HD guardada en la carpeta OptiReal!',
        'ad_msg': 'Mira el video completo para guardar en HD.',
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

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isBusy = false;

  Future<bool> _hasInternet() async {
    try {
      final host = 'clients3' '.google.com';
      final res = await http.get(Uri.https(host, '/generate_204')).timeout(const Duration(seconds: 4));
      return res.statusCode == 204 || res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<void> _openHardwareHdrCamera({bool front = false}) async {
    if (_isBusy) return;
    if (!await _hasInternet()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: Colors.redAccent));
      return;
    }
    try {
      final String? photoPath = await hdrChannel.invokeMethod('captureHardwareHdr', {'front': front});
      if (photoPath == null || photoPath.isEmpty) return;
      final bytes = await File(photoPath).readAsBytes();
      await _runNeuralPipeline(bytes, isSelfie: front);
    } catch (_) {}
  }

  Future<void> _pickFromGallery() async {
    if (_isBusy) return;
    if (!await _hasInternet()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: Colors.redAccent));
      return;
    }
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    await _runNeuralPipeline(bytes, isSelfie: false);
  }

  Future<void> _runNeuralPipeline(Uint8List rawBytes, {required bool isSelfie}) async {
    setState(() => _isBusy = true);
    try {
      final styles = await enhanceWithNeuralAndHdr(rawBytes, isSelfie: isSelfie);
      if (!mounted) return;
      setState(() => _isBusy = false);
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(originalBytes: styles['orig']!, styles: styles)),
      );
    } catch (_) {
      if (mounted) setState(() => _isBusy = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (_, __, ___) {
        return Scaffold(
          body: Stack(
            children: [
              Container(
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
                              height: 58,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00C853),
                                  foregroundColor: Colors.white,
                                  elevation: 8,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                                onPressed: () => _openHardwareHdrCamera(front: false),
                                icon: const Icon(Icons.camera_alt_rounded, size: 25),
                                label: Text(S.t('open_cam'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white30, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: _pickFromGallery,
                                icon: const Icon(Icons.photo_library_rounded, size: 22),
                                label: Text(S.t('open_gal'), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 16),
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
Future<Map<String, Uint8List>> enhanceWithNeuralAndHdr(Uint8List rawBytes, {required bool isSelfie}) async {
  Uint8List? modelBytes;
  try {
    final bd = await rootBundle.load('assets/models/esrgan.tflite');
    if (bd.lengthInBytes > 10000) {
      modelBytes = bd.buffer.asUint8List();
    }
  } catch (_) {}

  return compute(_neuralAndOpticsIsolate, {
    'bytes': rawBytes,
    'isSelfie': isSelfie,
    'model': modelBytes,
  });
}

Map<String, Uint8List> _neuralAndOpticsIsolate(Map<String, dynamic> args) {
  final Uint8List rawBytes = args['bytes'];
  final bool isSelfie = args['isSelfie'] == true;
  final Uint8List? modelBytes = args['model'];

  final decoded = img.decodeImage(rawBytes)!;
  img.Image oriented = img.bakeOrientation(decoded);
  if (isSelfie) oriented = img.flipHorizontal(oriented);
  final Uint8List cleanOrig = Uint8List.fromList(img.encodeJpg(oriented, quality: 95));

  img.Image neuralImg = oriented;
  if (modelBytes != null) {
    try {
      final interpreter = Interpreter.fromBuffer(modelBytes);
      final inShape = interpreter.getInputTensor(0).shape;
      final outShape = interpreter.getOutputTensor(0).shape;
      final inH = inShape[1], inW = inShape[2];
      final outH = outShape[1], outW = outShape[2];

      final resized = img.copyResize(oriented, width: inW, height: inH, interpolation: img.Interpolation.cubic);
      final input = List.generate(1, (_) => List.generate(inH, (y) => List.generate(inW, (x) {
        final p = resized.getPixel(x, y);
        return [p.r.toDouble(), p.g.toDouble(), p.b.toDouble()];
      })));
      final output = List.generate(1, (_) => List.generate(outH, (_) => List.generate(outW, (_) => [0.0, 0.0, 0.0])));

      interpreter.run(input, output);
      interpreter.close();

      final sr = img.Image(width: outW, height: outH);
      for (int y = 0; y < outH; y++) {
        for (int x = 0; x < outW; x++) {
          final px = output[0][y][x];
          sr.setPixelRgba(x, y, px[0].round().clamp(0, 255), px[1].round().clamp(0, 255), px[2].round().clamp(0, 255), 255);
        }
      }
      neuralImg = img.copyResize(sr, width: oriented.width, height: oriented.height, interpolation: img.Interpolation.cubic);
    } catch (_) {}
  }

  final natBytes = _finishProLook(neuralImg, blackCut: 10, whiteCut: 246, satBoost: 0.22, shadowLift: 0.18, warm: 3.0);
  final vibBytes = _finishProLook(neuralImg, blackCut: 14, whiteCut: 243, satBoost: 0.35, shadowLift: 0.22, warm: 5.0);
  final nitBytes = _finishProLook(neuralImg, blackCut: 6, whiteCut: 249, satBoost: 0.18, shadowLift: 0.36, warm: 2.0);

  return {'orig': cleanOrig, 'nat': natBytes, 'vib': vibBytes, 'nit': nitBytes};
}

Uint8List _finishProLook(
  img.Image src, {
  required double blackCut,
  required double whiteCut,
  required double satBoost,
  required double shadowLift,
  required double warm,
}) {
  final w = src.width, h = src.height;
  final out = img.Image(width: w, height: h);
  final span = (whiteCut - blackCut).clamp(180.0, 255.0);

  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p = src.getPixel(x, y);
      double r = ((p.r - blackCut) * 255.0 / span).clamp(0.0, 255.0);
      double g = ((p.g - blackCut) * 255.0 / span).clamp(0.0, 255.0);
      double b = ((p.b - blackCut) * 255.0 / span).clamp(0.0, 255.0);

      r = (r + warm).clamp(0.0, 255.0);
      g = (g + warm * 0.3).clamp(0.0, 255.0);
      b = (b - warm * 0.5).clamp(0.0, 255.0);

      final lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0;
      final lift = 1.0 + shadowLift * math.pow(1.0 - lum, 2.3);
      r = _acesFilmic((r * lift) / 255.0) * 255.0;
      g = _acesFilmic((g * lift) / 255.0) * 255.0;
      b = _acesFilmic((b * lift) / 255.0) * 255.0;

      final maxC = math.max(r, math.max(g, b));
      final minC = math.min(r, math.min(g, b));
      final curSat = maxC > 0 ? (maxC - minC) / maxC : 0.0;
      final vibrance = 1.0 + satBoost * (1.0 - curSat);
      final gray = 0.299 * r + 0.587 * g + 0.114 * b;

      out.setPixelRgba(x, y, (gray + (r - gray) * vibrance).clamp(0, 255).toInt(), (gray + (g - gray) * vibrance).clamp(0, 255).toInt(), (gray + (b - gray) * vibrance).clamp(0, 255).toInt(), 255);
    }
  }
  return Uint8List.fromList(img.encodeJpg(out, quality: 96));
}

double _acesFilmic(double x) {
  final v = x * 1.16;
  final num = v * (2.51 * v + 0.03);
  final den = v * (2.43 * v + 0.59) + 0.14;
  return (num / den).clamp(0.0, 1.0);
}
class ResultScreen extends StatefulWidget {
  final Uint8List originalBytes;
  final Map<String, Uint8List> styles;
  const ResultScreen({super.key, required this.originalBytes, required this.styles});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  String _selectedStyle = 'nat';
  double _intensity = 0.85;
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

  void _backHome() {
    Navigator.pop(context);
  }

  Future<Uint8List> _buildFinalExport() async {
    final styledBytes = widget.styles[_selectedStyle] ?? widget.originalBytes;
    if (_intensity >= 0.98) return styledBytes;
    if (_intensity <= 0.02) return widget.originalBytes;
    return compute(_blendImagesIsolate, {
      'orig': widget.originalBytes,
      'styled': styledBytes,
      'alpha': _intensity,
    });
  }

  Future<void> _savePhoto() async {
    if (_isSaving || _isSaved) return;
    setState(() => _isSaving = true);
    try {
      final finalBytes = await _buildFinalExport();
      await SaverGallery.saveImage(
        finalBytes,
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
      _backHome();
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
    final activePro = widget.styles[_selectedStyle] ?? widget.originalBytes;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSaving) _backHome();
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
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.memory(widget.originalBytes, fit: BoxFit.contain, gaplessPlayback: true),
                          if (!_showOriginal)
                            Opacity(
                              opacity: _intensity,
                              child: Image.memory(activePro, fit: BoxFit.contain, gaplessPlayback: true),
                            ),
                        ],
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
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
              color: const Color(0xFF101214),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _styleChip('nat', S.t('style_nat')),
                      const SizedBox(width: 8),
                      _styleChip('vib', S.t('style_vib')),
                      const SizedBox(width: 8),
                      _styleChip('nit', S.t('style_nit')),
                    ],
                  ),
                  Row(
                    children: [
                      Text('${S.t('intensity')} ${(_intensity * 100).round()}%', style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Slider(
                          value: _intensity,
                          min: 0.0,
                          max: 1.0,
                          activeColor: const Color(0xFF00C853),
                          inactiveColor: Colors.white24,
                          onChanged: _isSaved ? null : (v) => setState(() => _intensity = v),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                            onPressed: _isSaving ? null : _backHome,
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(S.t('discard'), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 52,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _styleChip(String id, String label) {
    final active = _selectedStyle == id;
    return Expanded(
      child: GestureDetector(
        onTap: _isSaved ? null : () => setState(() => _selectedStyle = id),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF00C853) : Colors.white10,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? Colors.black : Colors.white)),
        ),
      ),
    );
  }
}

Uint8List _blendImagesIsolate(Map<String, dynamic> args) {
  final orig = img.decodeImage(args['orig'] as Uint8List)!;
  final styled = img.decodeImage(args['styled'] as Uint8List)!;
  final double a = args['alpha'];
  final double inv = 1.0 - a;
  final w = orig.width, h = orig.height;
  final out = img.Image(width: w, height: h);
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p1 = orig.getPixel(x, y);
      final p2 = styled.getPixel(x, y);
      out.setPixelRgba(
        x,
        y,
        (p1.r * inv + p2.r * a).round().clamp(0, 255),
        (p1.g * inv + p2.g * a).round().clamp(0, 255),
        (p1.b * inv + p2.b * a).round().clamp(0, 255),
        255,
      );
    }
  }
  return Uint8List.fromList(img.encodeJpg(out, quality: 96));
}
