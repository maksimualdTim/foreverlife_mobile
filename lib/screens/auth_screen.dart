import 'dart:async';
import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import '../widgets/ui.dart';
import '../widgets/partner_suggest.dart';
import 'api_screens.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen(
      {super.key, required this.client, required this.onAuthenticated});
  final ApiClient client;
  final Future<void> Function() onAuthenticated;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  String mode = 'login';
  bool busy = false, accepted = false;
  String? error;
  JsonMap data = {};
  JsonMap fieldErrors = {};
  List<dynamic> accounts = [];
  int? sponsor;
  final phone = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  final first = TextEditingController(),
      last = TextEditingController(),
      code = TextEditingController();
  Timer? polling;
  String get endpoint => mode == 'recover' ? '/forgot-password' : '/$mode';
  @override
  void dispose() {
    polling?.cancel();
    for (final controller in [phone, password, confirm, first, last, code]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
      fieldErrors = {};
    });
    try {
      await action();
    } catch (exception) {
      if (mounted) {
        final authErrors =
            exception is ApiException ? exception.errors['auth'] : null;
        final code = authErrors is List && authErrors.isNotEmpty
            ? authErrors.first
            : null;
        final key = switch (code) {
          'INVALID_CREDENTIALS' => 'auth.login.errors.invalidCredentials',
          'ACCOUNT_NOT_ACTIVE' => 'auth.login.errors.accountNotActive',
          'ACCOUNT_BLOCKED' => 'auth.login.errors.accountBlocked',
          _ => null,
        };
        setState(() {
          if (key != null) {
            error = tr(context, key);
          } else if (exception is ApiException && exception.status == 422) {
            fieldErrors = Map<String, dynamic>.from(exception.errors);
            const fields = {
              'phone',
              'first_name',
              'last_name',
              'sponsor_id',
              'password',
              'password_confirmation',
              'agreement_accepted',
              'code'
            };
            final otherErrors = Map<String, dynamic>.from(fieldErrors)
              ..removeWhere((field, _) => fields.contains(field));
            error = otherErrors.isNotEmpty || fieldErrors.isEmpty
                ? exception.message
                : null;
          } else {
            error = key == null ? exception.toString() : tr(context, key);
          }
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> load() async {
    final result = await widget.client.get(endpoint);
    if (!mounted) return;
    setState(() {
      data = result;
      if (mode == 'register' && result['verification'] == null) {
        final draft = result['draft'] as JsonMap?;
        if (draft != null && draft.isNotEmpty) {
          first.text = draft['first_name']?.toString() ?? first.text;
          last.text = draft['last_name']?.toString() ?? last.text;
          phone.text = draft['phone']?.toString() ?? phone.text;
          sponsor = (result['sponsor']?['id'] as num?)?.toInt();
          accepted = draft['agreement_accepted'] == true;
        }
      }
    });
    polling?.cancel();
    if (data['verification'] != null &&
        data['verification']['contactConfirmed'] != true) {
      polling = Timer.periodic(const Duration(seconds: 4), (_) async {
        if (busy) return;
        try {
          final state = await widget.client.get(endpoint);
          if (mounted) setState(() => data = state);
        } catch (_) {
          polling?.cancel();
        }
      });
    }
  }

  Future<void> setMode(String value) async {
    polling?.cancel();
    setState(() {
      mode = value;
      sponsor = null;
      data = {};
      accounts = [];
      fieldErrors = {};
      error = null;
    });
    if (value != 'login') await run(load);
  }

  String? fieldError(String name) {
    final value = fieldErrors[name];
    return value is List ? value.join('\n') : value?.toString();
  }

  void clearFieldError(String name) {
    if (fieldErrors.containsKey(name)) setState(() => fieldErrors.remove(name));
  }

  Future<void> submit() async {
    if (mode == 'register' && data['verification'] == null && sponsor == null) {
      setState(() => fieldErrors['sponsor_id'] = tr(context, 'selectPartner'));
      return;
    }
    await run(() async {
      if (mode == 'login') {
        final result = await widget.client.login(phone.text, password.text);
        if (result['next'] == '/login/branch') {
          final branch = await widget.client.get('/login/branch');
          if (mounted) setState(() => accounts = branch['accounts']);
        } else {
          await widget.onAuthenticated();
        }
      } else if (data['verification'] != null) {
        final verification = data['verification'];
        if (mode == 'recover' && verification['verified'] == true) {
          await widget.client.request('POST', '/reset-password',
              data: {
                'password': password.text,
                'password_confirmation': confirm.text
              },
              refresh: false);
          await setMode('login');
        } else {
          await widget.client.request(
              'POST',
              mode == 'register'
                  ? '/register/verify'
                  : '/forgot-password/verify',
              data: {'code': code.text},
              refresh: false);
          if (mode == 'register') {
            await widget.onAuthenticated();
          } else {
            await load();
          }
        }
      } else {
        await widget.client.request('POST', endpoint,
            data: mode == 'register'
                ? {
                    'phone': phone.text,
                    'password': password.text,
                    'password_confirmation': confirm.text,
                    'first_name': first.text,
                    'last_name': last.text,
                    'sponsor_id': sponsor,
                    'agreement_accepted': accepted,
                  }
                : {'phone': phone.text},
            refresh: false);
        await load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final verification = data['verification'] as JsonMap?;
    final recoveryBranch = data['branchSelection'] as JsonMap?;
    return Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 25),
          const Center(child: BrandMark(width: 190)),
          const SizedBox(height: 25),
          const Center(child: LanguagePicker()),
          const SizedBox(height: 26),
          ScreenTitle(tr(
              context,
              mode == 'login'
                  ? 'login'
                  : mode == 'register'
                      ? 'register'
                      : 'forgotPassword')),
          if (error != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(error!, style: const TextStyle(color: C.red))),
          if (accounts.isNotEmpty) ...[
            for (final account in accounts)
              WhiteCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                      title: Text(
                          '${account['firstName']} ${account['lastName']}'),
                      subtitle: Text(account['market']),
                      onTap: busy
                          ? null
                          : () => run(() async {
                                await widget.client.request(
                                    'POST', '/login/branch',
                                    data: {'market': account['market']},
                                    refresh: false);
                                await widget.onAuthenticated();
                              }))),
          ] else if (recoveryBranch != null) ...[
            for (final market in recoveryBranch['markets'])
              PrimaryButton(
                  label: market,
                  onTap: busy
                      ? null
                      : () => run(() async {
                            await widget.client.request(
                                'POST', '/forgot-password/branch',
                                data: {'market': market}, refresh: false);
                            await load();
                          })),
          ] else if (verification != null &&
              !(mode == 'recover' && verification['verified'] == true)) ...[
            Text(verification['phone']),
            if (verification['contactConfirmed'] != true) ...[
              const SizedBox(height: 16),
              PrimaryButton(
                  label: tr(context, 'openTelegram'),
                  onTap: () async {
                    try {
                      await openExternal(verification['telegramUrl']);
                    } catch (e) {
                      if (mounted) setState(() => error = e.toString());
                    }
                  }),
              TextButton(
                  onPressed: busy ? null : () => run(load),
                  child: Text(tr(context, 'checkVerification'))),
            ] else ...[
              field(context, tr(context, 'verificationCode'), code,
                  keyboard: TextInputType.number,
                  errorText: fieldError('code'),
                  onChanged: (_) => clearFieldError('code'),
                  enabled: !busy),
              PrimaryButton(
                  label: tr(context, 'verify'),
                  onTap:
                      busy || verification['locked'] == true ? null : submit),
              TextButton(
                  onPressed: busy
                      ? null
                      : () => run(() async {
                            await widget.client.request(
                                'POST', '$endpoint/resend',
                                refresh: false);
                            await load();
                          }),
                  child: Text(tr(context, 'resendCode'))),
            ],
            TextButton(
                onPressed: busy
                    ? null
                    : () => run(() async {
                          await widget.client.request(
                              mode == 'register' ? 'POST' : 'DELETE',
                              mode == 'register'
                                  ? '/register/edit'
                                  : '/forgot-password',
                              refresh: false);
                          sponsor = null;
                          await load();
                        }),
                child: Text(tr(context, 'edit'))),
          ] else ...[
            if (verification == null)
              field(context, tr(context, 'phone'), phone,
                  keyboard: TextInputType.phone,
                  errorText: fieldError('phone'),
                  onChanged: (_) => clearFieldError('phone'),
                  enabled: !busy),
            if (mode == 'register') ...[
              field(context, tr(context, 'firstName'), first,
                  errorText: fieldError('first_name'),
                  onChanged: (_) => clearFieldError('first_name'),
                  enabled: !busy),
              field(context, tr(context, 'lastName'), last,
                  errorText: fieldError('last_name'),
                  onChanged: (_) => clearFieldError('last_name'),
                  enabled: !busy),
              PartnerSuggest(
                key: ValueKey('sponsor-${data['sponsor']?['id']}'),
                initialSelection: data['sponsor'] as JsonMap?,
                label: tr(context, 'sponsor'),
                enabled: !busy,
                errorText: fieldError('sponsor_id'),
                search: (query) async {
                  final result = await widget.client.request('GET',
                      '/register/sponsors?search=${Uri.encodeQueryComponent(query)}',
                      refresh: false);
                  return (result['data'] as List).cast<JsonMap>();
                },
                onSelected: (partner) => setState(() {
                  sponsor = partner?['id'] as int?;
                  fieldErrors.remove('sponsor_id');
                }),
              ),
            ],
            if (mode != 'recover' || verification?['verified'] == true)
              field(context, tr(context, 'password'), password,
                  secret: true,
                  errorText: fieldError('password'),
                  onChanged: (_) => clearFieldError('password'),
                  enabled: !busy),
            if (mode == 'register' || verification?['verified'] == true)
              field(context, tr(context, 'confirmPassword'), confirm,
                  secret: true,
                  errorText: fieldError('password_confirmation'),
                  onChanged: (_) => clearFieldError('password_confirmation'),
                  enabled: !busy),
            if (mode == 'register') ...[
              CheckboxListTile(
                  value: accepted,
                  onChanged: busy
                      ? null
                      : (value) => setState(() {
                            accepted = value == true;
                            fieldErrors.remove('agreement_accepted');
                          }),
                  title: Text(tr(context, 'acceptOffer')),
                  contentPadding: EdgeInsets.zero),
              if (fieldError('agreement_accepted') case final message?)
                Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(message, style: const TextStyle(color: C.red))),
              if (data['offer'] != null)
                TextButton(
                    onPressed: () async {
                      try {
                        await openExternal(widget.client.baseUri
                            .resolve(data['offer']['url'])
                            .toString());
                      } catch (e) {
                        if (mounted) setState(() => error = e.toString());
                      }
                    },
                    child: Text(tr(context, 'readOffer'))),
            ],
            PrimaryButton(
                label: tr(
                    context,
                    mode == 'login'
                        ? 'login'
                        : verification?['verified'] == true
                            ? 'save'
                            : 'continue'),
                onTap: busy ? null : submit),
          ],
          const SizedBox(height: 14),
          if (mode == 'login')
            TextButton(
                onPressed: busy ? null : () => setMode('recover'),
                child: Text(tr(context, 'forgotPassword'))),
          TextButton(
              onPressed: busy
                  ? null
                  : () => setMode(mode == 'register' ? 'login' : 'register'),
              child:
                  Text(tr(context, mode == 'register' ? 'login' : 'register'))),
          if (mode == 'recover')
            TextButton(
                onPressed: busy ? null : () => setMode('login'),
                child: Text(tr(context, 'login'))),
          if (busy)
            const Center(child: CircularProgressIndicator(color: C.purple)),
        ])));
  }
}
