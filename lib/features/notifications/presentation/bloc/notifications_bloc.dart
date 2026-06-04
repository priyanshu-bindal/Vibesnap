import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationModel extends Equatable {
  final String id;
  final String type; // 'like', 'comment', 'follow', 'mention', 'story_view'
  final String username;
  final String userAvatarUrl;
  final String content;
  final String timeAgo;
  final bool isRead;
  final String? postMediaUrl;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.username,
    required this.userAvatarUrl,
    required this.content,
    required this.timeAgo,
    this.isRead = false,
    this.postMediaUrl,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      type: type,
      username: username,
      userAvatarUrl: userAvatarUrl,
      content: content,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
      postMediaUrl: postMediaUrl,
    );
  }

  @override
  List<Object?> get props => [id, type, username, userAvatarUrl, content, timeAgo, isRead, postMediaUrl];
}

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object> get props => [];
}

class FetchNotificationsEvent extends NotificationsEvent {}

class MarkNotificationReadEvent extends NotificationsEvent {
  final String id;
  const MarkNotificationReadEvent(this.id);
  @override
  List<Object> get props => [id];
}

class DeleteNotificationEvent extends NotificationsEvent {
  final String id;
  const DeleteNotificationEvent(this.id);
  @override
  List<Object> get props => [id];
}

abstract class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<NotificationModel> notifications;
  
  const NotificationsLoaded(this.notifications);

  @override
  List<Object> get props => [notifications];
}

class NotificationsError extends NotificationsState {
  final String message;
  const NotificationsError(this.message);
  @override
  List<Object> get props => [message];
}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc() : super(NotificationsInitial()) {
    on<FetchNotificationsEvent>(_onFetchNotifications);
    on<MarkNotificationReadEvent>(_onMarkRead);
    on<DeleteNotificationEvent>(_onDelete);
  }

  Future<void> _onFetchNotifications(FetchNotificationsEvent event, Emitter<NotificationsState> emit) async {
    emit(NotificationsLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock notifications
    final mockData = [
      const NotificationModel(id: '1', type: 'like', username: 'alex', userAvatarUrl: 'https://i.pravatar.cc/150?u=1', content: 'liked your photo.', timeAgo: '2h', isRead: false, postMediaUrl: 'https://picsum.photos/100/100?1'),
      const NotificationModel(id: '2', type: 'comment', username: 'sarah', userAvatarUrl: 'https://i.pravatar.cc/150?u=2', content: 'commented: "Amazing shot!"', timeAgo: '4h', isRead: false, postMediaUrl: 'https://picsum.photos/100/100?2'),
      const NotificationModel(id: '3', type: 'follow', username: 'mike99', userAvatarUrl: 'https://i.pravatar.cc/150?u=3', content: 'started following you.', timeAgo: '1d', isRead: true),
      const NotificationModel(id: '4', type: 'story_view', username: 'jane', userAvatarUrl: 'https://i.pravatar.cc/150?u=4', content: 'and 3 others viewed your story.', timeAgo: '2d', isRead: true),
    ];

    emit(NotificationsLoaded(mockData));
  }

  void _onMarkRead(MarkNotificationReadEvent event, Emitter<NotificationsState> emit) {
    if (state is NotificationsLoaded) {
      final currentList = (state as NotificationsLoaded).notifications;
      final updatedList = currentList.map((n) {
        if (n.id == event.id) return n.copyWith(isRead: true);
        return n;
      }).toList();
      emit(NotificationsLoaded(updatedList));
    }
  }

  void _onDelete(DeleteNotificationEvent event, Emitter<NotificationsState> emit) {
    if (state is NotificationsLoaded) {
      final currentList = (state as NotificationsLoaded).notifications;
      final updatedList = currentList.where((n) => n.id != event.id).toList();
      emit(NotificationsLoaded(updatedList));
    }
  }
}
