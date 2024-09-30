class AnalyzePhotoJob < ApplicationJob
  queue_as :default

  def perform(photo_id)
    photo = Photo.find(photo_id)

    file_content = photo.image.download
    content_type = photo.image.content_type

    analysis, highlight_data_json = ClaudeService.new.analyze_image(file_content, content_type, photo.exif_data)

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
