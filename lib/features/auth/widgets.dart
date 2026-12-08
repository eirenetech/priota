import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/locale_controller.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/theme/skin_widgets.dart';

/// Shows what a function message returned: a [RichMsg] once it is ported
/// with its bold words or links, a plain string (or the `⟨…⟩` stand-in)
/// before. Taking `Object?` keeps a call compiling through the port.
Widget msgText(Object? message, {TextStyle? style, TextAlign? textAlign}) =>
    message is RichMsg
    ? RichMessageText(message, style: style, textAlign: textAlign)
    : Text('${message ?? ''}', style: style, textAlign: textAlign);

/// A function message as one string (a title, a tooltip).
String msgPlain(Object? message) =>
    message is RichMsg ? message.plain : '${message ?? ''}';

/// The sign-in steps' frame (upstream `AuthCard`): one centred column, a
/// way back, and the step's own heading and form.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.children,
    this.back,
    this.onBack,
    this.actions,
    this.maxWidth = 402,
    this.askLanguage = false,
  });

  final List<Widget> children;

  /// Float the language question over the page (the sign-up pages a
  /// newcomer meets signed out), as upstream's card: on top of a narrow
  /// window, bottom right on a wide one, never pushing the form down.
  final bool askLanguage;

  /// Where "Tilbage" goes when there is no page to pop to; null: no back.
  final String? back;

  /// A step back inside the page (a form's earlier step); wins over [back].
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    final router = GoRouter.maybeOf(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: back == null && onBack == null
            ? null
            : IconButton(
                tooltip: t.back,
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (onBack != null) {
                    onBack!();
                  } else if (router != null && router.canPop()) {
                    router.pop();
                  } else {
                    router?.go(back!);
                  }
                },
              ),
        actions: actions,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final page = Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: context.skin.isClassic
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: children,
                        )
                      // Studio skins: the brand over the step's card, a
                      // glass or paper panel on the skin's desk.
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: PriotaBrand(subtitle: true)),
                            const SizedBox(height: 22),
                            SkinPanel(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                22,
                                24,
                                24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: children,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            );
            if (!askLanguage) return page;
            final wide = constraints.maxWidth >= 1024;
            return Stack(
              children: [
                page,
                Positioned(
                  top: wide ? null : 8,
                  bottom: wide ? 16 : null,
                  right: 16,
                  left: wide ? null : 16,
                  child: Align(
                    alignment: wide
                        ? Alignment.bottomRight
                        : Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 384),
                      child: const LanguageQuestionCard(),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A step's heading (the page's h1).
class AuthHeading extends StatelessWidget {
  const AuthHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.skin.isClassic
          ? Theme.of(context).textTheme.headlineSmall
          : Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.8),
    ),
  );
}

/// The line under a heading.
class AuthIntro extends StatelessWidget {
  const AuthIntro(this.message, {super.key});

  /// A string or a function message's result.
  final Object? message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: msgText(message, style: Theme.of(context).textTheme.bodyMedium),
  );
}

/// A refusal, said in the form (role="alert" upstream).
class ErrorLine extends StatelessWidget {
  const ErrorLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
      ),
    );
  }
}

/// A full-width main action that says it is busy.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
    child: Text(busy ? (busyLabel ?? label) : label),
  );
}

/// A password field with "Vis adgangskode".
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.revealLabel,
    this.errorText,
    this.newPassword = false,
    this.onSubmitted,
    this.onChanged,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? revealLabel;
  final String? errorText;
  final bool newPassword;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      autofillHints: [
        widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
      ],
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: widget.revealLabel ?? t.showPassword,
          icon: Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

/// The login code's length (the backend's: six digits).
const codeLength = 6;

/// The code from the mail: one field that keeps digits only, so a pasted
/// code with a space still fits (upstream `CodeBoxes`).
class CodeField extends StatelessWidget {
  const CodeField({
    super.key,
    required this.controller,
    required this.label,
    this.enabled = true,
    this.autofocus = false,
    this.onSubmitted,
    this.errorText,
    this.maxLength = codeLength,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final int maxLength;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    autofocus: autofocus,
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.headlineSmall
        ?.copyWith(letterSpacing: 8),
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(maxLength),
    ],
    onSubmitted: onSubmitted,
    decoration: InputDecoration(
      labelText: label,
      errorText: errorText,
      border: const OutlineInputBorder(),
      counterText: '',
    ),
  );
}

/// A plain text field with a label above-the-line (named, not placeheld).
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.autofillHints,
    this.readOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final String? helperText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final bool readOnly;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;
  final int? maxLength;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: readOnly,
    keyboardType: keyboardType,
    autocorrect: keyboardType != TextInputType.emailAddress,
    autofillHints: autofillHints,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    maxLines: maxLines,
    maxLength: maxLength,
    textInputAction:
        textInputAction ??
        (maxLines == 1 ? TextInputAction.next : TextInputAction.newline),
    decoration: InputDecoration(
      labelText: label,
      errorText: errorText,
      helperText: helperText,
      helperMaxLines: 3,
      border: const OutlineInputBorder(),
      filled: readOnly,
    ),
  );
}

/// "Når du opretter en konto, accepterer du vores vilkår…" with its links.
class SignupPrivacyNote extends StatelessWidget {
  const SignupPrivacyNote({super.key, this.textAlign});

  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    return msgText(
      t.privacyNote(
        (String text) => RichSpan.link(text, '/privatlivspolitik'),
        (String text) => RichSpan.link(text, '/vilkaar-for-brug'),
      ),
      style: Theme.of(context).textTheme.bodySmall,
      textAlign: textAlign,
    );
  }
}

/// "Har du allerede en konto? Log ind" (upstream `HaveAccount`): signs in
/// and comes back to [here].
class HaveAccount extends StatelessWidget {
  const HaveAccount({super.key, required this.here, this.label});

  final String here;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label ?? t.haveAccount)),
          OutlinedButton(
            onPressed: () => context.push(loginHref(here)),
            child: Text(t.signIn),
          ),
        ],
      ),
    );
  }
}

/// The UI language's own name ("Dansk", "English", "Kalaallisut"), in
/// itself.
String languageName(AppLocale l) {
  final c = CommonMessages.forLocale(l);
  return switch (l) {
    AppLocale.da => c.languageDanish,
    AppLocale.en => c.languageEnglish,
    AppLocale.kl => c.languageGreenlandic,
  };
}

LocaleController? _localeOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<LocaleScope>()?.notifier;

/// The language switch on the sign-in pages: the three languages, each in
/// its own name.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = _localeOf(context);
    if (controller == null) return const SizedBox.shrink();
    final c = CommonMessages.of(context);
    return PopupMenuButton<AppLocale>(
      tooltip: c.languageHeading,
      icon: const Icon(Icons.language),
      initialValue: controller.locale,
      onSelected: controller.setLocale,
      itemBuilder: (_) => [
        for (final l in AppLocale.values)
          CheckedPopupMenuItem(
            value: l,
            checked: l == controller.locale,
            child: Text(languageName(l)),
          ),
      ],
    );
  }
}

/// THE LANGUAGE QUESTION BEFORE LOGIN (upstream `app/login/LanguageQuestion
/// .tsx`, and the native app's first-start `LanguageScreen`): asked once on
/// this device, over the page and without taking it away. Dansk, Kalaallisut
/// or English, each in its own voice; the answer is saved and, at the next
/// sign-in, written to the account (LocaleController). ✕ is "not now": it
/// closes the card for this run of the app and stores no answer.
class LanguageQuestionCard extends StatefulWidget {
  const LanguageQuestionCard({super.key});

  /// "Not now" for this run of the app.

  @override
  State<LanguageQuestionCard> createState() => _LanguageQuestionCardState();
}

class _LanguageQuestionCardState extends State<LanguageQuestionCard> {
  @override
  Widget build(BuildContext context) {
    final controller = _localeOf(context);
    if (controller == null ||
        controller.answered ||
        controller.questionDismissed) {
      return const SizedBox.shrink();
    }
    final c = CommonMessages.of(context);
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    c.languageHeading,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: c.close,
                  icon: const Icon(Icons.close),
                  onPressed: () => controller.dismissQuestion(),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in const [
                  AppLocale.da,
                  AppLocale.kl,
                  AppLocale.en,
                ])
                  OutlinedButton(
                    onPressed: () => controller.setLocale(l),
                    child: Text(languageName(l)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const gap4 = SizedBox(height: 4);
const gap8 = SizedBox(height: 8);
const gap12 = SizedBox(height: 12);
const gap16 = SizedBox(height: 16);
const gap24 = SizedBox(height: 24);
