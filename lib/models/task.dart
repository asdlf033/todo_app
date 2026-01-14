enum TaskStatus {
  todo,
  doing,
  done;

  String get displayName {
    switch (this) {
      case TaskStatus.todo:
        return '할 일';
      case TaskStatus.doing:
        return '진행중';
      case TaskStatus.done:
        return '완료';
    }
  }

  String get value {
    switch (this) {
      case TaskStatus.todo:
        return 'todo';
      case TaskStatus.doing:
        return 'doing';
      case TaskStatus.done:
        return 'done';
    }
  }

  static TaskStatus fromString(String value) {
    switch (value) {
      case 'todo':
        return TaskStatus.todo;
      case 'doing':
        return TaskStatus.doing;
      case 'done':
        return TaskStatus.done;
      default:
        return TaskStatus.todo;
    }
  }
}

class Task {
  final String id;
  final String title;
  final TaskStatus status;

  Task({
    required this.id,
    required this.title,
    required this.status,
  });

  Task copyWith({
    String? id,
    String? title,
    TaskStatus? status,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'status': status.value,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      status: TaskStatus.fromString(json['status'] as String),
    );
  }
}
