import '../models/user.dart';

class UserMockDataSource {
  final List<User> _users = _generateInitialUsers();

  static List<User> _generateInitialUsers() {
    final names = [
      'Aarav Sharma',
      'Vivaan Patel',
      'Aditya Verma',
      'Diya Nair',
      'Ananya Iyer',
      'Rohan Mehta',
      'Ishaan Gupta',
      'Kavya Reddy',
      'Arjun Singh',
      'Meera Joshi',
      'Karan Malhotra',
      'Priya Desai',
      'Rahul Kulkarni',
      'Sneha Kapoor',
      'Vikram Rao',
      'Neha Bhatt',
      'Siddharth Menon',
      'Pooja Chawla',
      'Amit Tiwari',
      'Riya Sen',
      'Manish Agarwal',
      'Lakshmi Pillai',
      'Suresh Kumar',
      'Geeta Devi',
      'Rameshwar Prasad',
      'Kamala Bai',
      'Mohan Das',
      'Shanti Devi',
      'Rajesh Khanna',
      'Sunita Williams',
      'Harish Chandra',
      'Usha Rani',
      'Dinesh Yadav',
      'Radha Krishna',
      'Prakash Jha',
      'Asha Parekh',
      'Narendra Modi',
      'Sarojini Naidu',
      'Bharat Ratna',
      'Indira Gandhi',
      'Jawahar Lal',
      'Lal Bahadur',
      'Atal Bihari',
      'Abdul Kalam',
      'Vikram Sarabhai',
    ];

    return List.generate(names.length, (index) {
      // Mix ages so both <=60 (younger) and >60 (older) have plenty of entries
      final int age = index % 3 == 0
          ? 61 +
                (index % 20) // Above 60
          : 20 + (index % 35); // Below or equal to 60

      final String phone = '98765${(10000 + index).toString().padLeft(5, '0')}';

      return User(
        id: 'u_${index + 1}',
        name: names[index],
        phone: phone,
        age: age,
        imageUrl: null,
      );
    });
  }

  Future<List<User>> fetchUsers({
    required int page,
    required int pageSize,
    String searchQuery = '',
  }) async {
    // Simulate network latency for lazy loading demo
    await Future.delayed(const Duration(milliseconds: 400));

    final query = searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? List<User>.from(_users)
        : _users.where((u) {
            return u.name.toLowerCase().contains(query) ||
                u.phone.contains(query);
          }).toList();

    final start = page * pageSize;
    if (start >= filtered.length) {
      return [];
    }

    final end = (start + pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  Future<User> addUser(User user) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _users.insert(0, user);
    return user;
  }

  Future<int> getTotalCount({String searchQuery = ''}) async {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _users.length;
    return _users.where((u) {
      return u.name.toLowerCase().contains(query) || u.phone.contains(query);
    }).length;
  }
}
