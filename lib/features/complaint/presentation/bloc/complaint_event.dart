part of 'complaint_bloc.dart';

abstract class ComplaintEvent extends Equatable {
  const ComplaintEvent();
  
  @override
  List<Object?> get props => [];
}

class SubmitComplaintEvent extends ComplaintEvent {
  final String category;
  final String description;
  final List<String> photos;
  final String? audioUrl;
  final double lat;
  final double lng;
  final String village;
  
  const SubmitComplaintEvent({
    required this.category,
    required this.description,
    required this.photos,
    this.audioUrl,
    required this.lat,
    required this.lng,
    required this.village,
  });
  
  @override
  List<Object?> get props => [category, description, photos, audioUrl, lat, lng, village];
}

class LoadComplaintsEvent extends ComplaintEvent {
  final String? userId;
  final String? status;
  
  const LoadComplaintsEvent({this.userId, this.status});
  
  @override
  List<Object?> get props => [userId, status];
}

class LoadComplaintDetailEvent extends ComplaintEvent {
  final String complaintId;
  
  const LoadComplaintDetailEvent(this.complaintId);
  
  @override
  List<Object> get props => [complaintId];
}

class UpdateComplaintStatusEvent extends ComplaintEvent {
  final String complaintId;
  final String status;
  final String? note;
  final List<String>? photos;
  
  const UpdateComplaintStatusEvent({
    required this.complaintId,
    required this.status,
    this.note,
    this.photos,
  });
  
  @override
  List<Object?> get props => [complaintId, status, note, photos];
}
