import 'package:flutter/material.dart';
import '../models/event.dart' as model;
import '../services/event_service.dart';

class EventProvider with ChangeNotifier {
  final EventService _service = EventService();

  bool _isLoading = false;
  String? _error;
  List<model.Event> _events = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<model.Event> get events => _events;

  Future<void> fetchEvents({String language = 'en'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _service.listEvents(language: language);
      _events = data.map((e) => model.Event.fromJson(Map<String, dynamic>.from(e))).toList();
      _events.sort((a, b) => a.startDate.compareTo(b.startDate));
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createEvent(model.Event event) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.createEvent(event.toCreatePayload());
      await fetchEvents();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateEvent(String id, Map<String, dynamic> payload) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.updateEvent(id, payload);
      await fetchEvents();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteEvent(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.deleteEvent(id);
      await fetchEvents();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

