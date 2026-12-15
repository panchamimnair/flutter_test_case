part of 'user_list_bloc.dart';

enum AgeSortOption {
  all,
  above60,
  below60,
}

abstract class UserListEvent extends Equatable {
  const UserListEvent();

  @override
  List<Object?> get props => [];
}

class LoadInitialUsers extends UserListEvent {
  const LoadInitialUsers();
}

class LoadMoreUsers extends UserListEvent {
  const LoadMoreUsers();
}

class SearchQueryChanged extends UserListEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class SortOptionChanged extends UserListEvent {
  final AgeSortOption option;

  const SortOptionChanged(this.option);

  @override
  List<Object?> get props => [option];
}