import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import '../providers/camera_provider.dart';
import '../providers/auth_provider.dart';
import '../services/camera_service.dart';
import '../models/photo_model.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraService _cameraService;
  bool _isCameraInitialized = false;
  bool _showGridOverlay = true;

  @override
  void initState() {
    super.initState();
    _cameraService = CameraService();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.initializeCameras();
      final success = await _cameraService.initializeCamera();
      if (success) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _takePicture() async {
    final cameraProvider = context.read<CameraProvider>();
    final authProvider = context.read<AuthProvider>();

    // 로그인 또는 게스트 모드 확인
    if (!authProvider.canUseApp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('앱을 사용할 수 없습니다')),
      );
      return;
    }

    cameraProvider.setProcessing(true);

    try {
      // 사진 촬영
      final imageFile = await _cameraService.takePicture();
      if (imageFile == null) {
        throw Exception('사진 촬영 실패');
      }

      // 이미지 로드
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception('이미지 디코딩 실패');
      }

      // 선택된 필터로 처리된 이미지들 생성
      final variations = <PhotoVariation>[];
      final ratios = ['1:1', '4:3', '16:9', '9:16'];

      for (final filter in cameraProvider.filters) {
        for (final ratio in ratios) {
          // 비율에 맞게 크롭
          var processedImage = CameraService.cropToRatio(image, ratio);
          if (processedImage == null) continue;

          // 필터 적용
          processedImage = CameraService.applyFilter(
            processedImage,
            filter.id,
            intensity: filter.intensity,
            grain: filter.grain,
            vignette: filter.vignette,
            sharpness: filter.sharpness,
            colorTemperature: filter.colorTemperature,
          );

          if (processedImage != null) {
            // 이미지를 파일로 저장
            final fileName =
                'photo_${DateTime.now().millisecondsSinceEpoch}_${filter.id}_$ratio.jpg';
            final tempDir = Directory.systemTemp;
            final file = File('${tempDir.path}/$fileName');
            final encoded = img.encodeJpg(processedImage, quality: 90);
            await file.writeAsBytes(encoded);

            variations.add(
              PhotoVariation(
                id: '${filter.id}_$ratio',
                filterId: filter.id,
                filterName: filter.name,
                ratio: ratio,
                imageUrl: file.path,
                confidence: 0.9,
              ),
            );
          }
        }
      }

      // 원본 이미지 저장
      final originalFileName =
          'photo_${DateTime.now().millisecondsSinceEpoch}_original.jpg';
      final tempDir = Directory.systemTemp;
      final originalFile = File('${tempDir.path}/$originalFileName');
      final originalEncoded = img.encodeJpg(image, quality: 95);
      await originalFile.writeAsBytes(originalEncoded);

      // Photo 모델 생성
      final photo = PhotoModel(
        id: 'photo_${DateTime.now().millisecondsSinceEpoch}',
        originalUrl: originalFile.path,
        variations: variations,
        capturedAt: DateTime.now(),
      );

      // 갤러리에 추가
      cameraProvider.addPhoto(photo);

      // 성공 메시지
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('사진이 촬영되었습니다 (${variations.length}개 변형)'),
            duration: const Duration(seconds: 2),
          ),
        );

        // Photo Booth 프리뷰로 이동
        context.push('/photo-booth', extra: photo);
      }
    } catch (e) {
      debugPrint('Error taking picture: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('사진 촬영 실패: $e')),
        );
      }
    } finally {
      cameraProvider.setProcessing(false);
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _cameraService.switchCamera();
      setState(() {});
    } catch (e) {
      debugPrint('Error switching camera: $e');
    }
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, CameraProvider>(
      builder: (context, authProvider, cameraProvider, _) {
        if (!authProvider.isAuthenticated) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('로그인이 필요합니다'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('홈으로'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('카메라 촬영'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          body: Column(
            children: [
              // 카메라 뷰
              Expanded(
                child: _isCameraInitialized &&
                        _cameraService.controller != null &&
                        _cameraService.controller!.value.isInitialized
                    ? Stack(
                        children: [
                          CameraPreview(_cameraService.controller!),
                          // 그리드 오버레이
                          if (_showGridOverlay)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: GridPainter(),
                              ),
                            ),
                        ],
                      )
                    : Container(
                        color: Colors.black,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              const Text(
                                '카메라 초기화 중...',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              // 컨트롤 패널
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  border: Border(
                    top: BorderSide(color: Colors.grey[800]!),
                  ),
                ),
                child: Column(
                  children: [
                    // 필터 선택
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: cameraProvider.filters.length,
                        itemBuilder: (context, index) {
                          final filter = cameraProvider.filters[index];
                          final isSelected =
                              cameraProvider.selectedFilter?.id == filter.id;

                          return GestureDetector(
                            onTap: () {
                              cameraProvider.selectFilter(filter);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF2563EB)
                                      : Colors.grey[700]!,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    filter.name,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    filter.category,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 비율 선택
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: ['1:1', '4:3', '16:9', '9:16'].map((ratio) {
                        final isSelected = cameraProvider.selectedRatio == ratio;
                        return GestureDetector(
                          onTap: () {
                            cameraProvider.selectRatio(ratio);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2563EB)
                                    : Colors.grey[700]!,
                              ),
                            ),
                            child: Text(
                              ratio,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    // 버튼 행
                    Row(
                      children: [
                        // 그리드 토글
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _showGridOverlay = !_showGridOverlay;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            child: Icon(
                              _showGridOverlay
                                  ? Icons.grid_on
                                  : Icons.grid_off,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // 촬영 버튼
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: cameraProvider.isProcessing ||
                                    !_isCameraInitialized
                                ? null
                                : _takePicture,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: cameraProvider.isProcessing
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    '촬영',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // 카메라 전환
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _switchCamera,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            child: const Icon(
                              Icons.flip_camera_android,
                              color: Color(0xFF2563EB),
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
        );
      },
    );
  }
}

// 그리드 오버레이 페인터
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1;

    // 수직선
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(size.width * i / 3, 0),
        Offset(size.width * i / 3, size.height),
        paint,
      );
    }

    // 수평선
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(0, size.height * i / 3),
        Offset(size.width, size.height * i / 3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) => false;
}
