require 'aws-sdk-bedrockruntime'
require 'base64'
require 'json'

class ClaudeService
  include ExifHelper

  def initialize
    @client = Aws::BedrockRuntime::Client.new(
      region: ENV['AWS_REGION'] || Rails.application.credentials.dig(:aws, :region) || 'us-east-1',
      credentials: Aws::Credentials.new(
        ENV['AWS_ACCESS_KEY_ID'] || Rails.application.credentials.dig(:aws, :access_key_id),
        ENV['AWS_SECRET_ACCESS_KEY'] || Rails.application.credentials.dig(:aws, :secret_access_key)
      )
    )
  end

  def analyze_image(file_content, content_type, exif_data)
    # Check if demo mode is enabled
    if ENV['DEMO_MODE'] == 'true'
      return get_demo_response(content_type)
    end
    
    model_id = ENV['CLAUDE_MODEL_ID'] || 
               Rails.application.credentials.dig(:aws, :bedrock, :model_id) || 
               'anthropic.claude-3-5-sonnet-20240620-v1:0'

    system_prompt = "You are an app that analyzes images and provides tips to improve the photo based on the image content and camera settings.\n" +
      "Give a tip for each camera setting. Respond in markdown format.\n" +
      "Additionally, provide highlight data for specific areas of the image that need improvement.\n" +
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
      "Use relative coordinates (0.00 to 1.00) for x, y, width, and height. Include markdown formatted json data in blockcode at the end of the message. Do not mention highlight data in text above it."

    formatted_exif = format_exif_data(exif_data)

    messages = [
      {
        role: 'user',
        content: [
          {
            text: "Please analyze this image and provide tips to improve the photo.\n\n" +
                  "Here are the EXIF data and camera settings used:\n" +
                  "#{formatted_exif}\n\n" +
                  "Based on these settings and the image content, provide specific tips for improvement."
          },
          {
            image: {
              format: content_type.split('/').last,
              source: {
                bytes: file_content
              }
            }
          }
        ]
      }
    ]

    response = @client.converse({
      model_id: model_id,
      messages: messages,
      system: [
        {
          text: system_prompt
        }
      ],
      inference_config: {
        max_tokens: 4096,
        temperature: 0.7
      },
    })

    response_text = response.dig('output', 'message', 'content', 0, 'text')

    # Extract analysis and highlight data
    analysis, highlight_data_json = extract_analysis_and_highlights(response_text)

    [analysis, highlight_data_json]
  rescue StandardError => e
    Rails.logger.error "Error in ClaudeService: #{e.message}"
    ['Error: Unable to analyze the image. Please try again later.', nil]
  end
  
  # Get a demo response from the sample files
  def get_demo_response(content_type)
    # Determine which sample to use based on content type or randomly select one
    sample_types = ['landscape', 'portrait', 'macro']
    sample_type = sample_types.sample
    
    # Try to load the sample file
    begin
      sample_path = Rails.root.join('config', 'demo_responses', "#{sample_type}_sample.json")
      sample_data = JSON.parse(File.read(sample_path))
      
      analysis = sample_data['analysis']
      highlight_data_json = sample_data['highlight_data'].to_json
      
      return [analysis, highlight_data_json]
    rescue StandardError => e
      Rails.logger.error "Error loading demo response: #{e.message}"
      return ["# Demo Analysis\n\nThis is a placeholder analysis in demo mode. Please check the demo configuration.", nil]
    end
  end

  private

  def format_exif_data(exif_data)
    formatted = ""
    exif_data.each do |key, value|
      formatted_key = key.to_s.titleize
      formatted_value = case key
                        when :exposure_bias_value
                          format_exposure_bias(value)
                        when :f_number
                          format_f_number(value)
                        when :focal_length, :focal_length_in_35mm_film
                          format_focal_length(value)
                        when :exposure_time
                          format_exposure_time(value)
                        else
                          value.to_s
                        end
      formatted += "#{formatted_key}: #{formatted_value}\n"
    end
    formatted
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
