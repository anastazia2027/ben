import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MahamiApp());
}

class MahamiApp extends StatelessWidget {
  const MahamiApp({super.key});

  static const Color ink = Color(0xFF172B4D);
  static const Color primary = Color(0xFF356B5A);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مهامي',
      locale: const Locale('ar'),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F5),
          foregroundColor: ink,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE9EDE8)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F8F5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const TasksHomePage(),
    );
  }
}

class _TaskItem {
  const _TaskItem({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  final bool isDone;

  _TaskItem copyWith({bool? isDone}) =>
      _TaskItem(id: id, title: title, isDone: isDone ?? this.isDone);

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  factory _TaskItem.fromJson(Map<String, dynamic> json) => _TaskItem(
        id: json['id'] as String,
        title: json['title'] as String,
        isDone: json['isDone'] as bool? ?? false,
      );
}

enum _TaskFilter { all, active, completed }

class TasksHomePage extends StatefulWidget {
  const TasksHomePage({super.key});

  @override
  State<TasksHomePage> createState() => _TasksHomePageState();
}

class _TasksHomePageState extends State<TasksHomePage> {
  static const String _storageKey = 'mahami_tasks_v1';
  final List<_TaskItem> _tasks = [];
  _TaskFilter _filter = _TaskFilter.all;
  bool _isLoading = true;

  int get _completedCount => _tasks.where((task) => task.isDone).length;

  List<_TaskItem> get _visibleTasks => _tasks.where((task) {
        switch (_filter) {
          case _TaskFilter.all:
            return true;
          case _TaskFilter.active:
            return !task.isDone;
          case _TaskFilter.completed:
            return task.isDone;
        }
      }).toList();

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_storageKey);
    if (saved != null) {
      try {
        final decoded = jsonDecode(saved) as List<dynamic>;
        _tasks
          ..clear()
          ..addAll(decoded.map(
            (item) => _TaskItem.fromJson(item as Map<String, dynamic>),
          ));
      } on FormatException {
        await preferences.remove(_storageKey);
      } on TypeError {
        await preferences.remove(_storageKey);
      }
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveTasks() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_tasks.map((task) => task.toJson()).toList()),
    );
  }

  Future<void> _openAddTaskSheet() async {
    final title = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => const _AddTaskSheet(),
    );

    if (title == null || title.trim().isEmpty) return;
    setState(() {
      _tasks.insert(
        0,
        _TaskItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title.trim(),
        ),
      );
      _filter = _TaskFilter.all;
    });
    await _saveTasks();
  }

  Future<void> _toggleTask(_TaskItem task, bool isDone) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    setState(() => _tasks[index] = task.copyWith(isDone: isDone));
    await _saveTasks();
  }

  Future<void> _deleteTask(_TaskItem task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    setState(() => _tasks.removeAt(index));
    await _saveTasks();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('تم حذف المهمة'),
          action: SnackBarAction(
            label: 'تراجع',
            onPressed: () {
              setState(() => _tasks.insert(index, task));
              _saveTasks();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;
    final progress = total == 0 ? 0.0 : _completedCount / total;

    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildHeader(),
                        const SizedBox(height: 24),
                        _buildProgressCard(progress, total),
                        const SizedBox(height: 28),
                        _buildTasksHeading(),
                        const SizedBox(height: 14),
                        _buildFilters(),
                        const SizedBox(height: 14),
                        if (_visibleTasks.isEmpty)
                          _buildEmptyState()
                        else
                          ..._visibleTasks.map(_buildTaskCard),
                      ]),
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: _isLoading
          ? null
          : FloatingActionButton.extended(
              key: const Key('add-task-button'),
              onPressed: _openAddTaskSheet,
              backgroundColor: MahamiApp.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'مهمة جديدة',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'صباح الخير'
        : hour < 17
            ? 'مساء الخير'
            : 'مساء النور';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  color: Color(0xFF728078),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'مهامي',
                style: TextStyle(
                  color: MahamiApp.ink,
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'خطوة صغيرة كل يوم تصنع فرقًا.',
                style: TextStyle(color: Color(0xFF728078), fontSize: 14),
              ),
            ],
          ),
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFE6EFE9),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.checklist_rounded,
            color: MahamiApp.primary,
            size: 26,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(double progress, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF356B5A), Color(0xFF244E43)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22356B5A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'إنجاز اليوم',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_completedCount من $total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            total == 0
                ? 'أضف أول مهمة وابدأ يومك بخطوة.'
                : _completedCount == total
                    ? 'رائع! أنجزت كل مهامك.'
                    : 'أنت تتقدم، واصل بنفس الهمة.',
            style: const TextStyle(color: Color(0xFFD9E8DF), fontSize: 13),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFC8E28A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksHeading() {
    final activeCount = _tasks.where((task) => !task.isDone).length;
    return Row(
      children: [
        const Expanded(
          child: Text(
            'قائمة المهام',
            style: TextStyle(
              color: MahamiApp.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          '$activeCount متبقية',
          style: const TextStyle(
            color: Color(0xFF728078),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _filterChip(_TaskFilter.all, 'الكل'),
        _filterChip(_TaskFilter.active, 'قيد التنفيذ'),
        _filterChip(_TaskFilter.completed, 'مكتملة'),
      ],
    );
  }

  Widget _filterChip(_TaskFilter filter, String label) {
    final selected = _filter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = filter),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF59675F),
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      selectedColor: MahamiApp.primary,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? MahamiApp.primary : const Color(0xFFE6EAE5),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    );
  }

  Widget _buildTaskCard(_TaskItem task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 5, end: 7),
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.only(start: 5, end: 5),
          leading: Checkbox.adaptive(
            value: task.isDone,
            onChanged: (value) => _toggleTask(task, value ?? false),
            activeColor: MahamiApp.primary,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              color: task.isDone ? const Color(0xFF8B9690) : MahamiApp.ink,
              fontWeight: FontWeight.w600,
              fontSize: 15,
              decoration: task.isDone ? TextDecoration.lineThrough : null,
              decorationColor: const Color(0xFF8B9690),
            ),
          ),
          trailing: IconButton(
            tooltip: 'حذف المهمة',
            onPressed: () => _deleteTask(task),
            icon: const Icon(Icons.delete_outline_rounded),
            color: const Color(0xFF9AA49E),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final message = switch (_filter) {
      _TaskFilter.all => 'لا توجد مهام بعد',
      _TaskFilter.active => 'لا توجد مهام قيد التنفيذ',
      _TaskFilter.completed => 'لم تُكمل أي مهمة بعد',
    };
    final hint = _filter == _TaskFilter.all
        ? 'أضف مهمتك الأولى لتنظيم يومك.'
        : 'جرّب اختيار تصنيف آخر أو أضف مهمة جديدة.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EDE8)),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF1EC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              size: 29,
              color: MahamiApp.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            style: const TextStyle(
              color: MahamiApp.ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF728078), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet();

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE3DD),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'أضف مهمة جديدة',
            style: TextStyle(
              color: MahamiApp.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('new-task-input'),
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              hintText: 'مثال: قراءة فصل من كتاب',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              key: const Key('save-task-button'),
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: MahamiApp.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'إضافة إلى المهام',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
