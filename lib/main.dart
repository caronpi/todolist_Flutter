import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/todo_model.dart';
import 'db/todo_database.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App (Cấp độ 1+2)',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: TodoScreen(
        isDark: isDark,
        toggleTheme: () => setState(() => isDark = !isDark),
      ),
    );
  }
}

class TodoScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback toggleTheme;
  const TodoScreen({super.key, required this.isDark, required this.toggleTheme});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  List<Todo> todos = [];
  List<Todo> filtered = [];

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();
  String category = 'Cá nhân';
  String priority = 'Trung bình';
  DateTime? deadline;
  String sortBy = 'Ngày tạo';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final data = await TodoDatabase.instance.readAllTodos();
    setState(() {
      todos = data;
      filtered = data;
    });
  }

  Future<void> _addTodo() async {
    final text = _titleCtrl.text.trim();
    if (text.isEmpty) return;

    final todo = Todo(
      title: text,
      category: category,
      priority: priority,
      deadline: deadline,
    );

    await TodoDatabase.instance.create(todo);
    _titleCtrl.clear();
    setState(() => deadline = null);
    _refresh();
  }

  Future<void> _editTodoDialog(Todo todo) async {
    final ctrl = TextEditingController(text: todo.title);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sửa công việc'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              final t = ctrl.text.trim();
              if (t.isNotEmpty) {
                await TodoDatabase.instance.update(todo.copyWith(title: t));
                _refresh();
              }
              Navigator.pop(context);
            },
            child: const Text('Lưu'),
          )
        ],
      ),
    );
  }

  void _search(String key) {
    setState(() {
      filtered = todos
          .where((t) => t.title.toLowerCase().contains(key.toLowerCase()))
          .toList();
    });
  }

  void _sort(String type) {
    setState(() {
      sortBy = type;
      if (type == 'Tên A-Z') {
        filtered.sort((a, b) => a.title.compareTo(b.title));
      } else if (type == 'Tên Z-A') {
        filtered.sort((a, b) => b.title.compareTo(a.title));
      } else {
        filtered.sort((a, b) => b.createdTime.compareTo(a.createdTime));
      }
    });
  }

  Future<void> _toggleDone(Todo todo) async {
    await TodoDatabase.instance.update(todo.copyWith(isDone: !todo.isDone));
    _refresh();
  }

  Future<void> _delete(int id) async {
    await TodoDatabase.instance.delete(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final total = todos.length;
    final done = todos.where((e) => e.isDone).length;
    final percent = total == 0 ? 0 : (done / total * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.dark_mode : Icons.light_mode),
            onPressed: widget.toggleTheme,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Statistics
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tổng: $total'),
                  Text('Hoàn thành: $done'),
                  Text('Tiến độ: $percent%'),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Search + Sort
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Tìm công việc...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: _search,
                  ),
                ),
                const SizedBox(width: 10),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.sort),
                  onSelected: _sort,
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'Ngày tạo', child: Text('Ngày tạo')),
                    const PopupMenuItem(value: 'Tên A-Z', child: Text('Tên A-Z')),
                    const PopupMenuItem(value: 'Tên Z-A', child: Text('Tên Z-A')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Category + Priority
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: category,
                    items: ['Cá nhân', 'Học tập', 'Công việc', 'Khác']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => category = v!),
                    decoration: const InputDecoration(labelText: 'Danh mục'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: priority,
                    items: ['Cao', 'Trung bình', 'Thấp']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => priority = v!),
                    decoration: const InputDecoration(labelText: 'Ưu tiên'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Deadline Picker
            Row(
              children: [
                Expanded(
                  child: Text(deadline == null
                      ? '⏰ Không có deadline'
                      : 'Hạn: ${DateFormat('dd/MM/yyyy').format(deadline!)}'),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => deadline = picked);
                  },
                  child: const Text('Chọn hạn'),
                )
              ],
            ),
            const SizedBox(height: 12),

            // Add new task
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Nhập công việc...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addTodo(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTodo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // List
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('🎉 Chưa có công việc nào!'))
                  : ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final t = filtered[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: Checkbox(
                        value: t.isDone,
                        onChanged: (_) => _toggleDone(t),
                        activeColor: Colors.indigo,
                      ),
                      title: Text(
                        t.title,
                        style: TextStyle(
                          decoration: t.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        '${t.category} • Ưu tiên: ${t.priority}\n'
                            'Tạo: ${DateFormat('dd/MM/yyyy').format(t.createdTime)}'
                            '${t.deadline != null ? '\nHạn: ${DateFormat('dd/MM/yyyy').format(t.deadline!)}' : ''}',
                      ),
                      isThreeLine: true,
                      trailing: Wrap(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editTodoDialog(t),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _delete(t.id!),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
