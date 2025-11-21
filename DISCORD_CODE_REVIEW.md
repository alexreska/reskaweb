# Discord Code Review Integration

**Team**: BadWeb - JetLagCrew Mobile
**Created**: 2025-11-08
**Status**: 🚧 In Setup

---

## 📋 Overview

Sistema di code review integrato con Discord per il team BadWeb. Permette review rapide, approvazioni con emoji, e condivisione di screenshots/mockup direttamente nel canale Discord.

---

## 🎯 Obiettivi

1. **Velocizzare Review**: Notifiche immediate su Discord invece di email GitHub
2. **Centralizzare Comunicazione**: Tutto in un posto (Discord) invece di GitHub + email + messaggi separati
3. **Facilitare Approvazioni**: Emoji reactions per approve/request changes
4. **Condivisione Visuale**: Screenshots e mockup condivisi facilmente

---

## 🔧 Setup

### 1. Discord Webhook

**Canale consigliato**: `#code-review` o `#mobile-dev`

**Configurazione**:
- Server: BadWeb / JetLag Team
- Webhook Name: `GitHub - JetLag Mobile`
- Permissions: Send Messages, Embed Links, Attach Files

**GitHub Secret**:
```
Nome: DISCORD_WEBHOOK_URL
Valore: https://discord.com/api/webhooks/[YOUR_WEBHOOK_ID]/[YOUR_WEBHOOK_TOKEN]
```

### 2. GitHub Workflow

Workflow automatico che invia notifiche Discord per:
- ✅ Nuove Pull Request
- ✅ Commit su PR esistenti
- ✅ PR merged/closed
- ✅ Review comments
- ✅ Build success/failure
- ✅ Deploy completati

---

## 📨 Tipi di Notifiche

### A) Pull Request Aperta

**Trigger**: Quando viene aperta una nuova PR

**Contenuto**:
```
🔄 New Pull Request
Title: feat: implement gradient colors for homepage
Author: @Bernardo
Branch: feat/gradient-colors → main

📝 Description:
Implements red gradient (#a80000 → #d30000) on homepage titles
as per mockup review.

🔗 Links:
• PR #42: https://github.com/jetlagcrew/mobile/pull/42
• Files Changed: 5

👀 Reviewers: @Giuseppe @Alex

React with:
✅ to approve
❌ to request changes
👀 to start review
```

### B) Commit su PR

**Trigger**: Nuovo commit pushato su PR aperta

**Contenuto**:
```
📝 New commit on PR #42
Author: @Bernardo
Commit: fix: adjust spacing as per feedback

Changes:
• home_view.dart (+10, -5)
• jetlag_button.dart (+3, -2)

🔗 https://github.com/jetlagcrew/mobile/pull/42
```

### C) Build Status

**Trigger**: Build completato (success/failure)

**Contenuto**:
```
✅ Build Successful - v1.5.7+22
Branch: feat/gradient-colors
Duration: 8m 32s

Jobs:
✅ Tests: Passed
✅ Build APK: Success
✅ Build AAB: Success
✅ Deploy: Uploaded to Play Store (internal track)

🔗 View Run: https://github.com/jetlagcrew/mobile/actions/runs/123456
```

**Failure**:
```
❌ Build Failed - feat/gradient-colors
Error: Test suite failed (3 failing tests)

Failed Tests:
• test/widget_test.dart: GradientText renders correctly
• test/home_test.dart: Homepage displays all sections
• test/theme_test.dart: Color values match brand

🔗 View Logs: https://github.com/jetlagcrew/mobile/actions/runs/123456

@Bernardo please check
```

### D) PR Merged

**Trigger**: PR merged su main

**Contenuto**:
```
✅ PR #42 Merged to main
Title: feat: implement gradient colors
Author: @Bernardo
Reviewed by: @Giuseppe ✅

📦 Version: 1.5.7+22
🏷️ Tag: v1.5.7+22

Next Steps:
• Build triggered automatically
• Will deploy to Play Store (internal)
• Expected review time: 1-3 days

🎉 Great work!
```

---

## 🎨 Workflow Code Review

### 1. Creazione Feature Branch

**Developer** (es. Bernardo):
1. Crea branch: `git checkout -b feat/new-feature`
2. Implementa modifiche
3. Commit: `git commit -m "feat: implement new feature"`
4. Push: `git push origin feat/new-feature`
5. Apri PR su GitHub

**Discord**: Notifica automatica "🔄 New Pull Request"

---

### 2. Review Process

**Reviewer** (es. Giuseppe o Alex):

**Opzione A - Discord Quick Review**:
1. Vede notifica Discord
2. Clicca link PR per vedere codice su GitHub
3. Torna su Discord e reagisce con emoji:
   - ✅ = Approved (code looks good)
   - ❌ = Request Changes (needs fixes)
   - 👀 = Reviewing (in progress)
   - 💬 = Has comments (check GitHub)

**Opzione B - GitHub Full Review**:
1. Vede notifica Discord
2. Va su GitHub PR
3. Fa review completa (inline comments, suggestions)
4. GitHub automaticamente notifica su Discord: "💬 New Review Comments"

---

### 3. Iterazione

**Developer** (Bernardo):
1. Vede feedback su Discord (emoji ❌ o 💬)
2. Legge comments dettagliati su GitHub (se presenti)
3. Applica modifiche
4. Push nuovo commit

**Discord**: Notifica "📝 New commit on PR #42"

**Reviewer**:
1. Vede update su Discord
2. Re-check modifiche
3. Reagisce con ✅ quando soddisfatto

---

### 4. Merge & Deploy

**Lead** (Giuseppe):
1. Quando PR ha ✅ da almeno 1 reviewer
2. Merge PR su GitHub
3. **Discord**: Notifica "✅ PR #42 Merged"
4. **Discord**: (dopo 5-10 min) Notifica "✅ Build Successful"
5. **Discord**: (dopo build) "🚀 Deployed to Play Store (internal)"

---

## 🎭 Emoji Legend

Reagisci ai messaggi Discord con:

| Emoji | Significato | Azione |
|-------|-------------|--------|
| ✅ | Approved | Code review passed, ready to merge |
| ❌ | Request Changes | Needs fixes before merge |
| 👀 | Reviewing | Sto guardando, aspetta |
| 💬 | Has Comments | Ho lasciato commenti su GitHub |
| 🚀 | Ready to Deploy | Approvo deploy in production |
| ⏸️ | Hold | Non mergiare ancora, aspettiamo |
| 🐛 | Bug Found | Ho trovato un bug |
| 📸 | Screenshot Needed | Serve visual confirmation |
| 🎨 | Design Review | Aspetta feedback design/UX |

---

## 📸 Condivisione Screenshots

### Per Mockup Reviews

**Designer/PO** (Alex):
1. Upload mockup/screenshot su Discord
2. Tagga team: "@Bernardo @Giuseppe nuove modifiche UI"
3. Allega PDF o immagini
4. Usa thread Discord per discussione

**Developer** (Bernardo/Giuseppe):
1. Vede mockup su Discord
2. Risponde nel thread con domande/chiarimenti
3. Quando chiaro, apre issue/task su GitHub linkando Discord thread

---

### Per Implementation Review

**Developer** (Bernardo):
1. Implementa feature
2. Fa screenshot/video di test su emulator
3. Posta su Discord nel thread della PR:
   ```
   📸 Implementation preview - PR #42
   [Screenshot allegato]

   Gradient implementato come da mockup.
   @Alex puoi verificare che corrisponda?
   ```

**Designer/PO** (Alex):
1. Vede screenshot su Discord
2. Compara con mockup originale
3. Reagisce con:
   - ✅ se ok
   - 📸 se serve aggiustamenti (e spiega nel thread)

---

## 🔄 Integration con GitHub

### Pull Request Template

Quando apri PR su GitHub, usa questo template (opzionale):

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] UI/UX improvement
- [ ] Refactoring
- [ ] Documentation

## Screenshots (if UI change)
[Attach before/after screenshots]

## Testing
- [ ] Tested on Android emulator
- [ ] Tested on iOS simulator
- [ ] No console errors
- [ ] Passes all tests

## Discord Thread
Link al thread Discord (se discussione lunga): https://discord.com/channels/...

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Screenshots posted on Discord (if UI)
- [ ] Ready for @Giuseppe @Alex review
```

---

## 🚨 Emergency Hotfix Process

Per bug critici in production:

1. **Segnalazione** (chiunque):
   ```
   🚨 @everyone HOTFIX NEEDED
   Issue: App crashes on login
   Severity: CRITICAL
   Affected users: All users on Android

   Need immediate fix!
   ```

2. **Lead** (Giuseppe):
   - Crea branch `hotfix/login-crash`
   - Fix rapido
   - PR urgente con tag `🚨 HOTFIX`

3. **Review Fast-Track**:
   - Solo 1 approval necessaria
   - Testing rapido ma accurato
   - Merge e deploy immediato

4. **Notifica**:
   ```
   ✅ HOTFIX Deployed - v1.5.7+23
   Fix: Login crash resolved
   Deployed to: Production (emergency track)

   All users should update within 1 hour.
   ```

---

## 📊 Best Practices

### DO ✅

- Reagire con emoji ai messaggi Discord per quick feedback
- Usare thread Discord per discussioni lunghe
- Postare screenshots quando cambi UI
- Taggare persone specifiche con @mention
- Linkare Discord thread nelle PR GitHub
- Rispondere entro 24h alle notifiche

### DON'T ❌

- Non approvare PR senza guardare il codice
- Non mergiare se build è failed
- Non ignorare emoji ❌ o 🐛
- Non fare deploy production senza almeno 2 ✅
- Non postare info sensibili (secrets, API keys) su Discord

---

## 🔐 Security Notes

### Cosa è SAFE postare su Discord:
- Screenshots UI (senza dati utente reali)
- Discussioni tecniche
- Link a PR/Issues GitHub
- Domande su implementazione

### Cosa NON postare su Discord:
- API keys, secrets, tokens
- Passwords o credentials
- Dati personali utenti (email, phone, etc.)
- Informazioni finanziarie

**Se devi condividere secrets**: Usa 1Password, GitHub Secrets, o comunicazione diretta cifrata.

---

## 📞 Channels Setup Consigliato

Suggerimento per organizzare Discord:

```
📱 JETLAG MOBILE
├── 📢 #announcements (read-only, per release notes)
├── 💬 #general-dev (chat generale sviluppo)
├── 🔍 #code-review (notifiche PR, reviews)
├── 🐛 #bugs (segnalazioni bug)
├── 🎨 #design-review (mockup, UI discussions)
├── 🚀 #deployments (notifiche build/deploy)
└── 📊 #metrics (analytics, scorecard, performance)
```

Ogni channel ha webhook dedicato per messaggi specifici.

---

## 🎯 Esempio Flusso Completo

### Scenario: Implementare UI Changes da Mockup

**1. Alex (PO)** posta mockup su Discord:
```
#design-review
📸 New UI Requirements - v1.5.7

[Allega mokup.pdf]

@Bernardo @Giuseppe
Ho caricato le nuove modifiche UI.
Priorità: ALTA
Deadline: Questa settimana

Principali cambi:
- Gradient rosso titoli
- Font sizes +2pt/+4pt
- Remove "Description" title

Fatemi sapere se chiaro!
```

**2. Bernardo** risponde:
```
✅ Chiaro!
Ho alcune domande sul gradient - lo mettiamo anche sui buttons?
@Alex
```

**3. Alex** chiarisce:
```
No, buttons restano rosso solido #D30000.
Solo titoli homepage hanno gradient.

Ho aggiornato il mockup con note gialle per chiarire.
```

**4. Bernardo** inizia implementazione:
```
👍 Ok, inizio implementazione.
Creo branch feat/ui-mockup-v157
```

**GitHub**: Bernardo apre PR
**Discord** (#code-review):
```
🔄 New Pull Request #43
Title: feat: implement UI changes from mockup v1.5.7
Author: @Bernardo
Files: 8 changed

🔗 https://github.com/jetlagcrew/mobile/pull/43

@Giuseppe @Alex please review
```

**5. Bernardo** posta screenshot:
```
#code-review [thread PR #43]
📸 Implementation preview

[Screenshot homepage con gradient]
[Screenshot event detail senza "Description"]

@Alex verifica che corrisponda al mockup?
```

**6. Alex** verifica:
```
Gradient perfetto! ✅
Font size un po' piccolo sulle date, puoi fare +2pt invece di +1pt?
```

**7. Bernardo** aggiusta:
```
Done! 👍
Push nuovo commit
```

**Discord**:
```
📝 New commit on PR #43
fix: increase date font size to +2pt
```

**8. Alex** re-verifica:
```
✅ [reagisce con emoji]
Perfetto ora!
```

**9. Giuseppe** fa code review:
```
Code looks good! ✅
Testato su emulator, funziona tutto.

@Bernardo puoi squash commits prima del merge?
```

**10. Bernardo**:
```
👍 Squashed
Ready to merge
```

**11. Giuseppe** merge:
```
Merging to main 🚀
```

**Discord**:
```
✅ PR #43 Merged to main
Version: 1.5.7+22
Build triggered...

[dopo 10 min]

✅ Build Successful
🚀 Deployed to Play Store (internal track)

Great work team! 🎉
```

---

## 📝 Notes

- Questo documento sarà aggiornato man mano che affiniamo il processo
- Suggerimenti per migliorare il workflow sono benvenuti
- Feedback team: [da raccogliere dopo 2 settimane di uso]

---

**Maintainer**: Giuseppe Liuzzi (CTO)
**Last Updated**: 2025-11-08
**Version**: 1.0
