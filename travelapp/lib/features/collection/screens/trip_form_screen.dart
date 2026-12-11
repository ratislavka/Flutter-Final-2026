import 'dart:async';
import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

class TripFormScreen extends StatefulWidget {
  final Trip? initialTrip;
  final String? initialCountry;

  const TripFormScreen({super.key, this.initialTrip, this.initialCountry});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _countryCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _ratingCtrl;
  late final TextEditingController _notesCtrl;

  DateTime? _startDate;
  DateTime? _endDate;
  late TripStatus _status;
  bool _dirty = false;
  bool _savedPop = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTrip;
    _startDate = t?.startDate;
    _endDate = t?.endDate;
    _status = t?.status ?? TripStatus.planned;

    _countryCtrl = TextEditingController(
      text: t?.country ?? widget.initialCountry ?? '',
    );
    final start = _startDate;
    final end = _endDate;
    _startCtrl = TextEditingController(text: start == null ? '' : _fmt(start));
    _endCtrl = TextEditingController(text: end == null ? '' : _fmt(end));
    _budgetCtrl = TextEditingController(
      text: t == null ? '' : t.budget.toStringAsFixed(0),
    );
    _ratingCtrl = TextEditingController(text: t == null ? '5' : '${t.rating}');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
  }

  @override
  void dispose() {
    _countryCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _budgetCtrl.dispose();
    _ratingCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<CollectionNotifier>().saving;

    return PopScope(
      canPop: !_dirty || _savedPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askDiscard());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.initialTrip == null ? 'New Trip' : 'Edit Trip'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _buildFields(saving),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields(bool saving) {
    return [
      TextFormField(
        controller: _countryCtrl,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Country'),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Country is required.' : null,
        onChanged: (_) => setState(() => _dirty = true),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _budgetCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Budget'),
        validator: (v) {
          final n = double.tryParse((v ?? '').trim());
          return (n == null || n <= 0) ? 'Enter budget > 0.' : null;
        },
        onChanged: (_) => setState(() => _dirty = true),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _ratingCtrl,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Rating (1-5)'),
        validator: (v) {
          final n = int.tryParse((v ?? '').trim());
          return (n == null || n < 1 || n > 5) ? 'Enter 1 to 5.' : null;
        },
        onChanged: (_) => setState(() => _dirty = true),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _startCtrl,
        readOnly: true,
        onTap: () => unawaited(_pickDate(true)),
        decoration: const InputDecoration(labelText: 'Start date'),
        validator: (_) => _startDate == null ? 'Pick start date.' : null,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _endCtrl,
        readOnly: true,
        onTap: () => unawaited(_pickDate(false)),
        decoration: const InputDecoration(labelText: 'End date'),
        validator: (_) {
          final start = _startDate;
          final end = _endDate;
          if (end == null) return 'Pick end date.';
          if (start != null && end.isBefore(start)) {
            return 'End date must be after start date.';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<TripStatus>(
        initialValue: _status,
        decoration: const InputDecoration(labelText: 'Status'),
        items: TripStatus.values
            .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
            .toList(),
        onChanged: (v) {
          if (v != null) {
            setState(() {
              _status = v;
              _dirty = true;
            });
          }
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _notesCtrl,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Notes'),
        onChanged: (_) => setState(() => _dirty = true),
      ),
      if (_errorText case final errText?) ...[
        const SizedBox(height: 12),
        Text(
          errText,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
      const SizedBox(height: 20),
      FilledButton(
        onPressed: saving ? null : () => unawaited(_save()),
        child: saving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Save'),
      ),
    ];
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (_startDate ?? now)
          : (_endDate ?? _startDate ?? now),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted || picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        _startCtrl.text = _fmt(picked);
      } else {
        _endDate = picked;
        _endCtrl.text = _fmt(picked);
      }
      _dirty = true;
    });
  }

  Future<void> _askDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _savedPop = true);
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final start = _startDate;
    final end = _endDate;
    if (start == null || end == null) return;

    setState(() => _errorText = null);

    final notes = _notesCtrl.text.trim();
    final trip = Trip(
      id: widget.initialTrip?.id ?? '',
      country: _countryCtrl.text.trim(),
      startDate: start,
      endDate: end,
      budget: double.parse(_budgetCtrl.text.trim()),
      notes: notes.isEmpty ? null : notes,
      rating: int.parse(_ratingCtrl.text.trim()),
      status: _status,
    );

    final notifier = context.read<CollectionNotifier>();
    final res = widget.initialTrip == null
        ? await notifier.createTrip(trip)
        : await notifier.updateTrip(trip);

    if (!mounted) return;
    final err = res.error;
    if (err != null) {
      if (err is UnauthorizedException) {
        final auth = context.read<AuthNotifier?>();
        if (auth != null) {
          await auth.expireSession();
        }
        if (!mounted) return;
        await Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
        return;
      }
      setState(() => _errorText = _errorMessage(err));
      return;
    }
    if (res.trip == null) return;
    _savedPop = true;
    Navigator.of(context).pop(res.trip);
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _errorMessage(ApiException error) {
    if (error is BadResponseException) {
      developer.log(error.message, name: 'api');
    }
    return switch (error) {
      NoConnectionException() => 'No internet connection.',
      UnauthorizedException() => 'Session expired.',
      NotFoundException() => 'This trip is gone — go back and refresh.',
      ClientException(:final statusCode, :final message) =>
        'Error $statusCode: $message',
      ServerException(:final statusCode) => 'Server error ($statusCode).',
      BadResponseException() => 'Unexpected server response. Please try again.',
    };
  }
}
