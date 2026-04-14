# FileList Component

Displays a searchable, sortable list of Draw.io files from the current Teams channel's SharePoint folder.

## Location

[src/components/FileList.tsx](../../src/components/FileList.tsx)

## Purpose

`FileList` is the main content view of the application. It authenticates users, fetches Draw.io files from SharePoint via Microsoft Graph API, and presents them in a searchable list with options to open in diagrams.net.

## Key Responsibilities

1. **Authentication**: Obtains Microsoft Graph access token via MSAL
2. **File Fetching**: Retrieves .drawio and .xml files from channel SharePoint folder
3. **Search/Filter**: Enables users to filter files by name or path
4. **File Display**: Shows file list with metadata (name, path, modified date)
5. **File Actions**: Provides "Open" functionality to launch files in diagrams.net
6. **Embedded Viewer**: Optionally embeds DrawioViewer for in-app editing

## Component Interface

```typescript
export interface DrawioFile {
  id: string;
  name: string;
  webUrl: string;
  path?: string; // Display path (e.g., "Dokumente > General > trash")
  lastModified: string;
  driveId: string;
  itemId: string;
}

const FileList: React.FC = () => {
  // No props
}
```

## State

| State | Type | Description |
|-------|------|-------------|
| `files` | `DrawioFile[]` | All fetched Draw.io files |
| `displayFiles` | `DrawioFile[]` | Filtered subset based on search |
| `search` | `string` | Current search query |
| `loading` | `boolean` | Whether files are being loaded |
| `error` | `string \| null` | Error message if loading failed |
| `selectedFile` | `DrawioFile \| null` | File currently open in viewer |
| `teamId` | `string \| null` | Current Teams team ID |

## Behavior

### Data Flow

```mermaid
sequenceDiagram
    participant User
    participant FileList
    participant MSAL
    participant GraphAPI
    participant SharePoint
    participant DrawioViewer

    User->>FileList: Opens tab
    FileList->>MSAL: getAccessToken()
    alt Token cached
        MSAL-->>FileList: Return token
    else Token requires renewal
        MSAL->>User: Login prompt
        User-->>MSAL: Authenticate
        MSAL-->>FileList: Return token
    end
    
    FileList->>GraphAPI: listDrawioFiles(teamId, token)
    GraphAPI->>SharePoint: GET /drives/.../root/children
    SharePoint-->>GraphAPI: File metadata
    GraphAPI-->>FileList: Filtered .drawio files
    FileList-->>User: Display file list
    
    User->>FileList: Searches "diagram"
    FileList->>FileList: Filter files by name/path
    FileList-->>User: Display filtered results
    
    User->>FileList: Clicks "Open" on file
    FileList->>DrawioViewer: Pass file & teamId
    DrawioViewer-->>User: Show embedded editor
```

### Search Algorithm

Files are filtered by case-insensitive substring match on:
- File name
- Display path (folder structure)

```typescript
const filtered = files.filter(file => {
  const query = search.toLowerCase();
  return (
    file.name.toLowerCase().includes(query) ||
    file.path?.toLowerCase().includes(query)
  );
});
```

## Usage

```tsx
import { FileList } from './components/FileList';

function App() {
  return <FileList />;
}
```

## Key Features

### 1. Authentication

Uses MSAL to obtain Graph API access token:

```typescript
const token = await getAccessToken();
```

Handles multiple scenarios:
- **Silent**: Token available in cache
- **Interactive**: Requires user login (popup or redirect)
- **Nested App Auth (NAA)**: Seamless in Teams without popup

### 2. File Loading

Fetches files via [graphApi.ts](../../src/services/graphApi.ts):

```typescript
const fetchedFiles = await listDrawioFiles(teamId, token);
setFiles(fetchedFiles);
```

Filters for extensions: `.drawio`, `.drawio.xml`, `.drawio.svg`, `.drawio.png`, `.xml`

### 3. Search Functionality

Real-time search as user types:

```tsx
<SearchBox
  placeholder={t('searchFiles')}
  value={search}
  onChange={(_, data) => setSearch(data.value)}
/>
```

### 4. File Opening Modes

Users can open files in multiple ways:

**Option 1: Embedded Viewer** (default if selected)
```typescript
setSelectedFile(file); // Renders DrawioViewer component
```

**Option 2: External diagrams.net**
```typescript
const url = getDrawioSharePointDirectUrl(file.driveId, file.id);
window.open(url, '_blank');
```

### 5. Loading & Error States

- **Loading**: Shows spinner while fetching files
- **Empty**: Message when no files found
- **Error**: Displays error message with potential causes

## Dependencies

### Internal

- [teamsAuth](../services/teamsAuth.md): Teams context retrieval
- [graphApi](../services/graphApi.md): File fetching and authentication
- [drawioLinks](../utils/drawioLinks.md): URL generation for diagrams.net
- [DrawioViewer](./DrawioViewer.md): Embedded file viewer
- [FileItem](./FileItem.md): Individual file list item
- [LoadingSpinner](./LoadingSpinner.md): Loading indicator

### External

- `@fluentui/react-components`: UI components (Button, SearchBox, Spinner, etc.)
- `@fluentui/react-icons`: Icons for UI
- `react-i18next`: Translation hooks

## Error Handling

### Authentication Errors

```typescript
catch (err) {
  if (err.message.includes('consent_required')) {
    setError('Admin consent required for Graph API permissions');
  } else if (err.message.includes('interaction_required')) {
    setError('Please sign in again');
  } else {
    setError('Failed to authenticate');
  }
}
```

### API Errors

```typescript
catch (err) {
  console.error('Failed to load files:', err);
  setError(err?.message || 'Failed to load Draw.io files');
}
```

## Localization

All user-facing text is internationalized:

```typescript
{t('searchFiles')}
{t('noFilesFound')}
{t('loadingFiles')}
{t('openFile')}
```

Translations in:
- [en.json](../../src/i18n/locales/en.json)
- [de.json](../../src/i18n/locales/de.json)

## Performance Considerations

### Debounced Search

Search filter applies instantly (no debounce) because:
- Filtering is a simple in-memory operation
- No API calls triggered by search
- List is typically small (<100 files)

### Memoization Opportunity

For large file lists, consider memoizing the filter operation:

```typescript
const displayFiles = useMemo(() => {
  return files.filter(file => {
    const query = search.toLowerCase();
    return (
      file.name.toLowerCase().includes(query) ||
      file.path?.toLowerCase().includes(query)
    );
  });
}, [files, search]);
```

## Related Components

- [App](./App.md): Parent component that renders FileList
- [DrawioViewer](./DrawioViewer.md): Embedded file viewer
- [FileItem](./FileItem.md): Individual file in list
- [TabConfig](./TabConfig.md): Configuration mode component

## Code Example

```tsx
export const FileList: React.FC = () => {
  const { t } = useTranslation();
  const [files, setFiles] = useState<DrawioFile[]>([]);
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [selectedFile, setSelectedFile] = useState<DrawioFile | null>(null);

  useEffect(() => {
    loadFiles();
  }, []);

  const loadFiles = async () => {
    try {
      setLoading(true);
      const token = await getAccessToken();
      const context = await initializeTeams();
      const fetchedFiles = await listDrawioFiles(context.teamId, token);
      setFiles(fetchedFiles);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const displayFiles = files.filter(file => {
    const query = search.toLowerCase();
    return (
      file.name.toLowerCase().includes(query) ||
      file.path?.toLowerCase().includes(query)
    );
  });

  if (selectedFile) {
    return (
      <DrawioViewer
        file={selectedFile}
        teamId={teamId}
        onBack={() => setSelectedFile(null)}
      />
    );
  }

  return (
    <div className="file-list">
      <SearchBox
        value={search}
        onChange={(_, data) => setSearch(data.value)}
      />
      {loading ? (
        <LoadingSpinner />
      ) : (
        displayFiles.map(file => (
          <FileItem
            key={file.id}
            file={file}
            onOpen={() => setSelectedFile(file)}
          />
        ))
      )}
    </div>
  );
};
```

## Testing Considerations

### Test Scenarios

1. **Empty Channel**: No .drawio files in SharePoint
2. **Large File List**: 50+ files to test performance
3. **Search Functionality**: Filter by partial name, folder path
4. **Authentication**: Token refresh, login required
5. **Network Errors**: API failure, timeout
6. **File Opening**: Click "Open", embedded viewer loads

### Mock Data

Use mock files for testing:

```typescript
const mockFiles: DrawioFile[] = [
  {
    id: '123',
    name: 'Architecture.drawio',
    webUrl: 'https://...',
    path: 'Documents > Diagrams',
    lastModified: '2024-02-19T10:00:00Z',
    driveId: 'abc',
    itemId: '123'
  }
];
```
