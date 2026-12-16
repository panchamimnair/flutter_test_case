import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_case/data/datasources/user_mock_datasource.dart';
import 'package:flutter_test_case/data/repositories/user_repository.dart';
import 'package:flutter_test_case/features/user/bloc/user_list_bloc.dart';

void main() {
  late UserListBloc bloc;

  setUp(() {
    final repository = UserRepositoryImpl(UserMockDataSource());
    bloc = UserListBloc(repository);
  });

  tearDown(() async {
    await bloc.close();
  });

  Future<void> waitForStatus(
    UserListBloc bloc,
    UserListStatus target,
  ) async {
    await bloc.stream.firstWhere((s) => s.status == target);
  }

  test('loads initial page of 10 users and supports lazy loading', () async {
    final initialFuture = waitForStatus(bloc, UserListStatus.success);
    bloc.add(const LoadInitialUsers());
    await initialFuture;

    expect(bloc.state.users.length, 10);
    expect(bloc.state.hasReachedMax, isFalse);

    final moreFuture = bloc.stream.firstWhere(
      (s) => !s.isLoadingMore && s.users.length > 10,
    );
    bloc.add(const LoadMoreUsers());
    await moreFuture;

    expect(bloc.state.users.length, 20);
  });

  test('sorts users above 60 first and below 60 first', () async {
    final initialFuture = waitForStatus(bloc, UserListStatus.success);
    bloc.add(const LoadInitialUsers());
    await initialFuture;

    bloc.add(const SortOptionChanged(AgeSortOption.above60));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.users.first.isAbove60, isTrue);

    bloc.add(const SortOptionChanged(AgeSortOption.below60));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.users.first.isAbove60, isFalse);
  });

  test('searches users by name and phone number', () async {
    final initialFuture = waitForStatus(bloc, UserListStatus.success);
    bloc.add(const LoadInitialUsers());
    await initialFuture;

    final searchByNameFuture = bloc.stream.firstWhere(
      (s) =>
          s.searchQuery == 'Aarav' &&
          s.status == UserListStatus.success &&
          s.users.isNotEmpty &&
          s.users.every((u) => u.name.toLowerCase().contains('aarav')),
    );
    bloc.add(const SearchQueryChanged('Aarav'));
    await searchByNameFuture;

    expect(bloc.state.users.isNotEmpty, isTrue);

    final searchByPhoneFuture = bloc.stream.firstWhere(
      (s) =>
          s.searchQuery == '9876510001' &&
          s.status == UserListStatus.success &&
          s.users.isNotEmpty &&
          s.users.every((u) => u.phone.contains('9876510001')),
    );
    bloc.add(const SearchQueryChanged('9876510001'));
    await searchByPhoneFuture;

    expect(bloc.state.users.isNotEmpty, isTrue);
  });
}