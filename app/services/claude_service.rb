require 'aws-sdk-bedrockruntime'
require 'base64'
require 'open-uri'
require 'json'

class ClaudeService
  def initialize
    @client = Aws::BedrockRuntime::Client.new(
      region: 'eu-central-1',
      credentials: Aws::Credentials.new(
        Rails.application.credentials.dig(:aws, :bedrock, :access_key_id),
        Rails.application.credentials.dig(:aws, :bedrock, :secret_access_key)
      )
    )
  end

  def analyze_image(image_url, exif_data)
    raw_image, media_type = image_to_raw_with_type(image_url)

    model_id = 'anthropic.claude-3-5-sonnet-20240620-v1:0'
    system_prompts = [
      {
        text: 'You are an app that analyzes images and provides tips to improve the photo based on the image content and camera settings. Give a tip for each camera setting. Respond in markdown format. Additionally, provide highlight data for specific areas of the image that need improvement.'
      }
    ]
    messages = [
      {
        role: 'user',
        content: [
          {
            text: "Please analyze this image and provide tips to improve the photo.\n\n" +
                  "Here are the camera settings used:\n" +
                  "#{exif_data}\n\n" +
                  "Based on these settings and the image content, provide specific tips for improvement. " +
                  "Also, provide highlight data for areas that need improvement in the following JSON format:\n" +
                  "{\n" +
                  "  \"highlights\": [\n" +
                  "    {\n" +
                  "      \"x\": 0.11,\n" +
                  "      \"y\": 0.22,\n" +
                  "      \"width\": 0.33,\n" +
                  "      \"height\": 0.44,\n" +
                  "      \"tip\": \"Tip for this area\"\n" +
                  "    }\n" +
                  "  ]\n" +
                  "}\n" +
                  "Use relative coordinates (0.00 to 1.00) for x, y, width, and height. Include markdown formatted json data at the end of the message. Do not mention highlight data in text above it."
          },
          {
            image: {
              format: media_type.split('/').last,
              source: {
                bytes: raw_image
              }
            }
          }
        ]
      }
    ]

    response = @client.converse({
      model_id: model_id,
      messages: messages,
      system: system_prompts,
      inference_config: {
        max_tokens: 4096,
        temperature: 0.7
      },
    })

    response_text = response.dig('output', 'message', 'content', 0, 'text')
    
    debugger

    # Extract analysis and highlight data
    analysis, highlight_data_json = extract_analysis_and_highlights(response_text)

    [analysis, highlight_data_json]
  rescue StandardError => e
    Rails.logger.error "Error in ClaudeService: #{e.message}"
    ['Error: Unable to analyze the image. Please try again later.', nil]
  end

  private

  def image_to_raw_with_type(image_url)
    uri = URI.parse(image_url)
    image_data = uri.open
    media_type = image_data.content_type || 'image/jpeg' # Default to JPEG if not detected
    raw_image = image_data.read
    [raw_image, media_type]
  end

  def extract_analysis_and_highlights(response_text)
    # Split the response into analysis and highlight data
    parts = response_text.split(/```json\n|\n```/)
    
    analysis = parts[0].strip
    highlight_data_json = parts[1] if parts.size > 1

    # Remove 'json' phrase at the beginning of highlight_data_json if present
    highlight_data_json = highlight_data_json.sub(/^json\s*/, '') if highlight_data_json

    # Ensure highlight_data_json is valid JSON
    if highlight_data_json
      begin
        JSON.parse(highlight_data_json)
        highlight_data_json = highlight_data_json.strip
      rescue JSON::ParserError
        Rails.logger.error "Invalid JSON in highlight data: #{highlight_data_json}"
        highlight_data_json = nil
      end
    end

    [analysis, highlight_data_json]
  end
end
