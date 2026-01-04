import 'package:flutter/material.dart';
import '../../widgets/base_list_page.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseListPage<Map>(
      title: '财务付款记录',
      apiUrl: '/finance/payment/list',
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
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12)
                  ),
                  child: const Icon(Icons.money_off, color: Colors.redAccent),
                ),
                const SizedBox(width: 16),

                // 中间信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['paymentNo'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("供应商ID: ${item['supplierId']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      Text("方式: ${item['paymentMethod']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),

                // 右侧金额
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("-${item['amount']}",
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(
                      isAudited ? "已付款" : "待付款",
                      style: TextStyle(
                          color: isAudited ? Colors.redAccent : Colors.grey,
                          fontSize: 12, fontWeight: FontWeight.w500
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