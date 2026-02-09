import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/camera_provider.dart';
import '../providers/auth_provider.dart';
import '../models/photo_model.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _sortBy = 'date'; // date, filter, ratio
  String _filterBy = 'all'; // all, or specific filter
  String _ratioBy = 'all'; // all, or specific ratio
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CameraProvider>().refreshPhotos();
      }
    });
  }

  List<PhotoModel> _getFilteredPhotos(List<PhotoModel> photos) {
    List<PhotoModel> filtered = photos;

    // 필터별 필터링
    if (_filterBy != 'all') {
      filtered = filtered.where((photo) {
        return photo.variations.any((v) => v.filterId == _filterBy);
      }).toList();
    }

    // 비율별 필터링
    if (_ratioBy != 'all') {
      filtered = filtered.where((photo) {
        return photo.variations.any((v) => v.ratio == _ratioBy);
      }).toList();
    }

    // 정렬
    switch (_sortBy) {
      case 'filter':
        filtered.sort((a, b) =>
            a.variations.first.filterName.compareTo(b.variations.first.filterName));
        break;
      case 'ratio':
        filtered.sort((a, b) =>
            a.variations.first.ratio.compareTo(b.variations.first.ratio));
        break;
      case 'date':
      default:
        filtered.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, CameraProvider>(
      builder: (context, authProvider, cameraProvider, _) {
        // 로그인 또는 게스트 모드 확인
        if (!authProvider.canUseApp) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('앱을 사용할 수 없습니다'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
                    child: const Text('홈으로'),
                  ),
                ],
              ),
            ),
          );
        }

        final filteredPhotos = _getFilteredPhotos(cameraProvider.photos);

        return Scaffold(
          appBar: AppBar(
            title: const Text('갤러리'),
            actions: [
              IconButton(
                icon: Icon(_isGridView ? Icons.list : Icons.grid_3x3),
                onPressed: () {
                  setState(() {
                    _isGridView = !_isGridView;
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.of(context).pushNamed('/settings'),
              ),
            ],
          ),
          body: Column(
            children: [
              // 필터 및 정렬 옵션
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      // 정렬 옵션
                      const Chip(
                        label: Text('정렬'),
                        onDeleted: null,
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _sortBy,
                        items: const [
                          DropdownMenuItem(
                            value: 'date',
                            child: Text('날짜순'),
                          ),
                          DropdownMenuItem(
                            value: 'filter',
                            child: Text('필터순'),
                          ),
                          DropdownMenuItem(
                            value: 'ratio',
                            child: Text('비율순'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _sortBy = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      // 필터 옵션
                      Chip(
                        label: const Text('필터'),
                        onDeleted: null,
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _filterBy,
                        items: [
                          const DropdownMenuItem(
                            value: 'all',
                            child: Text('모든 필터'),
                          ),
                          ...cameraProvider.filters.map((filter) {
                            return DropdownMenuItem(
                              value: filter.id,
                              child: Text(filter.name),
                            );
                          }],
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _filterBy = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      // 비율 옵션
                      const Chip(
                        label: Text('비율'),
                        onDeleted: null,
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _ratioBy,
                        items: const [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text('모든 비율'),
                          ),
                          DropdownMenuItem(
                            value: '1:1',
                            child: Text('1:1'),
                          ),
                          DropdownMenuItem(
                            value: '4:3',
                            child: Text('4:3'),
                          ),
                          DropdownMenuItem(
                            value: '16:9',
                            child: Text('16:9'),
                          ),
                          DropdownMenuItem(
                            value: '3:2',
                            child: Text('3:2'),
                          ),
                          DropdownMenuItem(
                            value: '9:16',
                            child: Text('9:16'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _ratioBy = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // 사진 목록
              Expanded(
                child: cameraProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredPhotos.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.photo_library, size: 64, color: Colors.grey),
                                const SizedBox(height: 16),
                                const Text('촬영한 사진이 없습니다'),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () =>
                                      Navigator.of(context).pushNamed('/camera'),
                                  child: const Text('카메라로 이동'),
                                ),
                              ],
                            ),
                          )
                        : _isGridView
                            ? GridView.builder(
                                padding: const EdgeInsets.all(8),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: filteredPhotos.length,
                                itemBuilder: (context, index) {
                                  final photo = filteredPhotos[index];
                                  final firstVariation = photo.variations.isNotEmpty
                                      ? photo.variations.first
                                      : null;

                                  return GestureDetector(
                                    onTap: () {
                                      _showPhotoDetail(context, photo);
                                    },
                                    child: Card(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          firstVariation != null
                                              ? Image.network(
                                                  firstVariation.imageUrl,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (context, error, stackTrace) {
                                                    return Container(
                                                      color: Colors.grey[300],
                                                      child: const Icon(Icons.error),
                                                    );
                                                  },
                                                )
                                              : Container(
                                                  color: Colors.grey[300],
                                                ),
                                          Positioned(
                                            bottom: 0,
                                            left: 0,
                                            right: 0,
                                            child: Container(
                                              color: Colors.black54,
                                              padding: const EdgeInsets.all(8),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    firstVariation?.filterName ?? '알 수 없음',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    firstVariation?.ratio ?? '1:1',
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: filteredPhotos.length,
                                itemBuilder: (context, index) {
                                  final photo = filteredPhotos[index];
                                  final firstVariation = photo.variations.isNotEmpty
                                      ? photo.variations.first
                                      : null;

                                  return GestureDetector(
                                    onTap: () {
                                      _showPhotoDetail(context, photo);
                                    },
                                    child: Card(
                                      margin: const EdgeInsets.symmetric(vertical: 8),
                                      child: ListTile(
                                        leading: firstVariation != null
                                            ? Image.network(
                                                firstVariation.imageUrl,
                                                width: 80,
                                                height: 80,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (context, error, stackTrace) {
                                                  return Container(
                                                    width: 80,
                                                    height: 80,
                                                    color: Colors.grey[300],
                                                    child: const Icon(Icons.error),
                                                  );
                                                },
                                              )
                                            : Container(
                                                width: 80,
                                                height: 80,
                                                color: Colors.grey[300],
                                              ),
                                        title: Text(
                                          firstVariation?.filterName ?? '알 수 없음',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '비율: ${firstVariation?.ratio ?? "1:1"}',
                                            ),
                                            Text(
                                              '촬영: ${photo.capturedAt.toString().split('.')[0]}',
                                            ),
                                          ],
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.delete),
                                          onPressed: () {
                                            _confirmDelete(context, photo.id);
                                          },
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPhotoDetail(BuildContext context, PhotoModel photo) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '촬영 상세 정보',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (photo.variations.isNotEmpty)
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: photo.variations.length,
                    itemBuilder: (context, index) {
                      final variation = photo.variations[index];
                      return Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Image.network(
                              variation.imageUrl,
                              width: 200,
                              height: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 200,
                                  height: 200,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.error),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            Text(
                              variation.filterName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(variation.ratio),
                            Text(
                              '신뢰도: ${(variation.confidence * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '촬영 일시: ${photo.capturedAt}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '변형 개수: ${photo.variations.length}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _confirmDelete(context, photo.id);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('삭제'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('공유 기능은 준비 중입니다')),
                            );
                          },
                          child: const Text('공유'),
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

  void _confirmDelete(BuildContext context, String photoId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('사진 삭제'),
          content: const Text('이 사진을 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<CameraProvider>().deletePhoto(photoId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('사진이 삭제되었습니다')),
                );
              },
              child: const Text('삭제', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
