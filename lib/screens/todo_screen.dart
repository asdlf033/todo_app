import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/add_task_form.dart';
import '../widgets/filter_tabs.dart';
import '../widgets/search_bar.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  @override
  void initState() {
    super.initState();
    // 초기 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadInitialTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        // 로딩 상태일 때는 전체 화면 로딩 화면 표시
        if (taskProvider.isLoading) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    '로딩 중...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // 로딩 완료 후 메인 화면
        return Scaffold(
          appBar: AppBar(
            title: const Text('작업 관리'),
            elevation: 0,
            centerTitle: true,
            actions: [
              // 다크 모드 토글
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return IconButton(
                    icon: Icon(
                      themeProvider.isDarkMode
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      ),
                    color: Colors.black87,
                    onPressed: () {
                      themeProvider.toggleTheme();
                    },
                    tooltip: themeProvider.isDarkMode
                        ? '라이트 모드'
                        : '다크 모드',
                  );
                },
              ),
              // 로그아웃 버튼
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  if (!authProvider.isAuthenticated) {
                    return const SizedBox.shrink();
                  }
                  return PopupMenuButton<String>(
                    icon: const Icon(Icons.account_circle, color: Colors.black87),
                    onSelected: (value) async {
                      if (value == 'logout') {
                        await authProvider.signOut();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'logout',
                        child: const Row(
                          children: [
                            Icon(Icons.logout, size: 20, color: Colors.black87),
                            SizedBox(width: 8),
                            Text('로그아웃'),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          body: Builder(
            builder: (context) {
              // 에러 표시
              if (taskProvider.error != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(taskProvider.error!),
                      backgroundColor: Colors.red,
                      action: SnackBarAction(
                        label: '확인',
                        textColor: Colors.white,
                        onPressed: () {
                          taskProvider.clearError();
                        },
                      ),
                    ),
                  );
                });
              }

              return Column(
                children: [
                  // 검색 바
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: SearchBarWidget(),
                  ),

                  // 필터 탭
                  const FilterTabs(),

                  // 작업 추가 폼
                  const AddTaskForm(),

                  // 작업 목록
                  if (taskProvider.tasks.isEmpty)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              taskProvider.searchQuery.isNotEmpty ||
                                      taskProvider.filterStatus != null
                                  ? '검색 결과가 없습니다'
                                  : '작업을 추가해보세요',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 80.0),
                        itemCount: taskProvider.tasks.length,
                        itemBuilder: (context, index) {
                          final task = taskProvider.tasks[index];
                      return TaskCard(
                        task: task,
                        onStatusChanged: (newStatus) async {
                          await taskProvider.updateTaskStatus(task.id, newStatus);
                        },
                        onDelete: () async {
                          await taskProvider.deleteTask(task.id);
                        },
                      );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
