🚀 CHANGELOG — Jetlag App (Book-In + QR Security Update)

Per branch: book_in_app

⸻

✅ 1. Added Secure QR System for Bookings (Dart + PHP)

Dart (Mobile)
	•	Implementato HMAC-SHA256 per generazione QR evento:
	•	Formato QR:
JT:{bookingId}:{eventId}:{seats}:{timestamp}:{signature}
	•	Firma generata usando segreto condiviso.
	•	Sostituito vecchio JSON/Base64 con QR semplice, veloce da leggere.
	•	Popup QR ridisegnato.
	•	In my_bookings_view.dart:
	•	Aggiunto _generateSecureQR() con HMAC.
	•	Semplificato layout QR.
	•	Migliorata UX nell’apertura dei dettagli.

PHP (Server)
	•	Implementato nuovo endpoint sicuro:
validate-ticket
	•	Ricostruzione payload e verifica firma HMAC.
	•	Verifica anti–replay tramite timestamp.
	•	Validazione booking → evento → seats → ownership.
	•	Risposta standardizzata:
	•	valid
	•	used
	•	invalid

⸻

🔐 2. Added Secure Membership QR Validation

Dart
	•	Aggiunta pagina:
	•	scan_membership_view.dart
	•	UI scansione stile “Airport Boarding Pass”.
	•	Validazione tramite endpoint server dedicato.
	•	Fullscreen result per:
	•	VALID
	•	EXPIRED
	•	INVALID

PHP
	•	Endpoint dedicato a Jetlag Card:
	•	Verifica membership
	•	Verifica scadenza
	•	Identità utente

⸻

📸 3. Reintroduced Scanner Features (Camera)
	•	Aggiunto package mobile_scanner:^5.1.1
	•	Implementato:
	•	Scan Jetlag Card
	•	Scan Event Ticket
	•	Fixata X per chiudere la view (problema noto).

⸻

🧭 4. Router Fix — Full Stability
	•	Ripristinato router funzionante al 100%.
	•	Fix errori “no route found”.
	•	Fix navigation caching.
	•	My Bookings ora:
	•	sempre ricarica cubit all’apertura
	•	non usa cache
	•	Bottom navigation:
	•	initialLocation: true su tutte le tab
	•	eliminato ritorno su schermate precedenti non volute
	•	Rimossi provider duplicati.

⸻

🧩 5. Added Venue-Only Scanner Logic

🔥 Requisiti implementati correttamente:

✔ Membership ID = 5 (VENUE):
	•	Mostra:
	•	Scan Jetlag Card
	•	Scan Event Ticket
	•	NON mostra:
	•	My Bookings

✔ Tutti gli altri utenti:
	•	Mostrano:
	•	My Bookings
	•	NON mostrano:
	•	Scan Jetlag Card
	•	Scan Event Ticket

Codice integrato in profile_view.dart:
	•	Lettura membership compatibile con tutte le API:
	•	membershipId
	•	membership_id
	•	membershipLevelId
	•	fallback → id
	•	UI condizionale perfetta.

⸻

🎨 6. Profile Screen Polishing
	•	Rimesso stile MyPassport aggiornato.
	•	Bottoni reimplementati con GradientButton.
	•	Aggiunti nuovi blocchi condizionali puliti.
	•	Zero warning, zero errori.

⸻

🧼 7. General Cleanup
	•	Fix deprecazioni “withOpacity” → withValues().
	•	Rimossa logica duplicata.
	•	Stabilizzati BlocBuilder/Consumer nei vari widget.
	•	Consolidate dipendenze in pubspec.

⸻

🧪 8. Test Completi Eseguiti

Test di successo:
	•	✈ QR Evento → Valid → Used → Invalid
	•	✈ Jetlag Card → Valid/Expired/Invalid
	•	💳 Scanner chiude con X correttamente
	•	📱 Venue User → vede solo i due scan
	•	👤 Normal user → vede solo My Bookings
	•	🔁 Event booking → My Bookings aggiorna sempre
	•	🎯 Router perfetto senza loop o cached states
	•	🧭 Bottom nav perfetta

⸻

🌟 RESULT: App stabile, QR sicuro, UX pulita, venue-ready.