import 'package:flutter/material.dart';
import 'package:m_9/module_9/db/task_database.dart';
import '../model/task.dart';

class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  final TextEditingController taskController = TextEditingController();

  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    refreshTask();
  }

  // Load all tasks
  Future<void> refreshTask() async {
    final data = await TaskDatabase.getTask();

    setState(() {
      tasks = data;
    });
  }

  // Add task
  Future<void> addTask() async {
    if (taskController.text.trim().isEmpty) {
      return;
    }

    await TaskDatabase.insertTask(
      Task(
        title: taskController.text.trim(),
        isDone: false,
      ),
    );

    taskController.clear();

    await refreshTask();
  }

  // Toggle task
  Future<void> toggleTask(Task task) async {
    if (task.id == null) return;

    final updatedTask = Task(
      id: task.id,
      title: task.title,
      isDone: !task.isDone,
    );

    await TaskDatabase.updateTask(updatedTask);

    await refreshTask();
  }

  // Delete task
  Future<void> deleteTask(int id) async {
    await TaskDatabase.deleteTask(id);

    await refreshTask();
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo App'),
        backgroundColor: Colors.orange,
      ),

      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: taskController,
                  onSubmitted: (_) {
                    addTask();
                  },
                  decoration: const InputDecoration(
                    hintText: 'Enter task',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                  ),
                ),
              ),

              IconButton(
                onPressed: addTask,
                icon: const Icon(Icons.add),
              ),
            ],
          ),

          Expanded(
            child: tasks.isEmpty
                ? const Center(
              child: Text('No tasks found'),
            )
                : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];

                return ListTile(
                  leading: Checkbox(
                    value: task.isDone,
                    onChanged: (_) {
                      toggleTask(task);
                    },
                  ),

                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          // Edit functionality পরে যোগ করা যাবে
                        },
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.amber,
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          if (task.id != null) {
                            deleteTask(task.id!);
                          }
                        },
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}