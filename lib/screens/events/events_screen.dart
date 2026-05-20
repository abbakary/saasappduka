import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../providers/event_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../models/event.dart' as model;

class EventsScreen extends StatefulWidget {
  final bool openCreate;
  const EventsScreen({super.key, this.openCreate = false});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<EventProvider>().fetchEvents();
      if (widget.openCreate) {
        _openEventForm(context, isEdit: false);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().user?.role ?? 'cashier';
    final isAdmin = role == 'admin' || role == 'super_admin';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Matukio (Events)'),
        actions: [
          IconButton(
            onPressed: () => context.read<EventProvider>().fetchEvents(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          if (isAdmin)
            IconButton(
              onPressed: () => _openEventForm(context, isEdit: false),
              icon: const Icon(Icons.add_circle_outline_rounded),
              tooltip: 'Ongeza tukio',
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: AppTheme.cardDecoration,
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Tafuta tukio...',
                  prefixIcon: Icon(Icons.search_rounded),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<EventProvider>(
              builder: (context, ev, _) {
                if (ev.isLoading && ev.events.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.primaryColor),
                  );
                }

                final q = _search.text.trim().toLowerCase();
                final list = ev.events.where((e) {
                  if (q.isEmpty) return true;
                  return e.title.toLowerCase().contains(q) ||
                      (e.description ?? '').toLowerCase().contains(q);
                }).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'Hakuna matukio.',
                      style: TextStyle(color: AppTheme.onSurfaceSubtle),
                    ),
                  );
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _eventTile(context, list[index], index, isAdmin),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventTile(BuildContext context, model.Event e, int index, bool isAdmin) {
    final date = DateFormat('dd MMM yyyy • HH:mm').format(e.startDate);
    final gradient = e.isPrivate
        ? const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF2563EB)])
        : const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF06B6D4)]);

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openDetails(context, e, isAdmin),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    e.isPrivate ? Icons.lock_rounded : Icons.public_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        date,
                        style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
                      ),
                      if ((e.description ?? '').isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          e.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 40).ms).slideX(begin: 0.08);
  }

  void _openDetails(BuildContext context, model.Event e, bool isAdmin) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.72,
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  )
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Chip(
                    label: Text(e.visibility.toUpperCase()),
                    avatar: Icon(e.isPrivate ? Icons.lock_rounded : Icons.public_rounded, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    DateFormat('dd MMM yyyy • HH:mm').format(e.startDate),
                    style: TextStyle(color: AppTheme.onSurfaceSubtle),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                (e.description ?? '').isEmpty ? 'Hakuna maelezo.' : e.description!,
                style: const TextStyle(color: AppTheme.onSurfaceSubtle, height: 1.4),
              ),
              const Spacer(),
              if (isAdmin)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _openEventForm(context, isEdit: true, existing: e);
                        },
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('HARIRI'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final ok = await context.read<EventProvider>().deleteEvent(e.id);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ok ? 'Imefutwa' : (context.read<EventProvider>().error ?? 'Imeshindikana')),
                            ),
                          );
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('FUTA'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEventForm(BuildContext context, {required bool isEdit, model.Event? existing}) {
    final title = TextEditingController(text: existing?.title ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    DateTime start = existing?.startDate ?? DateTime.now();
    bool isPrivate = existing?.isPrivate ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEdit ? 'Hariri Tukio' : 'Ongeza Tukio',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Kichwa (Title)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: desc,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Maelezo (Description)'),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: AppTheme.cardDecoration,
                  child: ListTile(
                    leading: const Icon(Icons.calendar_month_rounded, color: AppTheme.primaryColor),
                    title: Text(DateFormat('dd MMM yyyy • HH:mm').format(start)),
                    subtitle: const Text('Muda wa kuanza (Start)'),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        initialDate: start,
                      );
                      if (d == null) return;
                      final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
                      if (t == null) return;
                      setState(() {
                        start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                      });
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: AppTheme.cardDecoration,
                  child: SwitchListTile(
                    value: isPrivate,
                    onChanged: (v) => setState(() => isPrivate = v),
                    title: const Text('Private (Admin tu)'),
                    subtitle: const Text('Ikiwa private: itaonekana kwa admin pekee'),
                  ),
                ),
                const Spacer(),
                Consumer<EventProvider>(
                  builder: (context, ev, _) => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: ev.isLoading
                          ? null
                          : () async {
                              final t = title.text.trim();
                              if (t.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Weka kichwa kwanza')),
                                );
                                return;
                              }

                              final payload = {
                                'title': t,
                                'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
                                'start_date': start.toUtc().toIso8601String(),
                                'visibility': isPrivate ? 'private' : 'public',
                              };

                              bool ok;
                              if (isEdit && existing != null) {
                                ok = await context.read<EventProvider>().updateEvent(existing.id, payload);
                              } else {
                                final evObj = model.Event(
                                  id: '',
                                  companyId: '',
                                  title: t,
                                  description: desc.text.trim().isEmpty ? null : desc.text.trim(),
                                  startDate: start,
                                  visibility: isPrivate ? 'private' : 'public',
                                );
                                ok = await context.read<EventProvider>().createEvent(evObj);
                              }
                              if (!context.mounted) return;
                              if (ok) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Imehifadhiwa')),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(ev.error ?? 'Imeshindikana')),
                                );
                              }
                            },
                      child: Text(ev.isLoading ? 'Inahifadhi...' : 'HIFADHI'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

