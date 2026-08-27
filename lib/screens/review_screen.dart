import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../theme.dart';
import '../widgets/rating_stars.dart';

class ReviewScreen extends StatefulWidget {
  final ShopDetail shop;

  const ReviewScreen({super.key, required this.shop});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _controller = TextEditingController();
  int _rating = 5;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final comment = _controller.text.trim();
    if (comment.length < 3) {
      setState(() => _error = AppLocalizations.of(context).reviewTooShort);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Repository.instance.submitReview(
        shopId: widget.shop.id,
        rating: _rating,
        comment: comment,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _error = localizedError(AppLocalizations.of(context), e));
    } catch (_) {
      setState(() => _error = AppLocalizations.of(context).serverUnreachable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.writeReviewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(widget.shop.name, style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            l.reviewGateNote,
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          RatingInput(value: _rating, onChanged: (v) => setState(() => _rating = v)),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            maxLines: 5,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l.reviewHint,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: text.bodyMedium?.copyWith(color: Palette.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: Palette.gold,
              foregroundColor: Palette.charcoal,
            ),
            child: Text(_busy ? l.submitting : l.submitReview),
          ),
        ],
      ),
    );
  }
}
