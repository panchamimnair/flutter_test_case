import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/user_repository.dart';

part 'user_list_event.dart';
part 'user_list_state.dart';

class UserListBloc extends Bloc<UserListEvent, UserListState> {
  static const int _pageSize = 10;

  final UserRepository _repository;
  Timer? _searchDebounce;

  UserListBloc(this._repository) : super(const UserListState()) {
    on<LoadInitialUsers>(_onLoadInitial);
    on<LoadMoreUsers>(_onLoadMore);
    on<SearchQueryChanged>(_onSearchQueryChanged);
    on<SortOptionChanged>(_onSortOptionChanged);
  }

  List<User> _applySort(List<User> list, AgeSortOption option) {
    final sorted = List<User>.from(list);
    switch (option) {
      case AgeSortOption.above60:
        // Above 60 first, highest age first (Older)
        sorted.sort((a, b) {
          if (a.isAbove60 != b.isAbove60) {
            return a.isAbove60 ? -1 : 1;
          }
          return b.age.compareTo(a.age);
        });
        break;
      case AgeSortOption.below60:
        // Below 60 first, lowest age first (Younger)
        sorted.sort((a, b) {
          if (a.isAbove60 != b.isAbove60) {
            return a.isAbove60 ? 1 : -1;
          }
          return a.age.compareTo(b.age);
        });
        break;
      case AgeSortOption.all:
        sorted.sort((a, b) => b.age.compareTo(a.age));
        break;
    }
    return sorted;
  }

  Future<void> _onLoadInitial(
    LoadInitialUsers event,
    Emitter<UserListState> emit,
  ) async {
    emit(
      state.copyWith(
        status: UserListStatus.loading,
        users: const [],
        hasReachedMax: false,
        isLoadingMore: false,
        errorMessage: null,
      ),
    );

    try {
      final results = await Future.wait([
        _repository.fetchUsers(
          page: 0,
          pageSize: _pageSize,
          searchQuery: state.searchQuery,
        ),
        _repository.getTotalCount(searchQuery: state.searchQuery),
      ]);

      final firstPage = results[0] as List<User>;
      final totalCount = results[1] as int;

      emit(
        state.copyWith(
          status: UserListStatus.success,
          users: _applySort(firstPage, state.sortOption),
          hasReachedMax:
              firstPage.length >= totalCount || firstPage.length < _pageSize,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UserListStatus.failure,
          errorMessage: 'Failed to load users: $e',
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    LoadMoreUsers event,
    Emitter<UserListState> emit,
  ) async {
    if (state.hasReachedMax ||
        state.isLoadingMore ||
        state.status != UserListStatus.success) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = state.users.length ~/ _pageSize;

      final results = await Future.wait([
        _repository.fetchUsers(
          page: nextPage,
          pageSize: _pageSize,
          searchQuery: state.searchQuery,
        ),
        _repository.getTotalCount(searchQuery: state.searchQuery),
      ]);

      final nextUsers = results[0] as List<User>;
      final totalCount = results[1] as int;

      final combined = _applySort([
        ...state.users,
        ...nextUsers,
      ], state.sortOption);

      emit(
        state.copyWith(
          users: combined,
          isLoadingMore: false,
          hasReachedMax:
              combined.length >= totalCount || nextUsers.length < _pageSize,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: 'Failed to load more users: $e',
        ),
      );
    }
  }

  void _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<UserListState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      add(const LoadInitialUsers());
    });
  }

  void _onSortOptionChanged(
    SortOptionChanged event,
    Emitter<UserListState> emit,
  ) {
    emit(
      state.copyWith(
        sortOption: event.option,
        users: _applySort(state.users, event.option),
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
