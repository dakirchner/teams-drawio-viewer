# Teams Draw.io Viewer

> **[🇩🇪 Deutsche Version](./README.de.md)** | **[📚 Documentation](./docs/)** | **[🏗️ Architecture](./docs/architecture.md)** | **[⚙️ Setup Guide](./docs/setup.md)**

A Microsoft Teams app that lists Draw.io files from SharePoint channels and opens them in diagrams.net for viewing and editing.

[![Node.js](https://img.shields.io/badge/Node.js-24%2B-green)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.9%2B-blue)](https://www.typescriptlang.org/)
[![React](https://img.shields.io/badge/React-18.3-61dafb)](https://reactjs.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## Features

- **📁 File Listing**: Displays all `.drawio` and `.xml` diagram files from the current Teams channel's SharePoint folder
- **🔍 Search & Filter**: Quick search functionality to find diagrams by name or location
- **✏️ Embedded Viewer**: View and edit diagrams directly within Teams with auto-save
- **🌐 External Opening**: Open files in diagrams.net with full collaboration support
- **🔒 Permissions-Based**: Uses Microsoft Graph API - users only see files they have access to
- **🎨 Teams Integration**: Fluent UI design system matching Teams appearance
- **🌍 Internationalization**: Supports English and German (detects from Teams settings)

### Prerequisites

- **Node.js** 24+ and **Yarn** 1.22+
- **Microsoft 365** with Teams and SharePoint
- **Azure subscription** for Azure AD app registration

---

## Quick Start

### 1. Installation

```bash
git clone https://github.com/<your-org>/teams-drawio-viewer.git
cd teams-drawio-viewer
yarn install
```

### 2. Azure AD Setup

Create an Azure AD app registration with:
- API Permissions: `Files.ReadWrite.All`, `Sites.ReadWrite.All`, `User.Read`
- Application ID URI: `api://<your-hostname>/<client-id>`
- Teams client IDs authorized for `access_as_user` scope

**[→ Detailed Azure Setup Guide](./docs/setup.md#azure-ad-app-registration)**

### 3. Configuration

```bash
cp .env.example .env
```

Edit `.env`:
```env
VITE_CLIENT_ID=<your-azure-ad-client-id>
VITE_TENANT_ID=<your-azure-ad-tenant-id>
```

### 4. Development

```bash
yarn dev
```

Access at `http://localhost:3000`

### 5. Teams Installation

Package and upload to Teams:

```bash
cd public/manifest
zip teams-app.zip manifest.json color.png outline.png
```

Upload in Teams: **Apps** → **Manage your apps** → **Upload an app**

**[→ Complete Installation Guide](./docs/setup.md#teams-installation)**

---

## Documentation

### 📚 Core Documentation

- **[Architecture Overview](./docs/architecture.md)**: System design, component relationships, and key decisions
- **[Setup Guide](./docs/setup.md)**: Detailed installation and configuration instructions
- **[Component Documentation](./docs/components/index.md)**: Component inventory and API references

### 🔧 Component Guides

- [App Component](./docs/components/App.md): Root component and SDK initialization
- [FileList Component](./docs/components/FileList.md): File browser and search
- [DrawioViewer Component](./docs/components/DrawioViewer.md): Embedded diagram editor

---

## How It Works

The application operates as a configurable tab in Microsoft Teams channels:

1. **Teams Tab**: Runs as a configurable tab. When added to a channel, users see a configuration page, then the file list after saving.
2. **Authentication**: Uses Teams SSO (Single Sign-On) with MSAL Nested App Auth for seamless token acquisition.
3. **Data Access**: Retrieves files from the channel's SharePoint folder via Microsoft Graph API.
4. **Diagram Editing**: Opens files in diagrams.net with auto-save back to SharePoint.

**Tech Stack**: React 18, TypeScript 5, Vite 5, Fluent UI, Microsoft Teams SDK, Microsoft Graph API, MSAL Browser.

---

## Architecture

```mermaid
graph LR
    A[Teams User] --> B[Teams Tab]
    B --> C[MSAL Auth]
    C --> D[Microsoft Graph API]
    D --> E[SharePoint Files]
    B --> F[diagrams.net]
    F --> E
```

**[→ Full Architecture Documentation](./docs/architecture.md)**

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| **"Invalid operation" / No files** | Verify Azure AD API permissions, grant admin consent, ensure Teams client IDs are authorized |
| **"Not authorized" / 401** | Check admin consent and Application ID URI matches Teams manifest |
| **App not found when adding tab** | Re-upload app package, wait 2-3 mins, clear Teams cache and restart |
| **Save button inactive** | Wait a few seconds or refresh page (F5) |
| **Authentication errors** | Verify `.env` config, check redirect URIs, wait 5-10 mins after Azure changes |

**[→ Complete Troubleshooting Guide](./docs/setup.md#troubleshooting
)**

---

## Development

### Build

```bash
# Production build
yarn build

# Preview build
yarn preview
```

### Docker Deployment

```bash
cd deploy/dockerFiles
./build.sh
docker run -p 8080:80 teams-drawio-viewer:latest
```

### Kubernetes Deployment

```bash
kubectl apply -f deploy/production/
```

**[→ Deployment Guide](./docs/setup.md#docker-deployment)**

---

## Project Structure

```
src/
├── App.tsx                 # Root component
├── components/
│   ├── FileList.tsx       # Main file browser
│   ├── DrawioViewer.tsx   # Embedded editor
│   ├── TabConfig.tsx      # Configuration UI
│   └── ...
├── services/
│   ├── teamsAuth.ts       # Teams SDK integration
│   └── graphApi.ts        # Microsoft Graph API client
├── utils/
│   └── drawioLinks.ts     # diagrams.net URL generation
└── i18n/                  # Internationalization
```

**[→ Component Documentation](./docs/components/index.md)**

---

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## License

MIT

---

## Support

- **Issues**: [GitHub Issues](https://github.com/<your-org>/teams-drawio-viewer/issues)
- **Documentation**: [docs/](./docs/)
- **German Documentation**: [README.de.md](./README.de.md)


- **Dateien auflisten:** Zeigt alle `.drawio`- und `.xml`-Diagramme aus dem aktuellen Team-Channel (SharePoint-Ordner des Kanals).
- **Als Tab nutzbar:** Kann als Registerkarte in Teams-Kanälen hinzugefügt werden.
- **Suchen & Filtern:** Suchfunktion zum schnellen Finden von Diagrammen.
- **Direkt öffnen:** Öffnet Dateien in diagrams.net; Änderungen werden in SharePoint gespeichert.
- **Berechtigungen:** Nutzt die Microsoft Graph API – sichtbar sind nur Dateien, auf die der Benutzer Zugriff hat.
- **Teams-Design:** Fluent-UI-Oberfläche, angepasst an Teams.

**Voraussetzungen:** Node.js 24+, Azure-Abonnement, Microsoft 365 / Teams, Azure AD App Registration.

---

## Wie die App funktioniert

1. **Teams-Tab:** Die App läuft als konfigurierbarer Tab in einem Kanal. Beim Hinzufügen erscheint eine Konfigurationsseite; nach „Speichern“ wird die Diagramm-Liste angezeigt.
2. **Authentifizierung:** Teams SSO (Single Sign-On). Die App erhält einen Token von Teams und tauscht ihn gegen einen Microsoft-Graph-Zugriffstoken (für SharePoint/Dateien).
3. **Daten:** Über die Microsoft Graph API werden die Dateien des SharePoint-Ordners des Kanals abgefragt (`Files.Read.All`, `Sites.Read.All`).
4. **Öffnen in diagrams.net:** Ein Klick auf „Öffnen“ führt zur diagrams.net-URL mit dem SharePoint-Dateilink; Bearbeitung und Speichern laufen über diagrams.net und SharePoint.

**Technologie:** React, TypeScript, Vite, Fluent UI, Microsoft Teams SDK, Microsoft Graph API.

---

## Azure Portal – Einstellungen für die Installation

Damit die App in Teams funktioniert, muss in Azure eine **App-Registrierung** angelegt und wie folgt konfiguriert werden. Ersetzen Sie `<Ihre-App-URL>` (z. B. `teams-drawio-viewer.example.com` oder `localhost:3000`) und `<Ihre-Client-ID>` durch Ihre Werte.

### 1. App-Registrierung anlegen

1. [Azure Portal](https://portal.azure.com) → **Azure Active Directory** → **App registrations** → **New registration**.
2. **Name:** z. B. „Teams Draw.io Viewer“.
3. **Supported account types:** „Accounts in this organizational directory only“.
4. **Redirect URI:** Typ **Single-page application (SPA)**  
   - Entwicklung: `https://localhost:3000`  
   - Produktion: `https://<Ihre-App-URL>` (z. B. `https://teams-drawio-viewer.example.com`).
5. **Register** → **Application (client) ID** und **Directory (tenant) ID** notieren.

### 2. API-Berechtigungen (Microsoft Graph)

1. **API permissions** → **Add a permission** → **Microsoft Graph** → **Delegated permissions**.
2. Hinzufügen:
   - **Files.Read.All**
   - **Sites.Read.All**
   - **User.Read**
3. **Grant admin consent for [Ihr Tenant]** ausführen (erforderlich).

### 3. Expose an API (für Teams SSO)

1. **Expose an API** → bei **Application ID URI** „Set“ wählen.
2. **Application ID URI:**  
   `api://<Ihre-App-URL>/<Ihre-Client-ID>`  
   Beispiele:  
   - Produktion: `api://teams-drawio-viewer.example.com/<Ihre-Client-ID>`  
   - Entwicklung: `api://localhost:3000/<Ihre-Client-ID>`
3. **Add a scope:**
   - **Scope name:** `access_as_user`
   - **Who can consent:** Admins and users
   - **Admin consent display name:** z. B. „Access Draw.io Viewer as user“
   - **Admin consent description:** z. B. „Allows Teams to call the app's web APIs as the current user“
   - **User consent display name / description:** nach Bedarf
   - **State:** Enabled

### 4. Authorized client applications (Teams-Clients)

Unter **Expose an API** → **Authorized client applications** → **Add a client application**:

- **Teams Desktop & Mobile:** Client ID `1fec8e78-bce4-4aaf-ab1b-5451cc387264` → Scope `access_as_user` aktivieren.
- **Teams Web:** Client ID `5e3ce6c0-2b1f-4285-8d4b-75ee78787346` → Scope `access_as_user` aktivieren.

### 5. Authentication (Redirect URIs)

1. **Authentication** → **Platform configurations** → **Single-page application**.
2. Redirect URIs eintragen (für Produktion z. B.):
   - `https://<Ihre-App-URL>/auth-end`
   - `https://<Ihre-App-URL>/auth-start`
   - `https://<Ihre-App-URL>`
3. **Implicit grant and hybrid flows:** **ID tokens** und **Access tokens** aktivieren.
4. **Save**.

### Kurz-Checkliste Azure

- [ ] App Registration erstellt, Client ID & Tenant ID notiert  
- [ ] API Permissions: `Files.Read.All`, `Sites.Read.All`, `User.Read` (Delegated)  
- [ ] Admin Consent erteilt  
- [ ] Expose an API: Application ID URI = `api://<Ihre-App-URL>/<Ihre-Client-ID>`  
- [ ] Scope `access_as_user` angelegt  
- [ ] Beide Teams-Client-IDs unter „Authorized client applications“ mit `access_as_user`  
- [ ] Redirect URIs für SPA gesetzt (inkl. auth-end, auth-start)  
- [ ] ID tokens & Access tokens aktiviert  

Nach Änderungen in Azure 5–10 Minuten warten; danach App in Teams ggf. neu laden (Tab schließen und wieder öffnen).

---

## Installation & Entwicklung

```bash
yarn install
cp .env.example .env
```

In `.env` eintragen:

- `VITE_CLIENT_ID` = Application (client) ID aus Azure  
- `VITE_TENANT_ID` = Directory (tenant) ID aus Azure  

```bash
yarn dev
```

App z. B. unter `http://localhost:3000` (oder wie in Vite angezeigt). Für Tests in Teams: Redirect URI und Application ID URI in Azure wie oben für Development setzen.

---

## App-Icon überarbeiten

Das App-Icon wird in Teams an mehreren Stellen angezeigt (Store, App-Leiste, Tab). Es soll sich **an den Stil von draw.io/diagrams.net anlehnen** (Diagramm-Motiv, klare Formen), ohne das offizielle draw.io-Logo zu verwenden (draw.io ist eine eingetragene Marke).

### Vorgehen

1. **Anforderungen (Microsoft Teams)**  
   - **Color-Icon:** 192×192 px, PNG, Vollfläche; das eigentliche Logo sollte in der **Safe Area** 120×120 px (mittig) liegen.  
   - **Outline-Icon:** 32×32 px, PNG, einheitliche Farbe auf transparentem Grund (für die linke App-Leiste in Teams, Hell/Dunkel).  
   - Kein eigener Rahmen, keine abgerundeten Ecken – Teams wendet das selbst an.

2. **Icon-Inhalt**  
   - Motiv: z. B. Flowchart-Elemente (Rechtecke/Knoten + Verbindungslinien), Dokument mit Diagramm oder ähnliches.  
   - Farben: Anlehnung an draw.io/diagrams.net z. B. mit Grün/Türkis (#0DA068, #00C896), dazu Weiß oder Hellgrau für Kontrast.

3. **Technische Umsetzung**  
   - **Variante A – Skript:** Das Projekt enthält `scripts/generate-icons.py`, das Platzhalter-Icons (draw.io-inspiriert) erzeugt. Nach Anpassung des Skripts: `python3 scripts/generate-icons.py` ausführen → `public/manifest/color.png` und `outline.png` werden aktualisiert.  
   - **Variante B – Eigenes Design:** In Figma/Sketch/Inkscape ein 192×192-Design erstellen, als PNG exportieren. Für das Outline-Icon dasselbe Motiv als Strich/Outline in 32×32 px, eine Farbe (z. B. #242424), transparenter Hintergrund. Beide Dateien in `public/manifest/` als `color.png` und `outline.png` ablegen.  
   - **Variante C – SVG-Quelle:** Im Projekt liegt `public/manifest/icon-source.svg` (Flowchart-Motiv, draw.io-Stil). Mit Inkscape oder ImageMagick daraus die PNGs exportieren (192×192 für color, 32×32 für outline; beim Outline nur Strichfarbe, transparenter Hintergrund).

4. **Package neu bauen**  
   Nach dem Austausch der PNGs das Teams-Paket wie unter „App in Teams installieren“ neu packen und in Teams erneut hochladen.

### Kurz-Checkliste Icon

- [ ] Color: 192×192 px, Logo in 120×120 Safe Area  
- [ ] Outline: 32×32 px, eine Farbe, transparenter Hintergrund  
- [ ] Beide als PNG in `public/manifest/` (color.png, outline.png)  
- [ ] Kein draw.io-Logo verwendet (nur Anlehnung an Stil/Motiv)

---

## App in Teams installieren

1. **Manifest:** `public/manifest/manifest.json` anpassen (App-URL, Domain, Azure AD Client ID wie in der App-Registrierung).
2. **Package bauen:**
   ```bash
   cd public/manifest
   zip teams-app.zip manifest.json color.png outline.png
   ```
3. **In Teams:**  
   Teams → **Apps** → **Apps verwalten** → **App hochladen** / **Benutzerdefinierte App hochladen** → `teams-app.zip` wählen.
4. **Als Tab:** Kanal öffnen → **+** (Tab hinzufügen) → „Draw.io Viewer“ suchen → hinzufügen → Konfigurationsseite mit **Speichern** bestätigen.

**Hinweis:** Wenn „App hochladen“ fehlt, muss im Teams Admin Center unter **Setuprichtlinien** „Benutzerdefinierte Apps hochladen“ aktiviert sein.

---

## Troubleshooting

| Problem | Maßnahme |
|--------|----------|
| **„The operation attempted is invalid“ / Keine Dateien** | Azure: API Permissions prüfen, **Admin Consent** erteilen, beide Teams-Client-IDs unter „Authorized client applications“ mit `access_as_user`. |
| **„Nicht autorisiert“ / 401** | Admin Consent prüfen; Application ID URI in „Expose an API“ muss mit der URL im Manifest übereinstimmen. |
| **App wird beim Tab-Hinzufügen nicht gefunden** | App unter „Apps verwalten“ prüfen; ggf. alte Version entfernen, neue `teams-app.zip` hochladen, 2–3 Min. warten; Teams-Cache leeren und Teams neu starten. |
| **„Speichern“-Button in Konfiguration inaktiv** | Kurz warten (Teams SDK), Seite neu laden (F5). |
| **Authentifizierungsfehler** | `.env` (Client ID, Tenant ID), Redirect URIs und „Expose an API“ in Azure prüfen; 5–10 Min. nach Azure-Änderungen warten. |

Bei anhaltenden Fehlern: Browser-Konsole (F12) auf 401, `consent_required`, `invalid_grant` prüfen.

---

## Lizenz

MIT · Daniel Kirchner
