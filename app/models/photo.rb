class Photo < ApplicationRecord
  attr_accessor :exif_data_temp

  has_one_attached :image

  validates :image, presence: true
  validate :acceptable_image

  before_save :store_exif_data

  private

  def acceptable_image
    return unless image.attached?

    unless image.blob.byte_size <= 10.megabyte
      errors.add(:image, "is too big")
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
