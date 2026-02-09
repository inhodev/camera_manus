import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:math';
import 'package:image/image.dart' as img;

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;

  CameraController? get controller => _controller;
  List<CameraDescription>? get cameras => _cameras;

  Future<void> initializeCameras() async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      debugPrint('Error initializing cameras: $e');
    }
  }

  Future<bool> initializeCamera({
    int cameraIndex = 0,
    ResolutionPreset resolutionPreset = ResolutionPreset.high,
  }) async {
    try {
      if (_cameras == null || _cameras!.isEmpty) {
        await initializeCameras();
      }

      if (_cameras == null || _cameras!.isEmpty) {
        debugPrint('No cameras available');
        return false;
      }

      final cameraIndex0 = cameraIndex < _cameras!.length ? cameraIndex : 0;
      _controller = CameraController(
        _cameras![cameraIndex0],
        resolutionPreset,
        enableAudio: false,
      );

      await _controller!.initialize();
      return true;
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      return false;
    }
  }

  Future<XFile?> takePicture() async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        debugPrint('Camera is not initialized');
        return null;
      }

      final image = await _controller!.takePicture();
      return image;
    } catch (e) {
      debugPrint('Error taking picture: $e');
      return null;
    }
  }

  Future<String?> takePictureAsBase64() async {
    try {
      final image = await takePicture();
      if (image == null) return null;

      final bytes = await image.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      debugPrint('Error converting picture to base64: $e');
      return null;
    }
  }

  Future<void> switchCamera() async {
    try {
      if (_cameras == null || _cameras!.length < 2) {
        debugPrint('Not enough cameras available');
        return;
      }

      final currentLensDirection = _controller!.description.lensDirection;
      final newCameraIndex = currentLensDirection == CameraLensDirection.front
          ? _cameras!.indexWhere(
              (camera) => camera.lensDirection == CameraLensDirection.back)
          : _cameras!.indexWhere(
              (camera) => camera.lensDirection == CameraLensDirection.front);

      if (newCameraIndex == -1) {
        debugPrint('Camera not found');
        return;
      }

      await _controller?.dispose();
      await initializeCamera(cameraIndex: newCameraIndex);
    } catch (e) {
      debugPrint('Error switching camera: $e');
    }
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }

  // 이미지 필터 적용
  static img.Image? applyFilter(
    img.Image image,
    String filterId, {
    double intensity = 1.0,
    double grain = 0.5,
    double vignette = 0.3,
    double sharpness = 0.5,
    double colorTemperature = 0.0,
  }) {
    try {
      var result = image.clone();

      // 필터별 효과 적용
      switch (filterId) {
        case 'kodak-gold':
          result = _applyKodakGold(result, intensity);
          break;
        case 'fuji-provia':
          result = _applyFujiProvia(result, intensity);
          break;
        case 'fuji-velvia':
          result = _applyFujiVelvia(result, intensity);
          break;
        case 'polaroid-sx70':
          result = _applyPolaroidSX70(result, intensity);
          break;
        case 'holga':
          result = _applyHolga(result, intensity);
          break;
        case 'lca':
          result = _applyLCA(result, intensity);
          break;
        case 'blade-runner':
          result = _applyBladeRunner(result, intensity);
          break;
        case 'wes-anderson':
          result = _applyWesAnderson(result, intensity);
          break;
        case 'golden-hour':
          result = _applyGoldenHour(result, intensity);
          break;
        case 'blue-hour':
          result = _applyBlueHour(result, intensity);
          break;
        default:
          break;
      }

      // 그레인 효과
      if (grain > 0) {
        result = _addGrain(result, grain);
      }

      // 비네팅 효과
      if (vignette > 0) {
        result = _addVignette(result, vignette);
      }

      // 색온도 조정
      if (colorTemperature != 0) {
        result = _adjustColorTemperature(result, colorTemperature);
      }

      // 샤프니스 조정
      if (sharpness > 0) {
        result = _adjustSharpness(result, sharpness);
      }

      return result;
    } catch (e) {
      debugPrint('Error applying filter: $e');
      return null;
    }
  }

  // 개별 필터 구현
  static img.Image _applyKodakGold(img.Image image, double intensity) {
    // 따뜻하고 생생한 색감
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.05 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 - 0.1 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyFujiProvia(img.Image image, double intensity) {
    // 선명하고 정확한 색감
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.05 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.05 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.05 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyFujiVelvia(img.Image image, double intensity) {
    // 포화도 높은 색감
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.15 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.15 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyPolaroidSX70(img.Image image, double intensity) {
    // 따뜻한 톤의 폴라로이드 느낌
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.2 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 - 0.15 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyHolga(img.Image image, double intensity) {
    // 비네팅과 색수차가 있는 톤
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 - 0.05 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.15 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyLCA(img.Image image, double intensity) {
    // 높은 채도와 비네팅
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.2 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.15 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyBladeRunner(img.Image image, double intensity) {
    // 어두운 톤의 시네마틱 무드
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 - 0.2 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 - 0.1 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyWesAnderson(img.Image image, double intensity) {
    // 파스텔 톤의 대칭적 미학
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.1 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.15 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.2 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyGoldenHour(img.Image image, double intensity) {
    // 따뜻한 황금빛 톤
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + 0.25 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 + 0.15 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 - 0.2 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _applyBlueHour(img.Image image, double intensity) {
    // 차가운 파란빛 톤
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 - 0.15 * intensity)).toInt().clamp(0, 255);
      final g = (pixel.g * (1 - 0.1 * intensity)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 + 0.25 * intensity)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _addGrain(img.Image image, double intensity) {
    // 그레인 효과 추가
    final random = DateTime.now().millisecond;
    var result = image.clone();
    for (var pixel in result) {
      final grain =
          ((random * pixel.r) % 256 * intensity).toInt().clamp(-50, 50);
      final r = (pixel.r + grain).clamp(0, 255);
      final g = (pixel.g + grain).clamp(0, 255);
      final b = (pixel.b + grain).clamp(0, 255);
      pixel
        ..r = r
        ..g = g
        ..b = b;
    }
    return result;
  }

  static img.Image _addVignette(img.Image image, double intensity) {
    // 비네팅 효과 추가
    var result = image.clone();
    final centerX = image.width / 2;
    final centerY = image.height / 2;
    final maxDistance =
        sqrt(centerX * centerX + centerY * centerY);

    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final dx = x - centerX;
        final dy = y - centerY;
        final distance = sqrt(dx * dx + dy * dy);
        final vignetteFactor = 1 - (distance / maxDistance) * intensity;

        final pixel = result.getPixelSafe(x, y);
        final r = (pixel.r * vignetteFactor).toInt().clamp(0, 255);
        final g = (pixel.g * vignetteFactor).toInt().clamp(0, 255);
        final b = (pixel.b * vignetteFactor).toInt().clamp(0, 255);
        result.setPixelRgba(x, y, r, g, b, pixel.a);
      }
    }
    return result;
  }

  static img.Image _adjustColorTemperature(
      img.Image image, double temperature) {
    // 색온도 조정
    var result = image.clone();
    for (var pixel in result) {
      final r = (pixel.r * (1 + temperature * 0.1)).toInt().clamp(0, 255);
      final b = (pixel.b * (1 - temperature * 0.1)).toInt().clamp(0, 255);
      pixel
        ..r = r
        ..b = b;
    }
    return result;
  }

  static img.Image _adjustSharpness(img.Image image, double sharpness) {
    // 샤프니스 조정 (간단한 구현)
    return image;
  }

  // 이미지 크롭 (비율에 따라)
  static img.Image? cropToRatio(img.Image image, String ratio) {
    try {
      final ratios = ratio.split(':');
      if (ratios.length != 2) return image;

      final ratioX = double.parse(ratios[0]);
      final ratioY = double.parse(ratios[1]);
      final targetRatio = ratioX / ratioY;

      final currentRatio = image.width / image.height;

      int newWidth = image.width;
      int newHeight = image.height;

      if (currentRatio > targetRatio) {
        newWidth = (image.height * targetRatio).toInt();
      } else {
        newHeight = (image.width / targetRatio).toInt();
      }

      final x = (image.width - newWidth) ~/ 2;
      final y = (image.height - newHeight) ~/ 2;

      return img.copyCrop(
        image,
        x: x,
        y: y,
        width: newWidth,
        height: newHeight,
      );
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return image;
    }
  }
}
