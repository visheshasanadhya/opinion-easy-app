import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/address_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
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
      appBar: CustomAppBar(
        title: "My Addresses",
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: AppColor.primary),
            onPressed: () => _showAddressSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text("Add Address"),
        onPressed: () => _showAddressSheet(context),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.addresses.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.addresses.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_off_rounded,
                      size: 52, color: AppColor.textGrey),
                  VS(12),
                  Text(
                    "No addresses saved yet",
                    style: AppText.h3.copyWith(fontWeight: FontWeight.w700),
                  ),
                  VS(6),
                  Text(
                    "Tap Add Address to save your delivery or profile address.",
                    style: AppText.captionSm,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchAddresses,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: controller.addresses.length,
            separatorBuilder: (_, __) => VS(12),
            itemBuilder: (context, index) {
              final addr = controller.addresses[index];
              return _addressCard(context, addr);
            },
          ),
        );
      }),
    );
  }

  Widget _addressCard(BuildContext context, Address addr) {
    final parts = [
      if ((addr.city ?? '').isNotEmpty) addr.city!,
      if ((addr.district ?? '').isNotEmpty) addr.district!,
      if ((addr.state ?? '').isNotEmpty) addr.state!,
    ].join(', ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: addr.isDefault
              ? AppColor.primary.withValues(alpha: 0.6)
              : Theme.of(context).dividerColor.withValues(alpha: 0.16),
          width: addr.isDefault ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                addr.isDefault
                    ? Icons.location_on_rounded
                    : Icons.location_on_outlined,
                color: addr.isDefault ? AppColor.primary : AppColor.textGrey,
                size: 20,
              ),
              HS(8),
              Expanded(
                child: Text(
                  addr.address ?? '',
                  style: AppText.body.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (addr.isDefault)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColor.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "Default",
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primary,
                    ),
                  ),
                ),
            ],
          ),
          if (parts.isNotEmpty || (addr.pincode ?? '').isNotEmpty) ...[
            VS(6),
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Text(
                [parts, if ((addr.pincode ?? '').isNotEmpty) addr.pincode!]
                    .where((e) => e.isNotEmpty)
                    .join(' - '),
                style: AppText.captionSm,
              ),
            ),
          ],
          VS(10),
          Divider(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.12),
            height: 1,
          ),
          VS(6),
          Row(
            children: [
              if (!addr.isDefault)
                TextButton.icon(
                  onPressed: () {
                    if (addr.id != null) controller.setDefault(addr.id!);
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                  label: const Text("Set Default", style: TextStyle(fontSize: 12)),
                ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showAddressSheet(context, existing: addr),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text("Edit", style: TextStyle(fontSize: 12)),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
                onPressed: () => _confirmDelete(addr),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text("Delete", style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Address addr) {
    if (addr.id == null) return;
    Get.dialog(
      AlertDialog(
        title: const Text("Delete Address"),
        content: const Text("Are you sure you want to delete this address?"),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Get.back();
              controller.deleteAddress(addr.id!);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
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

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(
            20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        decoration: BoxDecoration(
          color: AppColor.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                    color: AppColor.textGrey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              VS(14),
              Text(
                existing == null ? "Add New Address" : "Edit Address",
                style: AppText.h3.copyWith(fontWeight: FontWeight.w800),
              ),
              VS(14),
              _field(addrCtrl, "Street Address / Landmark"),
              VS(10),
              Row(
                children: [
                  Expanded(child: _field(cityCtrl, "City")),
                  HS(10),
                  Expanded(child: _field(distCtrl, "District (Optional)")),
                ],
              ),
              VS(10),
              Row(
                children: [
                  Expanded(child: _field(stateCtrl, "State")),
                  HS(10),
                  Expanded(
                    child: _field(pinCtrl, "Pincode",
                        keyboardType: TextInputType.number),
                  ),
                ],
              ),
              VS(8),
              Obx(() => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColor.primary,
                    value: isDefault.value,
                    onChanged: (v) => isDefault.value = v ?? false,
                    title: Text("Set as default address", style: AppText.bodySm),
                  )),
              VS(10),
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
                      if (ok) Get.back();
                    },
                  )),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _field(TextEditingController ctrl, String label,
      {TextInputType? keyboardType}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColor.cardAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
