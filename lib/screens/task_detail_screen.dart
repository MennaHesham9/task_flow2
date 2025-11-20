import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedCategory;
  late DateTime? _selectedDate;
  late TimeOfDay? _selectedTime;
  late int _selectedPriority;
  late bool _isDraft;
  bool _isEditing = false;

  final List<String> _categories = ['Work', 'Personal', 'Shopping', 'Health', 'Study', 'Other'];
  
  final Map<String, Color> _categoryColors = {
    'Work': const Color(0xFFFF6B6B),
    'Personal': const Color(0xFF4ECDC4),
    'Shopping': const Color(0xFFF59E0B),
    'Health': const Color(0xFF10B981),
    'Study': const Color(0xFF9B59B6),
    'Other': const Color(0xFFA8E6CF),
  };

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _selectedCategory = widget.task.category;
    _selectedDate = widget.task.dueDate;
    _selectedTime = widget.task.dueTime;
    _selectedPriority = widget.task.priority;
    _isDraft = widget.task.isDraft;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6C5CE7),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF2D3436),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6C5CE7),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF2D3436),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveChanges() {
    final updatedTask = widget.task.copyWith(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      dueDate: _selectedDate,
      dueTime: _selectedTime,
      priority: _selectedPriority,
      isDraft: _isDraft,
    );
    Navigator.pop(context, updatedTask);
  }

  void _toggleComplete() {
    final updatedTask = widget.task.copyWith(
      isCompleted: !widget.task.isCompleted,
      isDraft: false,
    );
    Navigator.pop(context, updatedTask);
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _categoryColors[_selectedCategory] ?? const Color(0xFF6C5CE7);
    final isOverdue = _selectedDate != null && 
                      _selectedDate!.isBefore(DateTime.now()) && 
                      !widget.task.isCompleted;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3436)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Task Details',
          style: TextStyle(
            color: Color(0xFF2D3436),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Task'),
                  content: const Text('Are you sure you want to delete this task?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                Navigator.pop(context, 'deleted');
              }
            },
          ),
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit, color: const Color(0xFF6C5CE7)),
            onPressed: () {
              if (_isEditing) {
                _saveChanges();
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [categoryColor, categoryColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: categoryColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _selectedCategory,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (_isDraft && !widget.task.isCompleted) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'DRAFT',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: widget.task.isCompleted
                              ? Colors.white.withValues(alpha: 0.3)
                              : Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _isEditing
                      ? TextField(
                          controller: _titleController,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Task title',
                            hintStyle: TextStyle(color: Colors.white70),
                          ),
                        )
                      : Text(
                          _titleController.text,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                  const SizedBox(height: 12),
                  Text(
                    'Created ${DateFormat('MMM d, yyyy').format(widget.task.createdAt)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildInfoCard(
              title: 'Description',
              child: _isEditing
                  ? TextField(
                      controller: _descriptionController,
                      maxLines: 5,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF2D3436),
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        hintText: 'Add description...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                      ),
                    )
                  : Text(
                      _descriptionController.text.isEmpty
                          ? 'No description'
                          : _descriptionController.text,
                      style: TextStyle(
                        fontSize: 16,
                        color: _descriptionController.text.isEmpty
                            ? Colors.grey[400]
                            : const Color(0xFF2D3436),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            if (_isEditing)
              _buildInfoCard(
                title: 'Category',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _categories.map((category) {
                    final isSelected = _selectedCategory == category;
                    final color = _categoryColors[category]!;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? color : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? color : Colors.grey[300]!,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[700],
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            if (_isEditing) const SizedBox(height: 16),
            _buildInfoCard(
              title: 'Due Date',
              child: _isEditing
                  ? GestureDetector(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: _selectedDate != null ? const Color(0xFF6C5CE7) : Colors.grey[400],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedDate != null
                                    ? DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate!)
                                    : 'Select due date',
                                style: TextStyle(
                                  color: _selectedDate != null ? const Color(0xFF2D3436) : Colors.grey[500],
                                  fontWeight: _selectedDate != null ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: _selectedDate != null ? categoryColor : Colors.grey[400],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _selectedDate != null
                                ? DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate!)
                                : 'No due date',
                            style: TextStyle(
                              color: _selectedDate != null
                                  ? (isOverdue ? Colors.red[700] : const Color(0xFF2D3436))
                                  : Colors.grey[400],
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                        if (isOverdue) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Overdue',
                              style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: 'Due Time',
              child: _isEditing
                  ? GestureDetector(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: _selectedTime != null ? const Color(0xFF6C5CE7) : Colors.grey[400],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedTime != null
                                  ? _selectedTime!.format(context)
                                  : 'Select due time',
                              style: TextStyle(
                                color: _selectedTime != null ? const Color(0xFF2D3436) : Colors.grey[500],
                                fontWeight: _selectedTime != null ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: _selectedTime != null ? categoryColor : Colors.grey[400],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _selectedTime != null
                              ? _selectedTime!.format(context)
                              : 'No due time',
                          style: TextStyle(
                            color: _selectedTime != null ? const Color(0xFF2D3436) : Colors.grey[400],
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: 'Priority',
              child: _isEditing
                  ? Row(
                      children: [
                        _buildPriorityChip('Low', 1, Colors.green),
                        const SizedBox(width: 12),
                        _buildPriorityChip('Medium', 2, Colors.orange),
                        const SizedBox(width: 12),
                        _buildPriorityChip('High', 3, Colors.red),
                      ],
                    )
                  : Row(
                      children: [
                        Icon(
                          Icons.flag,
                          color: _selectedPriority == 3
                              ? Colors.red
                              : _selectedPriority == 2
                                  ? Colors.orange
                                  : Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _selectedPriority == 3
                              ? 'High Priority'
                              : _selectedPriority == 2
                                  ? 'Medium Priority'
                                  : 'Low Priority',
                          style: TextStyle(
                            color: _selectedPriority == 3
                                ? Colors.red[700]
                                : _selectedPriority == 2
                                    ? Colors.orange[700]
                                    : Colors.green[700],
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _isEditing ? null : FloatingActionButton.extended(
        onPressed: _toggleComplete,
        backgroundColor: widget.task.isCompleted ? Colors.orange : const Color(0xFF6C5CE7),
        icon: Icon(
          widget.task.isCompleted ? Icons.restart_alt : Icons.check_circle,
          color: Colors.white,
        ),
        label: Text(
          widget.task.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildPriorityChip(String label, int priority, Color color) {
    final isSelected = _selectedPriority == priority;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPriority = priority;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey[300]!,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}