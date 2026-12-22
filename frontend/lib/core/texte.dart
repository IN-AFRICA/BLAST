final _formeEmail = RegExp(r'^[^\s@,;]+@[^\s@,;]+\.[^\s@,;]+$');

/// Contrôle de forme seulement : le serveur garde le dernier mot.
bool emailValide(String texte) => _formeEmail.hasMatch(texte);

const _accents = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i',
  'ô': 'o',
  'ö': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
};

/// Minuscules sans accents, pour comparer : « helene » trouve « Hélène ».
String simplifier(String texte) => texte
    .trim()
    .toLowerCase()
    .split('')
    .map((lettre) => _accents[lettre] ?? lettre)
    .join();
