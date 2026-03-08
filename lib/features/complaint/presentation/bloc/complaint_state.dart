part of 'complaint_bloc.dart';

abstract class ComplaintState extends Equatable {
  const ComplaintState();
  
  @override
  List<Object?> get props => [];
}

class ComplaintInitial extends ComplaintState {}

class ComplaintSubmitting extends ComplaintState {}

class ComplaintSubmitted extends ComplaintState {}

class ComplaintsLoading extends ComplaintState {}

class ComplaintsLoaded extends ComplaintState {
  final List<ComplaintEntity> complaints;
  
  const ComplaintsLoaded(this.complaints);
  
  @override
  List<Object> get props => [complaints];
}

class ComplaintDetailLoading extends ComplaintState {}

class ComplaintDetailLoaded extends ComplaintState {
  final ComplaintEntity complaint;
  
  const ComplaintDetailLoaded(this.complaint);
  
  @override
  List<Object> get props => [complaint];
}

class ComplaintUpdating extends ComplaintState {}

class ComplaintUpdated extends ComplaintState {}

class ComplaintError extends ComplaintState {
  final String message;
  
  const ComplaintError(this.message);
  
  @override
  List<Object> get props => [message];
}
