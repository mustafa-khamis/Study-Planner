import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // STATIC: Root application configuration and theme.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // LOGIC: Goal data stored as a list of maps.
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Mathematics', 'hours': 5, 'done': false},
    {'subject': 'Physics', 'hours': 3, 'done': false},
    {'subject': 'Programming', 'hours': 4, 'done': false},
  ];

  // LOGIC: Add a sample goal.
  void _addGoal() {
    setState(() {
      _goals.add({'subject': 'New Subject', 'hours': 2, 'done': false});
    });
  }

  // LOGIC: Mark a goal as done or not done.
  void _toggleGoal(int index) {
    setState(() {
      _goals[index]['done'] = !_goals[index]['done'];
    });
  }

  // LOGIC: Remove a goal from the list.
  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar.
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // STATIC: Main content block.
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Study goals heading.
            const Text(
              'Study Goals',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // STATIC: Goal list built from the data.
            Expanded(
              // CONNECTION: The list reads its cards from the _goals data.
              child: ListView.builder(
                itemCount: _goals.length,
                itemBuilder: (context, index) {
                  final goal = _goals[index];
                  final bool done = goal['done'];
                  return Card(
                    child: ListTile(
                      // CONNECTION: Taps call the logic functions.
                      onTap: () => _toggleGoal(index),
                      leading: Checkbox(
                        value: done,
                        onChanged: (value) => _toggleGoal(index),
                      ),
                      title: Text(
                        goal['subject'],
                        style: TextStyle(
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done ? Colors.grey : null,
                        ),
                      ),
                      subtitle: Text('${goal['hours']} hours'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteGoal(index),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // STATIC: Floating action button that adds a sample goal.
      floatingActionButton: FloatingActionButton(
        onPressed: _addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}
