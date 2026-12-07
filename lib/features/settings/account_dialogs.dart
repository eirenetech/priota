import 'package:material_ui/material_ui.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/reports/widgets.dart' show MsgText;
import 'package:priota/features/settings/models.dart';
import 'package:priota/features/settings/settings_api.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_account_code.dart';
import 'package:priota/l10n/theta/c_delete.dart';
import 'package:priota/l10n/theta/c_email_change.dart';
import 'package:priota/l10n/theta/c_password.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/states.dart';

/// Upstream's dialog frame: a title with ✕, a body, and one action.
class _AccountDialog extends StatelessWidget {
  const _AccountDialog({
    required this.title,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tc = CommonMessages.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(title)),
          IconButton(
            tooltip: tc.close,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                children[i],
              ],
            ],
          ),
        ),
      ),
      actions: actions,
    );
  }
}

/// A coloured notice in a dialog (success or error).
class _Notice extends StatelessWidget {
  const _Notice(this.text, {this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: error ? scheme.errorContainer : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: error
                ? scheme.onErrorContainer
                : scheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    this.hint,
    required this.revealLabel,
    this.error,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String revealLabel;
  final String? error;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    obscureText: !_shown,
    autofillHints: const [AutofillHints.password],
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      errorText: widget.error,
      suffixIcon: IconButton(
        tooltip: widget.revealLabel,
        icon: Icon(_shown ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _shown = !_shown),
      ),
    ),
  );
}

/// The owner's proof for an account with no password (upstream
/// `AccountCodeField`): "Send kode" mails a code to the account's own
/// address (`POST /me/account-code`), then the field for it and "Send igen".
class AccountCodeField extends StatefulWidget {
  const AccountCodeField({
    super.key,
    required this.email,
    required this.intro,
    this.sendLabel,
    required this.controller,
    this.onSent,
  });

  final String email;

  /// Said before the first code is sent (a function message's result).
  final Object intro;
  final String? sendLabel;
  final TextEditingController controller;

  /// A new code is out: whatever the dialog said about the old one is old.
  final VoidCallback? onSent;

  @override
  State<AccountCodeField> createState() => _AccountCodeFieldState();
}

class _AccountCodeFieldState extends State<AccountCodeField> {
  bool _sent = false;
  bool _sending = false;
  String? _failed;

  Future<void> _send() async {
    final t = CAccountCodeMessages.of(context);
    setState(() {
      _sending = true;
      _failed = null;
    });
    try {
      await AppScope.api(context).requestAccountCode();
      if (!mounted) return;
      widget.controller.clear();
      setState(() => _sent = true);
      widget.onSent?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() => _failed = e is ApiException ? e.message : t.sendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CAccountCodeMessages.of(context);
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_sent) ...[
          MsgText(t.codeSent(widget.email), style: muted),
          const SizedBox(height: 8),
          TextField(
            controller: widget.controller,
            autofocus: true,
            maxLength: 32,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            decoration: InputDecoration(labelText: t.code, counterText: ''),
          ),
          TextButton(
            onPressed: _sending ? null : _send,
            child: Text(_sending ? t.sending : t.sendAgain),
          ),
        ] else ...[
          MsgText(widget.intro, style: muted),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _sending ? null : _send,
            child: Text(
              _sending ? t.sending : (widget.sendLabel ?? t.sendCode),
            ),
          ),
        ],
        if (_failed != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _failed!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

/// Skift / vælg adgangskode (upstream `PasswordModal`). With a password the
/// current one proves it; without, a code mailed to [email]. Every other
/// session is signed out; this one stays.
class PasswordDialog extends StatefulWidget {
  const PasswordDialog({
    super.key,
    required this.hasPassword,
    required this.email,
  });

  final bool hasPassword;
  final String email;

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final _current = TextEditingController();
  final _code = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _pending = false;
  ({bool ok, String text})? _feedback;

  @override
  void initState() {
    super.initState();
    for (final c in [_current, _code, _new, _confirm]) {
      c.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final c in [_current, _code, _new, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _matches => _new.text == _confirm.text;

  // Ten, not eight: the wire floors new passwords at 10.
  bool get _canSubmit =>
      (widget.hasPassword ? _current.text : _code.text.trim()).isNotEmpty &&
      _new.text.length >= 10 &&
      _matches &&
      !_pending;

  Future<void> _submit() async {
    final t = CPasswordMessages.of(context);
    final auth = AppScope.read(context);
    setState(() => _pending = true);
    try {
      await auth.api.changePassword(
        currentPassword: widget.hasPassword ? _current.text : null,
        emailCode: widget.hasPassword ? null : _code.text.trim(),
        newPassword: _new.text,
      );
      if (!mounted) return;
      setState(() {
        _feedback = (ok: true, text: widget.hasPassword ? t.changed : t.chosen);
        for (final c in [_current, _code, _new, _confirm]) {
          c.clear();
        }
      });
      // `hasPassword` is now true, so the next change asks for this one.
      if (!widget.hasPassword) auth.refreshMe();
    } catch (e) {
      if (!mounted) return;
      // A wrong current password is a field-level 422, not a 401.
      final wrong = e is ApiException && e.code == 'validationFailed';
      setState(
        () => _feedback = (
          ok: false,
          text: wrong
              ? (widget.hasPassword ? t.checkCurrent : t.checkCode)
              : t.changeFailed,
        ),
      );
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CPasswordMessages.of(context);
    final ta = AuthMessages.of(context);
    final title = widget.hasPassword ? t.title : t.chooseTitle;
    return _AccountDialog(
      title: title,
      actions: [
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: Text(_pending ? t.changing : title),
        ),
      ],
      children: [
        if (_feedback != null) _Notice(_feedback!.text, error: !_feedback!.ok),
        if (widget.hasPassword)
          _PasswordField(
            controller: _current,
            label: t.current,
            hint: t.currentPlaceholder,
            revealLabel: ta.showCurrentPassword,
          )
        else ...[
          Text(t.chooseIntro),
          AccountCodeField(
            email: widget.email,
            intro: t.codeIntro(widget.email),
            controller: _code,
            onSent: () => setState(() => _feedback = null),
          ),
        ],
        _PasswordField(
          controller: _new,
          label: t.new_,
          hint: t.newPlaceholder,
          revealLabel: ta.showNewPassword,
        ),
        _PasswordField(
          controller: _confirm,
          label: t.confirm,
          hint: t.confirmPlaceholder,
          revealLabel: ta.showRepeatedPassword,
          error: _confirm.text.isNotEmpty && !_matches ? t.mismatch : null,
        ),
      ],
    );
  }
}

/// Skift e-mailadresse (upstream `EmailChangeModal`): the new address and
/// the proof (password, or a code to the current address), then the code
/// mailed to the new address. Nothing changes until that code is back.
class EmailChangeDialog extends StatefulWidget {
  const EmailChangeDialog({
    super.key,
    required this.hasPassword,
    required this.email,
  });

  final bool hasPassword;
  final String email;

  @override
  State<EmailChangeDialog> createState() => _EmailChangeDialogState();
}

class _EmailChangeDialogState extends State<EmailChangeDialog> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _proof = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  bool _done = false;
  bool _pending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_email, _password, _proof, _code]) {
      c.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final c in [_email, _password, _proof, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _proved =>
      (widget.hasPassword ? _password.text : _proof.text.trim()).isNotEmpty;

  Future<void> _submit() async {
    final t = CEmailChangeMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      if (_sentTo == null) {
        final email = _email.text.trim();
        await auth.api.requestEmailChange(
          email,
          currentPassword: widget.hasPassword ? _password.text : null,
          emailCode: widget.hasPassword ? null : _proof.text.trim(),
        );
        if (mounted) setState(() => _sentTo = email);
      } else {
        await auth.api.confirmEmailChange(_code.text.trim());
        await auth.refreshMe();
        if (mounted) setState(() => _done = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e is ApiException ? e.message : t.failed);
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CEmailChangeMessages.of(context);
    final tc = CommonMessages.of(context);
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final canSubmit =
        !_pending &&
        (_sentTo != null
            ? _code.text.trim().isNotEmpty
            : _proved && _email.text.trim().isNotEmpty);
    return _AccountDialog(
      title: t.title,
      actions: [
        if (!_done && _sentTo != null)
          TextButton(
            // Back to step one with the proof code spent: ask for a new one.
            onPressed: () => setState(() {
              _sentTo = null;
              _proof.clear();
              _error = null;
            }),
            child: Text(tc.back),
          ),
        if (!_done)
          FilledButton(
            onPressed: canSubmit ? _submit : null,
            child: Text(
              _sentTo != null
                  ? (_pending ? t.confirming : t.confirm)
                  : (_pending ? t.sending : t.sendCode),
            ),
          ),
      ],
      children: [
        if (_done)
          _Notice(t.changed)
        else if (_sentTo != null) ...[
          MsgText(t.codeSent(_sentTo!), style: muted),
          TextField(
            controller: _code,
            autofocus: true,
            maxLength: 32,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            decoration: InputDecoration(labelText: t.code, counterText: ''),
            onSubmitted: (_) => canSubmit ? _submit() : null,
          ),
        ] else ...[
          Text(t.intro, style: muted),
          TextField(
            controller: _email,
            autofocus: true,
            maxLength: 320,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: t.newEmail, counterText: ''),
          ),
          if (widget.hasPassword)
            _PasswordField(
              controller: _password,
              label: t.password,
              revealLabel: AuthMessages.of(context).showCurrentPassword,
            )
          else
            AccountCodeField(
              email: widget.email,
              intro: t.proofIntro(widget.email),
              sendLabel: t.sendProofCode,
              controller: _proof,
              onSent: () => setState(() => _error = null),
            ),
        ],
        if (_error != null && !_done)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}

/// Slet konto (upstream `DeleteAccountDialog`): says what goes
/// (`GET /me/deletion-preview`), refuses up front for a sole group admin or
/// the last site admin, and asks for the password (or a mailed code).
/// Returns true once the account is deleted.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({
    super.key,
    required this.hasPassword,
    required this.email,
  });

  final bool hasPassword;
  final String email;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  late final Future<DeletionPreview> _preview = AppScope.api(context)
      .deletionPreview();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _pending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _password.addListener(_changed);
    _code.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final t = CDeleteMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await AppScope.api(context).deleteAccount(
        currentPassword: widget.hasPassword ? _password.text : null,
        emailCode: widget.hasPassword ? null : _code.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = e is ApiException
            ? (e.code == 'validationFailed'
                  ? (widget.hasPassword ? t.checkPassword : t.checkCode)
                  : e.message)
            : t.deleteFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CDeleteMessages.of(context);
    return FutureBuilder<DeletionPreview>(
      future: _preview,
      builder: (context, snap) {
        final data = snap.data;
        final blocked = data?.blocked ?? false;
        final proof = widget.hasPassword ? _password.text : _code.text.trim();
        final canSubmit =
            data != null && !blocked && proof.isNotEmpty && !_pending;
        final scheme = Theme.of(context).colorScheme;
        return _AccountDialog(
          title: t.title,
          actions: [
            if (!blocked)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: canSubmit ? _delete : null,
                child: Text(_pending ? t.deleting : t.deleteMyAccount),
              ),
          ],
          children: [
            if (snap.connectionState != ConnectionState.done)
              const LoadingView(),
            if (snap.hasError)
              Text(t.loadFailed, style: TextStyle(color: scheme.error)),
            if (data != null && blocked)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.blocked,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (data.soleAdminGroups.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(t.soleAdmin),
                      for (final g in data.soleAdminGroups)
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            openGroup(context, g.slug);
                          },
                          child: Text(g.name),
                        ),
                    ],
                    if (data.lastSiteAdmin) ...[
                      const SizedBox(height: 8),
                      Text(t.lastSiteAdmin),
                    ],
                  ],
                ),
              ),
            if (data != null && !blocked) ...[
              Text(
                t.immediate,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in <Object>[
                    t.postsAndMessages(data.posts, data.messages),
                    t.documentsAndEvents(data.documents, data.events),
                    t.filesRemoved,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(child: MsgText(line)),
                        ],
                      ),
                    ),
                ],
              ),
              if (widget.hasPassword)
                _PasswordField(
                  controller: _password,
                  label: t.confirmPassword,
                  revealLabel: AuthMessages.of(context).showCurrentPassword,
                )
              else
                AccountCodeField(
                  email: widget.email,
                  intro: t.codeIntro(widget.email),
                  controller: _code,
                  onSent: () => setState(() => _error = null),
                ),
            ],
            if (_error != null)
              Text(_error!, style: TextStyle(color: scheme.error)),
          ],
        );
      },
    );
  }
}
