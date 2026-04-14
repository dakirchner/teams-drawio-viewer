# App Component

Main application component that handles Teams SDK initialization and routing between configuration and content modes.

## Location

[src/App.tsx](../../src/App.tsx)

## Purpose

`App` is the root component of the application. It initializes the Microsoft Teams SDK, determines the application mode (configuration vs. content), applies localization, and renders the appropriate view.

## Key Responsibilities

1. **Teams SDK Initialization**: Initializes Microsoft Teams JavaScript SDK and retrieves context
2. **Mode Detection**: Determines if app is in configuration mode or content mode
3. **Locale Application**: Applies Teams language settings to i18next
4. **Routing**: Renders either `TabConfig` or `FileList` based on mode
5. **Optional DevTools**: Provides eruda in-app DevTools integration

## Component Interface

```typescript
const App: React.FC = () => {
  // No props - root component
}
```

## State

| State | Type | Description |
|-------|------|-------------|
| `isConfigMode` | `boolean \| null` | Whether app is in configuration mode. `null` during initialization |

## Behavior

### Initialization Flow

```mermaid
sequenceDiagram
    participant App
    participant TeamsSDK
    participant i18n
    
    App->>TeamsSDK: app.initialize()
    TeamsSDK-->>App: Success
    App->>TeamsSDK: app.getContext()
    TeamsSDK-->>App: Context object
    App->>i18n: applyTeamsLocale(context.app.locale)
    App->>App: Determine mode from context.page.frameContext
    App->>App: Render appropriate view
```

### Mode Detection

The app determines its mode by checking `context.page.frameContext`:

- **`'settings'`**: Configuration mode → Render `TabConfig`
- **Other values**: Content mode → Render `FileList`

### Loading States

```mermaid
stateDiagram-v2
    [*] --> Initializing: Component mounts
    Initializing --> Loading: Teams SDK initialized
    Loading --> ConfigMode: frameContext === 'settings'
    Loading --> ContentMode: frameContext !== 'settings'
    Loading --> Error: SDK initialization fails
    Error --> ContentMode: Fallback (assume content mode)
```

## Usage

```tsx
import App from './App';

// Render at application entry point
root.render(<App />);
```

## Key Features

### 1. Teams Context Integration

Reads critical information from Teams context:

```typescript
const context = await microsoftTeams.app.getContext();

// Access context properties
context.page?.frameContext    // Determines mode
context.app?.locale           // User's language preference
context.team?.groupId         // Team identifier
context.channel?.id           // Channel identifier
```

### 2. Locale Detection

Applies Teams language settings instead of browser language:

```typescript
applyTeamsLocale(context.app?.locale);
// e.g., "de-de" → switches to German
// e.g., "en-us" → switches to English
```

**Why?**: In Teams desktop apps, `navigator.language` may not reflect the user's Teams language setting.

### 3. eruda DevTools Integration (Optional)

Provides in-app developer tools for debugging within Teams mobile/desktop:

```typescript
// Uncomment to enable
useEruda();
```

Toggle methods:
- **Keyboard**: Cmd+L or Ctrl+L
- **Touch**: 3-finger tap

## Dependencies

### Internal

- [TabConfig](./TabConfig.md): Configuration UI component
- [FileList](./FileList.md): Main file browsing component
- [i18n](../../src/i18n/index.ts): Internationalization setup

### External

- `@microsoft/teams-js`: Teams SDK
- `@fluentui/react-components`: Fluent UI theming
- `react-i18next`: Translation hooks
- `eruda`: In-app DevTools (dynamically imported)

## Error Handling

### SDK Initialization Failure

If Teams SDK fails to initialize:

```typescript
catch (error) {
  console.error('Failed to initialize Teams:', error);
  setIsConfigMode(false); // Fallback to content mode
}
```

This ensures the app remains functional even outside Teams (e.g., during development).

## Related Components

- [TabConfig](./TabConfig.md): Rendered in configuration mode
- [FileList](./FileList.md): Rendered in content mode
- [LoadingSpinner](./LoadingSpinner.md): Used during initialization

## Code Example

```tsx
// App component structure
const App: React.FC = () => {
  const { t } = useTranslation();
  const [isConfigMode, setIsConfigMode] = useState<boolean | null>(null);

  useEffect(() => {
    const checkMode = async () => {
      try {
        await microsoftTeams.app.initialize();
        const context = await microsoftTeams.app.getContext();
        
        applyTeamsLocale(context.app?.locale);
        
        const isConfig = context.page?.frameContext === 'settings';
        setIsConfigMode(isConfig);
      } catch (error) {
        console.error('Failed to initialize Teams:', error);
        setIsConfigMode(false);
      }
    };

    checkMode();
  }, []);

  if (isConfigMode === null) {
    return <LoadingIndicator />;
  }

  if (isConfigMode) {
    return <TabConfig />;
  }

  return (
    <FluentProvider theme={webLightTheme}>
      <div className="app">
        <FileList />
      </div>
    </FluentProvider>
  );
};
```

## Testing Considerations

### Testing in Teams

1. Deploy to a public HTTPS endpoint
2. Configure Azure AD with the correct hostname
3. Upload app package to Teams
4. Add as tab to test channel

### Testing Configuration Mode

Add tab to channel → triggers configuration mode display

### Testing Content Mode

Click on existing tab → displays file list

### Testing Locale

Change Teams language:
- Teams → Settings → General → Language
- Reload app
- Verify language switches

## Performance Notes

- Teams SDK initialization is async and blocks mode detection
- Context retrieval is fast (<100ms typically)
- eruda is dynamically imported to avoid bloating main bundle
- Loading state prevents flashing/stuttering during initialization
