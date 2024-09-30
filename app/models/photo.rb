class Photo < ApplicationRecord
  attr_accessor :exif_data_temp

  has_one_attached :image

  validates :image, presence: true
  validate :acceptable_image

  before_save :store_exif_data

  # Add a method to get the analyze_base variant
  def analyze_base
    image.variant(
      resize_to_fit: [1092, 1092],
      saver: { quality: 90, strip: false },
      format: :jpg
    ).processed
  end

  # Add a method to access highlight_data as a hash
  def highlight_data_hash
    JSON.parse(highlight_data) if highlight_data.present?
  end

  private

  def acceptable_image
    return unless image.attached?

    unless image.blob.byte_size <= 10.megabyte
      errors.add(:image, "is too big, max filesize: 10 MB")
    end

    acceptable_types = ["image/jpeg", "image/png"]
    unless acceptable_types.include?(image.content_type)
      errors.add(:image, "must be a JPEG or PNG")
    end
  end

  def store_exif_data
    self.exif_data = exif_data_temp if exif_data_temp.present?
  end
end
