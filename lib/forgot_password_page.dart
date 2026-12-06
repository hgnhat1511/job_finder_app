import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';

class ForgotPasswordPage extends StatefulWidget {
  final String _title;
  const ForgotPasswordPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _resetFormKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  Member? _targetMember;
  String? _generatedOtp;
  bool _isLoading = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is String &&
        args.trim().isNotEmpty &&
        _emailController.text.isEmpty) {
      _emailController.text = args.trim();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasOtp = _targetMember != null && _generatedOtp != null;
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 28,
                    child: Icon(Icons.lock_reset, size: 30),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Khôi phục mật khẩu',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  hasOtp
                      ? 'Nhập mã OTP vừa cấp và thiết lập mật khẩu mới cho tài khoản.'
                      : 'Nhập email đã đăng ký để nhận mã xác thực OTP đặt lại mật khẩu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Form(
                  key: _emailFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _emailController,
                        enabled: !hasOtp && !_isLoading,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email đã đăng ký *',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Vui lòng nhập email';
                          }
                          if (!val.contains('@')) {
                            return 'Email không hợp lệ';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      if (!hasOtp)
                        ElevatedButton.icon(
                          onPressed: _isLoading ? null : _onSendOtp,
                          icon: const Icon(Icons.mark_email_read_outlined),
                          label: Text(
                            _isLoading ? 'Đang kiểm tra...' : 'Gửi mã xác thực OTP',
                          ),
                        ),
                    ],
                  ),
                ),
                if (hasOtp) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.notifications_active,
                            color: Colors.blue.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mã OTP mô phỏng gửi tới ${_targetMember!.email}:',
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 2),
                              SelectableText(
                                _generatedOtp!,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _onSendOtp,
                          child: const Text('Cấp lại'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Form(
                    key: _resetFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: 'Mã OTP (6 chữ số) *',
                            prefixIcon: Icon(Icons.pin_outlined),
                            border: OutlineInputBorder(),
                            counterText: '',
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Vui lòng nhập mã OTP';
                            }
                            if (val.trim() != _generatedOtp) {
                              return 'Mã OTP không chính xác';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: _obscureNew,
                          decoration: InputDecoration(
                            labelText: 'Mật khẩu mới (tối thiểu 6 ký tự) *',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscureNew = !_obscureNew),
                              icon: Icon(
                                _obscureNew
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().length < 6) {
                              return 'Mật khẩu mới phải từ 6 ký tự trở lên';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirm,
                          decoration: InputDecoration(
                            labelText: 'Xác nhận mật khẩu mới *',
                            prefixIcon: const Icon(Icons.lock_person_outlined),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm),
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Vui lòng xác nhận mật khẩu mới';
                            }
                            if (val.trim() !=
                                _newPasswordController.text.trim()) {
                              return 'Mật khẩu xác nhận không khớp';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isLoading ? null : _onChangeEmail,
                                child: const Text('Đổi email'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _onResetPassword,
                                icon: const Icon(Icons.check_circle_outline),
                                label: Text(
                                  _isLoading
                                      ? 'Đang lưu...'
                                      : 'Đặt lại mật khẩu',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onChangeEmail() {
    setState(() {
      _targetMember = null;
      _generatedOtp = null;
      _otpController.clear();
      _error = null;
    });
  }

  Future<void> _onSendOtp() async {
    if (_targetMember == null && !_emailFormKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final Member? member =
          await MemberRepository.getMemberByEmail(_emailController.text.trim());
      if (!mounted) return;
      if (member == null) {
        setState(() {
          _error = 'Không tìm thấy tài khoản nào với email này';
          _isLoading = false;
        });
        return;
      }
      setState(() {
        _targetMember = member;
        _generatedOtp = Helper.generateOtpCode();
        _isLoading = false;
      });
    } catch (ex) {
      if (!mounted) return;
      setState(() {
        _error = 'Lỗi kiểm tra tài khoản: $ex';
        _isLoading = false;
      });
    }
  }

  Future<void> _onResetPassword() async {
    if (!_resetFormKey.currentState!.validate() || _targetMember == null) {
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final String hashed = BCrypt.hashpw(
        _newPasswordController.text.trim(),
        BCrypt.gensalt(),
      );
      final int ret =
          await MemberRepository.updatePassword(_targetMember!.id, hashed);
      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Đặt lại mật khẩu thành công, vui lòng đăng nhập');
        Navigator.pop(context, _targetMember!.email);
      } else {
        setState(() {
          _error = 'Không thể cập nhật mật khẩu';
          _isLoading = false;
        });
      }
    } catch (ex) {
      if (!mounted) return;
      setState(() {
        _error = 'Lỗi đặt lại mật khẩu: $ex';
        _isLoading = false;
      });
    }
  }
}
