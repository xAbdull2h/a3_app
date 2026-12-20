import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/catalog_item.dart';
import '../navigation.dart';
import '../theme_switch.dart';
import '../widgets/app_drawer.dart';
import '../widgets/favourites_badge.dart';

// simple class to keep one registration
class Registration {
  final String name;
  final String email;
  final String phone;
  final String major;
  final double level;

  Registration(this.name, this.email, this.phone, this.major, this.level);
}

class RegistrationScreen extends StatefulWidget {
  final ValueChanged<bool> onThemeChanged;

  // VERSION 1 (lifted state): only needed for the drawer and the badge
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  const RegistrationScreen({
    super.key,
    required this.onThemeChanged,
    required this.favourites,
    required this.onToggleFavourite,
  });

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  // at first no validation while typing, it changes after first failed submit
  AutovalidateMode _autoMode = AutovalidateMode.disabled;

  bool _hidePassword = true;

  // values filled by onSaved
  String _name = '';
  String _email = '';
  String _password = '';
  String _phone = '';
  String _major = '';
  bool _acceptTerms = false;
  double _level = 3;

  // list of people who registered (swipe to delete)
  final List<Registration> _registrations = [];

  final List<String> _majors = [
    'Computer Science',
    'Information Systems',
    'Software Engineering',
    'Cyber Security',
    'Other',
  ];

  final List<String> _levelNames = [
    'Beginner',
    'Basic',
    'Intermediate',
    'Good',
    'Expert',
  ];

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _registrations.add(
            Registration(_name, _email, _phone, _major, _level));
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registered successfully, welcome $_name!')),
      );

      _showSummary();
    } else {
      // from now on the fields check themselves when user types
      setState(() {
        _autoMode = AutovalidateMode.onUserInteraction;
      });
    }
  }

  void _showSummary() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Your information'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name: $_name'),
              Text('Email: $_email'),
              Text('Password: ${'*' * _password.length}'),
              Text('Phone: $_phone'),
              Text('Major: $_major'),
              Text('Experience: ${_levelNames[_level.round() - 1]}'),
              Text('Accepted terms: ${_acceptTerms ? 'Yes' : 'No'}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _reset() {
    _formKey.currentState!.reset();
    setState(() {
      _autoMode = AutovalidateMode.disabled;
      _hidePassword = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registration'),
        actions: [
          FavouritesBadge(
            count: widget.favourites.length,
            onPressed: () => openPage(
              context,
              AppPage.favourites,
              onThemeChanged: widget.onThemeChanged,
              favourites: widget.favourites,
              onToggleFavourite: widget.onToggleFavourite,
            ),
          ),
          ThemeSwitch(onChanged: widget.onThemeChanged),
        ],
      ),
      drawer: AppDrawer(
        current: AppPage.registration,
        onThemeChanged: widget.onThemeChanged,
        favourites: widget.favourites,
        onToggleFavourite: widget.onToggleFavourite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: _autoMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Create your account', style: text.titleLarge),
              const SizedBox(height: 16),

              // ---- Full name ----
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  if (value.trim().length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
                onSaved: (value) => _name = value!.trim(),
              ),
              const SizedBox(height: 12),

              // ---- Email ----
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your email';
                  }
                  final emailPattern =
                      RegExp(r'^[\w.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');
                  if (!emailPattern.hasMatch(value.trim())) {
                    return 'Email is not valid (example: name@mail.com)';
                  }
                  return null;
                },
                onSaved: (value) => _email = value!.trim(),
              ),
              const SizedBox(height: 12),

              // ---- Password ----
              TextFormField(
                obscureText: _hidePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_hidePassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () {
                      setState(() {
                        _hidePassword = !_hidePassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
                onSaved: (value) => _password = value!,
              ),
              const SizedBox(height: 12),

              // ---- Phone (digits only) ----
              TextFormField(
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '05XXXXXXXX',
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (value.length != 10) {
                    return 'Phone number must be 10 digits';
                  }
                  return null;
                },
                onSaved: (value) => _phone = value!,
              ),
              const SizedBox(height: 12),

              // ---- Major (dropdown) ----
              DropdownButtonFormField<String>(
                // long names (Software Engineering) get "..." on small
                // phones instead of an overflow
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Major',
                  prefixIcon: Icon(Icons.school),
                ),
                items: _majors
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (value) {},
                validator: (value) =>
                    value == null ? 'Please choose your major' : null,
                onSaved: (value) => _major = value!,
              ),
              const SizedBox(height: 16),

              // ---- Experience level (slider) ----
              FormField<double>(
                initialValue: 3,
                onSaved: (value) => _level = value!,
                builder: (field) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Programming experience: '
                        '${_levelNames[field.value!.round() - 1]}',
                        style: text.bodyLarge,
                      ),
                      Slider(
                        value: field.value!,
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: _levelNames[field.value!.round() - 1],
                        onChanged: (value) => field.didChange(value),
                      ),
                    ],
                  );
                },
              ),

              // ---- Terms checkbox ----
              FormField<bool>(
                initialValue: false,
                validator: (value) =>
                    value == true ? null : 'You must accept the terms',
                onSaved: (value) => _acceptTerms = value!,
                builder: (field) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: field.value,
                            onChanged: (value) => field.didChange(value),
                          ),
                          const Expanded(
                            child: Text('I agree to the terms and conditions'),
                          ),
                        ],
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            field.errorText!,
                            style: text.bodySmall
                                ?.copyWith(color: colors.error),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // ---- Buttons ----
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: const Text('Submit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ---- Submitted list (swipe to delete) ----
              if (_registrations.isNotEmpty) ...[
                Text('Submitted registrations', style: text.titleMedium),
                Text(
                  'Swipe an item to delete it',
                  style: text.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
              ],
              ..._registrations.map((r) => _registrationItem(r)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _registrationItem(Registration r) {
    final colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ObjectKey(r),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: colors.onErrorContainer),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: colors.onErrorContainer),
      ),
      onDismissed: (direction) {
        setState(() {
          _registrations.remove(r);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${r.name} was deleted')),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            child: Text(r.name[0].toUpperCase()),
          ),
          title: Text(r.name),
          subtitle: Text('${r.email}\n${r.major}'),
          isThreeLine: true,
        ),
      ),
    );
  }
}
