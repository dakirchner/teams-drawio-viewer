# Setup Guide

This guide covers the complete setup process for the Teams Draw.io Viewer application, from prerequisites through deployment.

## Prerequisites

### Required Software

- **Node.js**: Version 24.0.0 or higher
- **Yarn**: Version 1.22.0 or higher
- **Microsoft 365**: Account with Teams and SharePoint access
- **Azure Subscription**: For Azure AD app registration

### Required Access

- **Azure AD Admin**: Permissions to create app registrations and grant consent
- **Teams Admin**: Permission to upload custom apps (or tenant policy allowing it)

### Development Tools (Optional)

- **Git**: For version control
- **VS Code**: Recommended editor
- **Docker**: For containerized deployment
- **kubectl**: For Kubernetes deployments

## Azure AD App Registration

The application requires an Azure AD app registration to authenticate users and access Microsoft Graph API.

### 1. Create App Registration

1. Navigate to [Azure Portal](https://portal.azure.com)
2. Go to **Azure Active Directory** → **App registrations**
3. Click **New registration**
4. Configure:
   - **Name**: `Teams Draw.io Viewer` (or your preferred name)
   - **Supported account types**: `Accounts in this organizational directory only (Single tenant)`
   - **Redirect URI**: 
     - Type: `Single-page application (SPA)`
     - URI: `https://localhost:3000` (for development)
5. Click **Register**
6. **Save** the following values:
   - **Application (client) ID**
   - **Directory (tenant) ID**

### 2. Configure API Permissions

1. In your app registration, go to **API permissions**
2. Click **Add a permission**
3. Select **Microsoft Graph** → **Delegated permissions**
4. Add the following permissions:
   - `Files.ReadWrite.All` - Read and write SharePoint files
   - `Sites.ReadWrite.All` - Access SharePoint sites
   - `User.Read` - Read user profile
5. Click **Add permissions**
6. **Important**: Click **Grant admin consent for [Your Tenant]**
   - This pre-approves the permissions for all users
   - Without this, users will see a consent prompt

### 3. Expose an API for Teams SSO

1. Go to **Expose an API**
2. Click **Set** next to "Application ID URI"
3. Set the **Application ID URI**:
   ```
   api://<your-hostname>/<client-id>
   ```
   
   **Examples**:
   - Development: `api://localhost:3000/<client-id>`
   - Production: `api://teams-drawio-viewer.example.com/<client-id>`

4. Click **Add a scope**:
   - **Scope name**: `access_as_user`
   - **Who can consent**: `Admins and users`
   - **Admin consent display name**: `Access Draw.io Viewer as user`
   - **Admin consent description**: `Allows Teams to call the app's web APIs as the current user`
   - **User consent display name**: `Access Draw.io Viewer`
   - **User consent description**: `Allows Teams to access the app on your behalf`
   - **State**: `Enabled`
5. Click **Add scope**

### 4. Authorize Teams Client Applications

Teams needs to be authorized to request tokens on behalf of users.

1. Still in **Expose an API**, go to **Authorized client applications**
2. Click **Add a client application**
3. Add **Teams Desktop & Mobile**:
   - **Client ID**: `1fec8e78-bce4-4aaf-ab1b-5451cc387264`
   - Check **Authorized scopes**: `api://<your-hostname>/<client-id>/access_as_user`
4. Click **Add application**
5. Repeat for **Teams Web**:
   - **Client ID**: `5e3ce6c0-2b1f-4285-8d4b-75ee78787346`
   - Check the same scope
6. Click **Add application**

### 5. Configure Authentication

1. Go to **Authentication**
2. Under **Platform configurations** → **Single-page application**
3. Add the following Redirect URIs:

   **Development**:
   ```
   https://localhost:3000
   https://localhost:3000/auth-start
   https://localhost:3000/auth-end
   ```

   **Production** (replace with your domain):
   ```
   https://teams-drawio-viewer.example.com
   https://teams-drawio-viewer.example.com/auth-start
   https://teams-drawio-viewer.example.com/auth-end
   ```

4. Under **Implicit grant and hybrid flows**:
   - ✅ **ID tokens** (used for user sign-in)
   - ✅ **Access tokens** (used for implicit flows)

5. Click **Save**

### Azure Configuration Checklist

Use this checklist to verify your Azure AD setup:

- [ ] App registration created
- [ ] Client ID and Tenant ID noted
- [ ] API permissions added: `Files.ReadWrite.All`, `Sites.ReadWrite.All`, `User.Read`
- [ ] Admin consent granted for all permissions
- [ ] Application ID URI set: `api://<hostname>/<client-id>`
- [ ] Scope `access_as_user` created and enabled
- [ ] Teams Desktop/Mobile client authorized: `1fec8e78-bce4-4aaf-ab1b-5451cc387264`
- [ ] Teams Web client authorized: `5e3ce6c0-2b1f-4285-8d4b-75ee78787346`
- [ ] Redirect URIs configured for SPA platform
- [ ] ID tokens and access tokens enabled

## Application Configuration

### 1. Clone and Install

```bash
# Clone the repository
git clone https://github.com/<your-org>/teams-drawio-viewer.git
cd teams-drawio-viewer

# Install dependencies
yarn install
```

### 2. Environment Configuration

Create a `.env` file in the project root:

```bash
cp .env.example .env
```

Edit `.env` and add your values:

```env
VITE_CLIENT_ID=<your-application-client-id>
VITE_TENANT_ID=<your-directory-tenant-id>
```

**Example**:
```env
VITE_CLIENT_ID=12345678-1234-1234-1234-123456789abc
VITE_TENANT_ID=87654321-4321-4321-4321-cba987654321
```

### 3. Configure Teams Manifest

Edit `public/manifest/manifest.json`:

1. Update `id` with your **Application Client ID**
2. Update `validDomains`:
   ```json
   "validDomains": [
     "localhost:3000",
     "teams-drawio-viewer.example.com"
   ]
   ```
3. Update `webApplicationInfo`:
   ```json
   "webApplicationInfo": {
     "id": "<your-client-id>",
     "resource": "api://<your-hostname>/<your-client-id>"
   }
   ```

**Example**:
```json
{
  "id": "12345678-1234-1234-1234-123456789abc",
  "validDomains": [
    "localhost:3000",
    "teams-drawio-viewer.example.com"
  ],
  "webApplicationInfo": {
    "id": "12345678-1234-1234-1234-123456789abc",
    "resource": "api://teams-drawio-viewer.example.com/12345678-1234-1234-1234-123456789abc"
  }
}
```

## Running the Application

### Development Mode

```bash
yarn dev
```

The application will start at `http://localhost:3000` (or the next available port).

**Note**: For testing in Teams:
- Ensure Azure AD is configured for `localhost:3000`
- Use HTTPS if required by your tenant policies

### Production Build

```bash
# Build the application
yarn build

# Preview the production build locally
yarn preview
```

Built files will be in the `build/` directory.

## Teams Installation

### 1. Package the Teams App

Create a Teams app package (ZIP file) with the manifest and icons:

```bash
cd public/manifest
zip teams-app.zip manifest.json color.png outline.png
```

### 2. Upload to Teams

**Option A: Via Teams Admin Center** (Recommended for production)
1. Go to [Teams Admin Center](https://admin.teams.microsoft.com)
2. Navigate to **Teams apps** → **Manage apps**
3. Click **Upload new app**
4. Upload `teams-app.zip`
5. Approve and publish the app

**Option B: Sideload for Development/Testing**
1. Open **Microsoft Teams**
2. Go to **Apps** in the left sidebar
3. Click **Manage your apps**
4. Click **Upload an app** or **Upload a custom app**
5. Select `teams-app.zip`

**Note**: If the "Upload an app" option is missing:
- Tenant admin must enable custom app uploads
- Go to Teams Admin Center → **Setup policies** → Enable **Upload custom apps**

### 3. Add Tab to Channel

1. Navigate to a Team channel
2. Click **+** (Add a tab)
3. Search for "Draw.io Viewer" (or your app name)
4. Click the app
5. Click **Save** in the configuration page
6. The tab will now display .drawio files from the channel's SharePoint folder

## Icon Customization

The app icon appears in the Teams store, app bar, and tabs. It should align with the draw.io/diagrams.net style.

### Requirements

- **Color icon**: 192×192 px PNG, logo in 120×120 px safe area (center)
- **Outline icon**: 32×32 px PNG, single color on transparent background

### Option 1: Generate with Script

```bash
python3 scripts/generate-icons.py
```

This creates placeholder icons in `public/manifest/`. Customize the script for your design.

### Option 2: Design Manually

1. Create icons in Figma/Sketch/Inkscape
2. Export as PNG:
   - `color.png`: 192×192 px, full color
   - `outline.png`: 32×32 px, single color (#242424), transparent background
3. Save to `public/manifest/`

### Option 3: Edit SVG Source

1. Edit `public/manifest/icon-source.svg`
2. Export with ImageMagick or Inkscape:
   ```bash
   # Color icon
   inkscape icon-source.svg --export-filename=color.png --export-width=192
   
   # Outline icon (adjust colors for outline version)
   inkscape icon-source.svg --export-filename=outline.png --export-width=32
   ```

After updating icons, rebuild the Teams app package and re-upload to Teams.

## Docker Deployment

### Build Docker Image

```bash
cd deploy/dockerFiles
./build.sh
```

This creates a Docker image with Nginx serving the built application.

### Run Docker Container Locally

```bash
docker run -p 8080:80 teams-drawio-viewer:latest
```

Access at `http://localhost:8080`

### Push to Container Registry

```bash
docker tag teams-drawio-viewer:latest your-registry.example.com/teams-drawio-viewer:latest
docker push your-registry.example.com/teams-drawio-viewer:latest
```

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster
- `kubectl` configured with cluster access
- Container registry with the application image

### 1. Create Namespace

```bash
kubectl apply -f deploy/production/namespace.yaml
```

### 2. Configure Secrets

Copy the secret template and fill in your values:

```bash
cp deploy/production/secret.template.yaml deploy/production/secret.yaml
```

Edit `secret.yaml` with your actual values (base64 encoded):

```bash
echo -n "your-client-id" | base64
echo -n "your-tenant-id" | base64
```

Apply the secret:

```bash
kubectl apply -f deploy/production/secret.yaml
```

**Important**: Add `secret.yaml` to `.gitignore` to avoid committing sensitive data.

### 3. Update ConfigMap

Edit `deploy/production/configmap.yaml` with your configuration values.

```bash
kubectl apply -f deploy/production/configmap.yaml
```

### 4. Deploy Application

```bash
# Apply all production manifests
kubectl apply -f deploy/production/

# Or apply individually
kubectl apply -f deploy/production/deployment.yaml
kubectl apply -f deploy/production/service.yaml
kubectl apply -f deploy/production/ingress.yaml
kubectl apply -f deploy/production/hpa.yaml
```

### 5. Verify Deployment

```bash
# Check pod status
kubectl get pods -n teams-drawio-viewer

# Check logs
kubectl logs -n teams-drawio-viewer deployment/teams-drawio-viewer

# Check ingress
kubectl get ingress -n teams-drawio-viewer
```

## SSL/TLS Configuration

Microsoft Teams requires HTTPS for custom apps.

### Option 1: Let's Encrypt with cert-manager

```bash
# Install cert-manager (if not already installed)
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml

# Create ClusterIssuer for Let's Encrypt
kubectl apply -f - <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: admin@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
    - http01:
        ingress:
          class: nginx
EOF
```

Update `deploy/production/ingress.yaml` to use cert-manager:

```yaml
metadata:
  annotations:
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
spec:
  tls:
  - hosts:
    - teams-drawio-viewer.example.com
    secretName: teams-drawio-viewer-tls
```

### Option 2: Manual Certificate

```bash
# Create TLS secret from certificate files
kubectl create secret tls teams-drawio-viewer-tls \
  --cert=path/to/tls.crt \
  --key=path/to/tls.key \
  -n teams-drawio-viewer
```

## Troubleshooting

### Common Issues

#### "The operation attempted is invalid" / No files shown

**Cause**: Missing or incomplete API permissions

**Solution**:
1. Verify all Graph API permissions are added
2. Ensure admin consent is granted
3. Check both Teams client IDs are authorized
4. Wait 5-10 minutes for Azure changes to propagate
5. Clear browser cache and reload Teams

#### "Not authorized" / 401 errors

**Cause**: Authentication configuration mismatch

**Solution**:
1. Verify Application ID URI matches Teams manifest: `api://<hostname>/<client-id>`
2. Check client ID and tenant ID in `.env`
3. Ensure redirect URIs include your hostname
4. Grant admin consent if not done
5. Restart Teams and clear cache

#### App not found when adding tab

**Cause**: Teams app not properly uploaded or cached

**Solution**:
1. Check app is in "Apps" → "Manage your apps"
2. Remove old version if present
3. Re-upload `teams-app.zip`
4. Wait 2-3 minutes for Teams to process
5. Clear Teams cache:
   - Windows: `%appdata%\Microsoft\Teams\Cache`
   - Mac: `~/Library/Application Support/Microsoft/Teams/Cache`
6. Restart Teams

#### "Save" button inactive in configuration

**Cause**: Teams SDK initialization delay

**Solution**:
1. Wait a few seconds
2. Reload the page (F5)
3. Check browser console for SDK errors

#### Authentication fails after Azure changes

**Cause**: Azure AD changes not yet propagated

**Solution**:
1. Wait 5-10 minutes after making Azure changes
2. Clear MSAL cache:
   ```javascript
   // In browser console
   localStorage.clear()
   ```
3. Sign out and sign in again
4. Restart Teams

### Debugging Tools

#### Browser DevTools

- Open Teams in web browser: `https://teams.microsoft.com`
- Press F12 to open DevTools
- Check Console for errors
- Monitor Network tab for failed API calls

#### In-App DevTools (eruda)

Uncomment in [App.tsx](../src/App.tsx#L102):

```typescript
// Uncomment the next line to enable:
useEruda();
```

Toggle with:
- **Keyboard**: Cmd+L (Mac) or Ctrl+L (Windows)
- **Touch**: 3-finger tap

#### Teams Desktop DevTools

- **Windows**: Right-click in Teams → Inspect
- **Mac**: Enable developer mode, then right-click → Inspect Element

### Log Analysis

#### Common Error Patterns

| Error | Meaning | Solution |
|-------|---------|----------|
| `consent_required` | Admin consent not granted | Grant admin consent in Azure AD |
| `invalid_grant` | Token/auth state mismatch | Clear MSAL cache, sign out/in |
| `AADSTS50011` | Redirect URI mismatch | Add redirect URI in Azure AD |
| `AADSTS650053` | App not approved by admin | Publish app in Teams Admin Center |
| `AADSTS700016` | Application not found | Check client ID |

#### Graph API Errors

Check `https://graph.microsoft.com/v1.0/...` responses:

- **401 Unauthorized**: Token invalid or insufficient permissions
- **403 Forbidden**: User lacks SharePoint access
- **404 Not Found**: Team/channel/drive not found
- **429 Too Many Requests**: Rate limit exceeded, implement retry logic

## Next Steps

After successful setup:

1. **Test File Access**: Verify .drawio files appear in the list
2. **Test File Opening**: Ensure files open in diagrams.net
3. **Test Save Functionality**: Edit and save a diagram
4. **Test Permissions**: Check with users who have different SharePoint access levels
5. **Monitor Performance**: Check load times and API response times
6. **Collect Feedback**: Gather user feedback for improvements

## Related Documentation

- [Architecture Overview](./architecture.md) - System design and decisions
- [Component Documentation](./components/index.md) - Component details
