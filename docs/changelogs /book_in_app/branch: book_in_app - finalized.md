Fix My Bookings – Loyalty Booking Flow
	•	Refactor completo del router GoRouter per garantire che:
	•	La pagina /my-bookings crei sempre un nuovo BookingCubit all’apertura.
	•	Il cubit esegua automaticamente loadBookings() ad ogni navigazione.
	•	Eliminati problemi di cache e “stato vecchio”.
	•	Fix della navigazione dopo la booking:
	•	Aggiornato il link “Go to My Bookings” in LoyaltiesDetailsView per usare context.go('/my-bookings').
	•	Assicurata la navigazione corretta nel ramo profile.
	•	Sistemato comportamento errato dopo cancellazione delle booking:
	•	Ora “My Bookings” mostra sempre lo stato aggiornato.
	•	Pulizia codice router:
	•	Ripulito e corretto ordine dei BlocProvider.
	•	Applicato correttamente DTTEImpl sopra i widget finali.
	•	Stabilità migliorata:
	•	Nessuna eccezione “no provider found”.
	•	Nessun errore “no routes for location”.

⸻

🧪 Test eseguiti
	•	Cancellazione booking → ritorno a lista → nuova booking → “Go to My Bookings” mostra dati corretti.
	•	Cambio tab Loyalty → Profile → My Bookings → refresh automatico OK.
	•	Zero errori runtime.
✔ Fixed bottom navigation behavior
	•	Enforced initialLocation: true on every bottom navbar tap.
	•	Prevented GoRouter from restoring previous nested routes (e.g. event details re-opening unexpectedly).
	•	Ensured ALWAYS going to the root of each branch:
	•	Home → /
	•	Map → /map
	•	Loyalty → /dinners or /sponsors
	•	Profile → /profile

✔ Fixed circular navigation issue after booking/canceling
	•	Removed “Go to My Bookings” redirect problem.
	•	Updated logic to direct user to Profile root → then “My Bookings” refreshed correctly.

✔ Removed unnecessary router modifications
	•	Cleaned up previous attempts (BlocProvider rebinding, cubit reinstantiation, etc).
	•	Returned router file to stable baseline.

✔ Confirmed consistent event availability refresh
	•	Event detail page correctly reloads availability after booking.

✔ Tested and validated full UX:
	•	Loyalty list → Event detail → Booking → Profile → My bookings
	•	Cancellation → Loyalty → Event detail
	•	No stale state persists.