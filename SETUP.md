# PhotoCritiqueAI Setup Guide

This document provides detailed instructions for setting up and running the PhotoCritiqueAI application.

## Development Environment Setup

### System Requirements

- **Ruby**: 3.2.2 (managed via rbenv or rvm recommended)
- **Rails**: 7.2.1
- **PostgreSQL**: 12.0 or higher
- **Redis**: 6.0 or higher (for ActionCable)
- **Node.js**: 16.0 or higher
- **Yarn**: 1.22 or higher

### Step-by-Step Setup

1. **Clone the repository**

   ```bash
   git clone https://github.com/your-username/photo_critique_ai.git
   cd photo_critique_ai
   ```

2. **Install Ruby dependencies**

   ```bash
   bundle install
   ```

3. **Install JavaScript dependencies**

   ```bash
   yarn install
   ```

4. **Set up environment variables**

   Copy the example environment file and update it with your settings:

   ```bash
   cp .env.example .env
   ```

   Edit the `.env` file with your specific configuration values.

5. **Set up the database**

   ```bash
   rails db:create db:migrate
   ```

6. **Start the development server**

   ```bash
   bin/dev
   ```

   This command starts the Rails server, CSS processing with Tailwind, and the GoodJob worker.

7. **Access the application**

   Open your browser and navigate to `http://localhost:3000`

## AWS Bedrock Configuration

PhotoCritiqueAI uses AWS Bedrock to access Claude 3.5 Sonnet for AI-powered photo analysis. Follow these steps to set up your AWS Bedrock access:

1. **Create an AWS account** if you don't already have one

2. **Enable AWS Bedrock access**
   - Navigate to the AWS Bedrock console
   - Request access to Claude 3.5 Sonnet model
   - Wait for approval (this may take some time)

3. **Create IAM credentials**
   - Create a new IAM user with programmatic access
   - Attach the `AmazonBedrockFullAccess` policy
   - Save the access key ID and secret access key

4. **Configure credentials in the application**

   Option 1: Using Rails credentials (recommended for development)
   ```bash
   EDITOR="nano" rails credentials:edit
   ```

   Add your AWS credentials:
   ```yaml
   aws:
     access_key_id: your_access_key_id
     secret_access_key: your_secret_access_key
     region: your_aws_region
   ```

   Option 2: Using environment variables (recommended for production)
   - Add the credentials to your `.env` file for local development
   - For production, set these as environment variables in your hosting platform

## System Architecture

### Component Overview

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│                 │     │                 │     │                 │
│  Web Interface  │────▶│  Rails Server   │────▶│  PostgreSQL DB  │
│                 │     │                 │     │                 │
└─────────────────┘     └─────────────────┘     └─────────────────┘
                               │  ▲
                               │  │
                               ▼  │
                        ┌─────────────────┐
                        │                 │
                        │  Background     │
                        │  Processing     │
                        │  (GoodJob)      │
                        │                 │
                        └─────────────────┘
                               │  ▲
                               │  │
                               ▼  │
                        ┌─────────────────┐
                        │                 │
                        │  AWS Bedrock    │
                        │  Claude AI      │
                        │                 │
                        └─────────────────┘
```

### Data Flow

1. **Photo Upload**:
   - User uploads a photo through the web interface
   - Photo is stored using Active Storage
   - EXIF data is extracted and stored in the database
   - A background job is queued for AI analysis

2. **Analysis Process**:
   - Background job prepares the image (resizing, optimization)
   - Image is sent to Claude 3.5 Sonnet via AWS Bedrock
   - AI generates analysis text and highlight data
   - Results are stored in the database

3. **Real-time Updates**:
   - ActionCable WebSocket connection is established after upload
   - As analysis progresses, updates are broadcast to the client
   - Client receives and displays the analysis results in real-time

### Key Files and Directories

- `app/controllers/photos_controller.rb`: Handles photo uploads and display
- `app/models/photo.rb`: Photo model with ActiveStorage attachment
- `app/services/exif_extractor_service.rb`: Extracts metadata from photos
- `app/services/claude_service.rb`: Interfaces with AWS Bedrock API
- `app/jobs/analyze_photo_job.rb`: Background job for photo analysis
- `app/channels/photo_analysis_channel.rb`: WebSocket channel for real-time updates
- `app/javascript/controllers/analysis_controller.js`: Stimulus controller for UI

## AI Prompt Structure

The application uses a carefully crafted prompt to guide Claude in generating useful photo critiques. The prompt instructs Claude to:

1. Analyze the composition, lighting, technical aspects, and subject matter
2. Provide constructive feedback with specific improvement suggestions
3. Generate highlight data for interactive feedback on the image
4. Structure the response in a specific format for parsing

The prompt is designed to balance detailed technical analysis with accessible language for photographers of all skill levels.

## Troubleshooting

### Common Issues

1. **AWS Bedrock Access**
   - Ensure you have been granted access to Claude 3.5 Sonnet
   - Verify your IAM user has the correct permissions
   - Check that your region supports Claude 3.5 Sonnet

2. **Image Processing**
   - Ensure ImageMagick is installed for Active Storage variants
   - Check file size limits (10MB maximum)
   - Verify supported file formats (JPEG and PNG only)

3. **Background Jobs**
   - Ensure GoodJob is running (`bin/good_job start` or via Procfile)
   - Check job logs for errors in processing

4. **WebSocket Connections**
   - Ensure Redis is running for ActionCable
   - Check browser console for WebSocket connection errors

### Getting Help

If you encounter issues not covered here, please:
1. Check the Rails logs for error messages
2. Review the AWS Bedrock documentation for API-specific issues
3. Open an issue on the GitHub repository with detailed information about the problem
