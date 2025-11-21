# OSSF Scorecard Security Analysis

**Data analisi**: 2025-11-08
**Score aggregato**: 5.5 / 10

## Executive Summary

Il repository JetLagCrew Mobile ha ottenuto un punteggio medio di **5.5/10** nell'analisi OSSF Scorecard. Ci sono alcuni punti di forza significativi (nessun binario, dependabot attivo, SECURITY.md presente) ma anche aree critiche che richiedono miglioramenti immediati.

## Risultati Dettagliati

### ✅ Punti di Forza (10/10)

1. **Binary-Artifacts**: Nessun binario committato nel repository
2. **Contributors**: 4 organizzazioni contributive
3. **Dangerous-Workflow**: Nessun pattern pericoloso nei workflow
4. **Dependency-Update-Tool**: Dependabot configurato e attivo
5. **Maintained**: 30+ commit negli ultimi 90 giorni
6. **Security-Policy**: SECURITY.md presente
7. **Vulnerabilities**: Nessuna vulnerabilità nota nelle dipendenze

### ⚠️ Da Migliorare (7/10)

1. **SAST**: CodeQL configurato ma non eseguito su tutti i commit

### ❌ Problemi Critici (0/10)

1. **Token-Permissions**: Token GitHub con permessi eccessivi
2. **Branch-Protection**: Branch protection non abilitata
3. **Code-Review**: 0/23 changeset approvati tramite PR
4. **CI-Tests**: 0/2 PR verificate da CI test
5. **License**: File LICENSE mancante
6. **Pinned-Dependencies**: Dipendenze non pinnate per hash

### ℹ️ Non Applicabili

1. **CII-Best-Practices**: Badge OpenSSF non richiesto per progetti privati
2. **Fuzzing**: Non critico per app mobile Flutter
3. **Packaging**: Non applicabile (mobile app, non libreria)
4. **Signed-Releases**: Nessuna release GitHub trovata

---

## Piano di Implementazione

### 🟢 Priority 1: Quick Wins (1-2 ore)

#### 1.1 Aggiungere LICENSE File
**Impact**: 🔴 Alto (compliance legale)
**Effort**: 🟢 Basso (5 minuti)

```bash
# Aggiungere file LICENSE alla root del repository
# Opzioni consigliate:
# - MIT License (più permissivo)
# - Apache 2.0 (più esplicito su brevetti)
# - Proprietary (se codice privato)
```

**Azione**:
```bash
touch LICENSE
# Copiare il testo della licenza scelta
git add LICENSE
git commit -m "docs: add LICENSE file"
```

---

#### 1.2 Fix Token-Permissions nei Workflow
**Impact**: 🔴 Alto (sicurezza)
**Effort**: 🟢 Basso (30 minuti)

**Problema**: Alcuni workflow usano permessi eccessivi o non specificano permessi.

**Files da modificare**:
1. `.github/workflows/android.yml` ✅ GIÀ FIXATO (permissions: contents: write)
2. `.github/workflows/ios.yml` ✅ GIÀ FIXATO
3. `.github/workflows/codeql.yml` ❌ DA VERIFICARE
4. `.github/workflows/dependency-review.yml` ❌ DA VERIFICARE
5. `.github/workflows/scorecard.yml` ✅ OK (read-all con override specifici)

**Principio**: Usare il principio del **least privilege** - dare solo i permessi necessari.

**Template corretto**:
```yaml
permissions:
  contents: read  # Default - solo lettura

jobs:
  job_name:
    permissions:
      contents: write  # Solo se necessario creare release/tag
      security-events: write  # Solo per SARIF upload
      pull-requests: write  # Solo per commentare PR
```

---

#### 1.3 Abilitare Branch Protection su `main`
**Impact**: 🔴 Alto (prevenzione errori)
**Effort**: 🟡 Medio (15 minuti)

**Azioni su GitHub**:
1. Settings → Branches → Add branch protection rule
2. Pattern: `main`
3. Configurazioni consigliate:
   - ✅ Require pull request reviews before merging (almeno 1 approvazione)
   - ✅ Require status checks to pass before merging
     - CodeQL
     - Android Build & Release (jobs: build-android)
   - ✅ Require conversation resolution before merging
   - ✅ Do not allow bypassing the above settings
   - ⚠️ Allow force pushes: administrators only (per emergenze)
   - ⚠️ Allow deletions: NO

**Nota**: Questo risolve anche il problema **Code-Review** perché forza l'uso di PR.

---

### 🟡 Priority 2: Miglioramenti Strutturali (2-4 ore)

#### 2.1 Implementare CI Tests sui PR
**Impact**: 🟠 Medio-Alto (qualità codice)
**Effort**: 🟡 Medio (1 ora)

**Obiettivo**: Far girare `flutter test` su ogni PR.

**Soluzione**: Modificare `.github/workflows/android.yml` per triggare su `pull_request`:

```yaml
on:
  push:
    branches: [main]
  pull_request:  # AGGIUNGERE QUESTO
    branches: [main]
  workflow_dispatch:
    # ...

jobs:
  test:  # NUOVO JOB
    name: Run Tests
    runs-on: ubuntu-latest
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.35.7'
          channel: 'stable'
      - run: flutter pub get
      - run: flutter test
      - run: flutter analyze

  build-android:
    name: Build Android
    needs: test  # AGGIUNGERE DEPENDENCY
    # ... resto del job
```

---

#### 2.2 Pin Dependencies per Hash
**Impact**: 🟠 Medio (supply chain security)
**Effort**: 🔴 Alto (2-3 ore)

**Problema**: GitHub Actions usa versioni semantiche (`@v4`) invece di hash SHA.

**Esempio conversione**:
```yaml
# PRIMA (versione semantica)
- uses: actions/checkout@v4

# DOPO (pinnato per hash + commento versione)
- uses: actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11  # v4.1.1
```

**Tool consigliato**:
```bash
# Usare il tool `pin-github-action` per automatizzare
npm install -g pin-github-action
pin-github-action .github/workflows/*.yml
```

**NOTA**: Questo è un miglioramento incrementale. Valutare se ne vale la pena per il vostro workflow.

---

#### 2.3 Migliorare Coverage SAST (CodeQL)
**Impact**: 🟠 Medio (sicurezza)
**Effort**: 🟢 Basso (30 minuti)

**Problema**: CodeQL non gira su tutti i commit.

**Verifica stato attuale**:
```yaml
# .github/workflows/codeql.yml
on:
  push:
    branches: [main]
  pull_request:  # Verificare che sia presente
    branches: [main]
  schedule:
    - cron: '0 0 * * 1'  # Weekly scan
```

**Se manca `pull_request`**, aggiungerlo per fare scan anche sui PR.

---

### 🔵 Priority 3: Best Practices Opzionali (4+ ore)

#### 3.1 Creare Release GitHub Firmate
**Impact**: 🔵 Basso (per mobile app)
**Effort**: 🟡 Medio

**Motivazione**: Le release GitHub sono utili per tracciare versioni, ma non critiche dato che il deploy avviene via Play Store/App Store.

**Se implementato**:
1. Usare `gh release create` con `--verify-tag`
2. Firmare i tag Git con GPG
3. Includere checksum SHA256 degli APK/AAB negli artifacts

---

#### 3.2 Fuzzing (Opzionale)
**Impact**: 🔵 Basso (per mobile app)
**Effort**: 🔴 Alto (giorni)

**Motivazione**: Il fuzzing è più utile per librerie/backend. Per app mobile Flutter, i test di integrazione e UI testing sono più rilevanti.

**Se interessati**:
- OSS-Fuzz integration
- Flutter widget fuzzing
- API endpoint fuzzing (backend)

---

#### 3.3 OpenSSF Best Practices Badge
**Impact**: 🔵 Basso (reputazione)
**Effort**: 🟡 Medio

**URL**: https://bestpractices.coreinfrastructure.org/

Richiede completare un questionario self-assessment. Utile per progetti open source ma non critico per app private.

---

## Checklist Implementazione

### Fase 1: Quick Wins (entro oggi)
- [ ] Aggiungere LICENSE file
- [ ] Verificare e fixare token permissions in tutti i workflow
- [ ] Abilitare branch protection su `main`
- [ ] Testare che i workflow girino correttamente

### Fase 2: CI/CD Improvements (entro settimana)
- [ ] Aggiungere test job su PR
- [ ] Verificare CodeQL su PR
- [ ] Documentare processo di review

### Fase 3: Hardening (opzionale)
- [ ] Pin dependencies per hash
- [ ] Setup GPG signing per commit
- [ ] Creare release GitHub per ogni deploy

---

## Comandi Utili

### Eseguire Scorecard localmente
```bash
# Con autenticazione GitHub
GITHUB_AUTH_TOKEN=$(gh auth token) scorecard --repo=https://github.com/jetlagcrew/mobile/

# Output JSON
GITHUB_AUTH_TOKEN=$(gh auth token) scorecard \
  --repo=https://github.com/jetlagcrew/mobile/ \
  --format=json > scorecard_results.json

# Mostrare solo fallimenti
GITHUB_AUTH_TOKEN=$(gh auth token) scorecard \
  --repo=https://github.com/jetlagcrew/mobile/ \
  | grep "0 / 10"
```

### Verificare permessi workflow
```bash
# Cercare permessi eccessivi
grep -r "permissions:" .github/workflows/
grep -r "write-all" .github/workflows/
```

### Pin GitHub Actions
```bash
# Installare tool
npm install -g pin-github-action

# Eseguire
pin-github-action .github/workflows/*.yml --verbose
```

---

## Riferimenti

- [OSSF Scorecard Documentation](https://github.com/ossf/scorecard)
- [GitHub Actions Security Hardening](https://docs.github.com/en/actions/security-guides/security-hardening-for-github-actions)
- [OpenSSF Best Practices](https://bestpractices.coreinfrastructure.org/)
- [SLSA Framework](https://slsa.dev/)

---

## Prossimi Passi

1. **Oggi**: Implementare Priority 1 (Quick Wins)
2. **Questa settimana**: Implementare Priority 2 (CI improvements)
3. **Ri-eseguire Scorecard**: Verificare miglioramenti
4. **Target score**: 8.0/10 entro fine mese

**Score target realistico**:
- Con Priority 1: ~7.0/10
- Con Priority 2: ~8.5/10
- Con Priority 3: ~9.0/10

Il 10/10 è difficile da raggiungere e spesso non necessario per progetti privati/interni.
