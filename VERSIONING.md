# App Versioning Guide

## Formato Versione

Nel file `pubspec.yaml`, la versione segue il formato:

```yaml
version: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

Esempio: `1.5.7+23`

- `1.5.7` = **Version Name** (visibile agli utenti negli store)
- `23` = **Version Code/Build Number** (numero interno per gli store)

## Regole Fondamentali

### ⚠️ REGOLA CRITICA: Il Build Number NON può MAI diminuire

Il numero dopo il `+` (Build Number) **DEVE SEMPRE AUMENTARE** ad ogni deploy:

```yaml
# ❌ SBAGLIATO - Causa errore "Version code already used"
version: 1.5.6+22  # Attuale in produzione
version: 1.5.7+1   # ERRORE! 1 < 22

# ✅ CORRETTO
version: 1.5.6+22  # Attuale in produzione
version: 1.5.7+23  # OK! 23 > 22
```

### Come Incrementare il Build Number

**Prima di fare QUALSIASI commit che modifica `pubspec.yaml`:**

1. Controlla l'ultima versione in produzione:
   - **Google Play Console**: Apri la console → Vai su "Release" → Guarda "Version code"
   - **App Store Connect**: Apri la dashboard → Vai su "App Information" → Guarda "Build number"
   - **Sul tuo smartphone**: Impostazioni → Info app → Versione

2. Incrementa SEMPRE di almeno +1 rispetto all'ultimo Build Number in produzione

3. Se non sei sicuro, usa un numero più alto (es. +5, +10) per stare sicuro

## Quando Incrementare la Versione

### Build Number (+N)
Incrementa **SEMPRE** quando:
- Fai un deploy su Play Store (internal/alpha/beta/production)
- Fai un deploy su App Store Connect (TestFlight o produzione)
- Crei un nuovo build anche solo per testing interno

### Version Name (MAJOR.MINOR.PATCH)
Usa il **Semantic Versioning**:

- **MAJOR** (1.x.x): Breaking changes, refactoring completo
  - Esempio: `1.5.7` → `2.0.0`

- **MINOR** (x.5.x): Nuove funzionalità, aggiunta feature
  - Esempio: `1.5.7` → `1.6.0`

- **PATCH** (x.x.7): Bug fix, piccole modifiche
  - Esempio: `1.5.7` → `1.5.8`

## Workflow Consigliato per il Team

### Scenario 1: Sviluppo su Branch Separato

```bash
# Prima di iniziare a lavorare
git checkout main
git pull origin main

# Controlla la versione attuale
grep "version:" pubspec.yaml
# Output: version: 1.5.7+23

# Crea il tuo branch
git checkout -b feature/my-feature

# LAVORA NORMALMENTE, NON TOCCARE LA VERSIONE

# Quando hai finito, prima del merge
git checkout main
git pull origin main

# Controlla di nuovo la versione (potrebbe essere cambiata!)
grep "version:" pubspec.yaml
# Output: version: 1.5.7+24  (è cambiata!)

# Fai merge del tuo branch
git merge feature/my-feature

# Se hai conflitti su pubspec.yaml, TIENI SEMPRE il Build Number PIÙ ALTO
```

### Scenario 2: Deploy in Produzione

```bash
# 1. Assicurati di essere su main aggiornato
git checkout main
git pull origin main

# 2. Incrementa la versione
# Se è un bug fix:
version: 1.5.7+23 → 1.5.8+24

# Se è una nuova feature:
version: 1.5.7+23 → 1.6.0+24

# 3. Commit e push
git add pubspec.yaml
git commit -m "chore: bump version to 1.5.8+24 for release"
git push origin main

# 4. Il workflow GitHub Actions farà il deploy automaticamente
```

### Scenario 3: Risoluzione Conflitti su pubspec.yaml

Quando hai conflitti sul file `pubspec.yaml` durante un merge:

```yaml
# ❌ NON FARE QUESTO
<<<<<<< HEAD
version: 1.5.7+25
=======
version: 1.6.0+23
>>>>>>> feature/my-branch

# ✅ FAI QUESTO - Prendi la version name più alta E il build number più alto
version: 1.6.0+26  # Version name: 1.6.0, Build: max(25,23)+1 = 26
```

## Checklist Prima di Pushare su Main

- [ ] Ho controllato la versione attuale in produzione?
- [ ] Il mio Build Number è MAGGIORE di quello in produzione?
- [ ] Ho fatto `git pull origin main` prima di modificare la versione?
- [ ] Ho testato il build localmente? (`flutter build apk --release`)
- [ ] Ho controllato che non ci siano altri PR aperti che modificano la versione?

## Comandi Utili

```bash
# Vedere la versione attuale
grep "version:" pubspec.yaml

# Vedere l'ultimo commit che ha modificato la versione
git log --oneline -- pubspec.yaml | head -5

# Vedere quale versione è in produzione su GitHub
gh release list | head -5

# Controllare i tag
git tag --sort=-v:refname | head -10
```

## Errori Comuni e Soluzioni

### Errore: "Version code X has already been used"

**Causa**: Hai usato un Build Number già presente in produzione

**Soluzione**:
```bash
# 1. Controlla la versione in produzione (es. 1.5.7+23)
# 2. Modifica pubspec.yaml con un numero più alto
version: 1.5.7+24  # o superiore

# 3. Commit e push
git add pubspec.yaml
git commit --amend --no-edit  # Se è l'ultimo commit
git push --force-with-lease origin main
```

### Errore: Ho fatto merge e la versione è scesa

**Soluzione**:
```bash
# 1. Modifica pubspec.yaml con la versione corretta
version: 1.5.7+25  # Usa il numero più alto disponibile

# 2. Commit
git add pubspec.yaml
git commit -m "fix: restore correct build number after merge"
git push origin main
```

## Sincronizzazione Android e iOS

**IMPORTANTE**: Android e iOS condividono lo stesso Build Number dal file `pubspec.yaml`:

- **Android**: `versionCode` viene generato da `FLUTTER_BUILD_NUMBER`
- **iOS**: `CFBundleVersion` viene generato da `FLUTTER_BUILD_NUMBER`

Quindi modificando `pubspec.yaml` aggiorni **entrambe** le piattaforme contemporaneamente.

## Tag Git (Opzionale)

Quando rilasci in produzione, puoi creare un tag:

```bash
git tag -a v1.5.7+23 -m "Release v1.5.7 build 23"
git push origin v1.5.7+23
```

Questo triggerà automaticamente i workflow di deploy se configurato.

## Domande Frequenti

**Q: Posso saltare dei numeri nel Build Number?**
A: Sì! Non c'è problema ad andare da +23 a +30. L'importante è che sia sempre crescente.

**Q: Ho deployato su TestFlight ma non su Play Store. Devo incrementare il Build Number?**
A: Sì, perché iOS ha "consumato" quel numero. Il prossimo deve essere più alto.

**Q: Sto lavorando su un branch. Devo cambiare la versione?**
A: No! Cambia la versione SOLO quando fai merge su `main` e sei pronto per il deploy.

**Q: Due persone hanno incrementato la versione contemporaneamente. Che faccio?**
A: Durante il merge, prendi il Build Number più alto e aggiungi +1.

## Strumenti di Supporto

Per evitare errori, considera di usare:

1. **Git hooks** (pre-commit) per verificare che il Build Number sia crescente
2. **Comunicazione nel team**: Usa un canale Discord/Slack dedicato per annunciare quando cambi la versione
3. **Issue/PR**: Crea sempre un issue o PR quando fai un release bump

## Riferimenti

- [Flutter Versioning Documentation](https://docs.flutter.dev/deployment/android#reviewing-the-gradle-build-configuration)
- [Semantic Versioning](https://semver.org/)
- Google Play Console: Version codes devono essere interi positivi crescenti
- App Store Connect: Build numbers devono essere stringhe crescenti (es. "23" < "24")
