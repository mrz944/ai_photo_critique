require 'exif'

class ExifExtractorService
  def initialize(image_file)
    @image_file = image_file
  end

  def extract
    return {} unless @image_file.present?

    begin
      image_data = @image_file.read
      exif = Exif::Data.new(StringIO.new(image_data))
      {
        camera_make: exif.make,
        camera_model: exif.model,
        lens_make: exif.lens_make,
        lens_model: exif.lens_model,
        exposure_time: exif.exposure_time,
        exposure_bias_value: exif.exposure_bias_value,
        f_number: exif.fnumber,
        iso_speed_ratings: exif.iso_speed_ratings,
        focal_length: exif.focal_length,
        focal_length_in_35mm_film: exif.focal_length_in_35mm_film,
        datetime: exif.date_time_original
      }
    rescue StandardError => e
      Rails.logger.error "Error extracting EXIF data: #{e.message}"
      {}
    ensure
      @image_file.rewind
    end
  end
end