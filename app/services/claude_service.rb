require 'aws-sdk-bedrockruntime'
require 'base64'
require 'open-uri'

class ClaudeService
  def initialize
    @client = Aws::BedrockRuntime::Client.new(
      region: 'eu-central-1',
      credentials: Aws::Credentials.new(
        Rails.application.credentials.aws[:access_key_id],
        Rails.application.credentials.aws[:secret_access_key]
      )
    )
  end

  def analyze_image(image_url, exif_data)
    raw_image, media_type = image_to_raw_with_type(image_url)

    model_id = 'anthropic.claude-3-5-sonnet-20240620-v1:0'
    system_prompts = [
      {
        text: 'You are an app that analyzes images and provides tips to improve the photo based on the image content and camera settings. Give tip to each camera setting. Respond in markdown format.'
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
                  "Based on these settings and the image content, provide specific tips for improvement."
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
      system: system_prompts
    })

    response.dig('output', 'message', 'content', 0, 'text')
  rescue StandardError => e
    Rails.logger.error "Error in ClaudeService: #{e.message}"
    'Error: Unable to analyze the image. Please try again later.'
  end

  private

  def image_to_raw_with_type(image_url)
    uri = URI.parse(image_url)
    image_data = uri.open
    media_type = image_data.content_type || 'image/jpeg' # Default to JPEG if not detected
    raw_image = image_data.read
    [raw_image, media_type]
  end
end
