# App-Store-Auftritt (iOS) – Cabo Board

Entwurf für App Store Connect (Ticket CAB-005, #135). Der Owner trägt die Inhalte in App Store Connect ein und reicht ein; dieser Ordner ist nur die Vorlage.

## Aufbau

| Ordner | Sprache in App Store Connect |
|---|---|
| `de-DE/` | Deutsch |
| `en-US/` | Englisch (USA), Primärsprache |
| `es-ES/` | Spanisch (Spanien) |
| `fr-FR/` | Französisch |
| `pl/` | Polnisch |

Je Sprache eine Datei pro Feld:

| Datei | Feld in App Store Connect | Grenze |
|---|---|---|
| `name.txt` | Name | 30 Zeichen |
| `subtitle.txt` | Untertitel | 30 Zeichen |
| `keywords.txt` | Keywords (kommagetrennt, ohne Leerzeichen nach Kommas) | 100 Zeichen |
| `promotional_text.txt` | Werbetext | 170 Zeichen |
| `description.txt` | Beschreibung | 4000 Zeichen |
| `release_notes.txt` | Neu in dieser Version | 4000 Zeichen |

Prüfen nach jeder Änderung: `python3 store_listing/ios/check_lengths.py` (prüft Grenzen, Keyword-Format und verbotene Begriffe wie Android, Google, Preise; Exit-Code 1 bei Verstoß).

Hinweise zu den Feldern:
- Wörter aus Name und Untertitel indexiert Apple bereits; sie stehen deshalb nicht noch einmal in den Keywords. Keine fremden Marken- oder Spielenamen in den Keywords (Richtlinie 2.3.7).
- „Neu in dieser Version“ zeigt App Store Connect bei der allerersten Version nicht an. Die Texte sind für die erste Version formuliert und dienen als Vorlage, falls die erste Veröffentlichung schon ein Update ist (z. B. nach einem abgelehnten ersten Build) oder für das erste Update.
- Die Texte nennen weder Android noch Google Play, keine Preise und keine Spenden-Links (Richtlinie 3.1.1).

## Name und Marke

„CABO“ ist ein verlegtes Kartenspiel (Risiko „Name und Marke“, `konzepte/ios-vorbereitung.md`). Darum:
- Name in allen Sprachen „Cabo Board“ (Owner-Entscheidung 2026-12-10, so ist der Eintrag in App Store Connect angelegt), nie „Cabo“ allein.
- Der Untertitel sagt in jeder Sprache „inoffiziell“ und trägt den beschreibenden Teil (Punktezähler, scorepad, marcador …).
- Die Beschreibung endet mit einem Hinweis: inoffizieller Punkteblock, kein Kartenspiel, keine Verbindung zu Verlag oder Rechteinhabern, das Kartenspiel selbst wird gebraucht.

| Sprache | Name | Untertitel |
|---|---|---|
| de-DE | Cabo Board | Inoffizieller Punktezähler |
| en-US | Cabo Board | Unofficial scorepad for Cabo |
| es-ES | Cabo Board | Marcador no oficial para Cabo |
| fr-FR | Cabo Board | Compteur non officiel de Cabo |
| pl | Cabo Board | Nieoficjalny notes do Cabo |

Der App-Eintrag in App Store Connect ist unter diesem Namen angelegt. Der Anzeigename unter dem Icon bleibt „Cabo Board“ (`CFBundleDisplayName`).

## Datenschutz-Angaben („App Privacy“) – Entwurf

Grundlage ist der Code auf `origin/main` (Stand 2026-12-07). Tracking: **nein** (keine Werbung, keine Weitergabe an Datenhändler, kein IDFA, kein Analytics-SDK). Alle Daten werden nur für **App-Funktionalität** genutzt.

| Datenart (Apple-Kategorie) | Funktion in der App | Zweck | Mit Identität verknüpft | Tracking | Beleg im Code |
|---|---|---|---|---|---|
| Kennungen › Nutzer-ID | Anonyme Anmeldung beim Start; Kennung des Kontos (Firebase-UID), im veröffentlichten Spiel als `ownerId` und `playerUids` gespeichert | App-Funktionalität | ja | nein | `application_cubit.dart` (`ensureSignedIn`), `public_game_service.dart` |
| Kontaktinformationen › E-Mail-Adresse | Konto mit E-Mail oder Google (nötig zum Veröffentlichen) | App-Funktionalität | ja | nein | `auth_service.dart` (`registerWithEmail`, `signInWithGoogle`, Scope `userinfo.email`) |
| Kontaktinformationen › E-Mail-Adresse | Feedback: optionale Antwortadresse | App-Funktionalität (Support) | nein (Feedback-Dokument ohne UID) | nein | `feedback_card.dart` (`_saveFeedback`) |
| Nutzerinhalte › Andere Nutzerinhalte | Veröffentlichtes Spiel: Spielernamen, Punkte je Runde, Regeln, Start- und Endzeit | App-Funktionalität | ja (`ownerId`) | nein | `public_game_service.dart`, `game.dart`, `player.dart` |
| Nutzerinhalte › Kundensupport | Feedback-Text | App-Funktionalität (Support) | nein | nein | `feedback_card.dart` |
| Nutzerinhalte › Fotos oder Videos | Feedback mit optionalem Bild (Upload nach Firebase Storage `feedback_images/`) | App-Funktionalität (Support) | nein | nein | `feedback_card.dart` (`_uploadImage`) |
| Diagnose › Absturzdaten | Crashlytics meldet Abstürze und unbehandelte Fehler | App-Funktionalität | nein (kein `setUserIdentifier`) | nein | `crash_reporting.dart` |

Nicht erhoben (laut Code): Standort, Kontakte, Gesundheit, Finanzen, Browserverlauf, Suchverlauf, Käufe, Werbedaten, Nutzungsdaten/Analytics. Lokale Spiele, Spielergruppen und Einstellungen bleiben auf dem Gerät (`shared_preferences`) und zählen nicht als erhoben.

**Unsicher, vom Owner zu entscheiden:**
1. **Name bei Google-Anmeldung.** Die App liest keinen Namen aus, Firebase Auth speichert aber bei der Google-Anmeldung Anzeigename und Profilbild-URL im Konto. Vorschlag: vorsichtshalber „Kontaktinformationen › Name“, verknüpft, App-Funktionalität angeben. Gilt entsprechend für „Mit Apple anmelden“ (CAB-003), falls der Name dort angefragt wird.
2. **Absturzdaten verknüpft?** Crashlytics nutzt eine Installations-ID, aber keine Konto-ID. Vorschlag „nicht verknüpft“; Apple wertet Geräte-Kennungen streng, daher vom Owner bestätigen.
3. **„Leistungsdaten“ / „Sonstige Diagnosedaten“.** Crashlytics sendet zu Abstürzen Geräte- und Systeminfos. Vorschlag: zusätzlich „Diagnose › Sonstige Diagnosedaten“, nicht verknüpft, App-Funktionalität.
4. **Spielernamen Dritter.** Im veröffentlichten Spiel stehen Namen von Mitspielern, die selbst kein Konto haben. Für App Privacy unter „Andere Nutzerinhalte“ abgedeckt; für die Datenschutzerklärung erwähnen.
5. **Privacy Manifest stimmt nicht mit diesen Angaben überein.** `ios/Runner/PrivacyInfo.xcprivacy` führt `NSPrivacyCollectedDataTypes` leer. Die Firebase-Pakete bringen eigene Manifeste mit; das App-Manifest sollte trotzdem die Datenarten oben aufführen. Vorschlag: Folge-Ticket, nachdem der Owner diese Tabelle freigegeben hat.

## Kategorie und Altersfreigabe (Vorschlag)

- **Primäre Kategorie: Unterhaltung.** Cabo Board ist kein Spiel, sondern ein Werkzeug zum Kartenspiel; „Spiele“ weckt falsche Erwartungen und lädt Prüfer zur Frage nach Richtlinie 4.2 ein.
- **Sekundäre Kategorie: Dienstprogramme.**
- **Altersfreigabe: 4+.** Fragebogen: keine Gewalt, keine Glücksspiel-Simulation (Punkte zählen ist kein Glücksspiel), kein uneingeschränkter Webzugriff, keine Werbung, keine In-App-Käufe. Nutzerinhalte: Spielernamen sind nur für Mitspieler sichtbar, die die Spiel-ID kennen; es gibt keinen Chat und keine öffentliche Liste. Vorschlag: „Nutzergenerierte Inhalte“ verneinen; falls der Owner es vorsichtiger will, bejahen (Folge: Apple verlangt Melde- und Blockierfunktion, Richtlinie 1.2).

## URLs

| Feld | Vorschlag | Stand (geprüft 2026-12-07 auf buggxs.com) |
|---|---|---|
| Support-URL (Pflicht) | `https://www.buggxs.com/projects/cabo` | Seite existiert (Projektseite der App mit Kontakt über die Website). Sie verlinkt bisher nur den Play Store; ein App-Store-Link und ein sichtbarer Kontakt-/Support-Hinweis sollten ergänzt werden (Website-Fabrik). |
| Marketing-URL (optional) | `https://www.buggxs.com/projects/cabo` | wie oben |
| Datenschutz-URL (Pflicht) | **offen**, Vorschlag `https://www.buggxs.com/legal/cabo-privacy` (analog zu `/legal/xrechnung-viewer-privacy`) | **Fehlt.** `https://www.buggxs.com/legal/data-protection` gilt laut eigenem Text nur für die Website. Eine Datenschutzerklärung der App muss entworfen, vom Owner freigegeben und auf der Website veröffentlicht werden. |

## Hinweise für die App-Prüfung (App Review Information)

Anmeldung erforderlich: **ja** (nur für „Spiel veröffentlichen“). Testkonto: **offen**, das Testkonto aus OWN-002 (bestätigte E-Mail) eintragen; Zugangsdaten nur in App Store Connect, nie in dieses Repo.

Text zum Einfügen (Englisch, Platzhalter in spitzen Klammern):

```
Cabo Board is an unofficial scorepad for the physical card game CABO. It is not a game itself; players use it at the table to enter the points of each round.

Core flow without an account (works offline):
1. Main menu > "Start Game", add two or more player names, start.
2. Tap a round, enter points for every player, confirm. The app adds up the scores and applies the selected rules.
3. Finish the game to see the final ranking. Past games appear in "Game History".

Publish a game (requires an account with a confirmed e-mail address; please use the demo account):
1. Start a game as above.
2. Open the "Public" tab in the game screen. Sign in with the demo account if asked.
3. Tap "Publish game". A QR code and a game ID appear.
4. On a second device, open main menu > "Join Game" and scan the QR code or enter the game ID. Points entered on either device are synced.

Account deletion: Settings > Account > <Bezeichnung nach CAB-002 eintragen>.
Feedback: About > feedback form (optional e-mail and image).

Demo account: <E-Mail aus OWN-002> / <Passwort nur in App Store Connect>
```

Vor dem Einreichen gegen die fertige App prüfen (Menübezeichnungen nach CAB-002/CAB-003 und dem iOS-Test CAB-004).

## Screenshots

Stand 2026-12-10, aufgenommen mit App-Version 2.4.0 (`main`) im Simulator **iPhone 17 Pro Max** (iOS 26.5), Format iPhone 6,9 Zoll, 1320 × 2868 px, Hochformat, PNG ohne Alphakanal, ohne Debug-Banner, Statusleiste einheitlich (9:41, volle Akku- und Netzanzeige), Design „Modern“ (Standard).

Ablage je Sprache unter `<locale>/screenshots/`, in App Store Connect in dieser Reihenfolge hochladen:

| Datei | Motiv |
|---|---|
| `01_game.png` | Laufendes Spiel: 4 Spieler, 5 Runden mit Punkten, Zwischenstand |
| `02_points_entry.png` | Punkte-Eingabe nach einer Runde (Ziffernblock, Spieler, der die Runde beendet hat) |
| `03_ranking.png` | Spielende mit Sieger und Rangliste |
| `04_rule_variants.png` | Regelvarianten (Punktegrenze, Kamikaze, Rundengewinner 0, Exakt 100) |
| `05_game_history.png` | Spielverlauf mit Statistik |

Spielernamen sind frei erfunden und je Sprache gewählt (de: Anna, Lukas, Marie, Felix; en: Emma, Jack, Olivia, Noah; es: Lucia, Pablo, Carmen, Diego; fr: Elise, Louis, Chloe, Hugo; pl: Kasia, Tomek, Ola, Marek). Alle Spiele wurden nur lokal geführt, nichts wurde veröffentlicht. Auf einigen Aufnahmen (Punkte-Eingabe, teils Spiel und Rangliste) ist die Dynamic Island als schwarze Pille sichtbar, wie auf dem echten Gerät.

Fehlt bewusst:
- **Spiel veröffentlichen mit QR-Code.** Braucht ein Konto mit bestätigter E-Mail (Testkonto OWN-002). Nachreichen, sobald das Testkonto existiert.
- **Über die App / Feedback.** Nicht aufgenommen, damit kein Feedback versehentlich in die Produktion gesendet wird.
- iPad-Screenshots: nicht nötig, die App ist nur für iPhone gebaut (`TARGETED_DEVICE_FAMILY = 1`).

## Muss der Owner freigeben

1. **Untertitel** je Sprache (Marken-Risiko). Der Name „Cabo Board“ ist entschieden (2026-12-10).
2. **Datenschutz-Angaben** (Tabelle oben und die fünf offenen Punkte).
3. **Datenschutzerklärung der App** (Rechtstext): fehlt noch, Entwurf und Veröffentlichung unter einer festen URL; ohne sie keine Einreichung.
4. **Support-URL** und Ergänzung der Projektseite (App-Store-Link, Kontakt).
5. **Kategorie und Altersfreigabe**, insbesondere die Antwort zu „Nutzergenerierte Inhalte“.
6. **Testkonto für die Prüfung** (OWN-002) und dessen Eintrag in App Store Connect.
7. Ob die Markenfrage „CABO“ vorab geklärt wird (keine Rechtsberatung).
