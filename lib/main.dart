import 'package:flutter/material.dart';

import 'database_helper.dart';

// LOGIC: Open the database before the app runs.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.initDatabase();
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
  // LOGIC: Goal data stored as a list of maps (id, subject, hours, done).
  final List<Map<String, dynamic>> _goals = [];

  // LOGIC: Load the saved goals when the screen starts.
  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final savedGoals = await DatabaseHelper.getGoals();
    setState(() {
      _goals.addAll(savedGoals);
    });
  }

  // LOGIC: Statistics computed from the goal data.
  num get totalHours =>
      _goals.fold(0, (sum, goal) => sum + (goal['hours'] as num));

  int get completedGoals => _goals.where((goal) => goal['done']).length;

  int get remainingGoals => _goals.where((goal) => !goal['done']).length;

  // LOGIC: Open the add goal screen and add the goal it returns.
  Future<void> _addGoal() async {
    final newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );

    // LOGIC: Ignore the result if the user pressed back.
    if (newGoal == null) return;

    // LOGIC: Save in the database, then keep the returned id in the list.
    final id = await DatabaseHelper.insertGoal(newGoal);
    newGoal['id'] = id;

    setState(() {
      _goals.add(newGoal);
    });
  }

  // LOGIC: Mark a goal as done or not done.
  Future<void> _toggleGoal(int index) async {
    final goal = _goals[index];
    setState(() {
      goal['done'] = !goal['done'];
    });
    await DatabaseHelper.updateGoal(goal['id'], goal['done']);
  }

  // LOGIC: Remove a goal from the list.
  Future<void> _deleteGoal(int index) async {
    final goal = _goals[index];
    setState(() {
      _goals.removeAt(index);
    });
    await DatabaseHelper.deleteGoal(goal['id']);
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
            // STATIC: Summary row with three statistic cards.
            Row(
              children: [
                Expanded(
                  child: StatCard(label: 'Total hours', value: totalHours),
                ),
                Expanded(
                  child: StatCard(label: 'Completed', value: completedGoals),
                ),
                Expanded(
                  child: StatCard(label: 'Remaining', value: remainingGoals),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
              // STATIC: Friendly message when there are no goals.
              child: _goals.isEmpty
                  ? const Center(
                      child: Text(
                        'No goals yet. Tap + to add one!',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  // CONNECTION: The list reads its cards from the _goals data.
                  : ListView.builder(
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
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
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
      // STATIC: Floating action button that opens the add goal screen.
      floatingActionButton: FloatingActionButton(
        onPressed: _addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: Reusable card that shows one statistic.
class StatCard extends StatelessWidget {
  final String label;
  final num value;

  const StatCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC: Controllers that hold the typed text.
  final _subjectController = TextEditingController();
  final _hoursController = TextEditingController();

  // LOGIC: Error messages shown under the fields.
  String? _subjectError;
  String? _hoursError;

  // LOGIC: Free the controllers when the screen closes.
  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  // LOGIC: Check the input and return the new goal.
  void _saveGoal() {
    final subject = _subjectController.text.trim();
    final hours = num.tryParse(_hoursController.text.trim());

    setState(() {
      _subjectError = subject.isEmpty ? 'Please enter a subject' : null;
      _hoursError = (hours == null || hours <= 0)
          ? 'Hours must be a number above 0'
          : null;
    });

    if (_subjectError != null || _hoursError != null) return;

    Navigator.pop(context, {'subject': subject, 'hours': hours, 'done': false});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar.
      appBar: AppBar(
        title: const Text('Add Goal'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // STATIC: Form with two text fields and a save button.
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _subjectController,
              decoration: InputDecoration(
                labelText: 'Subject',
                errorText: _subjectError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hoursController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Hours',
                errorText: _hoursError,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveGoal,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
