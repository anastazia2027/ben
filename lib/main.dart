
import 'package:flutter/material.dart';

void main() {
  runApp(const BenkApp());
}

class BenkApp extends StatelessWidget {
  const BenkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Benk App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF7564D8),
        scaffoldBackgroundColor: const Color(0xFFF7F6FC),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController controller = TextEditingController();

  final List<String> tasks = [];

  void addTask() {
    final text = controller.text.trim();

    if (text.isEmpty) return;

    setState(() {
      tasks.add(text);
      controller.clear();
    });
  }

  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Benk App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Manage your tasks',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Organize your day and achieve your goals.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),

            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter a new task...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  onPressed: addTask,
                  icon: const Icon(Icons.add_circle),
                  color: const Color(0xFF7564D8),
                ),
              ),
              onSubmitted: (_) => addTask(),
            ),

            const SizedBox(height: 25),

            Text(
              'My Tasks (${tasks.length})',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                      child: Text(
                        'No tasks yet. Add your first task!',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        return Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: const Icon(
                              Icons.radio_button_unchecked,
                              color: Color(0xFF7564D8),
                            ),
                            title: Text(tasks[index]),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => deleteTask(index),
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

