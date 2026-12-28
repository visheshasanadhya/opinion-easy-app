import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/address_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_loader.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/custom_text_field.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/profile_model.dart';

class AddressesView extends StatelessWidget {
  AddressesView({super.key});

  final AddressController controller = Get.isRegistered<AddressController>()
      ? Get.find<AddressController>()
      : Get.put(AddressController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "My Addresses",
        showBackButton: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.addresses.isEmpty) {
          return const AppLoader();
        }

        return AppRefresh(
          onRefresh: () => controller.fetchAddresses(),
          child: controller.addresses.isEmpty
              ? _buildEmptyState()
              : _buildAddressList(context),
        );
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: PrimaryBtnWidget(
            name: "Add Address",
            icon: Icons.add_rounded,
            onTap: () => _showAddressSheet(context),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColor.cardAlt,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColor.borderLight,
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.location_on_outlined,
                size: 64,
                color: AppColor.textWhite,
              ),
            ),
            VS(24),
            Text(
              'No Addresses Found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColor.textWhite,
              ),
            ),
            VS(8),
            Text(
              'Add your first address to get started',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.addresses.length,
      itemBuilder: (context, index) {
        final addr = controller.addresses[index];
        return _buildAddressCard(context, addr);
      },
    );
  }

  Widget _buildAddressCard(BuildContext context, Address addr) {
    final cityDistrict = [
      if ((addr.city ?? '').trim().isNotEmpty) addr.city!.trim(),
      if ((addr.district ?? '').trim().isNotEmpty) addr.district!.trim(),
    ].join(', ');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: addr.isDefault
              ? AppColor.primary.withValues(alpha: 0.45)
              : AppColor.borderFaint,
          width: addr.isDefault ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: Colors.white.withValues(alpha: 0.04),
          onTap: () => _showAddressSheet(context, existing: addr),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header row ─────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: addr.isDefault
                            ? AppColor.primary.withValues(alpha: 0.14)
                            : AppColor.cardAlt,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: addr.isDefault
                              ? AppColor.primary.withValues(alpha: 0.35)
                              : AppColor.borderLight,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            addr.isDefault
                                ? Icons.location_on_rounded
                                : Icons.location_on_outlined,
                            color: addr.isDefault
                                ? AppColor.primary
                                : AppColor.textWhite,
                            size: 14,
                          ),
                          HS(6),
                          Text(
                            addr.isDefault ? 'Default Address' : 'Saved Address',
                            style: TextStyle(
                              color: addr.isDefault
                                  ? AppColor.primary
                                  : AppColor.textWhite,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: Colors.grey[500]),
                      color: AppColor.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      itemBuilder: (context) => [
                        if (!addr.isDefault)
                          PopupMenuItem(
                            value: 'default',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: AppColor.primary,
                                ),
                                HS(12),
                                Text(
                                  'Set Default',
                                  style: TextStyle(color: AppColor.textWhite),
                                ),
                              ],
                            ),
                          ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_rounded,
                                size: 18,
                                color: AppColor.textWhite,
                              ),
                              HS(12),
                              Text(
                                'Edit',
                                style: TextStyle(color: AppColor.textWhite),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete_rounded,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                              HS(12),
                              const Text(
                                'Delete',
                                style: TextStyle(color: Colors.redAccent),
                              ),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'default' && addr.id != null) {
                          controller.setDefault(addr.id!);
                        } else if (value == 'edit') {
                          _showAddressSheet(context, existing: addr);
                        } else if (value == 'delete') {
                          _showDeleteDialog(addr);
                        }
                      },
                    ),
                  ],
                ),

                VS(16),

                // ── Street Address ─────────────────────────
                Text(
                  addr.address ?? '',
                  style: TextStyle(
                    color: AppColor.textWhite,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),

                VS(16),
                Divider(color: AppColor.borderFaint, height: 1),
                VS(16),

                // ── City / State / Pincode Rows ────────────
                Row(
                  children: [
                    if (cityDistrict.isNotEmpty)
                      Expanded(
                        child: _detailRow(
                          label: 'CITY / DISTRICT',
                          value: cityDistrict,
                        ),
                      ),
                    if ((addr.state ?? '').trim().isNotEmpty)
                      Expanded(
                        child: _detailRow(
                          label: 'STATE',
                          value: addr.state!.trim(),
                        ),
                      ),
                  ],
                ),

                if ((addr.pincode ?? '').trim().isNotEmpty) ...[
                  VS(14),
                  _detailRow(
                    label: 'PINCODE',
                    value: addr.pincode!.trim(),
                    monospace: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow({
    required String label,
    required String value,
    bool monospace = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        VS(5),
        Text(
          value,
          style: TextStyle(
            color: AppColor.textWhite,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: monospace ? 1 : 0,
            fontFamily: monospace ? 'monospace' : null,
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(Address addr) {
    if (addr.id == null) return;
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColor.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColor.borderFaint),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                ),
                child: const Icon(
                  Icons.delete_rounded,
                  color: Colors.redAccent,
                  size: 28,
                ),
              ),
              VS(16),
              Text(
                'Delete Address',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textWhite,
                ),
              ),
              VS(12),
              Text(
                'Are you sure you want to delete this address? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                  height: 1.5,
                ),
              ),
              VS(24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ),
                  ),
                  HS(12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.deleteAddress(addr.id!);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddressSheet(BuildContext context, {Address? existing}) {
    final addrCtrl = TextEditingController(text: existing?.address ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final distCtrl = TextEditingController(text: existing?.district ?? '');
    final stateCtrl = TextEditingController(text: existing?.state ?? '');
    final pinCtrl = TextEditingController(text: existing?.pincode ?? '');
    final isDefault = (existing?.isDefault ?? false).obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
        ),
        decoration: BoxDecoration(
          color: AppColor.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: AppColor.borderFaint),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColor.textGrey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              VS(16),
              Row(
                children: [
                  Text(
                    existing == null ? "Add Address" : "Edit Address",
                    style: AppText.h3.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.close_rounded, color: AppColor.textGrey),
                    onPressed: () => Navigator.pop(sheetCtx),
                  ),
                ],
              ),
              VS(14),
              CustomTextField(
                title: "Street Address / Landmark",
                controller: addrCtrl,
                hintText: "e.g. 23/234, Soft Link Road",
                maxLines: 2,
                keyboardType: TextInputType.streetAddress,
              ),
              VS(14),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      title: "City",
                      controller: cityCtrl,
                      hintText: "City",
                    ),
                  ),
                  HS(12),
                  Expanded(
                    child: CustomTextField(
                      title: "District (Optional)",
                      controller: distCtrl,
                      hintText: "District",
                    ),
                  ),
                ],
              ),
              VS(14),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      title: "State",
                      controller: stateCtrl,
                      hintText: "State",
                    ),
                  ),
                  HS(12),
                  Expanded(
                    child: CustomTextField(
                      title: "Pincode",
                      controller: pinCtrl,
                      hintText: "6-digit pincode",
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                  ),
                ],
              ),
              VS(10),
              Obx(() => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColor.primary,
                    value: isDefault.value,
                    onChanged: (v) => isDefault.value = v ?? false,
                    title: Text("Set as default address", style: AppText.bodySm),
                  )),
              VS(12),
              Obx(() => PrimaryBtnWidget(
                    name: controller.isSaving.value
                        ? "Saving..."
                        : (existing == null ? "Save Address" : "Update Address"),
                    onTap: () async {
                      if (addrCtrl.text.trim().isEmpty ||
                          cityCtrl.text.trim().isEmpty ||
                          stateCtrl.text.trim().isEmpty ||
                          pinCtrl.text.trim().isEmpty) {
                        Get.snackbar(
                          'Missing Fields',
                          'Please fill address, city, state, and pincode.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      final ok = await controller.saveAddress(
                        id: existing?.id,
                        address: addrCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        district: distCtrl.text.trim().isEmpty
                            ? null
                            : distCtrl.text.trim(),
                        state: stateCtrl.text.trim(),
                        pincode: pinCtrl.text.trim(),
                        isDefault: isDefault.value,
                      );
                      if (ok && sheetCtx.mounted) Navigator.pop(sheetCtx);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
