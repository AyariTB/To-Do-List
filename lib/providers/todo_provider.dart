import 'package:flutter/material.dart';
import '../models/todo_model.dart';

enum FilterType { all, active, done }

class TodoProvider extends ChangeNotifier {
  final List<Todo> _todos = [];
  FilterType _filterType = FilterType.all;

  // Getter: Filter Type yang sedang aktif
  FilterType get filterType => _filterType;

  // Getter: List yang sudah difilter
  List<Todo> get filteredTodos {
    switch (_filterType) {
      case FilterType.active:
        return _todos.where((todo) => !todo.isDone).toList();
      case FilterType.done:
        return _todos.where((todo) => todo.isDone).toList();
      case FilterType.all:
      default:
        return _todos;
    }
  }

  // Getter: Menghitung jumlah tugas aktif (Challenge)
  int get activeCount => _todos.where((todo) => !todo.isDone).length;

  // Fungsi Tambah
  void addTodo(String title) {
    _todos.add(Todo(
      id: DateTime.now().toString(),
      title: title,
    ));
    notifyListeners();
  }

  // Fungsi Ganti Status (Selesai/Belum)
  void toggleTodoStatus(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index].isDone = !_todos[index].isDone;
      notifyListeners();
    }
  }

  // Fungsi Hapus (Return item agar bisa di-Undo)
  Todo? removeTodo(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      final removedItem = _todos[index];
      _todos.removeAt(index);
      notifyListeners();
      return removedItem;
    }
    return null;
  }

  // Fungsi Undo Hapus
  void undoDelete(Todo todo) {
    _todos.add(todo);
    notifyListeners();
  }

  // Fungsi Ganti Filter
  void setFilter(FilterType newFilter) {
    _filterType = newFilter;
    notifyListeners();
  }
}