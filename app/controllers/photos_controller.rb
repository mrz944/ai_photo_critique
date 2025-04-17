class PhotosController < ApplicationController
  def new
    @photo = Photo.new
  end

  def show
    @photo = Photo.find(params[:photo_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: 'Photo not found.'
  end

  def create
    @photo = Photo.new(photo_params)
    
    if params[:photo][:image].present?
      @photo.exif_data_temp = ExifExtractorService.new(params[:photo][:image]).extract
    end

    if @photo.save
      AnalyzePhotoJob.perform_later(@photo.id)
      render json: { id: @photo.id, message: 'Photo uploaded successfully. Analysis in progress...' }, status: :created
    else
      render json: { errors: @photo.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def photo_params
    params.require(:photo).permit(:image)
  end
end
