PHASE 6 — Event List Seat Availability Integration

✔ Added seat-availability info inside Loyalty events list
	•	Implemented API call /jetlag/v1/event-full?event_id=X directly inside list items.
	•	Displayed "X seats available" below the event date.
	•	Styled text in white, Jetlag font, weight semi-bold — same as design guideline.
	•	Non-blocking UI via FutureBuilder, isolated to each list row.
	•	No new Cubit / Repository — keeps system stable and backward-compatible.

✔ Ensured performance safety
	•	Only one fast API request per event.
	•	No changes to backend or booking logic.
	•	Zero impact on existing Create/Cancel flow.

✔ UI improvements
	•	Matched Jetlag typography.
	•	Smooth animation with StaggeredAnimations kept intact.
	•	Proper fallback message (“Loading seats…”).