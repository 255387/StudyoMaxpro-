import 'dart:async';
import 'package:flutter/material.dart';
void main() { runApp(const StudyApp()); }
class StudyApp extends StatelessWidget {
  const StudyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Studyo Max Pro',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainScreen()),
    );
  }
}
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = [const TasksPage(), const TimerPage()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Studyo Max Pro 📚'), centerTitle: true, backgroundColor: Colors.indigo, foregroundColor: Colors.white),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) { setState(() { _currentIndex = index; }); },
        selectedItemColor: Colors.indigo,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'مهام المذاكرة'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'مؤقت التركيز'),
        ],
      ),
    );
  }
}
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}
class _TasksPageState extends State<TasksPage> {
  final List<Map<String, dynamic>> _tasks = [
    {'title': 'مراجعة الفصل الأول - فيزياء', 'done': false},
    {'title': 'حل تمارين رياضيات', 'done': true},
  ];
  final TextEditingController _controller = TextEditingController();
  void _addTask() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() { _tasks.add({'title': _controller.text.trim(), 'done': false}); _controller.clear(); });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(children: [
        Row(children: [
          Expanded(child: TextField(controller: _controller, decoration: const InputDecoration(hintText: 'اكتب الدرس أو المهمة الجديدة...', border: OutlineInputBorder()))),
          const SizedBox(width: 10),
          ElevatedButton(onPressed: _addTask, style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20)), child: const Text('إضافة')),
        ]),
        const SizedBox(height: 20),
        Expanded(child: _tasks.isEmpty ? const Center(child: Text('مفيش مهام لسه، ابدأ ضيف دروسك!')) : ListView.builder(
          itemCount: _tasks.length,
          itemBuilder: (context, index) {
            final task = _tasks[index];
            return Card(child: ListTile(
              leading: Checkbox(value: task['done'] as bool, onChanged: (value) { setState(() { task['done'] = value; }); }),
              title: Text(task['title'] as String, style: TextStyle(decoration: (task['done'] as bool) ? TextDecoration.lineThrough : null, color: (task['done'] as bool) ? Colors.grey : Colors.black)),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() { _tasks.removeAt(index); }); }),
            ));
          },
        )),
      ]),
    );
  }
}
class TimerPage extends StatefulWidget {
  const TimerPage({super.key});
  @override
  State<TimerPage> createState() => _TimerPageState();
}
class _TimerPageState extends State<TimerPage> {
  static const int _initialSeconds = 25 * 60;
  int _secondsLeft = _initialSeconds;
  Timer? _timer;
  bool _isRunning = false;
  void _toggleTimer() {
    if (_isRunning) { _timer?.cancel(); setState(() => _isRunning = false); }
    else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsLeft > 0) { setState(() => _secondsLeft--); }
        else { _timer?.cancel(); setState(() => _isRunning = false); }
      });
    }
  }
  void _resetTimer() { _timer?.cancel(); setState(() { _secondsLeft = _initialSeconds; _isRunning = false; }); }
  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }
  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('وقت التركيز والمذاكرة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 30),
      Container(padding: const EdgeInsets.all(40), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.indigo, width: 6)), child: Text(_formatTime(_secondsLeft), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.indigo))),
      const SizedBox(height: 40),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        ElevatedButton.icon(onPressed: _toggleTimer, icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow), label: Text(_isRunning ? 'إيقاف مؤقت' : 'ابدأ المذاكرة'), style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12))),
        const SizedBox(width: 15),
        OutlinedButton.icon(onPressed: _resetTimer, icon: const Icon(Icons.refresh), label: const Text('إعادة')),
      ]),
    ]));
  }
}
