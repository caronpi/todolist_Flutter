class Todo {
  final int? id;
  final String title;
  final bool isDone;
  final String category;     // Phân loại
  final String priority;     // Mức ưu tiên
  final DateTime createdTime;
  final DateTime? deadline;  // Hạn hoàn thành

  Todo({
    this.id,
    required this.title,
    this.isDone = false,
    this.category = 'Cá nhân',
    this.priority = 'Trung bình',
    DateTime? createdTime,
    this.deadline,
  }) : createdTime = createdTime ?? DateTime.now();

  factory Todo.fromMap(Map<String, dynamic> json) => Todo(
    id: json['id'] as int?,
    title: json['title'] as String,
    isDone: json['isDone'] == 1,
    category: json['category'] ?? 'Cá nhân',
    priority: json['priority'] ?? 'Trung bình',
    createdTime: DateTime.tryParse(json['createdTime'] ?? '') ?? DateTime.now(),
    deadline: json['deadline'] != null && json['deadline'].isNotEmpty
        ? DateTime.tryParse(json['deadline'])
        : null,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'isDone': isDone ? 1 : 0,
    'category': category,
    'priority': priority,
    'createdTime': createdTime.toIso8601String(),
    'deadline': deadline?.toIso8601String() ?? '',
  };

  Todo copyWith({
    int? id,
    String? title,
    bool? isDone,
    String? category,
    String? priority,
    DateTime? createdTime,
    DateTime? deadline,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      createdTime: createdTime ?? this.createdTime,
      deadline: deadline ?? this.deadline,
    );
  }
}
