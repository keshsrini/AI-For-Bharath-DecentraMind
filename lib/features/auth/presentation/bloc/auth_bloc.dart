import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<SendOTPEvent>(_onSendOTP);
    on<VerifyOTPEvent>(_onVerifyOTP);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LogoutEvent>(_onLogout);
  }
  
  Future<void> _onSendOTP(SendOTPEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    try {
      // TODO: Implement Supabase OTP sending
      await Future.delayed(const Duration(seconds: 1));
      emit(OTPSent(event.phoneNumber));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
  
  Future<void> _onVerifyOTP(VerifyOTPEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    try {
      // TODO: Implement Supabase OTP verification
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock user data
      final user = UserEntity(
        id: 'user_123',
        phone: event.phoneNumber,
        name: 'Test User',
        role: 'citizen',
        language: 'ta',
        createdAt: DateTime.now(),
      );
      
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
  
  Future<void> _onCheckAuthStatus(CheckAuthStatusEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    try {
      // TODO: Check Supabase session
      await Future.delayed(const Duration(milliseconds: 500));
      emit(Unauthenticated());
    } catch (e) {
      emit(Unauthenticated());
    }
  }
  
  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    try {
      // TODO: Implement Supabase logout
      await Future.delayed(const Duration(milliseconds: 500));
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
