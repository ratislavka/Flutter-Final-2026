import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

/// Shared create and edit form screen for a [Trip].
class TripFormScreen extends StatefulWidget {
  /// Existing trip to edit, or null when creating a new trip.
  final Trip? initialTrip;

  /// Optional destination country prefilled from the catalogue detail screen.
  final String? initialCountry;

  /// Creates a [TripFormScreen].
  const TripFormScreen({super.key, this.initialTrip, this.initialCountry});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _countryController;
  late final TextEditingController _startDateController;
  late final TextEditingController _endDateController;
  late final TextEditingController _budgetController;
  late final TextEditingController _ratingController;
  late final TextEditingController _notesController;

  DateTime? _startDate;
  DateTime? _endDate;
  late TripStatus _status;
  bool _dirty = false;
  bool _allowPopWithoutPrompt = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTrip;
    _startDate = initial?.startDate;
    _endDate = initial?.endDate;
    _status = initial?.status ?? TripStatus.planned;

    _countryController = TextEditingController(
      text: initial?.country ?? widget.initialCountry ?? '',
    );
    _startDateController = TextEditingController(
      text: _startDate == null ? '' : _formatDate(_startDate!),
    );
    _endDateController = TextEditingController(
      text: _endDate == null ? '' : _formatDate(_endDate!),
    );
    _budgetController = TextEditingController(
      text: initial == null ? '' : initial.budget.toStringAsFixed(0),
    );
    _ratingController = TextEditingController(
      text: initial == null ? '5' : '${initial.rating}',
    );
    _notesController = TextEditingController(text: initial?.notes ?? '');
  }

  @override
  void dispose() {
    _countryController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _budgetController.dispose();
    _ratingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<CollectionNotifier>().saving;

    return PopScope(
      canPop: !_dirty || _allowPopWithoutPrompt,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_confirmDiscard());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.initialTrip == null ? 'New Trip' : 'Edit Trip'),
        ),
        body: _buildFormBody(saving),
      ),
    );
  }

  Widget _buildFormBody(bool saving) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ..._buildTextFields(),
            const SizedBox(height: 12),
            ..._buildDateAndStatusFields(),
            if (_submitError != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                _submitError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            _buildSaveButton(saving),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTextFields() {
    return <Widget>[
      TextFormField(
        controller: _countryController,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          labelText: 'Country',
          border: OutlineInputBorder(),
        ),
        validator: _validateCountry,
        onChanged: (_) => _markDirty(),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _budgetController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          labelText: 'Budget (USD)',
          border: OutlineInputBorder(),
        ),
        validator: _validateBudget,
        onChanged: (_) => _markDirty(),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _ratingController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          labelText: 'Rating (1-5)',
          border: OutlineInputBorder(),
        ),
        validator: _validateRating,
        onChanged: (_) => _markDirty(),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _notesController,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          labelText: 'Notes (optional)',
          border: OutlineInputBorder(),
        ),
        onChanged: (_) => _markDirty(),
      ),
    ];
  }

  List<Widget> _buildDateAndStatusFields() {
    return <Widget>[
      TextFormField(
        controller: _startDateController,
        readOnly: true,
        onTap: () => unawaited(_pickDate(isStart: true)),
        decoration: const InputDecoration(
          labelText: 'Start date',
          border: OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today_outlined),
        ),
        validator: (_) => _startDate == null ? 'Select a start date.' : null,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _endDateController,
        readOnly: true,
        onTap: () => unawaited(_pickDate(isStart: false)),
        decoration: const InputDecoration(
          labelText: 'End date',
          border: OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today_outlined),
        ),
        validator: _validateEndDate,
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<TripStatus>(
        initialValue: _status,
        decoration: const InputDecoration(
          labelText: 'Status',
          border: OutlineInputBorder(),
        ),
        items: TripStatus.values
            .map(
              (status) => DropdownMenuItem<TripStatus>(
                value: status,
                child: Text(status.label),
              ),
            )
            .toList(growable: false),
        onChanged: (value) {
          if (value == null) {
            return;
          }
          setState(() {
            _status = value;
            _dirty = true;
          });
        },
      ),
    ];
  }

  Widget _buildSaveButton(bool saving) {
    return FilledButton(
      onPressed: saving ? null : () => unawaited(_submit()),
      child: saving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(widget.initialTrip == null ? 'Save Trip' : 'Save Changes'),
    );
  }

  String? _validateCountry(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Country is required.';
    }
    return null;
  }

  String? _validateBudget(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a budget greater than 0.';
    }
    return null;
  }

  String? _validateRating(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 1 || parsed > 5) {
      return 'Enter a rating between 1 and 5.';
    }
    return null;
  }

  String? _validateEndDate(String? _) {
    if (_endDate == null) {
      return 'Select an end date.';
    }
    if (_startDate != null && _endDate!.isBefore(_startDate!)) {
      return 'End date must be on or after start date.';
    }
    return null;
  }

  void _markDirty() {
    if (!_dirty) {
      setState(() {
        _dirty = true;
      });
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = _formatDate(picked);
      } else {
        _endDate = picked;
        _endDateController.text = _formatDate(picked);
      }
      _dirty = true;
    });
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes on this trip.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() {
        _allowPopWithoutPrompt = true;
      });
      Navigator.of(context).pop();
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final startDate = _startDate;
    final endDate = _endDate;
    if (startDate == null || endDate == null) {
      return;
    }

    setState(() {
      _submitError = null;
    });

    final notesText = _notesController.text.trim();
    final candidate = Trip(
      id: widget.initialTrip?.id ?? '',
      country: _countryController.text.trim(),
      startDate: startDate,
      endDate: endDate,
      budget: double.parse(_budgetController.text.trim()),
      notes: notesText.isEmpty ? null : notesText,
      rating: int.parse(_ratingController.text.trim()),
      status: _status,
    );

    final notifier = context.read<CollectionNotifier>();
    final result = widget.initialTrip == null
        ? await notifier.createTrip(candidate)
        : await notifier.updateTrip(candidate);

    if (!mounted) {
      return;
    }
    final error = result.error;
    if (error != null) {
      setState(() {
        _submitError = _errorMessage(error);
      });
      return;
    }
    final saved = result.trip;
    if (saved == null) {
      return;
    }
    _allowPopWithoutPrompt = true;
    Navigator.of(context).pop(saved);
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'No internet connection. Could not save trip.',
    UnauthorizedException() => 'Session expired. Please sign in again.',
    NotFoundException() => 'Trip no longer exists on the server.',
    ClientException(:final statusCode, :final message) =>
      'Could not save ($statusCode): $message',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Try again shortly.',
    BadResponseException(:final message) => 'Invalid response: $message',
  };
}
