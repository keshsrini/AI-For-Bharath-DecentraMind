part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  
  @override
  List<Object> get props => [];
}

class SendOTPEvent extends AuthEvent {
  final String phoneNumber;
  
  const SendOTPEvent(this.phoneNumber);
  
  @override
  List<Object> get props => [phoneNumber];
}

class VerifyOTPEvent extends AuthEvent {
  final String phoneNumber;
  final String otp;
  
  const VerifyOTPEvent(this.phoneNumber, this.otp);
  
  @override
  List<Object> get props => [phoneNumber, otp];
}

class CheckAuthStatusEvent extends AuthEvent {}

class LogoutEvent extends AuthEvent {}
