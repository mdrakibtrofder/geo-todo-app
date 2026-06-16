import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/activity.dart';
import '../models/activity_category.dart' show ActivityCategoryX;
import '../models/geo_location.dart';
import '../providers/activity_provider.dart';
import '../providers/location_provider.dart';
import '../services/gemini_service.dart';
import '../services/image_service.dart';
import '../utils/date_formatter.dart';
import '../widgets/location_picker.dart';

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({super.key, this.id});

  final String? id;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _costCtrl = TextEditingController();

  Activity? _activity;
  ActivityCategoryX _category = ActivityCategoryX.task;
  GeoLocation? _location;
  DateTime? _dueDate;
  DateTime? _reminder;
  List<String> _imagePaths = [];
  String? _generatedImageUrl;
  bool _isFavorite = false;
  String _priority = 'medium';
  String _status = 'pending';
  bool _generating = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) {
      _activity = context.read<ActivityProvider>().findById(widget.id!);
      if (_activity != null) {
        _titleCtrl.text = _activity!.title;
        _descCtrl.text = _activity!.description;
        _notesCtrl.text = _activity!.notes;
        _tagsCtrl.text = _activity!.tags.join(', ');
        _costCtrl.text = _activity!.estimatedCost.toString();
        _category = _activity!.category;
        _location = _activity!.location;
        _dueDate = _activity!.dueDate;
        _reminder = _activity!.reminderAt;
        _imagePaths = List.of(_activity!.imagePaths ?? const []);
        _generatedImageUrl = _activity!.generatedImageUrl;
        _isFavorite = _activity!.isFavorite;
        _priority = _activity!.priority;
        _status = _activity!.status;
      }
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    _tagsCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final path = await ImageService.pickFromGallery();
    if (path != null) {
      setState(() => _imagePaths = [..._imagePaths, path]);
    }
  }

  Future<void> _takePhoto() async {
    final path = await ImageService.takePhoto();
    if (path != null) {
      setState(() => _imagePaths = [..._imagePaths, path]);
    }
  }

  Future<void> _generateImage() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a title first to generate an image.')),
      );
      return;
    }
    final gemini = context.read<GeminiService>();
    if (!gemini.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Set your Gemini API key in Settings first.'),
        ),
      );
      return;
    }
    setState(() => _generating = true);
    final prompt =
        '${_titleCtrl.text.trim()}. ${_descCtrl.text.trim()}. ${_category.label}';
    final url = await gemini.generateImage(prompt);
    if (!mounted) return;
    setState(() {
      _generating = false;
      if (url != null) _generatedImageUrl = url;
    });
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image generation failed. Check API key.')),
      );
    }
  }

  Future<void> _pickDueDate() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      initialDate: _dueDate ?? DateTime.now(),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate ?? DateTime.now()),
    );
    setState(() {
      _dueDate = DateTime(
        d.year,
        d.month,
        d.day,
        t?.hour ?? 9,
        t?.minute ?? 0,
      );
    });
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title is required.')),
      );
      return;
    }
    final provider = context.read<ActivityProvider>();
    final cost = double.tryParse(_costCtrl.text.trim()) ?? 0.0;
    final tags = _tagsCtrl.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    await provider.upsert(
      id: _activity?.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      priority: _priority,
      status: _status,
      dueDate: _dueDate,
      reminderAt: _reminder,
      location: _location,
      imagePaths: _imagePaths,
      generatedImageUrl: _generatedImageUrl,
      notes: _notesCtrl.text.trim(),
      tags: tags,
      isFavorite: _isFavorite,
      estimatedCost: cost,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (_activity == null) {
      Navigator.of(context).pop();
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete activity?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<ActivityProvider>().delete(_activity!.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_activity == null ? 'New Activity' : 'Edit Activity'),
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.star : Icons.star_border),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
          if (_activity != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ActivityCategoryX>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
            items: ActivityCategoryX.values
                .map((c) => DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, color: c.color, size: 18),
                          const SizedBox(width: 8),
                          Text(c.label),
                        ],
                      ),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                  ],
                  onChanged: (v) => setState(() => _priority = v ?? _priority),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'in_progress',
                      child: Text('In progress'),
                    ),
                    DropdownMenuItem(
                      value: 'completed',
                      child: Text('Completed'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text('Due date'),
            subtitle: Text(
              _dueDate == null ? 'Not set' : DateFormatter.full(_dueDate!),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDueDate,
          ),
          const SizedBox(height: 12),
          Text('Location', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          LocationPicker(
            initial: _location,
            onPicked: (loc) {
              setState(() => _location = loc);
              context.read<LocationProvider>().setManual(loc);
            },
          ),
          const SizedBox(height: 16),
          Text('Images', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._imagePaths.map(
                (p) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(p),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        icon: const Icon(Icons.cancel, size: 18),
                        onPressed: () => setState(
                          () => _imagePaths = _imagePaths.where((x) => x != p).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_generatedImageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _generatedImageUrl!.startsWith('http')
                      ? Image.network(
                          _generatedImageUrl!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.image),
                        )
                      : Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.image),
                        ),
                ),
              IconButton.filledTonal(
                icon: const Icon(Icons.photo_library_outlined),
                tooltip: 'Add from gallery',
                onPressed: _pickImage,
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.camera_alt_outlined),
                tooltip: 'Take photo',
                onPressed: _takePhoto,
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            icon: _generating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(_generating ? 'Generating…' : 'Generate image with AI'),
            onPressed: _generating ? null : _generateImage,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tagsCtrl,
            decoration: const InputDecoration(
              labelText: 'Tags (comma-separated)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _costCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Estimated cost',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Save'),
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
