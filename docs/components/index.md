# Component Index

This document provides an overview of all components and services in the Teams Draw.io Viewer application.

## Component Hierarchy

```mermaid
graph TD
    A[App] --> B[TabConfig]
    A --> C[FileList]
    C --> D[FileItem]
    C --> E[DrawioViewer]
    C --> F[LoadingSpinner]
    B --> F
    E --> F
```

## UI Components

### Core Components

| Component | Purpose | Location |
|-----------|---------|----------|
| **[App](./App.md)** | Root component, SDK initialization, routing | [src/App.tsx](../../src/App.tsx) |
| **[TabConfig](./TabConfig.md)** | Configuration page for tab setup | [src/components/TabConfig.tsx](../../src/components/TabConfig.tsx) |
| **[FileList](./FileList.md)** | Main file browser with search | [src/components/FileList.tsx](../../src/components/FileList.tsx) |
| **[FileItem](./FileItem.md)** | Individual file list item | [src/components/FileItem.tsx](../../src/components/FileItem.tsx) |
| **[DrawioViewer](./DrawioViewer.md)** | Embedded diagram viewer/editor | [src/components/DrawioViewer.tsx](../../src/components/DrawioViewer.tsx) |

### Helper Components

| Component | Purpose | Location |
|-----------|---------|----------|
| **[LoadingSpinner](./LoadingSpinner.md)** | Loading indicator | [src/components/LoadingSpinner.tsx](../../src/components/LoadingSpinner.tsx) |

## Service Modules

### Authentication & API

| Service | Purpose | Location |
|---------|---------|----------|
| **[teamsAuth](./teamsAuth.md)** | Teams SDK integration, SSO token | [src/services/teamsAuth.ts](../../src/services/teamsAuth.ts) |
| **[graphApi](./graphApi.md)** | Microsoft Graph API client | [src/services/graphApi.ts](../../src/services/graphApi.ts) |

### Utilities

| Utility | Purpose | Location |
|---------|---------|----------|
| **[drawioLinks](./drawioLinks.md)** | URL generation for diagrams.net | [src/utils/drawioLinks.ts](../../src/utils/drawioLinks.ts) |
| **[i18n](./i18n.md)** | Internationalization setup | [src/i18n/index.ts](../../src/i18n/index.ts) |

## Component Relationships

### Data Flow

```mermaid
graph LR
    A[App] --> B[FileList]
    B --> C[teamsAuth]
    B --> D[graphApi]
    D --> E[Microsoft Graph]
    B --> F[FileItem]
    B --> G[DrawioViewer]
    G --> D
    G --> H[drawioLinks]
    H --> I[diagrams.net]
```

### State Management

```mermaid
graph TD
    A[App] -->|isConfigMode| B[TabConfig]
    A -->|!isConfigMode| C[FileList]
    C -->|files, search| D[FileItem]
    C -->|selectedFile| E[DrawioViewer]
    E -->|fileXml, saveStatus| F[Auto-save]
```

## Component Categories

### Presentation Components

Components that primarily render UI:
- [TabConfig](./TabConfig.md)
- [FileItem](./FileItem.md)
- [LoadingSpinner](./LoadingSpinner.md)

### Container Components

Components that manage state and data:
- [App](./App.md)
- [FileList](./FileList.md)
- [DrawioViewer](./DrawioViewer.md)

### Service Modules

Stateless modules providing functionality:
- [teamsAuth](./teamsAuth.md)
- [graphApi](./graphApi.md)
- [drawioLinks](./drawioLinks.md)
- [i18n](./i18n.md)

## Feature Map

Map of features to implementing components:

### Authentication
- Primary: [graphApi](./graphApi.md) (MSAL integration)
- Supporting: [teamsAuth](./teamsAuth.md) (Teams SSO)
- Consuming: [FileList](./FileList.md), [DrawioViewer](./DrawioViewer.md)

### File Management
- Listing: [FileList](./FileList.md)
- Display: [FileItem](./FileItem.md)
- Viewing/Editing: [DrawioViewer](./DrawioViewer.md)
- API: [graphApi](./graphApi.md)

### Search & Filter
- Implementation: [FileList](./FileList.md)
- Algorithm: Case-insensitive substring match on name and path

### File Opening
- URL Generation: [drawioLinks](./drawioLinks.md)
- Embedded: [DrawioViewer](./DrawioViewer.md)
- External: [FileItem](./FileItem.md), [DrawioViewer](./DrawioViewer.md)

### Localization
- Setup: [i18n](./i18n.md)
- Locale Detection: [App](./App.md)
- Usage: All UI components

### Configuration
- UI: [TabConfig](./TabConfig.md)
- Mode Detection: [App](./App.md)

## Dependencies Matrix

| Component | Teams SDK | MSAL | Fluent UI | i18next | Graph API |
|-----------|:---------:|:----:|:---------:|:-------:|:---------:|
| App | ✅ | - | ✅ | ✅ | - |
| TabConfig | ✅ | - | ✅ | ✅ | - |
| FileList | - | - | ✅ | ✅ | ✅ |
| FileItem | - | - | ✅ | ✅ | - |
| DrawioViewer | - | - | ✅ | ✅ | ✅ |
| LoadingSpinner | - | - | ✅ | - | - |
| teamsAuth | ✅ | - | - | - | - |
| graphApi | - | ✅ | - | - | ✅ |

## Extension Guide

### Adding a New Component

1. Create component file in `src/components/`
2. Create documentation file in `docs/components/`
3. Update this index
4. Update parent component to render new component
5. Add to dependency matrix if using external libraries

### Adding a New Service

1. Create service file in `src/services/` or `src/utils/`
2. Create documentation file in `docs/components/`
3. Update this index
4. Import and use in relevant components

### Adding a New Feature

1. Identify which components need modification
2. Update component documentation
3. Update architecture diagrams
4. Add to feature map above
5. Consider i18n requirements

## Common Patterns

### Error Handling

All components follow consistent error handling:
```typescript
try {
  // Operation
} catch (err: any) {
  console.error('[ComponentName] Error:', err);
  setError(err?.message || 'Fallback error message');
}
```

### Loading States

Components use boolean `loading` state:
```typescript
const [loading, setLoading] = useState(true);

if (loading) {
  return <LoadingSpinner />;
}
```

### Localization

All user-facing strings use i18next:
```typescript
const { t } = useTranslation();
return <div>{t('key')}</div>;
```

### API Calls

API calls are wrapped in async functions with try-catch:
```typescript
const loadData = async () => {
  try {
    setLoading(true);
    const data = await apiCall();
    setState(data);
  } catch (err) {
    setError(err.message);
  } finally {
    setLoading(false);
  }
};
```

## Testing Strategy

### Unit Tests

Focus on:
- Service modules (pure functions)
- Utility functions
- Data transformations

### Integration Tests

Focus on:
- Component interactions
- API call sequences
- Authentication flows

### E2E Tests

Focus on:
- User workflows (search → open → edit → save)
- Error scenarios
- Cross-browser compatibility

## Performance Optimization

### Current Optimizations

- **Code Splitting**: Dynamic import of eruda
- **Debounced Save**: 1.5s delay on auto-save
- **Silent Token Refresh**: Background token renewal

### Future Optimizations

- **Virtual Scrolling**: For large file lists
- **Memoization**: Expensive computations (search filter)
- **Lazy Loading**: Load diagrams.net iframe on demand
- **Service Worker**: Offline support and caching

## Related Documentation

- [Architecture](../architecture.md): System design and decisions
- [Setup Guide](../setup.md): Installation and configuration
