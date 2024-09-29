class AddAnalysisToPhotos < ActiveRecord::Migration[7.2]
  def change
    add_column :photos, :analysis, :text
  end
end
