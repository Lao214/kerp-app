import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'workflow/todo_page.dart';
import 'psi/inventory_page.dart';
import 'psi/sales/sales_page.dart';
import 'psi/purchase/purchase_page.dart';
import 'finance/receipt_page.dart';
import 'finance/payment_page.dart';

// 修改 MenuItem 类，增加一个 Widget 类型的 targetPage
class MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final String perm;
  final Widget? targetPage; // 🔥 改这里：直接存目标页面 Widget

  MenuItem(this.title, this.icon, this.color, this.perm, {this.targetPage});
}
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    // 🛠️ 配置所有可能的菜单
    final List<MenuItem> allMenus = [
      // MenuItem('用户管理', Icons.people, Colors.blue, 'system:user:list', '/user'),
      MenuItem('待办事项', Icons.menu, Colors.indigo, 'workflow:todo:list', targetPage: const TodoPage()),
      MenuItem('采购单', Icons.shopping_cart, Colors.orange, 'psi:purchase:list',targetPage: const PurchasePage()),
      MenuItem('销售单', Icons.sell, Colors.pink, 'psi:sales:list', targetPage: const SalesPage()),
      MenuItem('库存查询', Icons.inventory, Colors.teal, 'psi:inventory:list', targetPage: const InventoryPage()),
      MenuItem('财务收款', Icons.attach_money, Colors.green, 'finance:receipt:list',targetPage: const ReceiptPage()),
      MenuItem('财务付款', Icons.money_off, Colors.red, 'finance:payment:list',targetPage: const PaymentPage()),
    ];

    // 🛡️ 根据权限过滤菜单
    final visibleMenus = allMenus.where((m) => userProvider.hasPerm(m.perm)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("K-ERP 工作台"),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: visibleMenus.isEmpty
          ? _buildEmptyState()
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // 一行3个
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.0,
        ),
        itemCount: visibleMenus.length,
        itemBuilder: (context, index) {
          return _buildTile(context, visibleMenus[index]);
        },
      ),
    );
  }

  Widget _buildTile(BuildContext context, MenuItem item) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          if (item.targetPage != null) {
            // 页面跳转
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => item.targetPage!),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('功能【${item.title}】开发中...')),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: item.color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text("暂无权限，请联系管理员", style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }
}