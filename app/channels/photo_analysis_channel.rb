class PhotoAnalysisChannel < ApplicationCable::Channel
  def subscribed
    stream_from "photo_analysis_#{params[:photo_id]}"
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
