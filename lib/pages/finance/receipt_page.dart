import 'package:flutter/material.dart';
import '../../widgets/base_list_page.dart';

class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseListPage<Map>(
      title: '财务收款记录',
      apiUrl: '/finance/receipt/list',
      itemBuilder: (context, item) {
        int status = item['status'] ?? 0;
        bool isAudited = status == 1;

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // 左侧大图标
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12)
                  ),
                  child: const Icon(Icons.attach_money, color: Colors.green),
                ),
                const SizedBox(width: 16),

                // 中间信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['receiptNo'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("客户ID: ${item['customerId']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      Text("方式: ${item['paymentMethod']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),

                // 右侧金额和状态
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("+${item['amount']}",
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: isAudited ? Colors.green : Colors.grey,
                          borderRadius: BorderRadius.circular(4)
                      ),
                      child: Text(
                        isAudited ? "已入账" : "待确认",
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}