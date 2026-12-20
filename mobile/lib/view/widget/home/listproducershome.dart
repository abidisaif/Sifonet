import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sifonet/controller/home_controller.dart';
import 'package:sifonet/core/constant/color.dart';
import 'package:sifonet/core/constant/routes.dart';
import 'package:sifonet/data/model/producersmodel.dart';
import 'package:sifonet/linkapi.dart';

class ListProducersHome extends GetView<HomeControllerImp> {
  const ListProducersHome({super.key});

  bool _isArabic() {
    return Get.locale?.languageCode == 'ar';
  }

  String _textOrFallback(String? fr, String? ar) {
    if (_isArabic()) {
      return (ar != null && ar.isNotEmpty) ? ar : (fr ?? '');
    }
    return (fr != null && fr.isNotEmpty) ? fr : (ar ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.producers.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          return _ProducerCard(
            producersModel: ProducersModel.fromJson(
              controller.producers[index],
            ),
            textOrFallback: _textOrFallback,
          );
        },
      ),
    );
  }
}

class _ProducerCard extends StatelessWidget {
  final ProducersModel producersModel;
  final String Function(String? fr, String? ar) textOrFallback;

  const _ProducerCard({
    required this.producersModel,
    required this.textOrFallback,
  });

  @override
  Widget build(BuildContext context) {
    final imageName = producersModel.producersImage;
    final imageUrl =
        (imageName != null && imageName.isNotEmpty && imageName != 'fail')
        ? "${AppLink.imagestProducers}$imageName"
        : null;

    return InkWell(
      onTap: () {
        Get.toNamed(
          AppRoute.producerdetails,
          arguments: {"producersmodel": producersModel},
        );
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageUrl == null
                        ? Container(
                            color: AppColor.thirdColor,
                            child: const Icon(Icons.store, size: 48),
                          )
                        : CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 110,
                            errorWidget: (context, error, stackTrace) {
                              return Container(
                                color: AppColor.thirdColor,
                                child: const Icon(Icons.store, size: 48),
                              );
                            },
                          ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.32),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Voir',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColor.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textOrFallback(
                      producersModel.producersName,
                      producersModel.producersNameAr,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    textOrFallback(
                      producersModel.producersDescription,
                      producersModel.producersDescriptionAr,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColor.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
