import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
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

  Future<void> _showSortDialog(AgeSortOption current) async {
    final selected = await showModalBottomSheet<AgeSortOption>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        Widget buildOption(AgeSortOption option, String label) {
          final isSelected = current == option;
          return ListTile(
            leading: Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primaryBlue : Colors.black45,
            ),
            title: Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            onTap: () => Navigator.of(context).pop(option),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Sort',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                buildOption(AgeSortOption.all, 'All'),
                buildOption(
                  AgeSortOption.below60,
                  'Age Below 60 (Younger)',
                ),
                buildOption(
                  AgeSortOption.above60,
                  'Age Above 60 (Older)',
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      context.read<UserListBloc>().add(SortOptionChanged(selected));
    }
  }

  Widget _buildAvatar(User user) {
    if (user.imageUrl != null && user.imageUrl!.isNotEmpty) {
      try {
        if (user.imageUrl!.startsWith('data:image')) {
          final base64Str = user.imageUrl!.split(',').last;
          final Uint8List bytes = base64Decode(base64Str);
          return CircleAvatar(
            radius: 22,
            backgroundImage: MemoryImage(bytes),
          );
        } else {
          return CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(user.imageUrl!),
          );
        }
      } catch (_) {
        // Fallback to initials below
      }
    }

    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: 22,
      backgroundColor: user.isAbove60
          ? Colors.deepPurple.shade100
          : Colors.blue.shade100,
      child: Text(
        initial,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: user.isAbove60
              ? Colors.deepPurple.shade900
              : AppTheme.primaryBlue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppTheme.darkHeader,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TotalX',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              'Users',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddUser,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by name or phone number',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Colors.black45,
                        ),
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  context
                                      .read<UserListBloc>()
                                      .add(const SearchQueryChanged(''));
                                  setState(() {});
                                },
                              )
                            : null,
                        fillColor: const Color(0xFFF3F4F6),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onChanged: (value) {
                        context
                            .read<UserListBloc>()
                            .add(SearchQueryChanged(value));
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  BlocBuilder<UserListBloc, UserListState>(
                    buildWhen: (prev, curr) =>
                        prev.sortOption != curr.sortOption,
                    builder: (context, state) {
                      return InkWell(
                        onTap: () => _showSortDialog(state.sortOption),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.filter_list,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Users Lists',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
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
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount:
                        state.users.length + (state.hasReachedMax ? 0 : 1),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index >= state.users.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: SizedBox(
                              height: 24,
                              width: 24,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }

                      final user = state.users[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F8FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          leading: _buildAvatar(user),
                          title: Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            'Age: ${user.age}  •  +91 ${user.phone}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: user.isAbove60
                                  ? Colors.deepPurple.shade50
                                  : Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              user.isAbove60 ? 'Above 60' : 'Below 60',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: user.isAbove60
                                    ? Colors.deepPurple
                                    : AppTheme.primaryBlue,
                              ),
                            ),
                          ),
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