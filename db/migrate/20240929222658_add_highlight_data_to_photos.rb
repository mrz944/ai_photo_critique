class AddHighlightDataToPhotos < ActiveRecord::Migration[7.2]
  def change
    add_column :photos, :highlight_data, :json
  end
end
