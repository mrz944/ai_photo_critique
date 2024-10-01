class AnalyzePhotoJob < ApplicationJob
  queue_as :default

  def perform(photo_id)
    photo = Photo.find(photo_id)

    file_content = photo.analyze_base.download
    content_type = 'image/jpeg' # The analyze_base variant is always JPEG

    analysis, highlight_data_json = ClaudeService.new.analyze_image(file_content, content_type, photo.exif_data)

    photo.update(
      analysis: analysis,
      highlight_data: highlight_data_json
    )

    broadcast_analysis_update(photo)
  rescue StandardError => e
    Rails.logger.error "Error analyzing photo #{photo_id}: #{e.message}"
    photo.update(
      analysis: "Error: Unable to analyze the image. Please try again later.",
      highlight_data: nil
    )
    broadcast_analysis_update(photo)
  end

  private

  def broadcast_analysis_update(photo)
    analysis_html = ApplicationController.render(
      partial: 'photos/analysis',
      locals: { photo: photo }
    )
    ActionCable.server.broadcast(
      "photo_analysis_#{photo.id}",
      {
        analysis_html: analysis_html,
        highlight_data: photo.highlight_data
      }
    )
  end
end
