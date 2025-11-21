Improvements – Loyalty Events
	•	Implementato aggiornamento automatico dei posti disponibili (“seats available”) nella lista eventi Loyalty.
	•	Convertita LoyaltiesListView da StatelessWidget → StatefulWidget per abilitare refresh live.
	•	Aggiunto refresh immediato in initState() tramite addPostFrameCallback.
	•	Ridotto il bisogno di pull-to-refresh e migliorata la UX complessiva.

Booking Experience
	•	Migliorato messaggio “Already booked” con colori corretti (#FFF).
	•	SnackBar di conferma booking ripristinato al colore verde.
	•	Ottimizzato refresh dei posti disponibili dopo la prenotazione.

Code Modernization
	•	Migliorato FutureBuilder e gestione dello stato.
	•	Pulizia generale del codice.