import '../datasources/user_mock_datasource.dart';
import '../models/user.dart';

abstract class UserRepository {
  Future<List<User>> fetchUsers({
    required int page,
    required int pageSize,
    String searchQuery = '',
  });

  Future<User> addUser(User user);

  Future<int> getTotalCount({String searchQuery = ''});
}

class UserRepositoryImpl implements UserRepository {
  final UserMockDataSource _dataSource;

  UserRepositoryImpl(this._dataSource);

  @override
  Future<List<User>> fetchUsers({
    required int page,
    required int pageSize,
    String searchQuery = '',
  }) {
    return _dataSource.fetchUsers(
      page: page,
      pageSize: pageSize,
      searchQuery: searchQuery,
    );
  }

  @override
  Future<User> addUser(User user) {
    return _dataSource.addUser(user);
  }

  @override
  Future<int> getTotalCount({String searchQuery = ''}) {
    return _dataSource.getTotalCount(searchQuery: searchQuery);
  }
}
