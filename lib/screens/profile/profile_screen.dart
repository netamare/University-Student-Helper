import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/profile_model.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/gpa_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/profile_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _university = TextEditingController();
  final _department = TextEditingController();
  final _studentId = TextEditingController();
  final _year = TextEditingController();
  final _bio = TextEditingController();
  bool _editing = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _fill(context.read<ProfileProvider>().profile);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _university,
      _department,
      _studentId,
      _year,
      _bio,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(ProfileModel p) {
    _name.text = p.fullName;
    _email.text = p.email;
    _university.text = p.university;
    _department.text = p.department;
    _studentId.text = p.studentId;
    _year.text = p.academicYear;
    _bio.text = p.bio;
    _photoPath = p.photoPath;
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final gpa = context.watch<GpaProvider>().currentGpa;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_editing)
            IconButton(
              tooltip: 'Edit profile',
              onPressed: () => setState(() {
                _fill(profile);
                _editing = true;
              }),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: CustomCard(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _editing ? _pickPhoto : null,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundImage: _photoPath == null
                              ? null
                              : FileImage(File(_photoPath!)),
                          child: _photoPath == null
                              ? const Icon(Icons.person, size: 46)
                              : null,
                        ),
                        if (_editing)
                          const CircleAvatar(
                            radius: 16,
                            child: Icon(Icons.camera_alt_outlined, size: 18),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_editing) ...[
                    _field(_name, 'Full name', required: true),
                    _field(_email, 'Email', email: true),
                    _field(_university, 'University'),
                    _field(_department, 'Department'),
                    _field(_studentId, 'Student ID'),
                    _field(_year, 'Academic year'),
                    _field(_bio, 'About me', lines: 3),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() {
                              _fill(profile);
                              _editing = false;
                            }),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _save,
                            child: const Text('Save'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      profile.fullName,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(profile.email),
                    const SizedBox(height: 12),
                    _detail(Icons.school_outlined, profile.university),
                    _detail(Icons.account_tree_outlined, profile.department),
                    _detail(
                      Icons.badge_outlined,
                      '${profile.studentId} • Year ${profile.academicYear}',
                    ),
                    if (profile.bio.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(profile.bio, textAlign: TextAlign.center),
                      ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _stat(
                context,
                'Courses',
                context.watch<CourseProvider>().courses.length.toString(),
                Icons.school_outlined,
              ),
              _stat(
                context,
                'Assignments',
                context
                    .watch<AssignmentProvider>()
                    .assignments
                    .length
                    .toString(),
                Icons.assignment_outlined,
              ),
              _stat(
                context,
                'Notes',
                context.watch<NoteProvider>().notes.length.toString(),
                Icons.notes_outlined,
              ),
              _stat(context, 'GPA', gpa.toStringAsFixed(2), Icons.trending_up),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Flexible(child: Text(text, textAlign: TextAlign.center)),
      ],
    ),
  );
  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool email = false,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      maxLines: lines,
      keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final value = (v ?? '').trim();
        if (required && value.isEmpty) return '$label is required';
        if (email && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value))
          return 'Enter a valid email';
        return null;
      },
    ),
  );
  Widget _stat(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) => CustomCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(title),
      ],
    ),
  );
  Future<void> _pickPhoto() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (photo != null && mounted) setState(() => _photoPath = photo.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<ProfileProvider>().save(
      ProfileModel(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        university: _university.text.trim(),
        department: _department.text.trim(),
        studentId: _studentId.text.trim(),
        academicYear: _year.text.trim(),
        bio: _bio.text.trim(),
        photoPath: _photoPath,
      ),
    );
    if (mounted) setState(() => _editing = false);
  }
}
