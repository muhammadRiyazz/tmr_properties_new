import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ShimmerLeadItem extends StatelessWidget {
  const ShimmerLeadItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Expanded(child: ShimmerBox(width: 150, height: 18, borderRadius: 8)),
              SizedBox(width: 12),
              ShimmerBox(width: 82, height: 24, borderRadius: 20),
            ],
          ),
          const SizedBox(height: 10),
          const ShimmerBox(width: 190, height: 13, borderRadius: 6),
          const SizedBox(height: 12),
          Row(
            children: const [
              ShimmerBox(width: 96, height: 24, borderRadius: 8),
              SizedBox(width: 8),
              ShimmerBox(width: 72, height: 24, borderRadius: 8),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerBox(width: 110, height: 28, borderRadius: 8),
              ShimmerBox(width: 80, height: 32, borderRadius: 10),
            ],
          ),
        ],
      ),
    );
  }
}

class ShimmerLeadList extends StatelessWidget {
  final int count;
  const ShimmerLeadList({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: count,
      itemBuilder: (context, index) => const ShimmerLeadItem(),
    );
  }
}

class ShimmerCounselorList extends StatelessWidget {
  final int count;
  const ShimmerCounselorList({super.key, this.count = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: count,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  ShimmerBox(width: 42, height: 42, borderRadius: 21),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 140, height: 16, borderRadius: 6),
                        SizedBox(height: 6),
                        ShimmerBox(width: 170, height: 12, borderRadius: 6),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  ShimmerBox(width: 72, height: 24, borderRadius: 20),
                ],
              ),
              const SizedBox(height: 14),
              const ShimmerBox(width: 220, height: 13, borderRadius: 6),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: const [
                  ShimmerBox(width: 64, height: 32, borderRadius: 8),
                  ShimmerBox(width: 64, height: 32, borderRadius: 8),
                  ShimmerBox(width: 64, height: 32, borderRadius: 8),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class ShimmerAttendanceCard extends StatelessWidget {
  const ShimmerAttendanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerBox(width: 115, height: 26, borderRadius: 20),
              ShimmerBox(width: 80, height: 24, borderRadius: 8),
            ],
          ),
          const SizedBox(height: 20),
          const ShimmerBox(width: 140, height: 34, borderRadius: 10),
          const SizedBox(height: 8),
          const ShimmerBox(width: 110, height: 12, borderRadius: 6),
          const SizedBox(height: 18),
          const ShimmerBox(width: double.infinity, height: 64, borderRadius: 12),
          const SizedBox(height: 18),
          const ShimmerBox(width: double.infinity, height: 48, borderRadius: 12),
        ],
      ),
    );
  }
}

class ShimmerChatThread extends StatelessWidget {
  const ShimmerChatThread({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      children: const [
        Align(
          alignment: Alignment.centerLeft,
          child: ShimmerBox(width: 220, height: 68, borderRadius: 16),
        ),
        SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: ShimmerBox(width: 240, height: 76, borderRadius: 16),
        ),
        SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: ShimmerBox(width: 180, height: 54, borderRadius: 16),
        ),
        SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: ShimmerBox(width: 210, height: 64, borderRadius: 16),
        ),
      ],
    );
  }
}

class ShimmerDashboard extends StatelessWidget {
  const ShimmerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              ShimmerBox(width: 44, height: 44, borderRadius: 22),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 150, height: 12, borderRadius: 6),
                    SizedBox(height: 6),
                    ShimmerBox(width: 120, height: 18, borderRadius: 6),
                  ],
                ),
              ),
              ShimmerBox(width: 38, height: 38, borderRadius: 12),
              SizedBox(width: 8),
              ShimmerBox(width: 38, height: 38, borderRadius: 12),
            ],
          ),
          const SizedBox(height: 16),
          const ShimmerBox(width: double.infinity, height: 72, borderRadius: 16),
          const SizedBox(height: 16),
          const ShimmerBox(width: double.infinity, height: 185, borderRadius: 18),
          const SizedBox(height: 18),
          Row(
            children: const [
              Expanded(child: ShimmerBox(width: double.infinity, height: 84, borderRadius: 14)),
              SizedBox(width: 10),
              Expanded(child: ShimmerBox(width: double.infinity, height: 84, borderRadius: 14)),
              SizedBox(width: 10),
              Expanded(child: ShimmerBox(width: double.infinity, height: 84, borderRadius: 14)),
            ],
          ),
          const SizedBox(height: 18),
          const ShimmerBox(width: double.infinity, height: 210, borderRadius: 16),
        ],
      ),
    );
  }
}

class ShimmerPaginationItem extends StatelessWidget {
  const ShimmerPaginationItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          ShimmerBox(width: 22, height: 22, borderRadius: 11),
          SizedBox(width: 12),
          ShimmerBox(width: 140, height: 14, borderRadius: 6),
        ],
      ),
    );
  }
}

class ShimmerLeadDetail extends StatelessWidget {
  const ShimmerLeadDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Expanded(child: ShimmerBox(width: 170, height: 22, borderRadius: 8)),
                    SizedBox(width: 12),
                    ShimmerBox(width: 80, height: 24, borderRadius: 12),
                  ],
                ),
                const SizedBox(height: 10),
                const ShimmerBox(width: 140, height: 14, borderRadius: 6),
                const SizedBox(height: 18),
                Row(
                  children: const [
                    Expanded(child: ShimmerBox(width: double.infinity, height: 42, borderRadius: 12)),
                    SizedBox(width: 12),
                    Expanded(child: ShimmerBox(width: double.infinity, height: 42, borderRadius: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: ShimmerBox(width: double.infinity, height: 38, borderRadius: 10)),
              SizedBox(width: 8),
              Expanded(child: ShimmerBox(width: double.infinity, height: 38, borderRadius: 10)),
              SizedBox(width: 8),
              Expanded(child: ShimmerBox(width: double.infinity, height: 38, borderRadius: 10)),
            ],
          ),
          const SizedBox(height: 16),
          const ShimmerLeadItem(),
          const ShimmerLeadItem(),
        ],
      ),
    );
  }
}
