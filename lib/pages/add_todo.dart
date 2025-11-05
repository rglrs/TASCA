import 'package:flutter/material.dart';
import 'package:tasca_mobile1/widgets/add_todo/add_todo_coach_mark.dart';

class AddTodoPage extends StatefulWidget {
  final Function(Map<String, dynamic>) onTodoAdded;

  const AddTodoPage({super.key, required this.onTodoAdded});

  @override
  _AddTodoPageState createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  final TextEditingController _titleController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Global keys untuk coach mark
  final GlobalKey _titleInputKey = GlobalKey();
  final GlobalKey _priorityColorKey = GlobalKey();
  final GlobalKey _prioritySelectionKey = GlobalKey();
  final GlobalKey _addTaskButtonKey = GlobalKey();

  // Coach mark manager
  AddTodoCoachMark? _coachMark;

  String? _selectedUrgency;
  String? _selectedImportance;
  
  // Tambahkan state untuk validation error
  bool _showValidationError = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi coach mark setelah build pertama selesai
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCoachMark();
    });
  }

  // Inisialisasi coach mark
  void _initCoachMark() {
    _coachMark = AddTodoCoachMark(
      context: context,
      titleInputKey: _titleInputKey,
      priorityColorKey: _priorityColorKey,
      prioritySelectionKey: _prioritySelectionKey,
      addTaskButtonKey: _addTaskButtonKey,
    );

    _coachMark?.showCoachMarkIfNeeded();
  }

  // Method untuk menampilkan coach mark saat tombol bantuan diklik
  void _showCoachMark() {
    if (_coachMark != null) {
      AddTodoCoachMark.resetCoachMarkStatus().then((_) {
        _coachMark!.showCoachMark();
      });
    }
  }

  // Fungsi untuk mendapatkan priority berdasarkan pilihan urgency dan importance
  int _getPriorityLevel() {
    if (_selectedUrgency == 'Urgently' && _selectedImportance == 'Important') {
      return 2; // High Priority - Merah
    } else if ((_selectedUrgency == 'Urgently' && _selectedImportance == 'Not important') ||
               (_selectedUrgency == 'Not urgently' && _selectedImportance == 'Important')) {
      return 1; // Medium Priority - Kuning
    } else if (_selectedUrgency == 'Not urgently' && _selectedImportance == 'Not important') {
      return 0; // Low Priority - Hijau
    } else {
      return -1; // No selection
    }
  }

  // Fungsi untuk mendapatkan warna berdasarkan priority level
  String _getColorBasedOnPriority() {
    int priority = _getPriorityLevel();
    switch (priority) {
      case 2:
        return "#FC0101"; // Merah - High Priority
      case 1:
        return "#FFC107"; // Kuning - Medium Priority
      case 0:
        return "#28A745"; // Hijau - Low Priority
      default:
        return "#808080"; // Abu-abu - No Priority
    }
  }

  // Fungsi untuk mendapatkan object Color dari string hex
  Color _getColorFromHex(String hexColor) {
    switch (hexColor) {
      case "#FC0101":
        return Colors.red;
      case "#FFC107":
        return Colors.amber;
      case "#28A745":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _addTodo() {
    if (_formKey.currentState!.validate()) {
      if (_selectedUrgency == null || _selectedImportance == null) {
        // Tampilkan error dalam form alih-alih SnackBar
        setState(() {
          _showValidationError = true;
        });
        return;
      }
      
      // Reset error state jika validasi berhasil
      setState(() {
        _showValidationError = false;
      });
      
      // Kirim data dengan priority level alih-alih urgency/importance string
      final task = {
        'title': _titleController.text.trim(),
        'priority': _getPriorityLevel(), // Kirim priority sebagai integer
        'color': _getColorBasedOnPriority(),
      };
      widget.onTodoAdded(task);
    }
  }

  // Fungsi untuk mendapatkan deskripsi prioritas
  String _getPriorityDescription() {
    int priority = _getPriorityLevel();
    switch (priority) {
      case 2:
        return "High Priority (Red)";
      case 1:
        return "Medium Priority (Yellow)";
      case 0:
        return "Low Priority (Green)";
      default:
        return "No Priority (Grey)";
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color hintColor = Theme.of(context).hintColor;
    final Color errorColor = Theme.of(context).colorScheme.error;
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color cardColor = Theme.of(context).cardColor;
    final Color dividerColor = Theme.of(context).dividerColor;
    // ---

    // Mendapatkan warna saat ini berdasarkan prioritas
    String currentColor = _getColorBasedOnPriority();
    Color displayColor = _getColorFromHex(currentColor);

    return Padding(
      // Padding akan otomatis menggunakan warna tema BottomSheet
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: _titleInputKey,
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'To Do title...',
                  filled: true, // GANTI
                  fillColor: cardColor, // GANTI
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none, // GANTI
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              // Preview warna berdasarkan prioritas
              Row(
                key: _priorityColorKey,
                children: [
                  Text(
                    'Priority Color: ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryColor, // GANTI
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: displayColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: dividerColor), // GANTI
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _getPriorityDescription(),
                    style: TextStyle(
                      fontSize: 12,
                      color: hintColor, // GANTI
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              Text(
                'Prioritize',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _showValidationError ? errorColor : primaryColor, // GANTI
                ),
              ),
              const SizedBox(height: 10),
              Column(
                key: _prioritySelectionKey,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Urgency',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _selectedUrgency == null && _showValidationError 
                          ? errorColor // GANTI
                          : textColor, // GANTI
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _PriorityChip(
                        label: 'Urgently',
                        isSelected: _selectedUrgency == 'Urgently',
                        onSelected: () {
                          setState(() {
                            _selectedUrgency = _selectedUrgency == 'Urgently'
                                ? null
                                : 'Urgently';
                            // Reset validation error saat pilihan diubah
                            if (_selectedImportance != null && _selectedUrgency != null) {
                              _showValidationError = false;
                            }
                          });
                        },
                      ),
                      _PriorityChip(
                        label: 'Not urgently',
                        isSelected: _selectedUrgency == 'Not urgently',
                        onSelected: () {
                          setState(() {
                            _selectedUrgency = _selectedUrgency == 'Not urgently'
                                ? null
                                : 'Not urgently';
                            // Reset validation error saat pilihan diubah
                            if (_selectedImportance != null && _selectedUrgency != null) {
                              _showValidationError = false;
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Importance',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _selectedImportance == null && _showValidationError 
                          ? errorColor // GANTI
                          : textColor, // GANTI
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _PriorityChip(
                        label: 'Important',
                        isSelected: _selectedImportance == 'Important',
                        onSelected: () {
                          setState(() {
                            _selectedImportance =
                                _selectedImportance == 'Important'
                                    ? null
                                    : 'Important';
                            // Reset validation error saat pilihan diubah
                            if (_selectedImportance != null && _selectedUrgency != null) {
                              _showValidationError = false;
                            }
                          });
                        },
                      ),
                      _PriorityChip(
                        label: 'Not important',
                        isSelected: _selectedImportance == 'Not important',
                        onSelected: () {
                          setState(() {
                            _selectedImportance =
                                _selectedImportance == 'Not important'
                                    ? null
                                    : 'Not important';
                            // Reset validation error saat pilihan diubah
                            if (_selectedImportance != null && _selectedUrgency != null) {
                              _showValidationError = false;
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  
                  // Pesan error untuk prioritas
                  if (_showValidationError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Please select both urgency and importance',
                        style: TextStyle(
                          color: errorColor, // GANTI
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                key: _addTaskButtonKey,
                onPressed: _addTodo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor, // GANTI
                  foregroundColor: Theme.of(context).colorScheme.onPrimary, // GANTI
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text('Add Todo'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _PriorityChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color selectedChipColor = Theme.of(context).primaryColor.withOpacity(0.12);
    final Color unselectedChipColor = Theme.of(context).dividerColor.withOpacity(0.6);
    final Color selectedTextColor = Theme.of(context).primaryColor;
    final Color unselectedTextColor = Theme.of(context).hintColor;
    // ---

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: selectedChipColor, // GANTI
      backgroundColor: unselectedChipColor, // GANTI
      labelStyle: TextStyle(
        color: isSelected ? selectedTextColor : unselectedTextColor, // GANTI
      ),
    );
  }
}