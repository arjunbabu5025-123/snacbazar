import '../../Comptech.dart';

class ProfileCompletionWidget extends StatelessWidget {
  final double progress; // 0.0 to 1.0

  const ProfileCompletionWidget({
    super.key,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// LEFT : Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "profile_completion".tr,
                  style: TextStyle(
                    fontSize: 14, // ↓ smaller
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2), // ↓ spacing
                Text(
                  "profile_complete_percent".trParams({
                    "percent": percent.toString(),
                  }),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.3,
                  ),
                ),

              ],
            ),
          ),

          const SizedBox(width: 12),

          /// RIGHT : Circular Progress (smaller)
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 64, // ↓ from 90
                width: 64,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6, // ↓ thinner
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress < 0.4
                        ? Colors.red
                        : progress < 0.7
                        ? Colors.orange
                        : Colors.green,
                  ),
                ),
              ),
              Text(
                "$percent%",
                style: const TextStyle(
                  fontSize: 14, // ↓ smaller
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );

  }
}
