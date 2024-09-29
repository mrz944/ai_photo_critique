class AnalyzePhotoJob < ApplicationJob
  queue_as :default

  def perform(photo_id)
    photo = Photo.find(photo_id)
    image_url = Rails.application.routes.url_helpers.rails_blob_url(photo.image, only_path: false, host: 'localhost:3000')

    claude_service = ClaudeService.new
    analysis, highlight_data_json = claude_service.analyze_image(image_url, photo.exif_data)

    photo.update(
      analysis: analysis,
      highlight_data: highlight_data_json
    )
  rescue StandardError => e
    Rails.logger.error "Error analyzing photo #{photo_id}: #{e.message}"
    photo.update(
      analysis: "Error: Unable to analyze the image. Please try again later.",
      highlight_data: nil
    )
  end
end