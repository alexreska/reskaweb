# Soluzione Problema Password Keychain iOS

## Problema
Il sistema continua a chiedere la password del keychain per il certificato iOS anche dopo averla inserita, causando un loop infinito.

## Soluzione RAPIDA: Usare Xcode (Consigliato)

### Passo 1: Aprire Xcode
```bash
cd /Users/pirat3/MEGA/Websites/JetLagCrew.com/JetLag-app/dev-jetlag/mobile-main/mobile
open ios/Runner.xcworkspace
```

### Passo 2: Configurare il Code Signing in Xcode
1. **Seleziona il progetto "Runner"** nel navigator (icona blu in alto a sinistra)
2. **Seleziona il target "Runner"**
3. Vai alla tab **"Signing & Capabilities"**
4. **IMPORTANTE**: 
   - **Team**: Seleziona "JETLAG CREW EVENT MANAGEMENT L.L.C" (C339876H23)
   - **Provisioning Profile**: Dovrebbe essere "Xcode Managed Profile"
   - ✅ **Automatically manage signing** deve essere selezionato
   - Se vedi "Apple Development" come certificato, vai su **Build Settings** → cerca "Code Signing Identity" → per Release seleziona **"Apple Distribution"**

### Passo 3: Selezionare il dispositivo
- Nel menu in alto (accanto al play button), seleziona **"Any iOS Device"** o **"Generic iOS Device"**

### Passo 4: Creare l'archivio
- Menu: **Product** → **Archive**
- **QUANDO APPARE LA FINESTRA DELLA PASSWORD**:
  - Inserisci la **password del tuo account Mac** (non quella di KeePass)
  - Clicca **"Sempre"** (Always) per permettere l'accesso futuro
  - NON cliccare solo "Consenti" - deve essere "Sempre"!

### Passo 5: Pubblicare su App Store Connect
- Dopo che l'archivio è completato, si aprirà la finestra "Organizer"
- Seleziona l'archivio appena creato
- Clicca **"Distribute App"**
- Segui la procedura guidata:
  1. Seleziona **"App Store Connect"**
  2. Seleziona **"Upload"**
  3. Seleziona le opzioni di distribuzione (lascia default)
  4. Clicca **"Upload"**

---

## Soluzione ALTERNATIVA: Risolvere il Keychain manualmente

### Opzione A: Configurare il keychain per permettere l'accesso

1. **Apri Keychain Access** (applicazione macOS)
2. Cerca il certificato **"Apple Development: Daniele Toraldo"**
3. **Doppio click** sul certificato
4. Vai alla tab **"Access Control"**
5. ✅ **Seleziona "Allow all applications to access this item"**
   - Oppure aggiungi specificamente: `/usr/bin/codesign`
6. Clicca **"Save Changes"**
7. Inserisci la password del Mac quando richiesto

### Opzione B: Usare il terminale (richiede password Mac)

```bash
# Trova il nome esatto della chiave privata
security find-certificate -c "Apple Development: Daniele Toraldo" -p | openssl x509 -noout -subject

# Sblocca il keychain (sostituisci TUA_PASSWORD con la password del Mac)
security unlock-keychain -p TUA_PASSWORD ~/Library/Keychains/login.keychain-db

# Configura i permessi per codesign (sostituisci TUA_PASSWORD)
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k TUA_PASSWORD ~/Library/Keychains/login.keychain-db
```

### Opzione C: Rimuovere e reinstallare il certificato (ultima risorsa)

1. Vai su [Apple Developer Portal](https://developer.apple.com/account/resources/certificates/list)
2. Scarica il certificato **Apple Distribution** più recente
3. In **Keychain Access**, elimina il certificato vecchio/problematico
4. Installa il nuovo certificato facendo doppio click sul file .cer
5. Assicurati che la chiave privata corrispondente sia nel keychain

---

## Verifica dei Certificati Disponibili

```bash
# Lista tutti i certificati disponibili
security find-identity -v -p codesigning

# Dovresti vedere:
# "Apple Distribution: JETLAG CREW EVENT MANAGEMENT L.L.C (C339876H23)"
```

---

## Note Importanti

- **Password richiesta**: È la password del tuo **account Mac**, non quella di KeePass
- **"Sempre" vs "Consenti"**: Clicca sempre **"Sempre"** per evitare richieste future
- **Certificato corretto**: Per App Store Connect serve **"Apple Distribution"**, non "Apple Development"
- **Team ID**: C339876H23
- **Bundle ID**: com.jetlagcrew.mobile

---

## Se il problema persiste

1. **Riavvia il Mac** (a volte risolve problemi di cache del keychain)
2. **Riavvia Xcode** completamente
3. Usa **Xcode** invece di Flutter CLI per il build (gestisce meglio il keychain)
4. Verifica che il certificato non sia scaduto: `security find-certificate -c "Apple Distribution" -p`




