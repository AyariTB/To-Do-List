import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo_model.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  // Controller dan Key dipindah ke dalam fungsi Modal nanti agar lebih bersih
  
  @override
  Widget build(BuildContext context) {
    final todoProvider = context.watch<TodoProvider>();
    final activeCount = todoProvider.activeCount;
    final theme = Theme.of(context);

    return Scaffold(
      // Latar belakang abu-abu muda agar kartu terlihat menonjol
      backgroundColor: theme.colorScheme.surfaceVariant, 
      
      // Tombol Tambah Melayang (FAB)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTodoModal(context),
        label: const Text("Tambah Tugas"),
        icon: const Icon(Icons.add),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BAGIAN HEADER DINAMIS ---
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tugasku',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Lencana Penghitung Aktif
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "$activeCount tugas aktif",
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- BAGIAN FILTER CHIPS YANG LEBIH MODERN ---
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  _buildModernFilterChip(context, FilterType.all, 'Semua'),
                  _buildModernFilterChip(context, FilterType.active, 'Aktif'),
                  _buildModernFilterChip(context, FilterType.done, 'Selesai'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- BAGIAN LIST KARTU ---
            Expanded(
              child: Consumer<TodoProvider>(
                builder: (context, provider, child) {
                  final todos = provider.filteredTodos;

                  if (todos.isEmpty) {
                    return _buildEmptyState(theme, provider.filterType);
                  }

                  // Menggunakan ListView.separated agar ada jarak antar kartu
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), // Padding bawah untuk FAB
                    itemCount: todos.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      return _buildTodoCard(context, todo, provider, theme);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk Tampilan Kosong (Empty State)
  Widget _buildEmptyState(ThemeData theme, FilterType filter) {
    String message = "Belum ada tugas. Tambahkan satu!";
    IconData icon = Icons.assignment_add;

    if (filter == FilterType.done) {
      message = "Belum ada tugas yang selesai.";
      icon = Icons.done_all;
    } else if (filter == FilterType.active) {
      message = "Hore! Tidak ada tugas aktif.";
      icon = Icons.celebration;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }

  // Widget Kartu Tugas (Todo Card)
  Widget _buildTodoCard(BuildContext context, Todo todo, TodoProvider provider, ThemeData theme) {
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: theme.colorScheme.onError, size: 28),
      ),
      onDismissed: (_) {
        final removedItem = provider.removeTodo(todo.id);
        if (removedItem != null) {
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating, // Snackbar melayang
              content: Text('${removedItem.title} dihapus'),
              action: SnackBarAction(
                label: 'UNDO',
                onPressed: () => provider.undoDelete(removedItem),
              ),
            ),
          );
        }
      },
      // Kartu Utama
      child: Card(
        elevation: todo.isDone ? 0 : 2, // Kartu selesai terlihat datar
        shadowColor: Colors.black26,
        color: todo.isDone ? theme.colorScheme.surfaceVariant : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          // Memberikan border berwarna halus jika tugas aktif
          side: todo.isDone 
            ? BorderSide.none 
            : BorderSide(color: theme.colorScheme.primary.withOpacity(0.2), width: 1)
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Transform.scale(
            scale: 1.2,
            child: Checkbox(
              shape: const CircleBorder(), // Checkbox bulat modern
              activeColor: theme.colorScheme.primary,
              value: todo.isDone,
              onChanged: (_) => provider.toggleTodoStatus(todo.id),
            ),
          ),
          title: Text(
            todo.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: todo.isDone ? FontWeight.normal : FontWeight.w600,
              decoration: todo.isDone ? TextDecoration.lineThrough : TextDecoration.none,
              color: todo.isDone ? theme.colorScheme.outline : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  // Widget Filter Chip Modern
  Widget _buildModernFilterChip(BuildContext context, FilterType filter, String label) {
    final provider = context.watch<TodoProvider>();
    final isSelected = provider.filterType == filter;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) context.read<TodoProvider>().setFilter(filter);
        },
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline.withOpacity(0.3),
          ),
        ),
        backgroundColor: Colors.transparent,
        selectedColor: theme.colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  // Fungsi untuk menampilkan Modal Input (Bottom Sheet)
  void _showAddTodoModal(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Agar modal bisa naik penuh saat keyboard muncul
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        // Padding ini penting agar input tidak tertutup keyboard
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Tugas Baru",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller,
                autofocus: true, // Otomatis fokus ke keyboard
                decoration: const InputDecoration(
                  hintText: 'Apa yang ingin dikerjakan?',
                  prefixIcon: Icon(Icons.task_alt),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Minimal 3 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    context.read<TodoProvider>().addTodo(controller.text);
                    Navigator.of(ctx).pop(); // Tutup modal
                  }
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                ),
                icon: const Icon(Icons.add),
                label: const Text("SIMPAN TUGAS", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}