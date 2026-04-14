#!/bin/bash

# Setup-Script für Teams Draw.io Viewer
# Führt alle notwendigen Setup-Schritte aus

set -e  # Bei Fehler abbrechen

echo "🚀 Teams Draw.io Viewer Setup"
echo "================================"
echo ""

# Farben für Output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Funktion für Erfolgsmeldungen
success() {
    echo -e "${GREEN}✓${NC} $1"
}

# Funktion für Warnungen
warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Funktion für Fehler
error() {
    echo -e "${RED}✗${NC} $1"
}

# Schritt 1: Node.js prüfen
echo "1. Prüfe Node.js Installation..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node -v)
    success "Node.js ist installiert: $NODE_VERSION"
else
    error "Node.js ist nicht installiert!"
    echo "   Bitte installiere Node.js 24+ von https://nodejs.org"
    exit 1
fi
echo ""

# Schritt 2: Dependencies installieren
echo "2. Installiere Dependencies..."
if yarn install; then
    success "Dependencies erfolgreich installiert"
else
    error "Fehler beim Installieren der Dependencies"
    exit 1
fi
echo ""

# Schritt 3: .env-Datei erstellen
echo "3. Erstelle .env-Datei..."
if [ ! -f .env ]; then
    cp .env.example .env
    success ".env-Datei erstellt"
    warning "Bitte fülle die .env-Datei mit deinen Azure AD Credentials aus!"
    echo "   Öffne .env und trage ein:"
    echo "   - REACT_APP_CLIENT_ID"
    echo "   - REACT_APP_TENANT_ID"
else
    warning ".env existiert bereits - überspringe"
fi
echo ""

# Schritt 4: Icons generieren
echo "4. Generiere App-Icons..."
if command -v python3 &> /dev/null; then
    if python3 -c "import PIL" &> /dev/null; then
        if python3 scripts/generate-icons.py; then
            success "Icons erfolgreich generiert"
        else
            warning "Icons konnten nicht automatisch generiert werden"
            echo "   Du kannst sie später manuell erstellen (siehe public/manifest/README.md)"
        fi
    else
        warning "Pillow ist nicht installiert"
        echo "   Installiere mit: pip3 install pillow"
        echo "   Oder erstelle die Icons manuell (siehe public/manifest/README.md)"
    fi
else
    warning "Python3 nicht gefunden - Icons müssen manuell erstellt werden"
    echo "   Siehe: public/manifest/README.md"
fi
echo ""

# Schritt 5: Zusammenfassung
echo "================================"
echo "✅ Setup abgeschlossen!"
echo ""
echo "Nächste Schritte:"
echo ""
echo "1. Azure AD App registrieren:"
echo "   → https://portal.azure.com"
echo "   → Azure Active Directory → App registrations"
echo "   → Siehe SETUP.md für Details"
echo ""
echo "2. .env-Datei ausfüllen:"
echo "   → Öffne .env und trage Azure AD Credentials ein"
echo ""
echo "3. Manifest anpassen:"
echo "   → Öffne public/manifest/manifest.json"
echo "   → Ersetze alle {{PLATZHALTER}}"
echo ""
echo "4. Development Server starten:"
echo "   → yarn dev"
echo ""
echo "5. App in Teams testen:"
echo "   → Siehe SETUP.md Teil 3"
echo ""
echo "Ausführliche Anleitung: siehe SETUP.md"
echo "================================"
