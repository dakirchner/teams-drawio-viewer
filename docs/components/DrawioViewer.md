# DrawioViewer Component

Embedded Draw.io file viewer and editor with real-time save functionality.

## Location

[src/components/DrawioViewer.tsx](../../src/components/DrawioViewer.tsx)

## Purpose

`DrawioViewer` provides an embedded diagrams.net editor within the Teams app. It loads file content from SharePoint via Graph API, displays it in an iframe, and auto-saves changes back to SharePoint using postMessage communication.

## Key Responsibilities

1. **File Loading**: Fetches file XML content via Microsoft Graph API
2. **Embed Integration**: Displays diagrams.net editor in iframe with postMessage API
3. **Auto-Save**: Automatically saves file changes back to SharePoint (debounced)
4. **Status Indicators**: Shows save status (saving, saved, error)
5. **External Actions**: Provides options to open in external diagrams.net, download, copy link

## Component Interface

```typescript
interface DrawioViewerProps {
  file: DrawioFile;      // File to display
  teamId: string;        // Teams team ID for Graph API
  onBack: () => void;    // Callback to return to file list
}

export const DrawioViewer: React.FC<DrawioViewerProps> = ({ file, teamId, onBack }) => {
  // ...
}
```

## State

| State | Type | Description |
|-------|------|-------------|
| `loading` | `boolean` | Whether file content is loading |
| `error` | `string \| null` | Error message if loading/saving failed |
| `fileXml` | `string \| null` | Raw XML content of the .drawio file |
| `saveStatus` | `SaveStatus` | Save state: 'idle', 'saving', 'saved', 'error' |
| `hasUnsavedChanges` | `boolean` | Whether there are pending changes |
| `openingInDrawio` | `boolean` | Whether external open is in progress |
| `showCollaborationHint` | `boolean` | Whether to show collaboration notice |

```typescript
type SaveStatus = 'idle' | 'saving' | 'saved' | 'error';
```

## Behavior

### Data Flow

```mermaid
sequenceDiagram
    participant User
    participant DrawioViewer
    participant Iframe
    participant DiagramsNet
    participant GraphAPI
    participant SharePoint

    User->>DrawioViewer: Opens file
    DrawioViewer->>GraphAPI: getFileContent(teamId, fileId)
    GraphAPI->>SharePoint: GET /drives/.../items/{id}/content
    SharePoint-->>GraphAPI: XML content
    GraphAPI-->>DrawioViewer: File XML
    
    DrawioViewer->>Iframe: Load diagrams.net embed mode
    Iframe->>DiagramsNet: Initialize editor
    DrawioViewer->>Iframe: postMessage({action: 'load', xml: fileXml})
    DiagramsNet-->>Iframe: Render diagram
    
    User->>DiagramsNet: Edits diagram
    DiagramsNet->>Iframe: postMessage({event: 'autosave', xml: newXml})
    Iframe-->>DrawioViewer: Receive autosave event
    DrawioViewer->>DrawioViewer: Debounce (1.5s)
    DrawioViewer->>GraphAPI: saveFileContent(teamId, fileId, xml)
    GraphAPI->>SharePoint: PUT /drives/.../items/{id}/content
    SharePoint-->>GraphAPI: Success
    GraphAPI-->>DrawioViewer: Saved
    DrawioViewer-->>User: Show "Saved" badge
```

### postMessage Protocol

diagrams.net embed mode uses window.postMessage for communication:

**From Viewer → diagrams.net**:
```javascript
iframe.contentWindow.postMessage({
  action: 'load',
  xml: fileXmlContent,
  autosave: 1
}, 'https://embed.diagrams.net');
```

**From diagrams.net → Viewer**:
```javascript
window.addEventListener('message', (evt) => {
  if (evt.data.event === 'init') {
    // Editor ready
  } else if (evt.data.event === 'autosave') {
    // File changed: evt.data.xml
  }
});
```

### Auto-Save Strategy

Debounced save with 1.5-second delay:

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Debouncing: User makes change
    Debouncing --> Debouncing: Another change (reset timer)
    Debouncing --> Saving: 1.5s elapsed
    Saving --> Saved: Save successful
    Saving --> Error: Save failed
    Saved --> Idle: After 3s
    Error --> Idle: User dismisses
```

## Usage

```tsx
import { DrawioViewer } from './components/DrawioViewer';

function FileList() {
  const [selectedFile, setSelectedFile] = useState<DrawioFile | null>(null);

  if (selectedFile) {
    return (
      <DrawioViewer
        file={selectedFile}
        teamId={teamId}
        onBack={() => setSelectedFile(null)}
      />
    );
  }

  return <div>File list...</div>;
}
```

## Key Features

### 1. File Content Loading

Fetches raw XML content via Graph API:

```typescript
const xml = await getFileContent(teamId, file.id);
setFileXml(xml);
```

### 2. Embedded diagrams.net

Iframe with embed mode URL:

```tsx
<iframe
  ref={iframeRef}
  src="https://embed.diagrams.net/?embed=1&ui=min&spin=1&proto=json&configure=1"
  style={{ width: '100%', height: '100%', border: 'none' }}
/>
```

Parameters:
- `embed=1`: Enable embed mode
- `ui=min`: Minimal UI (no file menu)
- `spin=1`: Show spinner while loading
- `proto=json`: Use JSON postMessage protocol
- `configure=1`: Allow configuration via postMessage

### 3. Auto-Save with Debounce

Saves after 1.5 seconds of inactivity:

```typescript
const debouncedSave = useCallback((xml: string) => {
  if (saveTimeoutRef.current) {
    clearTimeout(saveTimeoutRef.current);
  }
  
  setHasUnsavedChanges(true);
  
  saveTimeoutRef.current = setTimeout(async () => {
    try {
      setSaveStatus('saving');
      await saveFileContent(teamId, file.id, xml);
      setSaveStatus('saved');
      setHasUnsavedChanges(false);
    } catch (err) {
      setSaveStatus('error');
    }
  }, 1500);
}, [teamId, file.id]);
```

### 4. Status Indicators

Visual feedback for save operations:

```tsx
{saveStatus === 'saving' && (
  <Badge appearance="tint" color="warning">
    {t('drawio.saving')}
  </Badge>
)}

{saveStatus === 'saved' && (
  <Badge appearance="tint" color="success" icon={<CheckmarkCircleRegular />}>
    {t('drawio.saved')}
  </Badge>
)}
```

### 5. External Actions

**Open in diagrams.net** (full collaboration support):
```typescript
const openInDrawio = () => {
  const url = getDrawioSharePointDirectUrl(file.driveId, file.id);
  window.open(url, '_blank');
};
```

**Download File**:
```typescript
const downloadFile = async () => {
  const downloadUrl = await getFreshDownloadUrl(teamId, file.id);
  window.open(downloadUrl, '_blank');
};
```

**Copy Link**:
```typescript
const copyLink = () => {
  navigator.clipboard.writeText(file.webUrl);
};
```

## Dependencies

### Internal

- [graphApi](../services/graphApi.md): File content operations
- [drawioLinks](../utils/drawioLinks.md): URL generation

### External

- `@fluentui/react-components`: UI components and theming
- `@fluentui/react-icons`: Icons for toolbar
- `react-i18next`: Translation hooks

## Error Handling

### Load Errors

```typescript
catch (err) {
  console.error('[DrawioViewer] Load error:', err);
  setError(err?.message || t('drawio.loadFileError'));
}
```

### Save Errors

```typescript
catch (err) {
  console.error('[DrawioViewer] Save error:', err);
  setSaveStatus('error');
  // Retry logic could be added here
}
```

### postMessage Errors

```typescript
try {
  if (!iframeRef.current?.contentWindow) {
    throw new Error('Iframe not ready');
  }
  
  iframeRef.current.contentWindow.postMessage(message, 'https://embed.diagrams.net');
} catch (err) {
  console.error('Failed to send message to iframe:', err);
}
```

## Localization

Key translation strings:

- `drawio.saving`: "Saving..."
- `drawio.saved`: "Saved"
- `drawio.openInDrawio`: "Open in diagrams.net"
- `drawio.download`: "Download"
- `drawio.copyLink`: "Copy Link"
- `drawio.loadFileError`: "Failed to load file"
- `drawio.collaborationHint`: "For real-time collaboration, open in diagrams.net"

## Performance Considerations

### Debounce Duration

1.5 seconds balances:
- **User Experience**: Not too aggressive, allows continuous editing
- **API Efficiency**: Reduces API calls
- **Data Loss Risk**: Short enough to minimize unsaved work

### Memory Management

Clean up iframe on unmount:

```typescript
useEffect(() => {
  return () => {
    if (saveTimeoutRef.current) {
      clearTimeout(saveTimeoutRef.current);
    }
  };
}, []);
```

### Large Files

For large diagram files (>1MB XML):
- Loading may be slow
- Consider showing file size warning
- Consider streaming or chunked loading

## Security Considerations

### iframe Sandbox

Consider adding sandbox attribute for additional security:

```tsx
<iframe
  sandbox="allow-scripts allow-same-origin allow-forms"
  src="https://embed.diagrams.net/..."
/>
```

### postMessage Origin Validation

Always validate message origin:

```typescript
window.addEventListener('message', (evt) => {
  if (evt.origin !== 'https://embed.diagrams.net') {
    return; // Ignore messages from other origins
  }
  // Process message
});
```

## Related Components

- [FileList](./FileList.md): Parent component that renders DrawioViewer
- [LoadingSpinner](./LoadingSpinner.md): Used during file loading

## Limitations

### Real-Time Collaboration

The embedded viewer does **not** support real-time collaboration:
- Multiple users can edit simultaneously but won't see each other's changes
- Last save wins (potential for overwriting)
- Show hint suggesting external diagrams.net for collaboration

### Offline Support

The viewer requires:
- Active internet connection
- Access to embed.diagrams.net
- Valid authentication token

### Browser Compatibility

Requires modern browser with:
- postMessage API
- localStorage for MSAL
- ES6+ JavaScript features

## Future Enhancements

1. **Conflict Detection**: Detect if file was modified by another user
2. **Version History**: Show previous versions, allow restore
3. **Export Options**: Export to PNG, SVG, PDF
4. **Theming**: Match Teams dark/high-contrast themes
5. **Offline Caching**: Cache file content for offline viewing
