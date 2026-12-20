import 'package:sifonet/modules/admin/controller/dashboard/dashboard_controller.dart';
import 'package:sifonet/modules/admin/core/class/handlingdataview.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(DashboardController());

    return Scaffold(
      appBar: AppBar(title: Text('dashboard_title'.tr)),
      body: GetBuilder<DashboardController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: RefreshIndicator(
            onRefresh: controller.getDashboardStats,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionTitle(title: 'dashboard_overview'.tr),
                const SizedBox(height: 12),
                _StatsGrid(
                  cards: [
                    _StatCardData(
                      label: 'dashboard_admin_total'.tr,
                      value: controller.adminTotal.toString(),
                      icon: Icons.admin_panel_settings_outlined,
                      color: Colors.indigo,
                    ),
                    _StatCardData(
                      label: 'dashboard_items_total'.tr,
                      value: controller.itemsTotal.toString(),
                      icon: Icons.inventory_2_outlined,
                      color: Colors.teal,
                    ),
                    _StatCardData(
                      label: 'dashboard_orders_total'.tr,
                      value: controller.ordersTotal.toString(),
                      icon: Icons.receipt_long_outlined,
                      color: Colors.blue,
                    ),
                    _StatCardData(
                      label: 'dashboard_users_total'.tr,
                      value: controller.usersTotal.toString(),
                      icon: Icons.people_alt_outlined,
                      color: Colors.deepPurple,
                    ),
                    _StatCardData(
                      label: 'dashboard_delivery_total'.tr,
                      value: controller.deliveryTotal.toString(),
                      icon: Icons.delivery_dining_outlined,
                      color: Colors.orange,
                    ),
                  ],
                ),
                // KPIs moved to Reports screen per new layout.
                const SizedBox(height: 20),
                _SectionTitle(title: 'dashboard_orders_section'.tr),
                const SizedBox(height: 12),
                _StatsGrid(
                  cards: [
                    _StatCardData(
                      label: 'dashboard_orders_pending'.tr,
                      value: controller.ordersPending.toString(),
                      icon: Icons.hourglass_empty,
                      color: Colors.orange,
                    ),
                    _StatCardData(
                      label: 'dashboard_orders_preparing'.tr,
                      value: controller.ordersPreparing.toString(),
                      icon: Icons.build_circle_outlined,
                      color: Colors.blueGrey,
                    ),
                    _StatCardData(
                      label: 'dashboard_orders_ready_for_delivery'.tr,
                      value: controller.ordersReadyForDelivery.toString(),
                      icon: Icons.inventory_2_outlined,
                      color: Colors.indigo,
                    ),
                    _StatCardData(
                      label: 'dashboard_orders_on_delivery'.tr,
                      value: controller.ordersOnDelivery.toString(),
                      icon: Icons.local_shipping_outlined,
                      color: Colors.deepOrange,
                    ),
                    _StatCardData(
                      label: 'dashboard_orders_archive'.tr,
                      value: controller.ordersArchive.toString(),
                      icon: Icons.archive_outlined,
                      color: Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: 'dashboard_users_section'.tr),
                const SizedBox(height: 12),
                _StatsGrid(
                  cards: [
                    _StatCardData(
                      label: 'dashboard_users_approved'.tr,
                      value: controller.usersApproved.toString(),
                      icon: Icons.verified_user_outlined,
                      color: Colors.green,
                    ),
                    _StatCardData(
                      label: 'dashboard_users_pending'.tr,
                      value: controller.usersPending.toString(),
                      icon: Icons.person_search_outlined,
                      color: Colors.redAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: 'dashboard_delivery_section'.tr),
                const SizedBox(height: 12),
                _StatsGrid(
                  cards: [
                    _StatCardData(
                      label: 'dashboard_delivery_approved'.tr,
                      value: controller.deliveryApproved.toString(),
                      icon: Icons.verified_outlined,
                      color: Colors.green,
                    ),
                    _StatCardData(
                      label: 'dashboard_delivery_pending'.tr,
                      value: controller.deliveryPending.toString(),
                      icon: Icons.schedule_outlined,
                      color: Colors.orange,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = Theme.of(context).colorScheme.primary;

    return ChoiceChip(
      label: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : accent,
          fontWeight: FontWeight.w700,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: accent,
      side: BorderSide(color: accent, width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}

class _StatCardData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _StatsGrid extends StatelessWidget {
  final List<_StatCardData> cards;

  const _StatsGrid({required this.cards});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 180,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: card.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(card.icon, color: card.color),
                ),
                const SizedBox(height: 10),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    card.value.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  card.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54, height: 1.15),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
