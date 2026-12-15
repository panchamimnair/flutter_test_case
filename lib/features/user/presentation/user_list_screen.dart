import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/user.dart';
import '../../../data/repositories/user_repository.dart';
import '../bloc/user_list_bloc.dart';
import 'add_user_screen.dart';

class UserListScreen extends StatelessWidget {
  final UserRepository repository;

  const UserListScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserListBloc(repository)..add(const LoadInitialUsers()),
      child: _UserListView(repository: repository),
    );
  }
}

class _UserListView extends StatefulWidget {
  final UserRepository repository;

  const _UserListView({required this.repository});

  @override
  State<_UserListView> createState() => _UserListViewState();
}

class _UserListViewState extends State<_UserListView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<UserListBloc>().add(const LoadMoreUsers());
    }
  }

  Future<void> _openAddUser() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddUserScreen(repository: widget.repository),
      ),
    );

    if (added == true && mounted) {
      context.read<UserListBloc>().add(const LoadInitialUsers());
    }
  }

  Widget _buildAvatar(User user) {
    if (user.imageUrl != null && user.imageUrl!.isNotEmpty) {
      try {
        if (user.imageUrl!.startsWith('data:image')) {
          final base64Str = user.imageUrl!.split(',').last;
          final Uint8List bytes = base64Decode(base64Str);
          return CircleAvatar(
            backgroundImage: MemoryImage(bytes),
          );
        } else {
          return CircleAvatar(
            backgroundImage: NetworkImage(user.imageUrl!),
          );
        }
      } catch (_) {
        // Fallback to initials below
      }
    }

    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    return CircleAvatar(
      backgroundColor: user.isAbove60
          ? Colors.deepPurple.shade100
          : Colors.teal.shade100,
      child: Text(
        initial,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: user.isAbove60
              ? Colors.deepPurple.shade900
              : Colors.teal.shade900,
        ),
      ),
    );
  }

  Widget _buildSortChips(AgeSortOption current) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: current == AgeSortOption.all,
            onSelected: (_) => context
                .read<UserListBloc>()
                .add(const SortOptionChanged(AgeSortOption.all)),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Above 60 (Older)'),
            selected: current == AgeSortOption.above60,
            onSelected: (_) => context
                .read<UserListBloc>()
                .add(const SortOptionChanged(AgeSortOption.above60)),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Below 60 (Younger)'),
            selected: current == AgeSortOption.below60,
            onSelected: (_) => context
                .read<UserListBloc>()
                .add(const SortOptionChanged(AgeSortOption.below60)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddUser,
        tooltip: 'Add User',
        child: const Icon(Icons.person_add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name or phone number',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            context
                                .read<UserListBloc>()
                                .add(const SearchQueryChanged(''));
                            setState(() {});
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) {
                  context
                      .read<UserListBloc>()
                      .add(SearchQueryChanged(value));
                  setState(() {});
                },
              ),
            ),
            BlocBuilder<UserListBloc, UserListState>(
              buildWhen: (prev, curr) => prev.sortOption != curr.sortOption,
              builder: (context, state) {
                return _buildSortChips(state.sortOption);
              },
            ),
            Expanded(
              child: BlocConsumer<UserListBloc, UserListState>(
                listener: (context, state) {
                  if (state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.errorMessage!)),
                    );
                  }
                },
                builder: (context, state) {
                  if (state.status == UserListStatus.loading &&
                      state.users.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == UserListStatus.failure &&
                      state.users.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.errorMessage ?? 'Something went wrong'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => context
                                .read<UserListBloc>()
                                .add(const LoadInitialUsers()),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state.users.isEmpty) {
                    return const Center(
                      child: Text('No users found'),
                    );
                  }

                  return ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: state.users.length + (state.hasReachedMax ? 0 : 1),
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index >= state.users.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }

                      final user = state.users[index];
                      return ListTile(
                        leading: _buildAvatar(user),
                        title: Text(user.name),
                        subtitle: Text('+91 ${user.phone}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Age: ${user.age}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.isAbove60 ? 'Above 60' : 'Below 60',
                              style: TextStyle(
                                fontSize: 12,
                                color: user.isAbove60
                                    ? Colors.deepPurple
                                    : Colors.teal,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}