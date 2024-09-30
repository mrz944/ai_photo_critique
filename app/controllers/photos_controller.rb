class PhotosController < ApplicationController
  def new
    @photo = Photo.new
  end

  def create
    @photo = Photo.new(photo_params)
    
    if params[:photo][:image].present?
      @photo.exif_data_temp = ExifExtractorService.new(params[:photo][:image]).extract
    end

    if @photo.save
      AnalyzePhotoJob.perform_later(@photo.id)
      redirect_to analyze_photos_path(photo_id: @photo.id), notice: 'Photo uploaded successfully. Analysis in progress...'
    else
      flash.now[:alert] = 'There was an error uploading the photo.'
      render :new, status: :unprocessable_entity
    end
  end

  def analyze
    @photo = Photo.find(params[:photo_id])
    if @photo.analysis
      @markdown_analysis = Kramdown::Document.new(@photo.analysis).to_html
      @highlight_data = @photo.highlight_data_hash
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: 'Photo not found.'
  end

  private

  def photo_params
    params.require(:photo).permit(:image)
  end
end