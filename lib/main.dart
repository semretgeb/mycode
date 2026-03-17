import 'package:flutter/material.dart';

void main() {
  runApp(const TaskHiveApp());
}

class TaskHiveApp extends StatelessWidget {
  const TaskHiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskHive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const TasksPage(),
    );
  }
}

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.isDone,
    required this.createdAt,
  });

  final String id;
  final String title;
  final bool isDone;
  final DateTime createdAt;

  Task copyWith({String? title, bool? isDone}) => Task(
        id: id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt,
      );
}

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final List<Task> _tasks = <Task>[
    Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: 'Welcome to TaskHive',
      isDone: false,
      createdAt: DateTime.now(),
    ),
  ];

  void _upsertTask({Task? existing}) {
    final controller = TextEditingController(text: existing?.title ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add task' : 'Edit task',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Task',
                    hintText: 'e.g., Reply to emails',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submitUpsert(
                    context: context,
                    existing: existing,
                    controller: controller,
                    formKey: formKey,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _submitUpsert(
                    context: context,
                    existing: existing,
                    controller: controller,
                    formKey: formKey,
                  ),
                  icon: Icon(existing == null ? Icons.add : Icons.check),
                  label: Text(existing == null ? 'Add' : 'Save'),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }

  void _submitUpsert({
    required BuildContext context,
    required Task? existing,
    required TextEditingController controller,
    required GlobalKey<FormState> formKey,
  }) {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final title = controller.text.trim();

    setState(() {
      if (existing == null) {
        _tasks.insert(
          0,
          Task(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title,
            isDone: false,
            createdAt: DateTime.now(),
          ),
        );
      } else {
        final index = _tasks.indexWhere((t) => t.id == existing.id);
        if (index != -1) {
          _tasks[index] = _tasks[index].copyWith(title: title);
        }
      }
    });

    Navigator.of(context).pop();
  }

  void _toggleDone(Task task, bool isDone) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) _tasks[index] = _tasks[index].copyWith(isDone: isDone);
    });
  }

  void _deleteTask(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    setState(() => _tasks.removeAt(index));

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted “${task.title}”'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _tasks.insert(index, task));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskHive'),
        actions: [
          IconButton(
            tooltip: 'Add task',
            onPressed: _upsertTask,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _tasks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No tasks yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add your first task to get started.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _upsertTask,
                      icon: const Icon(Icons.add),
                      label: const Text('Add task'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Dismissible(
                  key: ValueKey(task.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  onDismissed: (_) => _deleteTask(task),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Checkbox(
                        value: task.isDone,
                        onChanged: (value) =>
                            _toggleDone(task, value ?? false),
                      ),
                      title: Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: task.isDone
                            ? TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              )
                            : null,
                      ),
                      onTap: () => _upsertTask(existing: task),
                      trailing: IconButton(
                        tooltip: 'Edit',
                        onPressed: () => _upsertTask(existing: task),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (_, index) => const SizedBox(height: 8),
              itemCount: _tasks.length,
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _upsertTask,
        tooltip: 'Add task',
        child: const Icon(Icons.add),
      ),
    );
  }
}
