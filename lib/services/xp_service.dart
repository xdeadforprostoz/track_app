import 'package:shared_preferences/shared_preferences.dart';

int xpRequiredForLevel(int level) {
  if (level < 1) level = 1;
  return 100 + (level - 1) * 20;
}

class _XpState {
  final int level;
  final int xp;
  const _XpState(this.level, this.xp);
}

_XpState _applyXpDelta(_XpState state, int delta) {
  int level = state.level;
  int xp = state.xp + delta;

  if (xp < 0) xp = 0;

  while (xp >= xpRequiredForLevel(level)) {
    xp -= xpRequiredForLevel(level);
    level++;
  }

  return _XpState(level, xp);
}

/// Локальные ключи (чтобы Profile мог читать level/xp откуда угодно позже)
const _kLevel = 'local_level';
const _kXp = 'local_xp';

Future<_XpState> _readLocalXpState() async {
  final prefs = await SharedPreferences.getInstance();
  final level = prefs.getInt(_kLevel) ?? 1;
  final xp = prefs.getInt(_kXp) ?? 0;
  return _XpState(level, xp);
}

Future<void> _writeLocalXpState(_XpState s) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_kLevel, s.level);
  await prefs.setInt(_kXp, s.xp);
}

Future<void> addXpToCurrentUser(int delta) async {
  if (delta == 0) return;

  final current = await _readLocalXpState();
  final next = _applyXpDelta(current, delta);
  await _writeLocalXpState(next);
}

Future<void> addXpForTrackMinutes(int minutes) async {
  if (minutes <= 0) return;
  await addXpToCurrentUser(minutes * 11);
}

Future<void> unlockAchievementAndGiveXp(String achievementId) async {
  final prefs = await SharedPreferences.getInstance();

  final key = 'achv_$achievementId';
  final already = prefs.getBool(key) ?? false;
  if (already) return;

  await prefs.setBool(key, true);

  // награда XP за достижение (как у тебя было)
  await addXpToCurrentUser(50);
}

/// Если где-то нужно быстро получить текущие значения (удобно для Profile)
Future<Map<String, int>> getLocalXpAndLevel() async {
  final s = await _readLocalXpState();
  return {'level': s.level, 'xp': s.xp};
}
