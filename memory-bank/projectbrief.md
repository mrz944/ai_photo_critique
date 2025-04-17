# Project Brief: PhotoCritiqueAI

## Overview
PhotoCritiqueAI is a Rails application that uses AI to analyze and critique photos. It provides insightful feedback on composition, lighting, and other aspects of photography.

## Core Functionality
1. **Photo Upload**: Users can upload photos through a drag-and-drop interface or file selection.
2. **EXIF Data Extraction**: The system extracts and displays camera settings and metadata from uploaded photos.
3. **AI Analysis**: Using Claude 3.5 Sonnet via AWS Bedrock, the system analyzes photos and provides detailed critiques.
4. **Interactive Feedback**: The analysis includes highlighted areas on the image with specific improvement tips.
5. **Real-time Updates**: Analysis results are delivered in real-time using ActionCable.

## Key Requirements
- Support for JPEG and PNG image formats
- Maximum file size of 10MB
- Responsive design for various device sizes
- Real-time feedback delivery
- Visual highlighting of areas needing improvement

## Target Users
- Amateur and hobbyist photographers looking to improve their skills
- Photography students seeking feedback on their work
- Photography enthusiasts wanting to understand technical aspects of their photos

## Success Metrics
- Quality and usefulness of AI-generated critiques
- User engagement with the feedback
- Speed and reliability of the analysis process
- User satisfaction with the interface and experience
