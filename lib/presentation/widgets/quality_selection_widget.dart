import 'package:flutter/material.dart';
import '../../domain/entities/video_info.dart';

/// Quality selection widget for choosing video download quality
class QualitySelectionWidget extends StatelessWidget {
  final List<VideoQuality> availableQualities;
  final VideoQuality? selectedQuality;
  final Function(VideoQuality) onQualitySelected;
  final bool showDetailed;

  const QualitySelectionWidget({
    super.key,
    required this.availableQualities,
    this.selectedQuality,
    required this.onQualitySelected,
    this.showDetailed = false,
  });

  @override
  Widget build(BuildContext context) {
    if (availableQualities.isEmpty) {
      return _buildEmptyState(context);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.hd,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Select Quality',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const Spacer(),
              if (selectedQuality != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    selectedQuality!.label,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Quality options
          if (showDetailed)
            _buildDetailedQualityList(context)
          else
            _buildCompactQualityList(context),
          
          // Quality info
          if (selectedQuality != null) ...[
            const SizedBox(height: 12),
            _buildQualityInfo(context),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).dividerColor,
          ),
          const SizedBox(height: 8),
          Text(
            'No quality options available',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).dividerColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactQualityList(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: availableQualities.length,
        itemBuilder: (context, index) {
          final quality = availableQualities[index];
          final isSelected = selectedQuality == quality;
          
          return GestureDetector(
            onTap: () => onQualitySelected(quality),
            child: Container(
              width: 100,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected 
                    ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                    : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected 
                      ? Theme.of(context).primaryColor 
                      : Theme.of(context).dividerColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    quality.label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected 
                          ? Theme.of(context).primaryColor 
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quality.fileSizeFormatted,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  if (quality.isHd) ...[
                    const SizedBox(height: 2),
                    _buildQualityBadge('HD', Colors.amber),
                  ],
                  if (quality.isFullHd) ...[
                    const SizedBox(height: 2),
                    _buildQualityBadge('FHD', Colors.green),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailedQualityList(BuildContext context) {
    return Column(
      children: availableQualities.map((quality) {
        final isSelected = selectedQuality == quality;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: RadioListTile<VideoQuality>(
            value: quality,
            groupValue: selectedQuality,
            onChanged: (value) {
              if (value != null) onQualitySelected(value);
            },
            title: Row(
              children: [
                Text(
                  quality.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                if (quality.isHd) _buildQualityBadge('HD', Colors.amber),
                if (quality.isFullHd) _buildQualityBadge('FHD', Colors.green),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${quality.width}x${quality.height} • ${quality.format.toUpperCase()}'),
                Text('Size: ${quality.fileSizeFormatted} • Bitrate: ${quality.bitrate} kbps'),
              ],
            ),
            controlAffinity: ListTileControlAffinity.trailing,
            activeColor: Theme.of(context).primaryColor,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: isSelected 
                    ? Theme.of(context).primaryColor 
                    : Theme.of(context).dividerColor.withValues(alpha: 0.3),
                width: isSelected ? 2 : 1,
              ),
            ),
            tileColor: isSelected 
                ? Theme.of(context).primaryColor.withValues(alpha: 0.05)
                : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQualityBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildQualityInfo(BuildContext context) {
    if (selectedQuality == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selected Quality Details',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  context,
                  'Resolution',
                  '${selectedQuality!.width}x${selectedQuality!.height}',
                ),
              ),
              Expanded(
                child: _buildInfoRow(
                  context,
                  'Format',
                  selectedQuality!.format.toUpperCase(),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 4),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  context,
                  'File Size',
                  selectedQuality!.fileSizeFormatted,
                ),
              ),
              Expanded(
                child: _buildInfoRow(
                  context,
                  'Bitrate',
                  '${selectedQuality!.bitrate} kbps',
                ),
              ),
            ],
          ),
          
          // Quality recommendations
          if (selectedQuality!.isFullHd) ...[
            const SizedBox(height: 8),
            _buildRecommendationChip(
              context,
              'Excellent quality • Large file size',
              Colors.green,
            ),
          ] else if (selectedQuality!.isHd) ...[
            const SizedBox(height: 8),
            _buildRecommendationChip(
              context,
              'Good quality • Moderate file size',
              Colors.blue,
            ),
          ] else ...[
            const SizedBox(height: 8),
            _buildRecommendationChip(
              context,
              'Basic quality • Small file size',
              Colors.orange,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationChip(BuildContext context, String text, Color color) {
    return Row(
      children: [
        Icon(
          Icons.info_outline,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Quality selection dialog for modal display
class QualitySelectionDialog extends StatelessWidget {
  final List<VideoQuality> availableQualities;
  final VideoQuality? selectedQuality;
  final Function(VideoQuality) onQualitySelected;

  const QualitySelectionDialog({
    super.key,
    required this.availableQualities,
    this.selectedQuality,
    required this.onQualitySelected,
  });

  static Future<VideoQuality?> show(
    BuildContext context, {
    required List<VideoQuality> availableQualities,
    VideoQuality? selectedQuality,
  }) {
    return showDialog<VideoQuality>(
      context: context,
      builder: (context) => QualitySelectionDialog(
        availableQualities: availableQualities,
        selectedQuality: selectedQuality,
        onQualitySelected: (quality) {
          Navigator.of(context).pop(quality);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Video Quality'),
      content: SizedBox(
        width: double.maxFinite,
        child: QualitySelectionWidget(
          availableQualities: availableQualities,
          selectedQuality: selectedQuality,
          onQualitySelected: onQualitySelected,
          showDetailed: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
