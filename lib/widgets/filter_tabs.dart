import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class FilterTabs extends StatelessWidget {
  const FilterTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Container(
          height: 40,
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: '전체',
                isSelected: taskProvider.filterStatus == null,
                onTap: () => taskProvider.setFilter(null),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: TaskStatus.todo.displayName,
                isSelected: taskProvider.filterStatus == TaskStatus.todo,
                onTap: () => taskProvider.setFilter(TaskStatus.todo),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: TaskStatus.doing.displayName,
                isSelected: taskProvider.filterStatus == TaskStatus.doing,
                onTap: () => taskProvider.setFilter(TaskStatus.doing),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: TaskStatus.done.displayName,
                isSelected: taskProvider.filterStatus == TaskStatus.done,
                onTap: () => taskProvider.setFilter(TaskStatus.done),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
