part of 'user_list_bloc.dart';

enum UserListStatus { initial, loading, success, failure }

class UserListState extends Equatable {
  final UserListStatus status;
  final List<User> users;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String searchQuery;
  final AgeSortOption sortOption;
  final String? errorMessage;

  const UserListState({
    this.status = UserListStatus.initial,
    this.users = const [],
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.sortOption = AgeSortOption.all,
    this.errorMessage,
  });

  UserListState copyWith({
    UserListStatus? status,
    List<User>? users,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? searchQuery,
    AgeSortOption? sortOption,
    String? errorMessage,
  }) {
    return UserListState(
      status: status ?? this.status,
      users: users ?? this.users,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        users,
        hasReachedMax,
        isLoadingMore,
        searchQuery,
        sortOption,
        errorMessage,
      ];
}