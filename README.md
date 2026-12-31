# REWIND
Persönliche Videothek mit VHS-Schrank, Tagebuch, Bewertung, Kalender und Jahresrückblick.

## Betrieb
Statische Web-App auf GitHub Pages aus main im Stammverzeichnis. Kein Build nötig.
Die Supabase-Datenbank ist separat eingerichtet. schema.sql dokumentiert die angewendete Migration.
Der öffentliche Client-Schlüssel ist für den Browser vorgesehen. Die Datenbank beschränkt jede Sammlung per Row Level Security auf das angemeldete Konto.

## Erster Start
Ohne Konto bleiben Änderungen im Browser. Unter „Anmelden“ ein eigenes REWIND-Konto registrieren und per E-Mail bestätigen. Danach anmelden. Wenn das Cloud-Regal noch nicht eingerichtet ist, können persönliche Titel aus dem lokalen Speicher übernommen werden. Unveränderte Beispiele werden nicht hochgeladen.
Vor einem Gerätewechsel die Anzeige „Synchronisiert“ abwarten. Bei Konflikten den lokalen Stand als JSON sichern, bevor die Cloud neu geladen wird. Ein Import ersetzt die aktuell gewählte Sammlung.
