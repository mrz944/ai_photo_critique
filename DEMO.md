# PhotoCritiqueAI Demo Mode

This guide explains how to run PhotoCritiqueAI in demo mode, which allows you to test the application's functionality without setting up AWS Bedrock credentials.

## What is Demo Mode?

Demo mode simulates the AI analysis process using pre-defined responses instead of making actual API calls to AWS Bedrock. This is useful for:

- Testing the application's UI and functionality
- Development and debugging
- Demonstrations and presentations
- Users who want to try the application before setting up AWS credentials

## Enabling Demo Mode

To enable demo mode, set the `DEMO_MODE` environment variable to `true`:

1. In your `.env` file:
   ```
   DEMO_MODE=true
   ```

2. Or when starting the server:
   ```bash
   DEMO_MODE=true bin/dev
   ```

## How Demo Mode Works

When demo mode is enabled:

1. The application will bypass the actual AWS Bedrock API calls
2. Instead, it will use sample analysis responses stored in `config/demo_responses/`
3. The analysis will be delivered through the same real-time channels as the regular mode
4. EXIF data extraction will still work normally

## Sample Images

For the best demo experience, you can use the sample images provided in the `public/sample_images/` directory:

- `landscape.jpg` - A landscape photo with various composition elements
- `portrait.jpg` - A portrait photo with different lighting conditions
- `macro.jpg` - A macro photo showing close-up details

## Limitations of Demo Mode

Please note that demo mode has the following limitations:

1. Analysis is not personalized to the actual uploaded image
2. Highlight data is generic and may not match the actual image content
3. The same sample responses are used for all images (with slight randomization)

## Switching Back to Regular Mode

To switch back to regular mode with actual AI analysis:

1. Set `DEMO_MODE` to `false` or remove it from your environment variables
2. Ensure your AWS credentials are properly configured as described in the main README

## Creating Your Own Demo Responses

If you want to customize the demo responses:

1. Create JSON files in the `config/demo_responses/` directory
2. Follow the format of the existing sample responses
3. The application will randomly select from available responses

Example demo response format:

```json
{
  "analysis": "# Photo Analysis\n\nThis landscape photo shows good composition with a clear subject...",
  "highlight_data": {
    "highlights": [
      {
        "x": 0.2,
        "y": 0.3,
        "width": 0.4,
        "height": 0.2,
        "tip": "Consider adjusting exposure in this area to bring out more detail"
      },
      {
        "x": 0.6,
        "y": 0.7,
        "width": 0.3,
        "height": 0.2,
        "tip": "The composition could be improved by placing this element using the rule of thirds"
      }
    ]
  }
}
```
