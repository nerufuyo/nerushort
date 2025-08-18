import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/beta_testing_service.dart';

/// Widget for collecting beta testing feedback
class BetaFeedbackWidget extends ConsumerStatefulWidget {
  final bool enabled;
  final Function(BetaFeedback)? onFeedbackSubmitted;

  const BetaFeedbackWidget({
    super.key,
    this.enabled = false,
    this.onFeedbackSubmitted,
  });

  @override
  ConsumerState<BetaFeedbackWidget> createState() => _BetaFeedbackWidgetState();
}

class _BetaFeedbackWidgetState extends ConsumerState<BetaFeedbackWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isExpanded = false;
  bool _isSubmitting = false;

  final _feedbackController = TextEditingController();
  FeedbackCategory _selectedCategory = FeedbackCategory.general;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    return Positioned(
      right: 16,
      bottom: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_isExpanded) _buildFeedbackForm(),
          const SizedBox(height: 16),
          _buildFeedbackButton(),
        ],
      ),
    );
  }

  Widget _buildFeedbackButton() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FloatingActionButton(
        onPressed: _toggleFeedbackForm,
        backgroundColor: Theme.of(context).primaryColor,
        child: Icon(
          _isExpanded ? Icons.close : Icons.feedback,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFeedbackForm() {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bug_report, color: Colors.orange),
              const SizedBox(width: 8),
              Text(
                'Beta Feedback',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCategorySelector(),
          const SizedBox(height: 16),
          _buildFeedbackInput(),
          const SizedBox(height: 16),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<FeedbackCategory>(
              value: _selectedCategory,
              isExpanded: true,
              items: FeedbackCategory.values.map((category) {
                return DropdownMenuItem<FeedbackCategory>(
                  value: category,
                  child: Row(
                    children: [
                      Icon(_getCategoryIcon(category), size: 20),
                      const SizedBox(width: 8),
                      Text(category.displayName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (FeedbackCategory? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Feedback',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _feedbackController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: _getHintText(_selectedCategory),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitFeedback,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text('Submit Feedback'),
      ),
    );
  }

  IconData _getCategoryIcon(FeedbackCategory category) {
    switch (category) {
      case FeedbackCategory.bug:
        return Icons.bug_report;
      case FeedbackCategory.feature:
        return Icons.lightbulb_outline;
      case FeedbackCategory.performance:
        return Icons.speed;
      case FeedbackCategory.ui:
        return Icons.design_services;
      case FeedbackCategory.general:
        return Icons.chat_bubble_outline;
    }
  }

  String _getHintText(FeedbackCategory category) {
    switch (category) {
      case FeedbackCategory.bug:
        return 'Describe the bug you encountered. Include steps to reproduce if possible.';
      case FeedbackCategory.feature:
        return 'Describe the feature you would like to see added or improved.';
      case FeedbackCategory.performance:
        return 'Describe any performance issues you noticed (slow loading, crashes, etc.).';
      case FeedbackCategory.ui:
        return 'Share your thoughts on the user interface and experience.';
      case FeedbackCategory.general:
        return 'Share any general feedback or suggestions about the app.';
    }
  }

  void _toggleFeedbackForm() {
    setState(() {
      _isExpanded = !_isExpanded;
    });

    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
      _resetForm();
    }
  }

  void _resetForm() {
    _feedbackController.clear();
    _selectedCategory = FeedbackCategory.general;
    _isSubmitting = false;
  }

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.trim().isEmpty) {
      _showSnackBar('Please enter your feedback', isError: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final feedback = BetaFeedback(
        message: _feedbackController.text.trim(),
        category: _selectedCategory,
        timestamp: DateTime.now(),
        metadata: await _collectMetadata(),
      );

      // Submit feedback through beta testing service
      await BetaTestingService().submitFeedback(
        feedback: feedback.message,
        category: feedback.category.name,
        additionalData: feedback.metadata,
      );

      // Notify parent widget
      widget.onFeedbackSubmitted?.call(feedback);

      _showSnackBar('Thank you for your feedback!');
      _toggleFeedbackForm();
    } catch (e) {
      _showSnackBar('Failed to submit feedback. Please try again.', isError: true);
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<Map<String, dynamic>> _collectMetadata() async {
    final betaService = BetaTestingService();
    final deviceInfo = betaService.deviceInfo;

    return {
      'tester_id': betaService.testerId,
      'app_version': deviceInfo?['appVersion'],
      'platform': deviceInfo?['platform'],
      'device_model': deviceInfo?['device'] ?? deviceInfo?['model'],
      'timestamp': DateTime.now().toIso8601String(),
      'screen_route': ModalRoute.of(context)?.settings.name ?? 'unknown',
    };
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// Beta feedback data model
class BetaFeedback {
  final String message;
  final FeedbackCategory category;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  const BetaFeedback({
    required this.message,
    required this.category,
    required this.timestamp,
    required this.metadata,
  });

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'category': category.name,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }
}

/// Beta feedback floating action button for quick access
class BetaFeedbackFAB extends ConsumerWidget {
  final VoidCallback? onPressed;

  const BetaFeedbackFAB({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final betaService = BetaTestingService();
    
    if (!betaService.isBetaBuild) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.small(
      onPressed: onPressed ?? () => _showFeedbackDialog(context),
      backgroundColor: Colors.orange,
      child: const Icon(Icons.feedback, color: Colors.white),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.feedback, color: Colors.orange),
                  const SizedBox(width: 12),
                  Text(
                    'Beta Feedback',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Help us improve NeruShort by sharing your feedback, '
                'reporting bugs, or suggesting new features.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              BetaFeedbackWidget(
                enabled: true,
                onFeedbackSubmitted: (feedback) {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
