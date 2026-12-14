import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';

class ProfileAvatar extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;

  const ProfileAvatar({
    super.key,
    this.size = 38,
    this.onTap,
  });

  ProfileController get profileController =>
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    // Responsive scaling factor based on screen width (tablets vs small phones)
    final double scaleFactor =
        screenWidth > 600 ? 1.2 : (screenWidth < 360 ? 0.9 : 1.0);
    final double responsiveSize = size * scaleFactor;
    final iconSize = responsiveSize * 0.47;

    return GestureDetector(
      onTap: onTap,
      child: Obx(() {
        final profile = profileController.profile.value;
        final hasImage =
            profile?.profilePic != null && profile!.profilePic!.isNotEmpty;

        return Container(
          height: responsiveSize,
          width: responsiveSize,
          decoration: AppDeco.circleBorder,
          child: ClipOval(
            child: hasImage
                ? CachedNetworkImage(
                    imageUrl: profile.profilePic!,
                    memCacheWidth: (responsiveSize * 2).toInt(),
                    memCacheHeight: (responsiveSize * 2).toInt(),
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColor.cardAlt),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColor.cardAlt,
                      child: Icon(Icons.person,
                          color: AppColor.textGrey, size: iconSize),
                    ),
                  )
                : Container(
                    color: AppColor.cardAlt,
                    child: Icon(Icons.person,
                        color: AppColor.textGrey, size: iconSize),
                  ),
          ),
        );
      }),
    );
  }
}
