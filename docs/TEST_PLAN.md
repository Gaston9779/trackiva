# E2E Test Plan

Each scenario verifies local write, UI recovery, sync behavior, and anomaly creation.

1. First onboarding with permissions granted: tracking ready; block risk is permission complexity; UX explains each permission; handle OS denial callbacks.
2. Onboarding with permissions denied: manual mode still works; block risk is dead end; UX offers skip and settings; handle unavailable sensors.
3. Perfect automatic trip: detected, enriched, confirmed; risk battery throttling; handle missing route API.
4. Interrupted trip: partial route saved; risk data loss; UX shows anomaly; handle app kill and background restart.
5. Manual trip: user enters from/to/km; risk missing fields; UX accepts partial; validate km/date.
6. Passenger: trip marked not driven; risk false reimbursement; UX one-tap "non ero io"; exclude from report.
7. Private trip: masks details; risk export leakage; apply privacy rules.
8. Toll estimated: editable expense created; risk wrong amount; mark confidence and confirmation.
9. Toll detected without price: anomaly; risk fabricated data; no amount invented.
10. Electric trip: kWh cost applied; risk missing tariff; anomaly or zero estimate.
11. Diesel trip: fuel formula applied; risk stale price; source shown.
12. Autogrill with receipt: stop plus expense link; risk OCR error; confidence review.
13. Autogrill without receipt: optional suggestion dismissed; no forced flow.
14. Good fuel receipt: expense extracted; risk duplicate; duplicate check.
15. Illegible receipt: low-confidence anomaly; user can manually fill.
16. Receipt without time: date still accepted; correlation confidence lower.
17. Duplicate receipt: anomaly; user merges or keeps.
18. Manual undocumented expense: report marks undocumented.
19. Border crossing: note/anomaly; no amount invented.
20. Vehicle change: trip assigned to selected vehicle; avoid mixed rates.
21. Two Bluetooth cars: correct device maps to vehicle; conflict prompts selection.
22. Month end with anomalies: report checklist blocks final send until user confirms residuals.
23. Month end without anomalies: one-tap generation.
24. Report generated: files stored and versioned.
25. Report regenerated after edit: v2 created with change summary.
26. Send accountant: email/link logged; handle send failure.
27. Phone restore: pull sync rebuilds local DB and storage queue.
28. Offline 3 days: local queue grows; sync state visible.
29. Sync conflict: manual edit wins over AI; trip conflicts go to inbox.
30. Delete user data: soft delete then backend deletion workflow; storage purge verified.

