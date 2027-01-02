import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const LifeTrackApp());
}

class LifeTrackApp extends StatelessWidget {
  const LifeTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LifeTrack',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3978F6),
          brightness: Brightness.dark,
        ),
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isLoading = true;

  final List<Map<String, dynamic>> habits = [
    {'name': 'Ler 10 páginas', 'done': false, 'icon': Icons.menu_book},
    {'name': 'Estudar programação', 'done': false, 'icon': Icons.code},
    {'name': 'Fazer exercício', 'done': false, 'icon': Icons.fitness_center},
    {'name': 'Aprender inglês', 'done': false, 'icon': Icons.language},
  ];

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  // Carregar hábitos guardados
  Future<void> _loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final savedHabits = prefs.getString('habits');

    if (savedHabits != null) {
      final List decoded = jsonDecode(savedHabits);

      habits
        ..clear()
        ..addAll(decoded.map((item) {
          return {
            'name': item['name'],
            'done': item['done'],
            'icon': IconData(
              item['icon'] as int, // ignore: non_const_argument_for_const_parameter
              fontFamily: 'MaterialIcons',
            ),
          };
        }));
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Guardar hábitos
  Future<void> _saveHabits() async {
    final prefs = await SharedPreferences.getInstance();

    final data = habits.map((habit) {
      return {
        'name': habit['name'],
        'done': habit['done'],
        'icon': (habit['icon'] as IconData).codePoint,
      };
    }).toList();

    await prefs.setString('habits', jsonEncode(data));
  }

  // Adicionar hábito
  Future<void> _addHabit() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const AddHabitDialog(),
    );

    if (!mounted || result == null || result.isEmpty) return;

    setState(() {
      habits.add({
        'name': result,
        'done': false,
        'icon': Icons.flag,
      });
    });
    await _saveHabits();
  }

  // Editar hábito
  Future<void> _editHabit(int index) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AddHabitDialog(
        initialValue: habits[index]['name'],
        title: 'Editar hábito',
      ),
    );

    if (!mounted || result == null || result.isEmpty) return;

    setState(() {
      habits[index]['name'] = result;
    });
    await _saveHabits();
  }

  // Eliminar hábito
  Future<void> _deleteHabit(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF151F32),
        title: const Text('Eliminar hábito'),
        content: Text(
          'Tens a certeza de que desejas eliminar "${habits[index]['name']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    setState(() {
      habits.removeAt(index);
    });
    await _saveHabits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 800;

          return Row(
            children: [
              if (isDesktop) _buildSidebar(),
              Expanded(
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 32),
                        const Text(
                          'Visão geral',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildStatistics(),
                        const SizedBox(height: 35),
                        _buildHabits(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
            ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 230,
      color: const Color(0xFF111A2B),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'LifeTrack',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6095FF),
            ),
          ),
          const SizedBox(height: 45),
          _menuItem(Icons.dashboard, 'Dashboard', true),
          _menuItem(Icons.track_changes, 'Hábitos', false),
          _menuItem(Icons.task_alt, 'Tarefas', false),
          _menuItem(Icons.bar_chart, 'Estatísticas', false),
          _menuItem(Icons.settings, 'Definições', false),
          const Spacer(),
          const Text(
            'Build your best self.',
            style: TextStyle(color: Colors.white38),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, bool selected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF233B68) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: selected ? const Color(0xFF6095FF) : Colors.white54,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white60,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, Abrão! 👋',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Vamos tornar hoje um grande dia.',
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
        const CircleAvatar(
          radius: 23,
          backgroundColor: Color(0xFF233B68),
          child: Icon(Icons.person, color: Color(0xFF6095FF)),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    final completed = habits.where((habit) => habit['done'] == true).length;
    final pending = habits.length - completed;

    final productivity = habits.isEmpty
        ? 0
        : (completed / habits.length * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth < 500
            ? constraints.maxWidth
            : (constraints.maxWidth - 24) / 2;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: cardWidth,
              child: _statCard(
                'Hábitos totais',
                '${habits.length}',
                Icons.track_changes,
                const Color(0xFF6095FF),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                'Concluídos',
                '$completed',
                Icons.check_circle_outline,
                const Color(0xFF20C997),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                'Pendentes',
                '$pending',
                Icons.pending_actions,
                const Color(0xFFFFB454),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                'Produtividade',
                '$productivity%',
                Icons.trending_up,
                const Color(0xFFB48AFF),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF151F32),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildHabits() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Hábitos de hoje',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addHabit,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar'),
            ),
          ],
        ),
        const SizedBox(height: 18),

        if (habits.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                'Ainda não tens hábitos. Adiciona o primeiro!',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          ),

        ...habits.asMap().entries.map((entry) {
          final index = entry.key;
          final habit = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF151F32),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  habit['icon'],
                  color: const Color(0xFF6095FF),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    habit['name'],
                    style: TextStyle(
                      color: habit['done'] ? Colors.white54 : Colors.white,
                      decoration: habit['done']
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
                Checkbox(
                  value: habit['done'],
                  activeColor: const Color(0xFF20C997),
                  onChanged: (value) {
                    setState(() {
                      habits[index]['done'] = value ?? false;
                    });
                    _saveHabits();
                  },
                ),

                // Menu de opções
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.white54,
                  ),
                  color: const Color(0xFF1B2940),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editHabit(index);
                    } else if (value == 'delete') {
                      _deleteHabit(index);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 10),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Eliminar',
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// Diálogo para adicionar e editar hábitos
class AddHabitDialog extends StatefulWidget {
  final String initialValue;
  final String title;

  const AddHabitDialog({
    super.key,
    this.initialValue = '',
    this.title = 'Novo hábito',
  });

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.initialValue);
  }

  void saveHabit() {
    final name = controller.text.trim();

    if (name.isEmpty) return;

    Navigator.of(context).pop(name);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF151F32),
      title: Text(widget.title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => saveHabit(),
        decoration: InputDecoration(
          hintText: 'Ex: Ler um livro',
          filled: true,
          fillColor: const Color(0xFF0B1120),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: saveHabit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
