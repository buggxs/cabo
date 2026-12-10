# Todo-Liste für die Cabo App

## 1. iOS: Universal Links, Signing, Crashlytics

Android App Links sind fertig und im Build verifiziert. Für iOS ist im
Repository alles vorbereitet; offen sind nur noch Schritte außerhalb des Repos.

**Stand im Repository (erledigt):**

* Apple Developer Team ID `B375694JST`, App-Store-ID `6845714528`.
* `DEVELOPMENT_TEAM = B375694JST` und `CODE_SIGN_STYLE = Automatic` in allen
  drei Build-Konfigurationen des Runner-Targets.
* `ios/Runner/Runner.entitlements` mit `applinks:www.buggxs.com` und
  „Sign in with Apple“, verdrahtet über `CODE_SIGN_ENTITLEMENTS`.
* `FlutterDeepLinkingEnabled = false` in `Info.plist` — sonst landet
  `/cabo/verified` in `AppNavigator.generateRoute` und fällt auf die
  Error-Route durch. `app_links` übernimmt das Routing.
* Build-Phase „Upload Crashlytics Symbols“ lädt bei Release- und
  Profile-Builds die dSYM-Dateien zu Crashlytics hoch.
* „App bewerten“ öffnet auf iOS den App-Store-Eintrag (App-Store-ID in
  `lib/domain/rating/rating_service.dart`).

**Was noch fehlt:**

1. **`apple-app-site-association` ausliefern (Website).** Im Website-Repository
   (`~/workspace/web/website`) liegt eine Vorlage unter
   `src/assets/.well-known/apple-app-site-association.template`. App-ID ist
   `B375694JST.com.buggxs.cabo`, Pfad `/cabo/verified`. Die dortige
   `README.md` beschreibt die Schritte: Team ID einsetzen, Rewrite in
   `vercel.json` vor dem SPA-Catch-all, und einen `headers`-Eintrag für
   `Content-Type: application/json` — die Datei hat keine Endung, Vercel rät
   den Typ nicht, und Apple lehnt sie sonst stillschweigend ab.
   Apple cached die Datei aggressiv — nach dem Deploy einen Tag Puffer
   einplanen und die App neu installieren. Prüfen:
   `https://app-site-association.cdn-apple.com/a/v1/www.buggxs.com`.
2. **Xcode-Anmeldung:** Xcode → Settings → Accounts mit dem Apple-Konto des
   Teams anmelden, damit automatisches Signing Zertifikat und Profil holt.
3. **Crashlytics prüfen:** nach dem ersten Upload in der Firebase Console unter
   Crashlytics → dSYMs nachsehen, ob die UUID des Builds als hochgeladen gilt.

## 2. Firebase Console

* Authentication → Sign-in method → **E-Mail/Passwort aktivieren**.
  „Email link (passwordless sign-in)" bewusst **aus** lassen: das ist der Pfad,
  der eine Firebase-Hosting-Custom-Domain als `linkDomain` verlangt.
* Authentication → Settings → Authorized domains → **`www.buggxs.com`**
  hinzufügen. Ohne das lehnt Firebase die continueUrl mit
  `auth/unauthorized-continue-uri` ab.
* Anonymous-Provider muss **aktiv bleiben** — jeder Nutzer wird beim Start
  anonym angemeldet.
* Templates → „E-Mail-Adresse bestätigen" → deutsche Übersetzung und
  Absendername prüfen.

## 3. Play Console prüfen

Der SHA-256-Fingerprint im live ausgelieferten `assetlinks.json` muss der
**Play-App-Signing-Key** sein, nicht nur der lokale Upload-Key. Sonst schlägt
die App-Links-Verifizierung für die Store-Version fehl und der Link öffnet nur
den Browser. Nachsehen unter Play Console → Setup → App signing; beide
Fingerprints dürfen im Array stehen.
