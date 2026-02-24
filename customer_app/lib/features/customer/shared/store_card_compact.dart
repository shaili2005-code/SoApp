import 'package:flutter/material.dart';
import '../../../utils/theme.dart';

class StoreCardCompact extends StatelessWidget {
  final Map<String, dynamic> store;
  final VoidCallback onTap;

  const StoreCardCompact({
    super.key,
    required this.store,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // Remove fixed width/margin here if used in Grid, but keep for list capability if needed.
        // Usually better to let parent control sizing.
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Wrap content
          children: [
            // Store Image (Height fixed or aspect ratio)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                height: 120, // Premium image height
                width: double.infinity,
                child: store['image_url'] != null
                    ? Image.network(
                        store['image_url'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                          Container(color: AppColors.surfaceLight, child: const Icon(Icons.store, color: Colors.grey)),
                      )
                    : Container(
                        color: AppColors.surfaceLight,
                        child: Icon(Icons.store, size: 40, color: AppColors.textSecondary),
                      ),
              ),
            ),
            
            // Store Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          store['name'] ?? 'Unknown Store',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Verified/Premium Badge (Optional)
                      if (store['is_featured'] == true)
                        Icon(Icons.verified, size: 16, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 6),
                  
                  // Tags/Category (Mock for now or from data)
                  Text(
                    store['category'] ?? 'General Store',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Footer: Rating, Distance, Status
                  Row(
                    children: [
                      _buildBadge(
                        icon: Icons.star_rounded,
                        text: '${store['rating'] ?? 4.5}',
                        color: AppColors.warning,
                        bgColor: AppColors.warning.withValues(alpha: 0.1),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildBadge(
                          icon: Icons.location_on_rounded,
                          text: '${store['distance_km'] ?? "2.5"} km',
                          color: AppColors.primary,
                          bgColor: AppColors.primary.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String text,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
