import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<SendOtpRequested>(_onSendOtp);
    on<VerifyOtpRequested>(_onVerifyOtp);
  }

  Future<void> _onSendOtp(
    SendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    await Future.delayed(const Duration(milliseconds: 600));

    if (event.phone.length < 10) {
      emit(const AuthError('Enter a valid 10-digit phone number'));
      return;
    }

    emit(OtpSent(event.phone));
  }

  Future<void> _onVerifyOtp(
    VerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    await Future.delayed(const Duration(milliseconds: 600));

    if (event.otp == '123456') {
      emit(AuthAuthenticated());
    } else {
      emit(const AuthError('Invalid OTP. Use 123456 for demo.'));
    }
  }
}