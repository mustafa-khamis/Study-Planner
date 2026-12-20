import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // STATIC: app settings and theme
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "My Study Planner",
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
  // LOGIC: list of goals, every goal is a map (subject, hours, done)
  List<Map<String, dynamic>> goals = [
    {"subject": "Mathematics", "hours": 5, "done": false},
    {"subject": "Physics", "hours": 3, "done": false},
    {"subject": "Programming", "hours": 4, "done": false},
  ];

  // LOGIC: statistics for the cards
  int get totalHours {
    return goals.fold(0, (sum, goal) => sum + (goal["hours"] as int));
  }

  int get completedGoals {
    return goals.where((goal) => goal["done"] == true).length;
  }

  int get remainingGoals {
    return goals.where((goal) => goal["done"] == false).length;
  }

  // LOGIC: add a sample goal for now
  void addGoal() {
    setState(() {
      goals.add({"subject": "New Subject", "hours": 2, "done": false});
    });
  }

  // LOGIC: mark the goal as done or not done
  void toggleGoal(int index) {
    setState(() {
      goals[index]["done"] = !goals[index]["done"];
    });
  }

  // LOGIC: delete the goal
  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: app bar
      appBar: AppBar(
        title: const Text("My Study Planner"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // STATIC: page content
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: the 3 statistics cards
            Row(
              children: [
                Expanded(
                  child: StatCard(label: "Total hours", value: totalHours),
                ),
                Expanded(
                  child: StatCard(label: "Completed", value: completedGoals),
                ),
                Expanded(
                  child: StatCard(label: "Remaining", value: remainingGoals),
                ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
            // STATIC: heading
            const Text(
              "Study Goals",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            // STATIC: goals list or a message if there are no goals
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Text(
                        "No goals yet. Tap + to add one!",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  // CONNECTION: the list is built from the goals data
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        var goal = goals[index];
                        bool done = goal["done"];
                        return Card(
                          child: ListTile(
                            // CONNECTION: tapping calls the logic functions
                            onTap: () {
                              toggleGoal(index);
                            },
                            leading: Checkbox(
                              value: done,
                              onChanged: (value) {
                                toggleGoal(index);
                              },
                            ),
                            title: Text(
                              goal["subject"],
                              style: TextStyle(
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                                color: done ? Colors.grey : null,
                              ),
                            ),
                            subtitle: Text("${goal["hours"]} hours"),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                deleteGoal(index);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      // STATIC: add button, adds a sample goal
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          addGoal();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: one card for one statistic, used 3 times
class StatCard extends StatelessWidget {
  final String label;
  final int value;

  const StatCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              "$value",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 4,
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}
