import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/download_item.dart';
import '../providers/video_provider.dart';

/// Download queue interface for managing active downloads
class DownloadQueueWidget extends ConsumerWidget {
  const DownloadQueueWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadQueue = ref.watch(downloadQueueProvider);
    
    if (downloadQueue.isEmpty) {
      return _buildEmptyState(context);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.download_outlined,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Download Queue',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${downloadQueue.length} active',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: downloadQueue.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final downloadItem = downloadQueue[index];
              return DownloadItemCard(downloadItem: downloadItem);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.download_done_outlined,
            size: 64,
            color: Theme.of(context).dividerColor,
          ),
          const SizedBox(height: 16),
          Text(
            'No active downloads',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).dividerColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your downloads will appear here',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).dividerColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual download item card
class DownloadItemCard extends ConsumerWidget {
  final DownloadItem downloadItem;

  const DownloadItemCard({
    super.key,
    required this.downloadItem,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBorderColor(context),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and status
          Row(
            children: [
              // Thumbnail or platform icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          downloadItem.videoInfo.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.video_library,
                              color: Theme.of(context).primaryColor,
                            );
                          },
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              
              // Video info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      downloadItem.videoInfo.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildStatusChip(context),
                        const SizedBox(width: 8),
                        Text(
                          downloadItem.selectedQuality.label,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Action button
              _buildActionButton(context, ref),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress bar
          _buildProgressBar(context),
          
          const SizedBox(height: 8),
          
          // Progress details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getProgressText(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                _getSpeedText(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getBorderColor(BuildContext context) {
    switch (downloadItem.status) {
      case DownloadStatus.completed:
        return Colors.green;
      case DownloadStatus.failed:
        return Colors.red;
      case DownloadStatus.cancelled:
        return Colors.orange;
      default:
        return Theme.of(context).dividerColor;
    }
  }

  Widget _buildStatusChip(BuildContext context) {
    Color chipColor;
    String statusText;
    
    switch (downloadItem.status) {
      case DownloadStatus.pending:
        chipColor = Colors.orange;
        statusText = 'Pending';
        break;
      case DownloadStatus.downloading:
        chipColor = Colors.blue;
        statusText = 'Downloading';
        break;
      case DownloadStatus.processing:
        chipColor = Colors.purple;
        statusText = 'Processing';
        break;
      case DownloadStatus.paused:
        chipColor = Colors.grey;
        statusText = 'Paused';
        break;
      case DownloadStatus.completed:
        chipColor = Colors.green;
        statusText = 'Completed';
        break;
      case DownloadStatus.failed:
        chipColor = Colors.red;
        statusText = 'Failed';
        break;
      case DownloadStatus.cancelled:
        chipColor = Colors.orange;
        statusText = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: chipColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, WidgetRef ref) {
    switch (downloadItem.status) {
      case DownloadStatus.downloading:
      case DownloadStatus.processing:
        return IconButton(
          onPressed: () {
            ref.read(downloadQueueProvider.notifier).cancelDownload(downloadItem.id);
          },
          icon: const Icon(Icons.stop),
          tooltip: 'Cancel Download',
          color: Colors.red,
        );
      case DownloadStatus.completed:
        return IconButton(
          onPressed: () {
            // TODO: Open file or share
          },
          icon: const Icon(Icons.share),
          tooltip: 'Share',
          color: Theme.of(context).primaryColor,
        );
      case DownloadStatus.failed:
        return IconButton(
          onPressed: () {
            // TODO: Retry download
          },
          icon: const Icon(Icons.refresh),
          tooltip: 'Retry',
          color: Theme.of(context).primaryColor,
        );
      default:
        return const SizedBox(width: 48);
    }
  }

  Widget _buildProgressBar(BuildContext context) {
    final progress = downloadItem.progress;
    
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: _getProgressColor(context),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Color _getProgressColor(BuildContext context) {
    switch (downloadItem.status) {
      case DownloadStatus.completed:
        return Colors.green;
      case DownloadStatus.failed:
        return Colors.red;
      case DownloadStatus.cancelled:
        return Colors.orange;
      default:
        return Theme.of(context).primaryColor;
    }
  }

  String _getProgressText() {
    final progress = (downloadItem.progress * 100).toInt();
    
    switch (downloadItem.status) {
      case DownloadStatus.pending:
        return 'Waiting to start...';
      case DownloadStatus.downloading:
        return '$progress% downloaded';
      case DownloadStatus.processing:
        return 'Processing video...';
      case DownloadStatus.paused:
        return 'Download paused';
      case DownloadStatus.completed:
        return 'Download complete';
      case DownloadStatus.failed:
        return downloadItem.errorMessage ?? 'Download failed';
      case DownloadStatus.cancelled:
        return 'Download cancelled';
    }
  }

  String _getSpeedText() {
    if (downloadItem.downloadSpeed <= 0) {
      return '';
    }
    
    final speed = downloadItem.downloadSpeed;
    if (speed < 1024) {
      return '${speed.toStringAsFixed(0)} B/s';
    } else if (speed < 1024 * 1024) {
      return '${(speed / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${(speed / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
  }
}
