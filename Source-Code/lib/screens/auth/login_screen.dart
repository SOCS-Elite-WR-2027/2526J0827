import 'package:material_ui/material_ui.dart';
import 'package:wordiva/core/theme/wordiva_theme.dart';
import 'package:wordiva/models/auth_user.dart';
import 'package:wordiva/services/auth_service.dart';
import 'package:wordiva/services/google_sign_in_service.dart';
import 'package:wordiva/widgets/google_sign_in_button.dart';
import 'package:wordiva/widgets/wordiva_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authService,
    required this.onAuthenticated,
    required this.onShowSignUp,
  });

  final AuthService authService;
  final Future<void> Function() onAuthenticated;
  final VoidCallback onShowSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _googleLoading = false;
  String? _formError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final result = await widget.authService.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    switch (result) {
      case SignInResult.success:
        await widget.onAuthenticated();
        return;
      case SignInResult.notFound:
        setState(() => _formError = 'No account found for this email.');
      case SignInResult.wrongPassword:
        setState(() => _formError = 'Incorrect password. Please try again.');
      case SignInResult.invalid:
        setState(() => _formError = 'Please check your details and try again.');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _signInWithGoogle() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _formError = null;
      _googleLoading = true;
    });
    final result = await widget.authService.signInWithGoogle();
    if (!mounted) return;
    if (result.isSuccess) {
      await widget.onAuthenticated();
      return;
    }
    setState(() {
      _googleLoading = false;
      switch (result.status) {
        case GoogleAuthStatus.cancelled:
          _formError = null;
        case GoogleAuthStatus.configMissing:
          _formError = result.message ??
              'Add your Google Web OAuth Client ID to enable Google sign in.';
        case GoogleAuthStatus.failed:
          _formError =
              result.message ?? 'Google sign in failed. Please try again.';
        case GoogleAuthStatus.success:
          _formError = null;
      }
    });
  }

  Future<void> _showForgotPasswordDialog() async {
    final email = _emailController.text.trim();
    await showDialog<void>(
      context: context,
      builder: (context) => _ForgotPasswordDialog(
        authService: widget.authService,
        initialEmail: email,
        onPasswordReset: (resetEmail) {
          if (!mounted) return;
          _emailController.text = resetEmail;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password updated. You can now sign in.'),
            ),
          );
        },
      ),
    );
    if (mounted) setState(() => _formError = null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isWide = width >= 900;
          final isCompact = width < 380;
          final horizontalPadding = isWide ? 48.0 : (isCompact ? 20.0 : 24.0);
          final verticalPadding = isWide ? 32.0 : 20.0;

          if (isWide) {
            return Row(
              children: [
                const Expanded(flex: 5, child: _BrandPanel()),
                Expanded(
                  flex: 6,
                  child: SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: verticalPadding,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: _LoginForm(
                            formKey: _formKey,
                            emailController: _emailController,
                            passwordController: _passwordController,
                            obscure: _obscure,
                            loading: _loading,
                            googleLoading: _googleLoading,
                            error: _formError,
                            textTheme: textTheme,
                            scheme: scheme,
                            onToggleObscure: () =>
                                setState(() => _obscure = !_obscure),
                            onSubmit: _submit,
                            onGoogle: _signInWithGoogle,
                            onForgotPassword: _showForgotPasswordDialog,
                            onShowSignUp: widget.onShowSignUp,
                            showCompactBrand: false,
                            compact: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  verticalPadding,
                  horizontalPadding,
                  verticalPadding,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 460,
                    minWidth: 0,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: _LoginForm(
                      formKey: _formKey,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      obscure: _obscure,
                      loading: _loading,
                      googleLoading: _googleLoading,
                      error: _formError,
                      textTheme: textTheme,
                      scheme: scheme,
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                      onSubmit: _submit,
                      onGoogle: _signInWithGoogle,
                      onForgotPassword: _showForgotPasswordDialog,
                      onShowSignUp: widget.onShowSignUp,
                      showCompactBrand: true,
                      compact: isCompact,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = scheme.brightness == Brightness.dark;
    final top = isDark ? WordivaTheme.brandDarkTop : WordivaTheme.brandBlue;
    final bottom =
        isDark ? WordivaTheme.brandDarkBottom : WordivaTheme.brandSecondary;
    final onBrand = Colors.white;

    const highlights = [
      (
        icon: Icons.auto_stories_outlined,
        title: 'Build your vocabulary',
        subtitle: 'A fresh word and practical examples every day.',
      ),
      (
        icon: Icons.forum_outlined,
        title: 'Speak with confidence',
        subtitle: 'Real-world scenarios and pronunciation practice.',
      ),
      (
        icon: Icons.insights_outlined,
        title: 'Track your progress',
        subtitle: 'Streaks, mastery levels, and personalized quizzes.',
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            right: -110,
            child: _GlowCircle(
              color: WordivaTheme.brandAccent.withValues(alpha: 0.18),
              size: 320,
            ),
          ),
          Positioned(
            bottom: -140,
            left: -90,
            child: _GlowCircle(
              color: onBrand.withValues(alpha: 0.08),
              size: 360,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 44,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: onBrand.withValues(alpha: 0.96),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const WordivaLogo(
                              size: 40,
                              fallbackColor: WordivaTheme.brandPrimary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            'Wordiva',
                            style: textTheme.headlineSmall?.copyWith(
                              color: onBrand,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 44),
                      Text(
                        'Learn English.\nSpeak with confidence.',
                        style: textTheme.displaySmall?.copyWith(
                          color: onBrand,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your personal space for daily vocabulary, active recall, and real-world communication practice.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: onBrand.withValues(alpha: 0.86),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),
                      ...highlights.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 22),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: onBrand.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: onBrand,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: textTheme.titleMedium?.copyWith(
                                        color: onBrand,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.subtitle,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: onBrand.withValues(alpha: 0.78),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Vocabulary  ·  Communication  ·  Confidence',
                        style: textTheme.labelSmall?.copyWith(
                          color: WordivaTheme.brandAccent,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CompactBrandHeader extends StatelessWidget {
  const _CompactBrandHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final top = isDark ? WordivaTheme.brandDarkTop : WordivaTheme.brandBlue;
    final bottom =
        isDark ? WordivaTheme.brandDarkBottom : WordivaTheme.brandSecondary;
    final logoBox = compact ? 72.0 : 84.0;
    final logoSize = compact ? 52.0 : 64.0;

    return Column(
      children: [
        Container(
          width: logoBox,
          height: logoBox,
          padding: EdgeInsets.all(compact ? 8 : 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [top, bottom],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: WordivaTheme.brandPrimary.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: WordivaLogo(
            size: logoSize,
            fallbackColor: Colors.white,
          ),
        ),
        SizedBox(height: compact ? 12 : 16),
        Text(
          'Wordiva',
          style: (compact ? textTheme.titleLarge : textTheme.headlineSmall)
              ?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Learn English. Speak with confidence.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscure,
    required this.loading,
    required this.googleLoading,
    required this.error,
    required this.textTheme,
    required this.scheme,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onGoogle,
    required this.onForgotPassword,
    required this.onShowSignUp,
    required this.showCompactBrand,
    required this.compact,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscure;
  final bool loading;
  final bool googleLoading;
  final String? error;
  final TextTheme textTheme;
  final ColorScheme scheme;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onGoogle;
  final VoidCallback onForgotPassword;
  final VoidCallback onShowSignUp;
  final bool showCompactBrand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final busy = loading || googleLoading;
    final titleStyle = (compact ? textTheme.headlineSmall : textTheme.headlineMedium)
        ?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
    );
    final sectionGap = compact ? 20.0 : 28.0;
    final fieldGap = compact ? 12.0 : 16.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCompactBrand) ...[
          _CompactBrandHeader(compact: compact),
          SizedBox(height: compact ? 20 : 28),
        ],
        Text(
          'Welcome back',
          style: titleStyle,
          textAlign: showCompactBrand ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to continue building your vocabulary and communication confidence.',
          textAlign: showCompactBrand ? TextAlign.center : TextAlign.start,
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        SizedBox(height: sectionGap),
        if (error != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: scheme.onErrorContainer,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    error!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: emailController,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (v) => AuthService.validateEmail(v ?? ''),
              ),
              SizedBox(height: fieldGap),
              TextFormField(
                controller: passwordController,
                enabled: !busy,
                obscureText: obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: obscure ? 'Show password' : 'Hide password',
                    onPressed: onToggleObscure,
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Password is required'
                    : null,
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy ? null : onForgotPassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Forgot password?',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          onPressed: busy ? null : onSubmit,
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: scheme.onPrimary,
                  ),
                )
              : const Text('Sign in'),
        ),
        SizedBox(height: compact ? 18 : 24),
        Row(
          children: [
            Expanded(child: Divider(color: scheme.outlineVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'or continue with',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(child: Divider(color: scheme.outlineVariant)),
          ],
        ),
        SizedBox(height: compact ? 14 : 20),
        GoogleSignInButton(
          onPressed: busy ? null : onGoogle,
          isLoading: googleLoading,
        ),
        SizedBox(height: compact ? 18 : 24),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 0,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'New to Wordiva?',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: busy ? null : onShowSignUp,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Create account'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.authService,
    required this.initialEmail,
    required this.onPasswordReset,
  });

  final AuthService authService;
  final String initialEmail;
  final ValueChanged<String> onPasswordReset;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final result = await widget.authService.resetPassword(
      email: _emailController.text,
      newPassword: _passwordController.text,
    );
    if (!mounted) return;
    switch (result) {
      case PasswordResetResult.success:
        Navigator.of(context).pop();
        widget.onPasswordReset(AuthUser.normalizeEmail(_emailController.text));
        return;
      case PasswordResetResult.notFound:
        setState(() => _error = 'No account found for this email.');
      case PasswordResetResult.googleAccount:
        setState(() =>
            _error = 'This account uses Google sign in. Continue with Google.');
      case PasswordResetResult.invalid:
        setState(() => _error = 'Please check your details and try again.');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.lock_reset_rounded,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Reset password',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _loading ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your Wordiva email and choose a new password to sign in again.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _error!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _emailController,
                  enabled: !_loading,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (v) => AuthService.validateEmail(v ?? ''),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  enabled: !_loading,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: 'New password',
                    helperText: 'At least 8 characters, with letters and numbers',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip:
                          _obscurePassword ? 'Show password' : 'Hide password',
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => AuthService.validatePassword(v ?? ''),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmController,
                  enabled: !_loading,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Confirm new password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip:
                          _obscureConfirm ? 'Show password' : 'Hide password',
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => AuthService.validateConfirmPassword(
                    _passwordController.text,
                    v ?? '',
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Update password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
