# Active Context: PhotoCritiqueAI

## Current Focus
The project is currently focused on providing AI-powered photo critique functionality with an emphasis on:
1. User-friendly photo upload experience
2. Detailed EXIF data extraction and display
3. High-quality AI analysis using Claude 3.5 Sonnet
4. Interactive visual feedback with highlighted areas
5. Real-time updates during the analysis process

## Recent Changes
Based on the codebase examination, recent development appears to have centered on:
- Implementation of the highlight data feature for interactive feedback
- Integration with AWS Bedrock for Claude 3.5 Sonnet access
- Real-time updates via ActionCable
- GoodJob integration for background processing

## Next Steps
The immediate priorities appear to be:
1. User authentication implementation (Devise integration mentioned in TODO)
2. Enhanced error handling for API failures
3. Improved documentation with specific version requirements
4. Comprehensive test coverage

## Active Decisions
Key decisions that are currently shaping development:
1. Using AWS Bedrock for AI capabilities instead of direct API access
2. Implementing a service-oriented architecture for business logic
3. Using background jobs for processing to ensure responsive UI
4. Storing analysis results and highlight data as JSON in the database

## Important Patterns and Preferences
The codebase demonstrates preferences for:
1. Service objects for complex business logic
2. Background job processing for time-consuming tasks
3. Stimulus controllers for frontend interactivity
4. JSON storage for flexible data structures
5. Real-time updates via WebSockets
6. Tailwind CSS for styling

## Learnings and Insights
Based on the implementation, key insights include:
1. The importance of asynchronous processing for AI-intensive applications
2. The value of structured prompts for generating both analysis text and structured data
3. The effectiveness of visual feedback through interactive highlights
4. The benefits of extracting and displaying technical metadata for context

## Current Challenges
Potential challenges that may need addressing:
1. Scaling the application with increased user load
2. Managing API costs and rate limits with AWS Bedrock
3. Implementing user authentication while maintaining the current user experience
4. Ensuring consistent analysis quality across different types of photos
5. Optimizing image processing for performance

## Development Environment
The project is set up for development with:
- Ruby on Rails framework
- PostgreSQL database
- GoodJob for background processing
- Tailwind CSS for styling
- Docker for containerization
- Fly.io for deployment
