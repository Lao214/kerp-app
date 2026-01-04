import 'package:flutter/material.dart';
import '../../widgets/base_list_page.dart';
import '../../utils/http_client.dart';

class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  // 审批动作
  void _handleApprove(BuildContext context, Map item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("审批确认"),
        content: Text("确认通过任务【${item['taskName']}】吗？\n单据ID: ${item['orderId']}"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("取消")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // 关弹窗
              try {
                // 调用后端审批接口
                await HttpClient.instance.post('/flow/complete/${item['taskId']}');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("审批成功"), backgroundColor: Colors.green),
                );
                // 此时应该刷新列表，为了简单，建议用户手动下拉刷新
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("审批失败"), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text("确定通过", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseListPage<Map>(
      title: '我的待办任务',
      apiUrl: '/flow/tasks', // 对应后端接口
      itemBuilder: (context, item) {
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.access_time_filled, color: Colors.orange),
            ),
            title: Text(item['taskName'] ?? '未知任务', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("关联单据: ${item['orderId']}\n时间: ${item['createTime']}"),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(60, 30)
              ),
              onPressed: () => _handleApprove(context, item),
              child: const Text("审批"),
            ),
          ),
        );
      },
    );
  }
}