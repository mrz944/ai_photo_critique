# Technical Context: PhotoCritiqueAI

## Technology Stack

### Backend
- **Framework**: Ruby on Rails (version TBD)
- **Database**: PostgreSQL
- **Storage**: Active Storage for image handling
- **Background Processing**: GoodJob for asynchronous job processing
- **Real-time Communication**: ActionCable for WebSockets

### Frontend
- **Framework**: Rails views with Stimulus.js for interactivity
- **CSS Framework**: Tailwind CSS for styling
- **JavaScript Libraries**:
  - ExifReader for client-side EXIF extraction
  - Stimulus controllers for UI interactions

### AI Integration
- **Service**: Claude 3.5 Sonnet via AWS Bedrock
- **API Client**: AWS SDK for Ruby (aws-sdk-bedrockruntime)
- **Image Processing**: Active Storage variants for image optimization

### Deployment
- **Platform**: Fly.io (indicated by fly.toml in project)
- **Docker**: Containerized deployment (Dockerfile present)

## Development Environment

### Requirements
- Ruby (version TBD)
- Rails (version TBD)
- PostgreSQL
- Node.js and Yarn (for JavaScript dependencies)

### Setup Process
1. Clone repository
2. Install dependencies with `bundle install`
3. Set up database with `rails db:create db:migrate`
4. Start server with `rails server` or `bin/dev`

### Configuration
- AWS credentials for Bedrock API stored in Rails credentials
- Environment-specific settings in config/environments/

## Key Technical Decisions

### Image Processing
- Images are resized to a maximum of 1092x1092 pixels for analysis
- JPEG format is used for analysis to ensure compatibility
- Quality is set to 90% to balance size and detail

### EXIF Data Handling
- EXIF data extracted both client-side (for preview) and server-side (for storage)
- Stored as JSON in the database for flexibility
- Helper methods format technical values for human readability

### AI Prompt Engineering
- System prompt designed to generate both textual analysis and highlight data
- Structured JSON format for highlight coordinates
- Markdown formatting for analysis text

### Real-time Updates
- WebSocket connection established after photo upload
- Channel subscription based on photo ID
- Updates pushed when analysis completes

## Technical Constraints

### File Limitations
- Maximum file size: 10MB
- Supported formats: JPEG and PNG only

### API Limitations
- AWS Bedrock API has rate limits and token limits
- Claude 3.5 Sonnet has a maximum context window size
- Response time varies based on image complexity

### Performance Considerations
- Image processing is resource-intensive
- Background jobs handle heavy processing
- WebSockets maintain connection for real-time updates

## Security Considerations

### Image Storage
- Images stored using Active Storage
- No public access to raw images

### API Security
- AWS credentials stored securely in Rails credentials
- No client-side exposure of API keys

### User Data
- No user authentication currently implemented
- TODO noted for future Devise integration
