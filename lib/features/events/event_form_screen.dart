import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/event_detail_screen.dart'
    show askSeriesScope;
import 'package:priota/features/events/event_form_logic.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/form_fields.dart';
import 'package:priota/features/events/widgets/place_field.dart';
import 'package:priota/l10n/app/events.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/c_pin.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/event_attendance_admin.dart';
import 'package:priota/l10n/theta/event_organizers.dart';
import 'package:priota/l10n/theta/groupless_events.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';

/// `/begivenheder/opret`, and the same form for an edit from the event page
/// (`EventComposer`): name, time, series, place with a pin, cover, groups
/// and organizer, description, FAQ, and under "Avanceret" who may see and
/// sign up, capacity, invite-only and its list, and the co-editors.
///
/// A new event pops into its own page; an edit pops back with the event.
class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.editEvent, this.defaultGroupId});

  final ThetaEvent? editEvent;

  /// `?gruppe=` on the create page: the group the event starts in.
  final int? defaultGroupId;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  ThetaEvent? get _edit => widget.editEvent;
  bool get _isEdit => _edit != null;

  List<Group> _myGroups = const [];
  bool _groupsLoading = true;
  bool _groupsFailed = false;

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _locationUrl = TextEditingController();
  final _capacity = TextEditingController();
  final _requestQuestion = TextEditingController();
  final _inviteEmails = TextEditingController();
  late List<FaqDraft> _faq;

  DateTime? _startDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _endOtherDay = false;
  DateTime? _endDate;

  List<int> _groupIds = [];
  int? _hostGroupId;
  bool _groupless = false;
  bool _listed = false;
  bool? _isPublic;
  bool _openSignup = false;
  int? _signupGroupId;
  bool _inviteOnly = false;
  String _repeat = '';
  DateTime? _repeatUntil;
  EventPoint? _point;
  String? _address;

  Uint8List? _coverBytes;
  String? _coverName;
  int? _coverUploadId;
  String? _coverScopeKey;

  bool _linkOpened = false;
  bool _advancedOpen = false;
  bool _showMissing = false;
  bool _saving = false;
  bool _dirty = false;
  String? _error;
  DateTime? _warnedStart;
  int? _listPendingFor;
  bool _soleGroupDecided = false;

  /// One `Idempotency-Key` per body: a retry of the same save reuses it.
  String _key = const Uuid().v4();
  String? _keyBody;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    final e = _edit;
    _title.text = e?.title ?? '';
    _description.text = e?.description ?? '';
    _location.text = e?.location ?? '';
    _locationUrl.text = e?.locationUrl ?? '';
    _linkOpened = (e?.locationUrl ?? '').isNotEmpty;
    _capacity.text = e?.capacity?.toString() ?? '';
    _requestQuestion.text = e?.requestQuestion ?? '';
    _faq = faqDrafts(e?.faq ?? const []);
    if (e != null) {
      _startDate = DateTime(e.startsAt.year, e.startsAt.month, e.startsAt.day);
      _startTime = TimeOfDay.fromDateTime(e.startsAt);
      final end = e.endsAt;
      if (end != null) {
        _endTime = TimeOfDay.fromDateTime(end);
        final sameDay =
            end.year == e.startsAt.year &&
            end.month == e.startsAt.month &&
            end.day == e.startsAt.day;
        _endOtherDay = !sameDay;
        if (!sameDay) _endDate = DateTime(end.year, end.month, end.day);
      }
      // The organizing group first.
      _groupIds = [
        for (final g in e.groups)
          if (g.id == e.hostGroup?.id) g.id,
        for (final g in e.groups)
          if (g.id != e.hostGroup?.id) g.id,
      ];
      _hostGroupId = e.hostGroup?.id;
      _groupless = e.groupless;
      _listed = e.listed;
      _openSignup = e.openSignup;
      _signupGroupId = e.signupGroup?.id;
      _inviteOnly = e.inviteOnly;
      _point = e.point;
      _address = e.address;
      _advancedOpen =
          e.inviteOnly ||
          (e.groupless
              ? e.listed || e.capacity != null
              : e.isPublic ||
                    e.openSignup ||
                    e.capacity != null ||
                    e.groups.length > 1);
    } else if (widget.defaultGroupId != null) {
      _groupIds = [widget.defaultGroupId!];
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadGroups());
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _location,
      _locationUrl,
      _capacity,
      _requestQuestion,
      _inviteEmails,
    ]) {
      c.dispose();
    }
    for (final f in _faq) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _loadGroups() async {
    setState(() {
      _groupsLoading = true;
      _groupsFailed = false;
    });
    try {
      final groups = await _api.myEventGroups();
      if (!mounted) return;
      setState(() {
        _myGroups = groups
            .where((g) => g.membershipStatus == 'active')
            .toList();
        _groupsLoading = false;
        _decideSoleGroup();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _groupsLoading = false;
        _groupsFailed = true;
      });
    }
  }

  /// A new event by a member of exactly one group is that group's; in no
  /// group at all, "Personlig" is the only choice. A group with a pin lends
  /// it to a new event.
  void _decideSoleGroup() {
    if (_isEdit || _soleGroupDecided) return;
    _soleGroupDecided = true;
    if (_myGroups.isEmpty) {
      if (_groupIds.isEmpty) _groupless = true;
      return;
    }
    if (_myGroups.length == 1 && _groupIds.isEmpty && !_groupless) {
      _groupIds = [_myGroups.first.id];
    }
    _prefillPin();
  }

  void _prefillPin() {
    if (_isEdit || _point != null || _groupIds.length != 1) return;
    final g = _myGroups.where((g) => g.id == _groupIds.first).firstOrNull;
    final p = EventPoint.maybe(g?.raw['point']);
    if (p != null) _point = p;
  }

  void _changed([VoidCallback? fn]) {
    setState(() {
      fn?.call();
      _dirty = true;
    });
  }

  // ---- derived ----

  DateTime? get _startsAt {
    final d = _startDate;
    final t = _startTime;
    if (d == null || t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  DateTime? get _endsAt {
    final t = _endTime;
    if (t == null) return null;
    final d = _endOtherDay ? _endDate : _startDate;
    if (d == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  bool get _endBeforeStart {
    final s = _startsAt;
    final e = _endsAt;
    return s != null && e != null && e.isBefore(s);
  }

  Publicity get _current => Publicity.of(_groupIds, _myGroups);

  String? get _groupsMessage {
    final t = CEventsMessages.of(context);
    if (_groupsLoading) return t.groupsLoading;
    if (_groupsFailed) return t.groupsUnreadable;
    return null;
  }

  bool get _publicLocked => _groupsMessage != null;

  bool get _defaultPublic {
    final e = _edit;
    return e != null
        ? !e.isPrivate && (e.isPublic || _current.somePublicGroup)
        : _current.somePublicGroup;
  }

  bool get _publicOn => !_publicLocked && (_isPublic ?? _defaultPublic);

  bool get _signupOffered => _publicOn && !_current.signupBlocked;

  bool _storesPublic(bool on, bool signupOn) =>
      on && (!_current.somePublicGroup || signupOn);

  bool get _wasPublic {
    final e = _edit;
    if (e == null || e.isPrivate) return false;
    return e.isPublic ||
        Publicity.of(
          e.groups.map((g) => g.id).toList(),
          _myGroups,
        ).somePublicGroup;
  }

  bool get _listEditedApart => _edit?.inviteOnly ?? false;
  bool get _listInForm => _inviteOnly && !_listEditedApart;

  ({bool title, bool start, bool group, String? repeatUntil}) get _missing => (
    title: _title.text.trim().isEmpty,
    start: _startsAt == null,
    group: _groupIds.isEmpty && !_groupless,
    repeatUntil:
        !_isEdit && _repeat.isNotEmpty && !_groupless && _startsAt != null
        ? repeatUntilProblem(_startsAt!, _repeat, _repeatUntil)
        : null,
  );

  String get _coverScope =>
      _groupless ? 'event_cover' : '${_scopeGroupId ?? ''}';

  int? get _scopeGroupId =>
      _groupIds.where((id) => _myGroups.any((g) => g.id == id)).firstOrNull ??
      _groupIds.firstOrNull;

  // ---- actions ----

  Future<void> _pickCover() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final bytes = await files.first.readAsBytes();
    if (!mounted) return;
    _changed(() {
      _coverBytes = bytes;
      _coverName = files.first.name;
      _coverUploadId = null;
      _coverScopeKey = null;
    });
  }

  Future<void> _pickDate({
    required DateTime? current,
    required void Function(DateTime) onPicked,
    DateTime? first,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: first ?? DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) _changed(() => onPicked(picked));
  }

  Future<void> _pickTime({
    required TimeOfDay? current,
    required void Function(TimeOfDay) onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 17, minute: 0),
    );
    if (picked != null) _changed(() => onPicked(picked));
  }

  Future<void> _save({bool inviteOffConfirmed = false}) async {
    final t = CEventsMessages.of(context);
    final ta = EventAttendanceAdminMessages.of(context);
    setState(() => _error = null);

    // The event is saved and only its list is not: send the list alone.
    if (_listPendingFor != null) {
      await _sendListThenFinish(_listPendingFor!, null);
      return;
    }

    final missing = _missing;
    if (missing.title ||
        missing.start ||
        missing.group ||
        missing.repeatUntil != null) {
      setState(() => _showMissing = true);
      return;
    }
    final startsAt = _startsAt!;
    final endsAt = _endsAt;
    if (_endOtherDay && _endTime != null && _endDate == null) {
      setState(() => _error = t.dateUnreadable);
      return;
    }
    if (_endBeforeStart) {
      setState(() => _error = t.endBeforeStart);
      return;
    }
    // A soft gate: a new event with a past start stops once per value.
    if (!_isEdit &&
        startsAt.isBefore(DateTime.now()) &&
        _warnedStart != startsAt) {
      setState(() {
        _warnedStart = startsAt;
        _error = t.startInPast;
      });
      return;
    }

    final parsedInvites = parseInviteEmails(_inviteEmails.text);
    final listProblem = _listInForm ? inviteListProblem(parsedInvites) : null;
    if (listProblem != null) {
      setState(() {
        _advancedOpen = true;
        _error = listProblem == 'invalid'
            ? ta.fixInvalid
            : ta.tooMany(formatCount(context, maxInvitees));
      });
      return;
    }
    final sendsList = _listInForm && parsedInvites.valid.isNotEmpty;

    setState(() => _saving = true);

    // The cover is uploaded at save, against the groups actually saved:
    // `cover` in a group the viewer is in, or `event_cover` with no group.
    var coverId = _coverUploadId;
    final bytes = _coverBytes;
    if (bytes != null) {
      final scopeKey = _coverScope;
      if (!_groupless && _scopeGroupId == null) {
        setState(() {
          _saving = false;
          _error = t.chooseGroupBeforeCover;
        });
        return;
      }
      if (coverId == null || _coverScopeKey != scopeKey) {
        try {
          final up = await _api.uploadBytes(
            bytes,
            filename: _coverName ?? 'event-cover.jpg',
            scope: RawUploadScope(
              _groupless
                  ? {'type': 'event_cover'}
                  : {'type': 'cover', 'id': _scopeGroupId!},
            ),
          );
          coverId = up.id;
          _coverUploadId = up.id;
          _coverScopeKey = scopeKey;
        } on ApiException catch (e) {
          if (!mounted) return;
          setState(() {
            _saving = false;
            _error = e.message.isNotEmpty ? e.message : t.coverUploadFailed;
          });
          return;
        }
      }
    }
    if (!mounted) return;

    final signupOn = _openSignup && _publicOn;
    final signupGroupId =
        signupOn && _signupGroupId != null && _groupIds.contains(_signupGroupId)
        ? _signupGroupId
        : null;
    final question = _requestQuestion.text.trim().isEmpty
        ? null
        : _requestQuestion.text.trim();
    final description = _description.text.trim();
    final capacity = int.tryParse(_capacity.text.trim());
    final faq = faqBody(_faq);

    final fields = <String, Object?>{
      'title': _title.text.trim(),
      'description': description.isEmpty ? null : description,
      'faq': faq,
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'locationUrl': _locationUrl.text.trim().isEmpty
          ? null
          : _locationUrl.text.trim(),
      if (_point != null) 'point': _point!.toJson(),
      if (_point != null) 'address': _address,
      'startsAt': startsAt.toUtc().toIso8601String(),
      'endsAt': endsAt?.toUtc().toIso8601String(),
      'capacity': capacity,
      'coverUploadId': ?coverId,
      'inviteOnly': _inviteOnly,
      if (_inviteOnly && question != null) 'requestQuestion': question,
      if (_groupless) ...{
        'groupless': true,
        'listed': _listed,
      } else ...{
        'isPublic': _storesPublic(_publicOn, signupOn),
        'isPrivate': !_publicOn,
        'openSignup': signupOn,
        'signupGroupId': signupGroupId,
        'hostGroupId': _hostGroupId != null && _groupIds.contains(_hostGroupId)
            ? _hostGroupId
            : null,
        'groupIds': _groupIds,
        if (_repeat.isNotEmpty && _repeatUntil != null)
          'repeat': {
            'every': _repeat,
            'until':
                '${_repeatUntil!.year.toString().padLeft(4, '0')}-'
                '${_repeatUntil!.month.toString().padLeft(2, '0')}-'
                '${_repeatUntil!.day.toString().padLeft(2, '0')}',
          },
      },
    };

    final edit = _edit;
    if (edit == null) {
      final bodyKey = jsonEncode(fields);
      if (_keyBody != bodyKey) {
        _key = const Uuid().v4();
        _keyBody = bodyKey;
      }
      try {
        final created = await _api.createEvent(fields, idempotencyKey: _key);
        if (!mounted) return;
        if (sendsList) {
          await _sendListThenFinish(created.id, parsedInvites.valid);
        } else {
          _finish(created);
        }
      } on ApiException catch (e) {
        _failed(e);
      }
      return;
    }

    final patch = _patchFrom(
      edit,
      fields,
      coverId,
      signupOn,
      signupGroupId,
      question,
    );
    if (patch['inviteOnly'] == false &&
        (edit.pendingRequestCount ?? 0) > 0 &&
        !inviteOffConfirmed) {
      final ok = await showConfirmDialog(
        context,
        title: ta.inviteOffTitle,
        body: ta.inviteOffBody(edit.pendingRequestCount ?? 0),
        confirmLabel: ta.inviteOffConfirm,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() => _saving = false);
        return;
      }
    }
    SeriesScope? scope;
    if (edit.series != null) {
      scope = await askSeriesScope(context, title: t.seriesEditTitle);
      if (!mounted) return;
      if (scope == null) {
        setState(() => _saving = false);
        return;
      }
    }
    try {
      final updated = await _api.updateEvent(edit.id, patch, scope: scope);
      if (!mounted) return;
      if (sendsList) {
        await _sendListThenFinish(
          updated.id,
          parsedInvites.valid,
          scope: scope,
        );
      } else {
        _finish(updated);
      }
    } on ApiException catch (e) {
      _failed(e);
    }
  }

  Map<String, Object?> _patchFrom(
    ThetaEvent edit,
    Map<String, Object?> fields,
    int? coverId,
    bool signupOn,
    int? signupGroupId,
    String? question,
  ) {
    final patch = <String, Object?>{};
    void put(String key, Object? now, Object? before) {
      if (now != before) patch[key] = now;
    }

    put('title', fields['title'], edit.title);
    put('description', fields['description'], edit.description);
    final faq = fields['faq'] as List<Map<String, String>>;
    if (faqDiffers(faq, edit.faq)) patch['faq'] = faq;
    put('location', fields['location'], edit.location);
    put('locationUrl', fields['locationUrl'], edit.locationUrl);
    if (_point != edit.point) patch['point'] = _point?.toJson();
    put('address', _address, edit.address);
    if (_startsAt != edit.startsAt) patch['startsAt'] = fields['startsAt'];
    if (_endsAt != edit.endsAt) patch['endsAt'] = fields['endsAt'];
    put('capacity', fields['capacity'], edit.capacity);
    if (coverId != null) patch['coverUploadId'] = coverId;
    if (edit.groupless && _listed != edit.listed) patch['listed'] = _listed;
    final placed = !edit.groupless;
    if (placed && edit.cap('manageEditors')) {
      if (_hostGroupId != edit.hostGroup?.id) {
        patch['hostGroupId'] = _hostGroupId;
      }
      final before = edit.groups.map((g) => g.id).toSet();
      if (before.length != _groupIds.length ||
          !_groupIds.every(before.contains)) {
        patch['groupIds'] = _groupIds;
      }
    }
    if (placed &&
        !_publicLocked &&
        (_isPublic != null || patch.containsKey('groupIds')) &&
        (_publicOn != _wasPublic ||
            (_publicOn && !edit.isPublic && !_current.somePublicGroup))) {
      patch['isPublic'] = _storesPublic(_publicOn, signupOn);
      patch['isPrivate'] = !_publicOn;
    }
    if (placed && !_publicLocked) {
      if (signupOn && !edit.isPublic) {
        patch['isPublic'] = true;
        patch['isPrivate'] = false;
      }
      if (signupOn != edit.openSignup) patch['openSignup'] = signupOn;
      if (signupGroupId != edit.signupGroup?.id) {
        patch['signupGroupId'] = signupGroupId;
      }
    }
    if (_inviteOnly != edit.inviteOnly) patch['inviteOnly'] = _inviteOnly;
    if (question != edit.requestQuestion) patch['requestQuestion'] = question;
    return patch;
  }

  Future<void> _sendListThenFinish(
    int eventId,
    List<String>? emails, {
    SeriesScope? scope,
  }) async {
    final ta = EventAttendanceAdminMessages.of(context);
    final list = emails ?? parseInviteEmails(_inviteEmails.text).valid;
    setState(() => _saving = true);
    try {
      // A new series' list goes to every date.
      await _api.replaceInvitees(
        eventId,
        list,
        scope: scope ?? (_repeat.isNotEmpty ? 'following' : null),
      );
      if (!mounted) return;
      _listPendingFor = null;
      final e = await _api.event(eventId);
      if (mounted) _finish(e);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _listPendingFor = eventId;
        _error = ta.listAfterCreateFailed;
      });
    }
  }

  void _finish(ThetaEvent e) {
    _dirty = false;
    if (_isEdit) {
      Navigator.of(context).pop(e);
    } else {
      // The new event replaces the create page.
      context.pushReplacement(eventPath(e.id), extra: e);
    }
  }

  void _failed(ApiException e) {
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = e.message.isNotEmpty
          ? e.message
          : CEventsMessages.of(context).saveFailed;
    });
  }

  Future<bool> _confirmDiscard() async {
    final t = CEventsMessages.of(context);
    return showConfirmDialog(
      context,
      title: _isEdit ? t.discardChangesTitle : t.discardEventTitle,
      body: _isEdit ? t.discardChangesBody : t.discardEventBody,
      confirmLabel: t.discard,
      destructive: true,
    );
  }

  // ---- UI ----

  @override
  Widget build(BuildContext context) {
    final t = CEventsMessages.of(context);
    final tc = CommonMessages.of(context);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          setState(() => _dirty = false);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? t.editEvent : t.createEvent),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving
                      ? t.savingDots
                      : (_isEdit ? t.saveChanges : tc.create),
                ),
              ),
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, c) => ListView(
            padding:
                readablePadding(c.maxWidth, vertical: 16) +
                const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ..._typeAndGroups(context),
              _titleField(context),
              const SizedBox(height: 20),
              ..._timeFields(context),
              const SizedBox(height: 20),
              ..._placeFields(context),
              const SizedBox(height: 20),
              ..._coverField(context),
              const SizedBox(height: 20),
              TextField(
                controller: _description,
                onChanged: (_) => _changed(),
                minLines: 4,
                maxLines: 16,
                decoration: InputDecoration(
                  labelText: t.descriptionLabel,
                  hintText: t.descriptionPlaceholder,
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              EventFaqEditor(drafts: _faq, onChanged: () => _changed()),
              const SizedBox(height: 12),
              _advanced(context),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving
                        ? t.savingDots
                        : (_isEdit ? t.saveChanges : t.createEvent),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _missingNote(String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: TextStyle(
        color: Theme.of(context).colorScheme.error,
        fontSize: 12,
      ),
    ),
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );

  Widget _titleField(BuildContext context) {
    final t = CEventsMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _title,
          onChanged: (_) => _changed(),
          decoration: InputDecoration(
            labelText: t.nameLabel,
            hintText: t.titlePlaceholder,
            border: const OutlineInputBorder(),
            errorText: _showMissing && _missing.title ? t.nameMissing : null,
          ),
        ),
      ],
    );
  }

  List<Widget> _typeAndGroups(BuildContext context) {
    final t = CEventsMessages.of(context);
    final tg = GrouplessEventsMessages.of(context);
    final to = EventOrganizersMessages.of(context);
    final theme = Theme.of(context);
    final edit = _edit;
    // An edit changes groups only with `can.manageEditors`; a groupless
    // event's groups are fixed.
    if (edit != null && (edit.groupless || !edit.cap('manageEditors'))) {
      return const [];
    }
    final out = <Widget>[];
    if (edit == null && _myGroups.isNotEmpty) {
      out.addAll([
        Text(tg.eventType, style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(tg.personal)),
            ButtonSegment(value: false, label: Text(tg.groupEvent)),
          ],
          selected: {_groupless},
          onSelectionChanged: (s) => _changed(() => _groupless = s.first),
        ),
        const SizedBox(height: 4),
        Text(
          _groupless ? tg.personalExplained : tg.groupEventExplained,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
      ]);
    }
    if (_groupless) return out;

    if (_groupsLoading) {
      out.add(Text(t.groupsLoading));
    } else if (_myGroups.isEmpty && edit == null) {
      out.add(Text(t.noGroupsYet));
    } else {
      final organizer = _groupIds.firstOrNull;
      final locked =
          _hostGroupId != null && !administers(_myGroups, _hostGroupId);
      final foreign =
          organizer != null && !_myGroups.any((g) => g.id == organizer)
          ? edit?.groups.where((g) => g.id == organizer).firstOrNull
          : null;
      out.addAll([
        DropdownButtonFormField<int>(
          isExpanded: true,
          key: ValueKey('organizer-$organizer'),
          initialValue: organizer,
          decoration: InputDecoration(
            labelText: to.organizerRequired,
            border: const OutlineInputBorder(),
            errorText: _showMissing && _missing.group
                ? t.organizerMissing
                : null,
            helperText: locked ? to.organizerLocked : null,
          ),
          hint: Text(t.chooseGroup),
          items: [
            for (final g in _myGroups)
              DropdownMenuItem(value: g.id, child: Text(g.name)),
            if (foreign != null)
              DropdownMenuItem(value: foreign.id, child: Text(foreign.name)),
          ],
          onChanged: locked || foreign != null
              ? null
              : (id) => _changed(() {
                  if (id == null) return;
                  _groupIds = [id, ..._groupIds.where((g) => g != id).skip(1)];
                  if (_hostGroupId != null) _hostGroupId = null;
                  _prefillPin();
                }),
        ),
      ]);
      if (organizer != null && administers(_myGroups, organizer) && !locked) {
        final me = AppScope.of(context).me;
        final creatorIsViewer =
            edit == null || (me != null && edit.createdBy?.id == me.id);
        final creatorName = creatorIsViewer
            ? to.me
            : (edit.createdBy?.name ?? to.noGroup);
        final groupName =
            _myGroups.where((g) => g.id == organizer).firstOrNull?.name ?? '';
        out.addAll([
          const SizedBox(height: 8),
          Text(to.shownAs, style: theme.textTheme.labelLarge),
          RadioGroup<int?>(
            groupValue: _hostGroupId == organizer ? organizer : null,
            onChanged: (v) => _changed(() => _hostGroupId = v),
            child: Wrap(
              children: [
                for (final (value, label) in [
                  (organizer, groupName),
                  (null, creatorName),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<int?>(value: value),
                      Text(label),
                      const SizedBox(width: 12),
                    ],
                  ),
              ],
            ),
          ),
          Text(to.shownAsHelp, style: theme.textTheme.bodySmall),
        ]);
      } else if (locked && edit?.hostGroup != null) {
        out.add(Text('${to.shownAs}: ${edit!.hostGroup!.name}'));
      }
      // Co-organizing groups: only those the viewer administers.
      final coGroups = _myGroups
          .where((g) => g.id != organizer && administers(_myGroups, g.id))
          .toList();
      if (organizer != null && coGroups.isNotEmpty) {
        out.addAll([
          const SizedBox(height: 12),
          Text(t.coGroupsHeading, style: theme.textTheme.labelLarge),
          Text(
            '${t.coGroupsHelp} ${t.coGroupsOnlyAdmin}',
            style: theme.textTheme.bodySmall,
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final g in coGroups)
                FilterChip(
                  label: Text(g.name),
                  selected: _groupIds.contains(g.id),
                  onSelected: (on) => _changed(() {
                    if (on) {
                      _groupIds = [..._groupIds, g.id];
                    } else {
                      _groupIds = _groupIds.where((x) => x != g.id).toList();
                    }
                  }),
                ),
            ],
          ),
        ]);
      }
    }
    out.add(const SizedBox(height: 20));
    return out;
  }

  Widget _dateButton({
    required String label,
    required String? value,
    required VoidCallback onPressed,
    IconData icon = Icons.calendar_today_outlined,
    String? error,
  }) {
    final ta = AppEventsMessages.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Semantics(
            label: ta.dateOf(label, value ?? ta.pickDate),
            excludeSemantics: true,
            child: Text(
              value ?? (icon == Icons.schedule ? ta.pickTime : ta.pickDate),
            ),
          ),
        ),
        if (error != null) _missingNote(error),
      ],
    );
  }

  List<Widget> _timeFields(BuildContext context) {
    final t = CEventsMessages.of(context);
    final ta = AppEventsMessages.of(context);
    final loc = MaterialLocalizations.of(context);
    final missingStart = _showMissing && _missing.start;
    final start = _startsAt;
    final inPast = !_isEdit && start != null && start.isBefore(DateTime.now());
    final repeatProblem = _showMissing ? _missing.repeatUntil : null;
    String? fmtTime(TimeOfDay? v) =>
        v == null ? null : loc.formatTimeOfDay(v, alwaysUse24HourFormat: true);
    return [
      _heading(t.timeHeading),
      Wrap(
        spacing: 16,
        runSpacing: 12,
        children: [
          _dateButton(
            label: t.dateLabel,
            value: _startDate == null
                ? null
                : eventShortDate(context, _startDate!),
            onPressed: () =>
                _pickDate(current: _startDate, onPicked: (d) => _startDate = d),
            error: missingStart && _startDate == null ? t.startMissing : null,
          ),
          _dateButton(
            label: t.fromLabel,
            icon: Icons.schedule,
            value: fmtTime(_startTime),
            onPressed: () =>
                _pickTime(current: _startTime, onPicked: (v) => _startTime = v),
            error: missingStart && _startTime == null ? t.startMissing : null,
          ),
          _dateButton(
            label: t.toLabel,
            icon: Icons.schedule,
            value: fmtTime(_endTime),
            onPressed: () =>
                _pickTime(current: _endTime, onPicked: (v) => _endTime = v),
          ),
          if (_endOtherDay)
            _dateButton(
              label: ta.endDate,
              value: _endDate == null
                  ? null
                  : eventShortDate(context, _endDate!),
              onPressed: () => _pickDate(
                current: _endDate ?? _startDate,
                onPicked: (d) => _endDate = d,
              ),
            ),
        ],
      ),
      if (_endTime != null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _changed(() {
              _endOtherDay = !_endOtherDay;
              if (_endOtherDay) _endDate ??= _startDate;
            }),
            child: Text(_endOtherDay ? t.endSameDay : t.endOtherDay),
          ),
        ),
      if (_endTime != null && !_endOtherDay && _endBeforeStart)
        _missingNote('${t.endBeforeStart} ${t.overMidnightHint}')
      else if (_endBeforeStart)
        _missingNote(t.endBeforeStart),
      if (inPast) _missingNote(t.startInPast),
      if (!_isEdit && !_groupless) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _repeat,
                decoration: InputDecoration(
                  labelText: t.repeatLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: '', child: Text(t.repeatNone)),
                  DropdownMenuItem(
                    value: 'weekly',
                    child: Text(t.repeatWeekly),
                  ),
                  DropdownMenuItem(
                    value: 'biweekly',
                    child: Text(t.repeatBiweekly),
                  ),
                  DropdownMenuItem(
                    value: 'triweekly',
                    child: Text(t.repeatTriweekly),
                  ),
                  DropdownMenuItem(
                    value: 'monthly',
                    child: Text(t.repeatMonthly),
                  ),
                ],
                onChanged: (v) => _changed(() {
                  _repeat = v ?? '';
                  if (_repeat.isNotEmpty && _startDate != null) {
                    _repeatUntil ??= DateTime(
                      _startDate!.year,
                      _startDate!.month + 2,
                      _startDate!.day,
                    );
                  }
                }),
              ),
            ),
            if (_repeat.isNotEmpty)
              _dateButton(
                label: t.repeatUntil,
                value: _repeatUntil == null
                    ? null
                    : eventShortDate(context, _repeatUntil!),
                onPressed: () => _pickDate(
                  current: _repeatUntil ?? _startDate,
                  first: _startDate,
                  onPicked: (d) => _repeatUntil = d,
                ),
              ),
          ],
        ),
        if (_repeat.isNotEmpty &&
            _startDate != null &&
            _repeatUntil != null &&
            seriesDateCount(_startDate!, _repeat, _repeatUntil!) >
                maxSeriesDates)
          _missingNote(t.repeatCapped(maxSeriesDates)),
        if (repeatProblem == 'range') _missingNote(t.repeatUntilMissing),
        if (repeatProblem == 'oneDate') _missingNote(t.repeatUntilOneDate),
      ],
    ];
  }

  List<Widget> _placeFields(BuildContext context) {
    final t = CEventsMessages.of(context);
    final tp = CPinMessages.of(context);
    return [
      _heading(t.placeHeading),
      TextField(
        controller: _location,
        onChanged: (_) => _changed(),
        decoration: InputDecoration(
          labelText: t.placeNameLabel,
          hintText: t.placeNamePlaceholder,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 8),
      if (_linkOpened)
        TextField(
          controller: _locationUrl,
          onChanged: (_) => _changed(),
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: t.locationUrlLabel,
            border: const OutlineInputBorder(),
          ),
        )
      else
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _linkOpened = true),
            child: Text(t.addLink),
          ),
        ),
      const SizedBox(height: 12),
      Text(tp.placeLabel, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 6),
      PlaceField(
        point: _point,
        address: _address,
        onChanged: (p, a) => _changed(() {
          _point = p;
          _address = a;
        }),
      ),
    ];
  }

  List<Widget> _coverField(BuildContext context) {
    final t = CEventsMessages.of(context);
    final ta = AppEventsMessages.of(context);
    final theme = Theme.of(context);
    final existing = _edit?.coverUrl;
    final bytes = _coverBytes;
    return [
      _heading(t.coverImage),
      Text(t.coverHelp, style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      if (bytes != null || existing != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 2,
            child: bytes != null
                ? Image.memory(bytes, fit: BoxFit.cover)
                : NetImage(existing),
          ),
        ),
      Wrap(
        spacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickCover,
            icon: const Icon(Icons.image_outlined),
            label: Text(
              bytes != null || existing != null
                  ? t.changeCover
                  : t.addCoverImage,
            ),
          ),
          if (bytes != null)
            TextButton(
              onPressed: () => _changed(() {
                _coverBytes = null;
                _coverName = null;
                _coverUploadId = null;
              }),
              child: Text(ta.removeCover),
            ),
        ],
      ),
    ];
  }

  Widget _advanced(BuildContext context) {
    final t = CEventsMessages.of(context);
    final ta = EventAttendanceAdminMessages.of(context);
    final tg = GrouplessEventsMessages.of(context);
    final theme = Theme.of(context);
    final edit = _edit;
    final helper =
        _groupsMessage ??
        (_current.somePublicGroup
            ? t.visibleToEveryone
            : _current.notAllowed
            ? (_groupIds.length > 1
                  ? t.groupsDisallowPublic
                  : t.groupDisallowsPublic)
            : _current.everyKnown
            ? t.visibleByLink
            : t.visibleByLinkIfAllowed);
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        key: ValueKey('advanced-$_advancedOpen'),
        initiallyExpanded: _advancedOpen,
        onExpansionChanged: (open) => _advancedOpen = open,
        title: Text(ta.advanced),
        subtitle: Text(ta.advancedIntro),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_groupless) ...[
            Text(tg.visibility, style: theme.textTheme.titleSmall),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _listed,
              onChanged: (v) => _changed(() => _listed = v),
              title: Text(tg.showOnTheta),
              subtitle: Text(tg.visibilityNote),
            ),
          ] else ...[
            Text(t.openLinkHeading, style: theme.textTheme.titleSmall),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _publicOn,
              onChanged: _publicLocked
                  ? null
                  : (v) => _changed(() => _isPublic = v),
              title: Text(t.publicEvent),
              subtitle: Text(helper),
            ),
            if (_signupOffered) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _openSignup,
                onChanged: (v) => _changed(() => _openSignup = v),
                title: Text(t.openSignup),
                subtitle: Text(t.openSignupHelp),
              ),
              if (_openSignup) ...[
                DropdownButtonFormField<int?>(
                  isExpanded: true,
                  initialValue: _groupIds.contains(_signupGroupId)
                      ? _signupGroupId
                      : null,
                  decoration: InputDecoration(
                    labelText: t.signupJoinsGroupLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(t.signupJoinsNoGroup),
                    ),
                    for (final id in _groupIds)
                      DropdownMenuItem(
                        value: id,
                        child: Text(
                          _myGroups
                                  .where((g) => g.id == id)
                                  .firstOrNull
                                  ?.name ??
                              edit?.groups
                                  .where((g) => g.id == id)
                                  .firstOrNull
                                  ?.name ??
                              '$id',
                        ),
                      ),
                  ],
                  onChanged: (v) => _changed(() => _signupGroupId = v),
                ),
                if (_signupGroupId != null &&
                    (_myGroups
                            .where((g) => g.id == _signupGroupId)
                            .firstOrNull
                            ?.requiresApproval ??
                        false))
                  Text(t.signupJoinIsRequest, style: theme.textTheme.bodySmall),
                if (!_isEdit)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      t.signupPageLinkAfterSave,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ],
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _capacity,
            onChanged: (_) => _changed(),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: t.capacityLabel,
              hintText: t.noLimit,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Text(t.invitationHeading, style: theme.textTheme.titleSmall),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _inviteOnly,
            onChanged: (v) => _changed(() => _inviteOnly = v),
            title: Text(ta.inviteOnly),
            subtitle: Text(ta.inviteOnlyHelp),
          ),
          if (_inviteOnly) ...[
            TextField(
              controller: _requestQuestion,
              onChanged: (_) => _changed(),
              decoration: InputDecoration(
                labelText: ta.requestQuestionLabel,
                helperText: ta.requestQuestionHelp,
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (_listEditedApart && edit != null)
              EventInviteListManager(eventId: edit.id)
            else
              InviteListInput(
                controller: _inviteEmails,
                onChanged: () => _changed(),
              ),
          ],
          if (edit != null && edit.cap('manageEditors')) ...[
            const Divider(height: 32),
            EventEditorsField(event: edit, myGroups: _myGroups),
          ],
          if (_groupsFailed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(child: Text(t.groupsUnreadable)),
                  TextButton(
                    onPressed: _loadGroups,
                    child: Text(CommonMessages.of(context).tryAgain),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
