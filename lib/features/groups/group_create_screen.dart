// `/grupper/opret`: create a group (upstream app/grupper/opret): the start
// choice, the quick form ("Hurtig"), the wizard ("Trin for trin"), the
// sub-group mode (`?parent_group_id=`), and the verification wall.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/group_create_parts.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/l10n/theta/c_pin.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/group_create.dart';
import 'package:priota/l10n/theta/verification_gate.dart';

class GroupCreateScreen extends StatefulWidget {
  const GroupCreateScreen({super.key, this.query = const {}});

  /// The URL's query: `parent_group_id`, `parent_name`, `start`
  /// (`hurtig` / `trin`).
  final Map<String, String> query;

  @override
  State<GroupCreateScreen> createState() => _GroupCreateScreenState();
}

/// The wizard's steps, in order.
enum _Step { type, name, privacy, location, features, rules, review, invite }

class _GroupCreateScreenState extends State<GroupCreateScreen> {
  late final int? _parentId = int.tryParse(
    widget.query['parent_group_id'] ?? '',
  );
  late String? _parentName = widget.query['parent_name'];
  late final CreateAnswers _answers = CreateAnswers(
    subGroup: _parentId != null,
  );

  /// `form`, `wizard` or null (not chosen yet).
  late String? _way = switch (widget.query['start']) {
    'hurtig' => 'form',
    'trin' => 'wizard',
    _ => null,
  };
  bool _choicesOpen = false;
  int _flow = 0;

  bool _creating = false;
  bool _nameWarning = false;
  String? _error;
  String? _pinError;
  bool _verificationNeeded = false;

  _Step _step = _Step.type;
  ({String slug, String name, bool approves})? _created;
  final _nameFocus = FocusNode();

  bool get _subGroup => _parentId != null;

  @override
  void initState() {
    super.initState();
    _answers.addListener(_onChanged);
    if (_parentId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadParent());
    }
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {
      if (_answers.name.text.trim().isNotEmpty) _nameWarning = false;
    });
  }

  @override
  void dispose() {
    _answers.removeListener(_onChanged);
    _answers.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _loadParent() async {
    try {
      final g = await AppScope.api(context).fetchGroup('$_parentId');
      if (mounted) setState(() => _parentName = g.name);
    } on ApiException {
      // The name from the link stands in.
    }
  }

  bool get _readOnly {
    final v = AppScope.of(context).me?.raw['verification'];
    return v is Json && v['enforced'] == true && v['isVerified'] != true;
  }

  Future<void> _create({required bool wizard}) async {
    if (_creating) return;
    final t = GroupCreateMessages.of(context);
    if (_answers.name.text.trim().isEmpty) {
      setState(() {
        _nameWarning = true;
        if (wizard) _step = _Step.name;
      });
      _nameFocus.requestFocus();
      return;
    }
    final api = AppScope.api(context);
    setState(() {
      _creating = true;
      _error = null;
      _pinError = null;
      _verificationNeeded = false;
    });
    try {
      final res = await api.post(
        '/groups',
        body: createGroupBody(_answers, parentGroupId: _parentId),
      );
      final g = Group.fromJson(res.data as Json);
      if (!mounted) return;
      if (wizard) {
        setState(() {
          _creating = false;
          _created = (
            slug: g.slug,
            name: g.name,
            approves: g.requiresApproval || g.privacyLevel != 'public_group',
          );
          _step = _Step.invite;
        });
      } else {
        // Stays "creating" while the group's page opens.
        context.go('/grupper/${g.slug}');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        if (e.code == 'pinOutsideDenmark') {
          _pinError = e.message;
          if (wizard) _error = e.message;
        } else if (e.code == 'identityVerificationRequired') {
          _verificationNeeded = true;
        } else if (wizard) {
          _error = t.createGroupFailed;
        } else {
          _error = e.message.isEmpty || e.code.startsWith('http')
              ? t.createGroupFailed
              : e.message;
        }
      });
    }
  }

  Future<void> _startOver() async {
    final t = GroupCreateMessages.of(context);
    final c = CommonMessages.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.startOverTitle),
        content: Text(t.startOverText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(c.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.startOverConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _answers.reset();
    setState(() {
      _way = null;
      _choicesOpen = false;
      _step = _Step.type;
      _error = null;
      _pinError = null;
      _nameWarning = false;
      _verificationNeeded = false;
      _flow++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final title = _subGroup ? t.createSubGroup : t.createNewGroup;
    final children = <Widget>[];
    if (_readOnly) {
      children.add(const _VerificationWall());
    } else {
      if (_subGroup) {
        if (_parentName != null) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(t.subGroupOf(_parentName ?? '')),
            ),
          );
        }
        children.add(_quickForm());
      } else {
        if (_created == null) children.add(_startChoice());
        if (_way == 'form') children.add(_quickForm());
        if (_way == 'wizard') children.add(_wizard());
      }
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (!_readOnly && !_subGroup && _way != null && _created == null)
            TextButton(onPressed: _startOver, child: Text(t.startOverShort)),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) => ListView(
          padding: readablePadding(
            c.maxWidth,
          ).add(const EdgeInsets.fromLTRB(16, 16, 16, 32)),
          children: children,
        ),
      ),
    );
  }

  // ---- start choice ----

  Widget _startChoice() {
    final t = GroupCreateMessages.of(context);
    Widget option(String way, String title, String time, String description) {
      final selected = _way == way;
      return Card(
        key: Key('start-$way'),
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: ListTile(
          enabled: !_creating,
          leading: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
          ),
          title: Text('$title · $time'),
          subtitle: Text(description),
          onTap: () => setState(() {
            if (selected) {
              _choicesOpen = !_choicesOpen;
            } else {
              _way = way;
              _choicesOpen = false;
            }
          }),
        ),
      );
    }

    final quick = option(
      'form',
      t.startQuick,
      t.startQuickTime,
      t.startQuickDescription,
    );
    final guided = option(
      'wizard',
      t.startGuided,
      t.startGuidedTime,
      t.startGuidedDescription,
    );
    if (_way != null && !_choicesOpen) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _way == 'form' ? t.startQuick : t.startGuided,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _choicesOpen = true),
              child: Text(t.startShowChoices),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_way == null) ...[
            Text(
              t.startQuestion,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(t.startHelp),
            const SizedBox(height: 8),
          ],
          quick,
          guided,
          if (_way == null) ...[
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t.startExplore),
                TextButton(
                  onPressed: () => context.go('/grupper'),
                  child: Text(t.startExploreLink),
                ),
              ],
            ),
          ] else
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => setState(() => _choicesOpen = false),
                child: Text(t.startHideChoices),
              ),
            ),
        ],
      ),
    );
  }

  // ---- shared bits ----

  String _namePlaceholder(GroupCreateMessages t) => switch (_answers.kind) {
    'venner' => t.kindVennerName,
    'forening' => t.kindForeningName,
    'interesse' => t.kindInteresseName,
    'begivenhed' => t.kindBegivenhedName,
    'lokal' => t.kindLokalName,
    _ => t.groupNamePlaceholder,
  };

  String _aboutPlaceholder(GroupCreateMessages t) => switch (_answers.kind) {
    'venner' => t.kindVennerAbout,
    'forening' => t.kindForeningAbout,
    'interesse' => t.kindInteresseAbout,
    'begivenhed' => t.kindBegivenhedAbout,
    'lokal' => t.kindLokalAbout,
    _ => t.aboutPlaceholder,
  };

  List<Widget> _problems({required bool wizard}) {
    final t = GroupCreateMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return [
      if (_nameWarning && !wizard)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: WarnNotice(title: t.nameMissingTitle, text: t.nameMissingText),
        ),
      if (_verificationNeeded)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _VerificationNotice(),
        ),
      if (_error != null && (wizard || _pinError == null))
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(_error!, style: TextStyle(color: scheme.error)),
        ),
    ];
  }

  // ---- quick form ----

  Widget _quickForm() {
    final t = GroupCreateMessages.of(context);
    return _QuickForm(
      key: ValueKey('form-$_flow'),
      answers: _answers,
      namePlaceholder: _namePlaceholder(t),
      aboutPlaceholder: _aboutPlaceholder(t),
      nameFocus: _nameFocus,
      autofocusName: _subGroup,
      nameError: _nameWarning,
      pinError: _pinError,
      who: _subGroup
          ? WhoChoice(answers: _answers, parentName: _parentName)
          : null,
      footer: [
        ..._problems(wizard: false),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            key: const Key('create-submit'),
            onPressed: _creating ? null : () => _create(wizard: false),
            child: Text(
              _creating
                  ? t.creating
                  : (_subGroup ? t.createSubGroup : t.createGroup),
            ),
          ),
        ),
      ],
    );
  }

  // ---- wizard ----

  String _kindLabel(GroupCreateMessages t, String k) => switch (k) {
    'venner' => t.kindVenner,
    'forening' => t.kindForening,
    'interesse' => t.kindInteresse,
    'begivenhed' => t.kindBegivenhed,
    'lokal' => t.kindLokal,
    _ => t.kindAndet,
  };

  String _kindExamples(GroupCreateMessages t, String k) => switch (k) {
    'venner' => t.kindVennerExamples,
    'forening' => t.kindForeningExamples,
    'interesse' => t.kindInteresseExamples,
    'begivenhed' => t.kindBegivenhedExamples,
    'lokal' => t.kindLokalExamples,
    _ => t.kindAndetExamples,
  };

  String _stepTitle(GroupCreateMessages t, _Step s) => switch (s) {
    _Step.type => t.stepType,
    _Step.name => t.stepName,
    _Step.privacy => t.stepPrivacy,
    _Step.location => t.stepLocation,
    _Step.features => t.stepFeatures,
    _Step.rules => t.stepRules,
    _Step.review => t.stepReview,
    _Step.invite => t.stepInvite,
  };

  String _stepQuestion(GroupCreateMessages t, _Step s) => switch (s) {
    _Step.type => t.stepTypeQuestion,
    _Step.name => t.stepNameQuestion,
    _Step.privacy => t.stepPrivacyQuestion,
    _Step.location => t.stepLocationQuestion,
    _Step.features => t.stepFeaturesQuestion,
    _Step.rules => t.stepRulesQuestion,
    _Step.review => t.stepReviewQuestion,
    _Step.invite => t.stepInviteQuestion,
  };

  Widget _wizard() {
    final t = GroupCreateMessages.of(context);
    final steps = _Step.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.wizardStepOf(_step.index + 1, steps.length),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        // The steps (upstream's step list): any step can be gone back to,
        // until the group is made.
        Semantics(
          label: t.wizardSteps,
          container: true,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in steps)
                ChoiceChip(
                  label: Text('${s.index + 1}. ${_stepTitle(t, s)}'),
                  selected: s == _step,
                  onSelected:
                      _created != null || s == _Step.invite || s == _step
                      ? null
                      : (_) => setState(() => _step = s),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          key: ValueKey('wizard-$_flow-${_step.name}'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _stepTitle(t, _step),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  _stepQuestion(t, _step),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                _stepBody(t, _step),
                _wizardControls(t),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _wizardControls(GroupCreateMessages t) {
    final created = _created;
    Widget primary;
    if (_step == _Step.review) {
      primary = FilledButton(
        key: const Key('create-submit'),
        onPressed: _creating ? null : () => _create(wizard: true),
        child: Text(_creating ? t.creating : t.createGroup),
      );
    } else if (_step == _Step.invite) {
      primary = FilledButton(
        onPressed: created == null
            ? null
            : () => context.go('/grupper/${created.slug}'),
        child: Text(t.goToGroup),
      );
    } else {
      primary = FilledButton(
        key: const Key('wizard-next'),
        onPressed: () => setState(() => _step = _Step.values[_step.index + 1]),
        child: Text(t.wizardNext),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_step == _Step.review) ..._problems(wizard: true),
          Row(
            children: [
              if (_step.index > 0 && created == null)
                TextButton(
                  onPressed: () =>
                      setState(() => _step = _Step.values[_step.index - 1]),
                  child: Text(t.wizardBack),
                ),
              const Spacer(),
              primary,
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepBody(GroupCreateMessages t, _Step s) {
    final a = _answers;
    switch (s) {
      case _Step.type:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.stepTypeWhat),
            for (final k in kKinds)
              ListTile(
                key: Key('kind-$k'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  a.kind == k
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(_kindLabel(t, k)),
                subtitle: Text(_kindExamples(t, k)),
                onTap: () {
                  if (a.kind == k) {
                    // Un-choosing keeps the settings it made.
                    a.kind = null;
                    a.changed();
                  } else {
                    a.applyKind(
                      k,
                      board: t.subBoard,
                      organisers: t.subOrganisers,
                    );
                  }
                },
              ),
          ],
        );
      case _Step.name:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameField(
              answers: a,
              placeholder: _namePlaceholder(t),
              error: _nameWarning,
              focusNode: _nameFocus,
              help: t.nameHelp,
            ),
            const SizedBox(height: 12),
            AboutField(
              answers: a,
              placeholder: _aboutPlaceholder(t),
              help: t.aboutHelp,
            ),
            const SizedBox(height: 12),
            CoverField(answers: a, help: t.coverHelp),
          ],
        );
      case _Step.privacy:
        return PrivacyChoice(answers: a, help: t.privacyHelp);
      case _Step.location:
        return PlaceField(answers: a, error: _pinError);
      case _Step.features:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldHeading(t.stepChat, help: t.stepChatWhat),
            ChatChoice(answers: a),
            const SizedBox(height: 12),
            SubGroupsEditor(
              answers: a,
              title: t.stepSubGroup,
              help: t.subGroupsHelp,
            ),
            const SizedBox(height: 12),
            TabsChoice(answers: a, policies: true),
          ],
        );
      case _Step.rules:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PostsChoice(answers: a),
            const SizedBox(height: 12),
            RulesEditor(
              answers: a,
              help: '${t.rulesHelp}\n${t.rulesHelpModeration}',
            ),
            const SizedBox(height: 12),
            QuestionsEditor(answers: a, locked: t.questionsLockedOpen),
          ],
        );
      case _Step.review:
        return _review(t);
      case _Step.invite:
        return _invite(t);
    }
  }

  Widget _review(GroupCreateMessages t) {
    final a = _answers;
    final pin = CPinMessages.of(context);
    final area = lookupLocation(a.baseLocation);
    final place = a.point != null
        ? (a.address ?? pin.pinSet)
        : area != null
        ? locationLabel(context, area)
        : (a.baseLocation ?? t.locationNone);
    final privacy = switch (a.privacyLevel) {
      'public_group' =>
        a.requiresApproval ? t.privacyPublicApproval : t.privacyPublicOpen,
      'secret_group' => t.privacySecret,
      _ => t.privacyPrivate,
    };
    final labels = tabLabels(t);
    final hidden = [
      for (final tab in kCreateTabs)
        if (a.hiddenTabs.contains(tab)) labels[tab]!,
      if (!a.emojis) t.tabEmojis,
    ];
    final rules = a.rules.where((r) => r.title.text.trim().isNotEmpty).length;
    final questions = a.approvalNeeded
        ? a.questions.where((q) => q.text.trim().isNotEmpty).length
        : null;
    final named = a.namedSubGroups;
    final rows = <(_Step, String, String)>[
      (
        _Step.type,
        t.stepType,
        a.kind == null ? t.kindNotChosen : _kindLabel(t, a.kind!),
      ),
      (
        _Step.name,
        t.summaryName,
        a.name.text.trim().isEmpty ? t.nameMissingValue : a.name.text.trim(),
      ),
      (
        _Step.name,
        t.coverImage,
        a.coverId != null ? t.coverChosen : t.coverNone,
      ),
      (_Step.privacy, t.privacy, privacy),
      (_Step.location, t.location, place),
      (_Step.features, t.groupChat, a.chat ? t.yes : t.no),
      (
        _Step.features,
        t.stepSubGroup,
        named.isEmpty ? t.subGroupNone : named.join(', '),
      ),
      (
        _Step.features,
        t.stepTabs,
        t.tabsSummary(
          a.hiddenTabs.contains('dokumenter') ? null : a.documentsWhoCanUpload,
          hidden,
          a.emojis ? a.emojisWhoCanAdd : null,
        ),
      ),
      (
        _Step.rules,
        t.tabPosts,
        t.postsSummary(
          a.anonymousPosts,
          a.privacyLevel == 'public_group' ? null : a.publicPosts,
        ),
      ),
      (_Step.rules, t.stepRules, t.rulesSummary(rules, questions)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.stepReviewWhat),
        if (_nameWarning)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: WarnNotice(
              title: t.nameMissingTitle,
              text: t.nameMissingText,
              action: TextButton(
                onPressed: () => setState(() => _step = _Step.name),
                child: Text(t.nameMissingGo),
              ),
            ),
          ),
        for (final (step, label, value) in rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label, style: Theme.of(context).textTheme.bodySmall),
            subtitle: Text(value),
            trailing: TextButton(
              onPressed: () => setState(() => _step = step),
              child: Text(t.wizardChange),
            ),
          ),
      ],
    );
  }

  Widget _invite(GroupCreateMessages t) {
    final created = _created;
    if (created == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.notCreatedTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(t.notCreatedText),
        ],
      );
    }
    return _InviteStep(
      name: created.name,
      url: '$kThetaUrl/grupper/${created.slug}',
      approves: created.approves,
    );
  }
}

class _QuickForm extends StatefulWidget {
  const _QuickForm({
    super.key,
    required this.answers,
    required this.namePlaceholder,
    required this.aboutPlaceholder,
    required this.nameFocus,
    required this.autofocusName,
    required this.nameError,
    required this.pinError,
    required this.who,
    required this.footer,
  });

  final CreateAnswers answers;
  final String namePlaceholder;
  final String aboutPlaceholder;
  final FocusNode nameFocus;
  final bool autofocusName;
  final bool nameError;
  final String? pinError;
  final Widget? who;
  final List<Widget> footer;

  @override
  State<_QuickForm> createState() => _QuickFormState();
}

class _QuickFormState extends State<_QuickForm> {
  late bool _more = widget.answers.hasMoreSettings;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = widget.answers;
    final more = _more || widget.pinError != null;
    const gap = SizedBox(height: 16);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameField(
              answers: a,
              placeholder: widget.namePlaceholder,
              error: widget.nameError,
              autofocus: widget.autofocusName,
              focusNode: widget.nameFocus,
            ),
            gap,
            AboutField(answers: a, placeholder: widget.aboutPlaceholder),
            gap,
            widget.who ?? PrivacyChoice(answers: a),
            gap,
            CoverField(answers: a),
            gap,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('create-more'),
                icon: Icon(more ? Icons.expand_less : Icons.expand_more),
                label: Text(t.moreSettings),
                onPressed: () => setState(() => _more = !more),
              ),
            ),
            if (more) ...[
              PlaceField(answers: a, error: widget.pinError),
              gap,
              ChatChoice(answers: a),
              if (widget.who == null && a.subGroups.isNotEmpty) ...[
                gap,
                SubGroupsEditor(
                  answers: a,
                  title: t.stepSubGroup,
                  help: t.subGroupHelp,
                ),
              ],
              gap,
              TabsChoice(answers: a),
              gap,
              RulesEditor(
                answers: a,
                help:
                    '${t.rulesHelp}\n${t.rulesHelpModeration}\n${t.rulesChangeLater}',
              ),
              gap,
              QuestionsEditor(answers: a, locked: t.questionsLocked),
            ],
            gap,
            ...widget.footer,
          ],
        ),
      ),
    );
  }
}

/// The wizard's last step: the group is made; share its link.
class _InviteStep extends StatefulWidget {
  const _InviteStep({
    required this.name,
    required this.url,
    required this.approves,
  });

  final String name;
  final String url;
  final bool approves;

  @override
  State<_InviteStep> createState() => _InviteStepState();
}

class _InviteStepState extends State<_InviteStep> {
  String? _copyState;

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.url));
      if (mounted) setState(() => _copyState = 'copied');
    } catch (_) {
      if (mounted) setState(() => _copyState = 'failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.inviteCreated(widget.name), style: theme.textTheme.titleMedium),
        Text(t.inviteIntro),
        const SizedBox(height: 12),
        Text(t.inviteShareTitle, style: theme.textTheme.titleSmall),
        Text(widget.approves ? t.inviteShareApproval : t.inviteShareOpen),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                readOnly: true,
                controller: TextEditingController(text: widget.url),
                decoration: InputDecoration(labelText: t.inviteLinkLabel),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: _copy,
              child: Text(switch (_copyState) {
                'copied' => t.inviteCopied,
                'failed' => t.inviteCopyFailed,
                _ => t.inviteCopy,
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class _VerificationWall extends StatelessWidget {
  const _VerificationWall();

  @override
  Widget build(BuildContext context) {
    final v = VerificationGateMessages.of(context);
    final t = GroupCreateMessages.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              v.enforcedTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(v.enforcedBody),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => context.push('/indstillinger/verificering'),
                  child: Text(v.dmVerify),
                ),
                TextButton(
                  onPressed: () => context.go('/grupper'),
                  child: Text(t.startExploreLink),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// `403 identityVerificationRequired` on create: the same ask as the wall.
class _VerificationNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final v = VerificationGateMessages.of(context);
    return WarnNotice(
      title: v.enforcedTitle,
      text: v.enforcedBody,
      action: TextButton(
        onPressed: () => context.push('/indstillinger/verificering'),
        child: Text(v.dmVerify),
      ),
    );
  }
}
