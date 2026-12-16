import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/user_repository.dart';

part 'add_user_event.dart';
part 'add_user_state.dart';

class AddUserBloc extends Bloc<AddUserEvent, AddUserState> {
  final UserRepository _repository;

  AddUserBloc(this._repository) : super(AddUserInitial()) {
    on<SubmitAddUser>(_onSubmitAddUser);
  }

  Future<void> _onSubmitAddUser(
    SubmitAddUser event,
    Emitter<AddUserState> emit,
  ) async {
    emit(AddUserLoading());

    try {
      if (event.name.trim().isEmpty) {
        emit(const AddUserError('Name is required'));
        return;
      }

      if (event.phone.trim().length < 10) {
        emit(const AddUserError('Enter a valid 10-digit phone number'));
        return;
      }

      if (event.age <= 0 || event.age > 120) {
        emit(const AddUserError('Enter a valid age between 1 and 120'));
        return;
      }

      final newUser = User(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: event.name.trim(),
        phone: event.phone.trim(),
        age: event.age,
        imageUrl: event.imageUrl,
      );

      await _repository.addUser(newUser);
      emit(AddUserSuccess(newUser));
    } catch (e) {
      emit(AddUserError('Failed to add user: $e'));
    }
  }
}
