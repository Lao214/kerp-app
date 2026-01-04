import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/http_client.dart';

class UserProvider with ChangeNotifier {
  Map<String, dynamic> _userInfo = {};
  List<String> _permissions = [];
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic> get userInfo => _userInfo;
  List<String> get permissions => _permissions;

  // 核心：判断是否有权限 (复刻 Web 端的逻辑)
  // 这个方法可以在任何地方调用，比如：
  // if (Provider.of<UserProvider>(context, listen: false).hasPerm('report:export')) {
  // showExportButton();
  // }
  bool hasPerm(String perm) {
    if (_permissions.contains('*')) return true; // 超管
    return _permissions.contains(perm);
  }

  // 登录后加载用户信息
  Future<void> loadUserInfo() async {
    try {
      final res = await HttpClient.instance.get('/auth/info');
      // 假设后端返回结构: { code: 200, data: { user: {...}, permissions: [...] } }
      // 注意：之前的 getInfo 接口可能没返回 user 详情，建议后端补上 user 对象
      final data = res.data['data'];

      _permissions = List<String>.from(data['permissions'] ?? []);
      // 如果后端 /auth/info 没返回 user 详情，这里可能需要单独调个接口，或者暂且用空
      _userInfo = data['user'] ?? {'realName': '员工', 'username': 'User'};

      _isLoggedIn = true;
      notifyListeners(); // 通知 UI 更新
    } catch (e) {
      print("加载用户信息失败: $e");
      logout();
    }
  }

  // 退出登录
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('kerp-token');
    _userInfo = {};
    _permissions = [];
    _isLoggedIn = false;
    notifyListeners();
  }
}