import 'package:flutter/material.dart';
import '../models/filter_model.dart';
import '../models/photo_model.dart';

class CameraProvider extends ChangeNotifier {
  List<FilterModel> _filters = [];
  List<PhotoModel> _photos = [];
  FilterModel? _selectedFilter;
  String _selectedRatio = '1:1';
  bool _showGridOverlay = true;
  bool _isProcessing = false;

  List<FilterModel> get filters => _filters;
  List<PhotoModel> get photos => _photos;
  FilterModel? get selectedFilter => _selectedFilter;
  String get selectedRatio => _selectedRatio;
  bool get showGridOverlay => _showGridOverlay;
  bool get isProcessing => _isProcessing;

  CameraProvider() {
    _initializeFilters();
  }

  void _initializeFilters() {
    _filters = [
      FilterModel(
        id: 'kodak-gold',
        name: '코닥 골드 200',
        category: '필름',
        description: '따뜻하고 생생한 색감',
      ),
      FilterModel(
        id: 'fuji-provia',
        name: '후지 프로비아',
        category: '필름',
        description: '선명하고 정확한 색감',
      ),
      FilterModel(
        id: 'fuji-velvia',
        name: '후지 벨비아',
        category: '필름',
        description: '포화도 높은 색감',
      ),
      FilterModel(
        id: 'polaroid-sx70',
        name: '폴라로이드 SX-70',
        category: '빈티지',
        description: '따뜻한 톤의 폴라로이드 느낌',
      ),
      FilterModel(
        id: 'holga',
        name: '홀가',
        category: '빈티지',
        description: '비네팅과 색수차가 있는 톤',
      ),
      FilterModel(
        id: 'lca',
        name: 'LC-A',
        category: '빈티지',
        description: '높은 채도와 비네팅',
      ),
      FilterModel(
        id: 'blade-runner',
        name: '블레이드 러너',
        category: '시네마틱',
        description: '어두운 톤의 시네마틱 무드',
      ),
      FilterModel(
        id: 'wes-anderson',
        name: '웨스 앤더슨',
        category: '시네마틱',
        description: '파스텔 톤의 대칭적 미학',
      ),
      FilterModel(
        id: 'golden-hour',
        name: '골든 아워',
        category: '분위기',
        description: '따뜻한 황금빛 톤',
      ),
      FilterModel(
        id: 'blue-hour',
        name: '블루 아워',
        category: '분위기',
        description: '차가운 파란빛 톤',
      ),
    ];
  }

  void selectFilter(FilterModel filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void selectRatio(String ratio) {
    _selectedRatio = ratio;
    notifyListeners();
  }

  void toggleGridOverlay() {
    _showGridOverlay = !_showGridOverlay;
    notifyListeners();
  }

  void setProcessing(bool value) {
    _isProcessing = value;
    notifyListeners();
  }

  void addPhoto(PhotoModel photo) {
    _photos.insert(0, photo);
    notifyListeners();
  }

  void removePhoto(String photoId) {
    _photos.removeWhere((photo) => photo.id == photoId);
    notifyListeners();
  }

  void clearPhotos() {
    _photos.clear();
    notifyListeners();
  }

  Future<void> refreshPhotos() async {
    // 갤러리 새로고침 로직
    notifyListeners();
  }

  bool get isLoading => _isProcessing;

  Future<void> deletePhoto(String photoId) async {
    removePhoto(photoId);
  }
}
