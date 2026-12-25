class ValueNotifier<T> { T value; ValueNotifier(this.value); void addListener(void Function() f) {} void removeListener(void Function() f) {} }
class _Loc { String get languageCode => 'es'; }
class _Disp { _Loc get locale => _Loc(); }
class _Bind { _Disp get platformDispatcher => _Disp(); }
class WidgetsBinding { static final _Bind instance = _Bind(); }
class Color { final int value; const Color(this.value); int toARGB32() => value; }
