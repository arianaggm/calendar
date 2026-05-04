import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:http/http.dart' as http;
import '../models/cal_event.dart';

const _iosClientId =
    '470664360905-on87kge640pkhtsp9lbscmsvppa6tn5e.apps.googleusercontent.com';
const _webClientId =
    '470664360905-7l0lhntuthkdugnjv7q02v4bcd6tqvbb.apps.googleusercontent.com';

const _scopes = [
  gcal.CalendarApi.calendarReadonlyScope,
  gcal.CalendarApi.calendarEventsScope,
];

class CalendarService extends ChangeNotifier {
  final _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? _webClientId : _iosClientId,
    scopes: _scopes,
  );

  GoogleSignInAccount? _user;
  gcal.CalendarApi? _api;
  bool _loading = false;
  String? _error;

  GoogleSignInAccount? get user => _user;
  bool get isSignedIn => _user != null;
  bool get apiReady => _api != null;
  bool get loading => _loading;
  String? get error => _error;

  CalendarService() {
    _googleSignIn.onCurrentUserChanged.listen((account) async {
      _user = account;
      if (account != null) {
        await _initApi(account);
      } else {
        _api = null;
      }
      notifyListeners();
    });
    _googleSignIn.signInSilently().then((account) async {
      if (account != null) {
        _user = account;
        await _initApi(account);
        notifyListeners();
      }
    });
  }

  Future<void> signIn() async {
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      await _googleSignIn.signIn();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _user = null;
    _api = null;
    notifyListeners();
  }

  Future<void> _initApi(GoogleSignInAccount account) async {
    // On web, requestScopes first to ensure calendar access
    if (kIsWeb) {
      final granted = await _googleSignIn.requestScopes(_scopes);
      if (!granted) {
        _error = 'Calendar permissions not granted';
        notifyListeners();
        return;
      }
    }
    final auth = await account.authentication;
    final accessToken = auth.accessToken;
    print('accessToken null: ${accessToken == null}');
    if (accessToken == null) return;
    final client = _AccessTokenClient(accessToken);
    _api = gcal.CalendarApi(client);
    final now = DateTime.now();
    await fetchEventsForMonth(now.year, now.month);
    notifyListeners();
  }

  /// Fetch events for a given month from Google Calendar
  Future<List<CalEvent>> fetchEventsForMonth(int year, int month) async {
    print('Fetching events for $year-$month, api null: ${_api == null}');
    if (_api == null) return [];
    final timeMin = DateTime(year, month, 1).toUtc();
    final timeMax = DateTime(year, month + 1, 0, 23, 59).toUtc();

    try {
      final result = await _api!.events.list(
        'primary',
        timeMin: timeMin,
        timeMax: timeMax,
        singleEvents: true,
        orderBy: 'startTime',
      );
      final items = (result.items ?? []).where((e) => e.start != null).toList();
      debugPrint('fetchEventsForMonth $year-$month: ${items.length} events');
      return items.map(_toCalEvent).toList();
    } catch (e) {
      _error = 'Failed to fetch events: $e';
      notifyListeners();
      return [];
    }
  }

  /// Create a new event in Google Calendar
  Future<CalEvent?> createEvent(CalEvent event) async {
    if (_api == null) return null;
    final gcalEvent = gcal.Event(
      summary: event.title,
      start: gcal.EventDateTime(dateTime: event.start.toUtc()),
      end: gcal.EventDateTime(dateTime: event.end.toUtc()),
      description: event.note,
      colorId: _categoryToColorId(event.category),
    );
    try {
      final created = await _api!.events.insert(gcalEvent, 'primary');
      return _toCalEvent(created);
    } catch (e) {
      _error = 'Failed to create event: $e';
      notifyListeners();
      return null;
    }
  }

  /// Update an existing event
  Future<CalEvent?> updateEvent(CalEvent event) async {
    if (_api == null) return null;
    final gcalEvent = gcal.Event(
      summary: event.title,
      start: gcal.EventDateTime(dateTime: event.start.toUtc()),
      end: gcal.EventDateTime(dateTime: event.end.toUtc()),
      description: event.note,
    );
    try {
      final updated =
          await _api!.events.update(gcalEvent, 'primary', event.id);
      return _toCalEvent(updated);
    } catch (e) {
      _error = 'Failed to update event: $e';
      notifyListeners();
      return null;
    }
  }

  /// Delete an event
  Future<bool> deleteEvent(String eventId) async {
    if (_api == null) return false;
    try {
      await _api!.events.delete('primary', eventId);
      return true;
    } catch (e) {
      _error = 'Failed to delete event: $e';
      notifyListeners();
      return false;
    }
  }

  CalEvent _toCalEvent(gcal.Event e) {
    final start = e.start?.dateTime?.toLocal() ?? e.start!.date!;
    final end = e.end?.dateTime?.toLocal() ?? e.end?.date ?? start;
    return CalEvent(
      id: e.id ?? '',
      title: e.summary ?? '(sin título)',
      start: start,
      end: end,
      category: _colorIdToCategory(e.colorId),
      note: e.description,
    );
  }

  // Maps our category names to Google Calendar color IDs
  String? _categoryToColorId(String category) {
    const map = {
      'universidad': '1',  // Lavender
      'trabajo': '2',      // Sage
      'ejercicio': '4',    // Banana
      'deadline': '11',    // Tomato
      'personal': '3',     // Grape
    };
    return map[category];
  }

  String _colorIdToCategory(String? colorId) {
    const map = {
      '1': 'universidad',
      '2': 'trabajo',
      '4': 'ejercicio',
      '11': 'deadline',
      '3': 'personal',
    };
    return map[colorId] ?? 'personal';
  }
}

class _AccessTokenClient extends http.BaseClient {
  final String _token;
  final http.Client _inner = http.Client();
  _AccessTokenClient(this._token);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _inner.send(request);
  }
}
