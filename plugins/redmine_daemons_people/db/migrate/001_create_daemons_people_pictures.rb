# A user's own picture (T-671): one a user, a small PNG or JPEG.
class CreateDaemonsPeoplePictures < ActiveRecord::Migration[6.1]
  def change
    create_table :daemons_people_pictures do |t|
      t.integer :user_id, null: false
      t.string :content_type, null: false, limit: 20
      t.binary :data, null: false, limit: 1.megabyte
      t.datetime :updated_on, null: false
    end
    add_index :daemons_people_pictures, :user_id, unique: true
  end
end
