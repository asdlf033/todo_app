import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/task.dart';

class TaskProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;
  TaskStatus? _filterStatus;
  String _searchQuery = '';
  StreamSubscription<List<Task>>? _tasksSubscription;

  List<Task> get tasks {
    var filteredTasks = _tasks;

    // 필터링
    if (_filterStatus != null) {
      filteredTasks = filteredTasks
          .where((task) => task.status == _filterStatus)
          .toList();
    }

    // 검색
    if (_searchQuery.isNotEmpty) {
      filteredTasks = filteredTasks
          .where((task) =>
              task.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return filteredTasks;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  TaskStatus? get filterStatus => _filterStatus;
  String get searchQuery => _searchQuery;

  // 초기 데이터 로드
  Future<void> loadInitialTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      
      if (user != null) {
        // 로그인된 경우 Firestore에서 로드
        await _loadTasksFromFirestore(user.uid);
      } else {
        // 로그인하지 않은 경우 1초 지연 후 빈 목록
        await Future.delayed(const Duration(seconds: 1));
        _tasks = [];
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = '데이터를 불러오는 중 오류가 발생했습니다.';
      notifyListeners();
    }
  }

  // Firestore에서 작업 로드
  Future<void> _loadTasksFromFirestore(String userId) async {
    try {
      await _tasksSubscription?.cancel();

      // 실시간 리스너 설정
      _tasksSubscription = _firestore
          .collection('users')
          .doc(userId)
          .collection('tasks')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return Task(
            id: doc.id,
            title: data['title'] as String,
            status: TaskStatus.fromString(data['status'] as String),
          );
        }).toList();
      }).listen(
        (tasks) {
          _tasks = tasks;
          notifyListeners();
        },
        onError: (error) {
          _error = '데이터를 불러오는 중 오류가 발생했습니다.';
          notifyListeners();
        },
      );
    } catch (e) {
      _error = '데이터를 불러오는 중 오류가 발생했습니다.';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }

  // 작업 추가
  Future<void> addTask(String title) async {
    if (title.trim().isEmpty) {
      _error = '작업 제목을 입력해주세요.';
      notifyListeners();
      return;
    }

    final user = _auth.currentUser;
    if (user == null) {
      _error = '로그인이 필요합니다.';
      notifyListeners();
      return;
    }

    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      status: TaskStatus.todo,
    );

    try {
      await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks')
        .doc(newTask.id)
        .set(newTask.toJson());
      _error = null;
    } catch (e) {
      _error = '작업 추가 중 오류가 발생했습니다.';
      notifyListeners();
    }
  }

  // 작업 상태 변경
  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus) async {
    final user = _auth.currentUser;
    if (user == null) {
      _error = '로그인이 필요합니다.';
      notifyListeners();
      return;
    }

    try {
      await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks')
        .doc(taskId)
        .update({'status': newStatus.value});
      _error = null;
    } catch (e) {
      _error = '작업 상태 변경 중 오류가 발생했습니다.';
      notifyListeners();
    }
  }

  // 작업 삭제
  Future<void> deleteTask(String taskId) async {
    final user = _auth.currentUser;
    if (user == null) {
      _error = '로그인이 필요합니다.';
      notifyListeners();
      return;
    }

    try {
      await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks')
        .doc(taskId)
        .delete();
    } catch (e) {
      _error = '작업 삭제 중 오류가 발생했습니다.';
      notifyListeners();
    }
  }

  // 필터 설정
  void setFilter(TaskStatus? status) {
    _filterStatus = status;
    notifyListeners();
  }

  // 검색 쿼리 설정
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // 에러 시뮬레이션
  Future<void> simulateError() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      throw Exception('시뮬레이션된 에러');
    } catch (e) {
      _isLoading = false;
      _error = '에러가 발생했습니다. 다시 시도해 주세요.';
      notifyListeners();
    }
  }

  // 에러 초기화
  void clearError() {
    _error = null;
    notifyListeners();
  }
}