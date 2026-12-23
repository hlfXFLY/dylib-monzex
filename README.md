# OneScript X — dylib (macOS + iOS jailbreak)

Le code SwiftUI d'origine est maintenant un **dylib injectable** qui affiche le
dashboard dans une **fenêtre flottante** par-dessus l'app hôte.

```
dylib/
├── Sources/
│   ├── OneScriptXDashboard.swift   # Vues SwiftUI (partagé macOS/iOS)
│   ├── OneScriptXLoader.swift      # Fenêtre flottante + point d'entrée @_cdecl
│   └── OneScriptXInit.m            # Constructeur → appelle onescriptx_load()
├── build_macos.sh                  # Build macOS (sur un Mac)
├── Makefile                        # Build iOS jailbreak (Theos)
├── OneScriptX.plist                # Filtre : dans quels process charger le dylib
└── README.md
```

## Comprendre le fonctionnement

1. Au chargement du dylib, le constructeur ObjC (`__attribute__((constructor))`)
   déclenche `onescriptx_load()` après 2 s (le temps que l'app démarre).
2. `OneScriptXLoader.swift` crée la fenêtre :
   - **macOS** : `NSWindow` flottante (`.floating`, tous les espaces) avec `NSHostingController`.
   - **iOS** : `UIWindow` attachée à la `UIWindowScene` de l'app, niveau `alert+1`.
3. La barre du haut du dashboard (⇄) sert de poignée pour **glisser** la fenêtre,
   le bouton ✕ la ferme.

## Build macOS (sur un Mac)

```bash
chmod +x build_macos.sh
./build_macos.sh                        # arch de la machine
ARCHS="x86_64 arm64" ./build_macos.sh   # universel
```

Chargement :

```bash
DYLD_INSERT_LIBRARIES="$PWD/libOneScriptX.dylib" /Applications/VotreApp.app/Contents/MacOS/VotreApp
```

Notes macOS :
- La cible doit être **arm64** (ou x86_64 si app Rosetta) → même arch que le dylib.
- `DYLD_INSERT_LIBRARIES` ne marche pas sur les binaires protégés par SIP
  (Safari, Finder…) → désactiver SIP ou utiliser un outil d'injection
  (`task_for_pid` : Sink, DylibInjector, `inject`…).
- L'app cible doit être signée pour autoriser le chargement (ou désactiver
  la validation de signature).

## Build iOS jailbreak (Theos)

Prérequis : [Theos](https://theos.dev) installé, puis dans `OneScriptX.plist`
mets l'ID de bundle de ton app cible.

```bash
make package FINALPACKAGE=1                              # jailbreak classique
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless # Dopamine, etc.
```

Le `.deb` généré s'installe sur l'appareil ; le dylib est injecté au lancement
de l'app listée dans le filtre.

## Personnalisation

- Taille de la fenêtre : `kDashboardSize` dans `OneScriptXLoader.swift`
  (défaut 340 × 520).
- Position de départ sur iOS : `bounds.minY + 64` dans `showDashboard`.
- Niveau de la fenêtre iOS : `windowLevel` (`alert + 1` par défaut).

## Limites

- `DYLD_INSERT_LIBRARIES` / injection = processus **non protégés** uniquement.
- Si le dylib est chargé dans un processus sans UI (daemon), la création de
  fenêtre échoue silencieusement → garde-fous avec retries (20 × 1 s),
  mais garde un **filtre précis** dans `OneScriptX.plist`.
- Nécessite iOS 16+ / macOS 13+ (`NavigationStack`).
- Compilation impossible sous Windows : il faut un Mac (macOS) ou Theos
  (macOS/Linux) pour iOS.
