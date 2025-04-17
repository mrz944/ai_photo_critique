# System Patterns: PhotoCritiqueAI

## Architecture Overview

The application follows a standard Rails MVC architecture with additional components for AI integration and real-time updates:

```mermaid
graph TD
    Client[Client Browser] -->|Upload Photo| Server[Rails Server]
    Server -->|Store| DB[(Database)]
    Server -->|Store| Storage[(Active Storage)]
    Server -->|Queue Job| Queue[Background Job]
    Queue -->|Process| AI[Claude AI Service]
    AI -->|Return Analysis| Queue
    Queue -->|Update| DB
    Queue -->|Broadcast| WS[WebSocket]
    WS -->|Update UI| Client
```

## Key Components

### 1. Photo Management
- **Model**: `Photo` with ActiveStorage attachment for image
- **Controller**: `PhotosController` for handling uploads and display
- **Views**: Upload interface and analysis display

### 2. EXIF Data Processing
- **Service**: `ExifExtractorService` extracts metadata from uploaded images
- **Helper**: `ExifHelper` formats EXIF data for display
- **Storage**: EXIF data stored as JSON in the photos table

### 3. AI Analysis Pipeline
- **Job**: `AnalyzePhotoJob` processes photos asynchronously
- **Service**: `ClaudeService` interfaces with AWS Bedrock API
- **Processing**: Image is resized and optimized before analysis
- **Storage**: Analysis results and highlight data stored in the photos table

### 4. Real-time Updates
- **Channel**: `PhotoAnalysisChannel` for WebSocket communication
- **Broadcasting**: Job broadcasts results when analysis is complete
- **Client**: JavaScript controller subscribes to updates

## Data Flow

1. **Upload Flow**:
   ```
   User → Upload Photo → Extract EXIF → Save Photo → Queue Analysis Job → Return ID
   ```

2. **Analysis Flow**:
   ```
   Job → Prepare Image → Call Claude API → Process Response → Save Results → Broadcast Update
   ```

3. **Display Flow**:
   ```
   Client → Subscribe to Channel → Receive Update → Render Analysis → Display Highlights
   ```

## Design Patterns

### 1. Service Objects
Services encapsulate complex business logic:
- `ExifExtractorService`: Extracts and normalizes EXIF data
- `ClaudeService`: Handles AI API communication and response processing

### 2. Background Processing
- Uses GoodJob for background processing to handle time-consuming tasks
- Ensures responsive user experience during analysis

### 3. Pub/Sub Pattern
- ActionCable implements publish-subscribe pattern for real-time updates
- Clients subscribe to specific channels based on photo ID

### 4. Frontend Controllers
- Stimulus.js controllers manage UI interactions and WebSocket communication
- Separation of concerns between different UI components

## Error Handling

1. **Upload Validation**:
   - File type restrictions (JPEG/PNG only)
   - File size limits (10MB max)
   - Appropriate error messages

2. **Analysis Fallbacks**:
   - Timeout handling for API calls
   - Error states in UI during processing
   - Fallback messages when analysis fails

3. **Graceful Degradation**:
   - System can function without EXIF data if not available
   - UI adapts to missing highlight data
