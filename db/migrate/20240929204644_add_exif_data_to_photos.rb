class AddExifDataToPhotos < ActiveRecord::Migration[7.2]
  def change
    add_column :photos, :exif_data, :json
  end
end
