import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/theme.dart';
import '../models/event.dart' as model;

class EventsMarquee extends StatefulWidget {
  final List<model.Event> events;
  final VoidCallback? onOpen;
  final VoidCallback? onAdd;
  final bool isAdmin;

  const EventsMarquee({
    super.key,
    required this.events,
    this.onOpen,
    this.onAdd,
    this.isAdmin = false,
  });

  @override
  State<EventsMarquee> createState() => _EventsMarqueeState();
}

class _EventsMarqueeState extends State<EventsMarquee> {
  final ScrollController _controller = ScrollController();
  Timer? _timer;
  bool _userInteracting = false;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void didUpdateWidget(covariant EventsMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.events.length != widget.events.length) {
      _restartAutoScroll();
    }
  }

  void _restartAutoScroll() {
    _timer?.cancel();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    if (widget.events.length <= 1) return;
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted || _userInteracting) return;
      if (!_controller.hasClients) return;
      final max = _controller.position.maxScrollExtent;
      final next = _controller.offset + 1.0;
      if (next >= max) {
        _controller.jumpTo(0);
      } else {
        _controller.jumpTo(next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.events.isEmpty) {
      return _empty();
    }

    final items = widget.events.take(8).toList();
    final doubled = [...items, ...items];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(Icons.event_available_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: const Text(
                  'Matukio ya Mwezi Huu',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.onOpen != null)
                TextButton(
                  onPressed: widget.onOpen,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Fungua', style: TextStyle(color: Colors.white, fontSize: 13)),
                ),
              if (widget.isAdmin && widget.onAdd != null) ...[
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: widget.onAdd,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Text('Ongeza', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        NotificationListener<UserScrollNotification>(
          onNotification: (n) {
            _userInteracting = n.direction != ScrollDirection.idle;
            return false;
          },
          child: SizedBox(
            height: 120,
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: doubled.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) => _eventCard(doubled[index]),
            ),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.12);
  }

  Widget _eventCard(model.Event e) {
    final gradient = e.isPrivate
        ? const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF2563EB)], begin: Alignment.topLeft, end: Alignment.bottomRight)
        : const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF06B6D4)], begin: Alignment.topLeft, end: Alignment.bottomRight);

    return Container(
      width: 280,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      Icon(e.isPrivate ? Icons.lock_rounded : Icons.public_rounded, size: 12, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        e.visibility.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '${e.startDate.day}/${e.startDate.month}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                e.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  height: 1.1,
                ),
              ),
            ),
            Row(
              children: [
                Icon(Icons.person_rounded, size: 12, color: Colors.white.withOpacity(0.7)),
                const SizedBox(width: 4),
                Text(
                  'By ${e.createdByName ?? 'Admin'}',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.event_busy_rounded, color: Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Hakuna matukio kwa sasa. Admin anaweza kuongeza matukio ya umma au binafsi.',
              style: TextStyle(color: Colors.white, fontSize: 12, height: 1.3),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }
}

