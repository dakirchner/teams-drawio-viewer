# Architecture

Teams Draw.io Viewer is a Microsoft Teams tab application that enables users to browse and open Draw.io diagram files stored in SharePoint channels, with direct integration to diagrams.net for editing.

## System Overview

The application serves as a bridge between Microsoft Teams, SharePoint (via Microsoft Graph API), and diagrams.net. It provides a seamless user experience for discovering and editing diagram files without leaving the Teams environment.

### High-Level Flow

```mermaid
graph TD
    A[User in Teams Channel] --> B[Teams Tab: Draw.io Viewer]
    B --> C[Teams SSO Authentication]
    C --> D[Microsoft Graph API]
    D --> E[SharePoint Channel Files]
    B --> F[diagrams.net Editor]
    F --> E
```

## Architecture Diagram

```mermaid
graph TB
    subgraph "Microsoft Teams"
        UI[React App UI]
        TeamsSDK[Teams JS SDK]
    end
    
    subgraph "Authentication Layer"
        MSAL[MSAL Browser]
        NAA[Nested App Auth]
        SSO[Teams SSO]
    end
    
    subgraph "Services Layer"
        TeamsAuth[teamsAuth.ts]
        GraphAPI[graphApi.ts]
        DrawioLinks[drawioLinks.ts]
    end
    
    subgraph "Components"
        App[App.tsx]
        TabConfig[TabConfig.tsx]
        FileList[FileList.tsx]
        FileItem[FileItem.tsx]
        DrawioViewer[DrawioViewer.tsx]
        LoadingSpinner[LoadingSpinner.tsx]
    end
    
    subgraph "External Services"
        MicrosoftGraph[Microsoft Graph API]
        SharePoint[SharePoint]
        Diagrams[diagrams.net]
    end
    
    UI --> TeamsSDK
    UI --> App
    App --> TabConfig
    App --> FileList
    FileList --> FileItem
    FileList --> DrawioViewer
    FileList --> LoadingSpinner
    
    TeamsSDK --> TeamsAuth
    TeamsAuth --> MSAL
    TeamsAuth --> NAA
    TeamsAuth --> SSO
    
    GraphAPI --> MSAL
    GraphAPI --> MicrosoftGraph
    MicrosoftGraph --> SharePoint
    
    DrawioViewer --> GraphAPI
    DrawioViewer --> DrawioLinks
    DrawioLinks --> Diagrams
    
    FileItem --> DrawioLinks
```

## Core Technologies

| Technology | Purpose | Version |
|------------|---------|---------|
| **React** | UI framework | ^18.3.1 |
| **TypeScript** | Type-safe development | ^5.9.3 |
| **Vite** | Build tool and dev server | ^5.4.11 |
| **Microsoft Teams JS SDK** | Teams integration | ^2.48.0 |
| **@azure/msal-browser** | Authentication (MSAL) | ^5.1.0 |
| **Fluent UI React Components** | Microsoft design system | ^9.72.10 |
| **i18next / react-i18next** | Internationalization | ^25.8.7 / ^16.5.4 |

## Key Design Decisions

### 1. Authentication Strategy

**Decision**: Use Nested App Auth (NAA) with fallback to standard MSAL

**Context**: Teams applications require secure authentication without disrupting user flow. NAA provides seamless authentication within Teams without popups.

**Implementation**:
- Primary: MSAL Nested App Auth (NAA) for Teams/Outlook/Office hosts
- Fallback: Standard MSAL PublicClientApplication with popup/redirect flows
- Token acquisition: Silent token refresh with interactive fallback

**Benefits**:
- No popup blockers or redirect interruptions in Teams
- Seamless user experience
- Graceful degradation for unsupported environments

### 2. File Opening Strategy

**Decision**: Support multiple opening modes with SharePoint direct URL as primary

**Context**: diagrams.net has limited support for programmatic SharePoint file opening. Multiple strategies ensure maximum compatibility.

**Modes**:
1. **Embedded Viewer**: Loads file content via Graph API, displays in iframe with postMessage communication
2. **Direct SharePoint URL**: `#W{driveId}/{itemId}` format for collaboration support
3. **OneDrive Mode**: Opens diagrams.net with OneDrive picker for manual navigation
4. **Content URL**: Opens file from direct download URL

**Trade-offs**:
- Embedded viewer: Best integration, limited collaboration
- Direct URL: Full collaboration, requires correct driveId/itemId
- OneDrive mode: Most reliable, manual navigation required

### 3. Internationalization

**Decision**: Detect language from Teams context, fallback to browser locale

**Context**: Teams desktop app may not reflect user's Teams language in `navigator.language`

**Implementation**:
- Read `context.app.locale` from Teams SDK after initialization
- Apply language dynamically using i18next
- Support German (de) and English (en) with German as fallback

### 4. Development Tools Integration

**Decision**: Include eruda in-app DevTools (production-optional)

**Context**: Testing and debugging within Teams mobile/desktop requires alternative to browser DevTools

**Implementation**:
- Dynamically imported eruda module (tree-shakeable)
- Hidden by default, toggle with Cmd+L or 3-finger tap
- Commented out in production by default (easy to enable for support)

## Component Architecture

### Application Modes

The app operates in two distinct modes based on Teams context:

1. **Configuration Mode** (`frameContext === 'settings'`)
   - Shown when user adds tab to channel
   - Renders `TabConfig` component
   - Allows user to confirm tab addition

2. **Content Mode** (default)
   - Shown when tab is active in channel
   - Renders `FileList` component
   - Displays and manages Draw.io files

### State Management

**Approach**: React hooks and local state (no global state library)

**Rationale**:
- Application is relatively simple with limited shared state
- Props drilling is manageable with current component depth
- Authentication state managed via MSAL
- File data fetched on-demand via Graph API

### Data Flow

```mermaid
sequenceDiagram
    participant User
    participant App
    participant TeamsSDK
    participant MSAL
    participant GraphAPI
    participant SharePoint
    participant Diagrams

    User->>App: Opens Teams Tab
    App->>TeamsSDK: Initialize & Get Context
    TeamsSDK-->>App: Context (teamId, channelId, locale)
    App->>App: Apply locale, determine mode
    
    alt Configuration Mode
        App->>User: Show TabConfig
        User->>App: Clicks Save
        App->>TeamsSDK: Save settings
    else Content Mode
        App->>MSAL: Get access token (silent)
        alt Token cached
            MSAL-->>App: Return token
        else Token expired
            MSAL->>User: Interactive login
            User-->>MSAL: Credentials
            MSAL-->>App: Return token
        end
        
        App->>GraphAPI: List files (teamId, channelId, token)
        GraphAPI->>SharePoint: GET /drives/.../root/children
        SharePoint-->>GraphAPI: File metadata
        GraphAPI-->>App: Filtered .drawio files
        
        User->>App: Clicks "Open"
        App->>Diagrams: Redirect to diagrams.net
        Diagrams->>SharePoint: Load file
        User->>Diagrams: Edits file
        Diagrams->>SharePoint: Save changes
    end
```

## Security Considerations

### Authentication & Authorization

- **SSO**: Uses Teams Single Sign-On via MSAL
- **Least Privilege**: Requests only required Graph API scopes:
  - `Files.ReadWrite.All`: Read/write SharePoint files
  - `Sites.ReadWrite.All`: Access SharePoint sites
  - `User.Read`: Basic user profile
- **Token Storage**: MSAL handles secure token storage in localStorage
- **Admin Consent**: Requires tenant admin to pre-consent permissions

### Data Protection

- **Client-Side Only**: No backend server, all operations from browser
- **No Data Persistence**: File content not cached beyond session
- **HTTPS Only**: All communication over secure channels
- **CORS**: Microsoft Graph API handles CORS headers

### Azure AD App Registration

Required configuration:
- **Application ID URI**: `api://{hostname}/{clientId}` for Teams SSO
- **Authorized Clients**: Pre-authorize Teams client IDs (desktop, mobile, web)
- **Redirect URIs**: SPA-type redirects for authentication flows
- **Implicit Grant**: ID tokens and access tokens enabled for SPA

## Performance Considerations

### Build Optimization

- **Vite**: Fast HMR during development, optimized production builds
- **Code Splitting**: Dynamic imports for optional features (eruda)
- **Tree Shaking**: Unused code eliminated in production bundle

### Runtime Optimization

- **Lazy Loading**: File content loaded on-demand when opened
- **Debounced Save**: Auto-save with 1.5s debounce to prevent excessive API calls
- **Silent Token Refresh**: Background token renewal without user interaction

### Loading States

- Comprehensive loading indicators for all async operations
- Error boundaries for graceful failure handling
- Optimistic UI updates where appropriate

## Deployment Architecture

### Production Deployment

```mermaid
graph LR
    A[GitHub Repository] --> B[Docker Build]
    B --> C[Container Registry]
    C --> D[Kubernetes Cluster]
    D --> E[Nginx Pod]
    E --> F[Ingress]
    F --> G[Users in Teams]
```

### Infrastructure Components

- **Docker**: Containerized application with Nginx web server
- **Kubernetes**: Orchestration with deployment, service, ingress, HPA
- **ConfigMap**: Environment-specific configuration (client ID, tenant ID)
- **Secret**: Sensitive configuration (stored separately)
- **Ingress**: TLS termination and routing

### Configuration Management

- **Development**: `.env` file with `VITE_CLIENT_ID` and `VITE_TENANT_ID`
- **Production**: Kubernetes ConfigMap injected at runtime
- **Build-time**: Vite embeds environment variables during build

## Extension Points

### Adding New File Types

To support additional diagram formats:

1. Update `DRAWIO_EXTENSIONS` in [graphApi.ts](../src/services/graphApi.ts)
2. Update file filtering logic in `listDrawioFiles()`
3. Add corresponding icons/labels if needed

### Adding New Languages

To add a new language:

1. Create `src/i18n/locales/{lang}.json` with translations
2. Update `supportedLngs` in [i18n/index.ts](../src/i18n/index.ts)
3. Update language detection logic if needed

### Custom Authentication Flow

To implement custom authentication:

1. Modify `getMsalInstance()` in [graphApi.ts](../src/services/graphApi.ts)
2. Update Azure AD app registration configuration
3. Adjust token acquisition logic in `getAccessToken()`

## Monitoring & Debugging

### Console Logging

Strategic console logging throughout:
- `[AUTH]` prefix: Authentication events
- `[DrawioViewer]` prefix: File operations
- Standard `console.error()` for errors

### In-App DevTools

- **eruda**: Mobile-friendly DevTools within Teams
- Toggle with Cmd+L keyboard shortcut or 3-finger tap
- Hidden by default, uncomment `useEruda()` in App.tsx to enable

### Teams Debugging

- F12 DevTools in Teams desktop (Windows) or web client
- Check Network tab for Graph API calls
- Monitor Console for SDK initialization errors

## Related Documentation

- [Setup Guide](./setup.md) - Detailed installation and configuration
- [Component Documentation](./components/index.md) - Individual component details
