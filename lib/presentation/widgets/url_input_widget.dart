import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'platform_selector.dart';

/// Enhanced URL input widget with platform detection and validation
class UrlInputWidget extends StatefulWidget {
  final String? initialUrl;
  final SupportedPlatform? selectedPlatform;
  final Function(String) onUrlChanged;
  final Function(SupportedPlatform) onPlatformDetected;
  final VoidCallback? onPasteFromClipboard;
  final VoidCallback? onClearUrl;
  final bool isLoading;

  const UrlInputWidget({
    super.key,
    this.initialUrl,
    this.selectedPlatform,
    required this.onUrlChanged,
    required this.onPlatformDetected,
    this.onPasteFromClipboard,
    this.onClearUrl,
    this.isLoading = false,
  });

  @override
  State<UrlInputWidget> createState() => _UrlInputWidgetState();
}

class _UrlInputWidgetState extends State<UrlInputWidget> {
  late TextEditingController _controller;
  String? _validationError;
  bool _hasClipboardContent = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUrl ?? '');
    _checkClipboard();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final clipboardText = clipboardData?.text?.trim() ?? '';

      if (clipboardText.isNotEmpty &&
          PlatformDetector.isValidUrl(clipboardText)) {
        if (mounted) {
          setState(() {
            _hasClipboardContent = true;
          });
        }
      }
    } catch (e) {
      // Clipboard access failed - ignore
    }
  }

  void _onUrlChanged(String value) {
    setState(() {
      _validationError = null;
    });

    // Auto-detect platform
    final detectedPlatform = PlatformDetector.detectPlatform(value);
    if (detectedPlatform != null &&
        detectedPlatform != widget.selectedPlatform) {
      widget.onPlatformDetected(detectedPlatform);
    }

    // Validate if platform is selected
    if (widget.selectedPlatform != null && value.isNotEmpty) {
      final error = PlatformDetector.validatePlatformUrl(
        value,
        widget.selectedPlatform!,
      );
      setState(() {
        _validationError = error;
      });
    }

    widget.onUrlChanged(value);
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final clipboardText = clipboardData?.text?.trim() ?? '';

      if (clipboardText.isNotEmpty) {
        _controller.text = clipboardText;
        _onUrlChanged(clipboardText);

        // Check clipboard again to update button state
        _checkClipboard();

        if (widget.onPasteFromClipboard != null) {
          widget.onPasteFromClipboard!();
        }
      }
    } catch (e) {
      _showErrorSnackBar('Failed to paste from clipboard');
    }
  }

  void _clearUrl() {
    _controller.clear();
    setState(() {
      _validationError = null;
    });
    widget.onUrlChanged('');

    if (widget.onClearUrl != null) {
      widget.onClearUrl!();
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and paste button
          Row(
            children: [
              Expanded(
                child: Text(
                  'Video URL',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_hasClipboardContent && _controller.text.isEmpty)
                TextButton.icon(
                  onPressed: _pasteFromClipboard,
                  icon: const Icon(Icons.content_paste, size: 18),
                  label: const Text('Paste'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // URL input field
          TextField(
            controller: _controller,
            onChanged: _onUrlChanged,
            enabled: !widget.isLoading,
            decoration: InputDecoration(
              hintText: widget.selectedPlatform != null
                  ? 'Paste ${widget.selectedPlatform!.displayName} video URL...'
                  : 'Paste video URL from any supported platform...',
              prefixIcon: widget.selectedPlatform != null
                  ? Icon(
                      widget.selectedPlatform!.icon,
                      color: widget.selectedPlatform!.color,
                    )
                  : const Icon(Icons.link),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_controller.text.isNotEmpty && !widget.isLoading)
                    IconButton(
                      onPressed: _clearUrl,
                      icon: const Icon(Icons.clear),
                      tooltip: 'Clear URL',
                    ),
                  if (widget.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _validationError != null
                      ? Colors.red
                      : Theme.of(context).dividerColor,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _validationError != null
                      ? Colors.red
                      : Theme.of(context).dividerColor,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _validationError != null
                      ? Colors.red
                      : widget.selectedPlatform?.color ??
                            Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            maxLines: 2,
          ),

          // Validation error
          if (_validationError != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _validationError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],

          // Help text
          if (_validationError == null && widget.selectedPlatform == null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Supported: YouTube, TikTok, Instagram, Reddit, Twitter/X, Facebook',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
