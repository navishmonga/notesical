import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import '../models/note.dart';
import '../database/database_helper.dart';
import '../services/quill_service.dart';

class NotePopup extends StatefulWidget {
  final Note note;
  final VoidCallback? onNoteUpdated;

  const NotePopup({super.key, required this.note, this.onNoteUpdated});

  @override
  State<NotePopup> createState() => _NotePopupState();

  static Future<void> show({
    required BuildContext context,
    required Note note,
    VoidCallback? onNoteUpdated,
  }) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Note',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) =>
          NotePopup(note: note, onNoteUpdated: onNoteUpdated),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
        );
      },
    );
  }
}

class _NotePopupState extends State<NotePopup> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final QuillService _quillService = QuillService();

  late final TextEditingController _titleController;
  late final QuillController _quillController;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  static const double _popupSize = 400.0;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _initializeControllers() {
    _titleController = TextEditingController(text: widget.note.title);
    _quillController = _quillService.createControllerFromNote(widget.note);
  }

  void _disposeControllers() {
    _titleController.dispose();
    _quillController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final plainText = _quillService.getPlainText(_quillController);
    final deltaJson = _quillService.getDeltaJson(_quillController);

    // Don't save if both title and content are empty
    if (title.isEmpty && plainText.isEmpty) {
      if (mounted && context.mounted) {
        Navigator.pop(context);
      }
      return;
    }

    final now = DateTime.now();
    final noteType = _quillService.hasListFormatting(_quillController)
        ? 'list'
        : 'text';

    final updatedNote = widget.note.copyWith(
      type: noteType,
      title: title,
      content: plainText,
      contentDelta: deltaJson,
      updatedAt: now,
    );

    await _dbHelper.updateNote(updatedNote);

    if (mounted && context.mounted) {
      Navigator.pop(context);
      widget.onNoteUpdated?.call();
    }
  }

  void _toggleBulletList() {
    _quillService.toggleBulletList(_quillController, _focusNode);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Material(
        borderRadius: BorderRadius.circular(12),
        color: Colors.yellow.shade50,
        elevation: 12,
        shadowColor: Colors.black26,
        child: SizedBox(
          width: _popupSize,
          height: _popupSize,
          child: Column(
            children: [_buildToolbar(), _buildContent(), _buildSaveButton()],
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            icon: const Icon(Icons.format_list_bulleted),
            onPressed: _toggleBulletList,
            tooltip: 'Bullet list',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitleField(),
            const SizedBox(height: 16),
            _buildQuillEditor(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextField(
      controller: _titleController,
      decoration: const InputDecoration(
        hintText: 'Title',
        border: InputBorder.none,
      ),
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      maxLines: null,
    );
  }

  Widget _buildQuillEditor() {
    return QuillEditor.basic(
      controller: _quillController,
      focusNode: _focusNode,
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _saveNote,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.yellow.shade700,
            foregroundColor: Colors.black,
          ),
          child: const Text('Save'),
        ),
      ),
    );
  }
}
