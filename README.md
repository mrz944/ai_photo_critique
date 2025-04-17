# PhotoCritiqueAI

PhotoCritiqueAI is a Rails application that uses artificial intelligence to analyze and critique photographs. The app provides insightful feedback on composition, lighting, technical aspects, and other elements of photography to help photographers improve their skills.

![PhotoCritiqueAI](public/icon.svg)

## Features

- **AI-Powered Photo Analysis**: Leverages Claude 3.5 Sonnet via AWS Bedrock to provide detailed critiques of photographs
- **EXIF Data Extraction**: Automatically extracts and displays camera settings and metadata from uploaded photos
- **Interactive Feedback**: Highlights specific areas of the photo with improvement suggestions
- **Real-time Updates**: Delivers analysis results in real-time using ActionCable
- **Responsive Design**: Works seamlessly across desktop and mobile devices
- **Background Processing**: Handles analysis tasks asynchronously for a smooth user experience

## Screenshots

*[Consider adding screenshots of your application here]*

## Technology Stack

### Backend
- Ruby 3.2.2
- Rails 7.2.1
- PostgreSQL
- Active Storage for image handling
- GoodJob for background processing
- ActionCable for WebSockets

### Frontend
- Stimulus.js for interactivity
- Tailwind CSS for styling
- ExifReader for client-side EXIF extraction

### AI Integration
- Claude 3.5 Sonnet via AWS Bedrock
- AWS SDK for Ruby

### Deployment
- Docker containerization
- Fly.io hosting

## Getting Started

These instructions will get you a copy of the project up and running on your local machine for development and testing purposes.

### Prerequisites

* Ruby 3.2.2
* Rails 7.2.1
* PostgreSQL
* Node.js and Yarn
* AWS account with Bedrock access (for AI functionality)

### Installation

1. Clone the repository
   ```
   git clone https://github.com/your-username/photo_critique_ai.git
   cd photo_critique_ai
   ```

2. Install dependencies
   ```
   bundle install
   yarn install
   ```

3. Set up the database
   ```
   rails db:create db:migrate
   ```

4. Configure AWS credentials
   
   You'll need to set up your AWS credentials to use the Claude AI functionality. Use Rails credentials to securely store your AWS access keys:
   
   ```
   EDITOR="nano" rails credentials:edit
   ```
   
   Add your AWS credentials in this format:
   
   ```yaml
   aws:
     access_key_id: your_access_key_id
     secret_access_key: your_secret_access_key
     region: your_aws_region
   ```

5. Start the server
   ```
   bin/dev
   ```

6. Visit `http://localhost:3000` in your browser

## System Architecture

PhotoCritiqueAI follows a standard Rails MVC architecture with additional components for AI integration and real-time updates:

- **Photo Upload**: Users upload photos through a drag-and-drop interface
- **EXIF Extraction**: The system extracts camera settings and metadata
- **Background Processing**: Analysis jobs are queued for asynchronous processing
- **AI Analysis**: Claude 3.5 Sonnet analyzes the photo and generates feedback
- **Real-time Updates**: Results are delivered via WebSockets as they become available
- **Interactive Display**: Analysis is presented with interactive highlighted areas

## Running the tests

To run the test suite:

```
rails test
```

## Deployment

The application is configured for deployment on Fly.io:

1. Install the Fly CLI
   ```
   curl -L https://fly.io/install.sh | sh
   ```

2. Log in to Fly
   ```
   fly auth login
   ```

3. Launch the application
   ```
   fly launch
   ```

4. Set up your environment secrets
   ```
   fly secrets set AWS_ACCESS_KEY_ID=your_access_key_id AWS_SECRET_ACCESS_KEY=your_secret_access_key AWS_REGION=your_aws_region
   ```

5. Deploy the application
   ```
   fly deploy
   ```

## Project Status

This project is currently in active development. Core features are implemented and functional.

## Future Enhancements

- User authentication and accounts
- Saving and comparing multiple analyses
- Additional AI models for specialized photography types
- Social sharing capabilities

## Acknowledgments

- AWS Bedrock and Claude AI for powering the analysis capabilities
- The Ruby on Rails community for the excellent framework and tools
