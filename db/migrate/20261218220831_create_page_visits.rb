class CreatePageVisits < ActiveRecord::Migration[8.1]
  def change
    create_table :page_visits do |t|
      t.references :store, null: false, foreign_key: true, index: false
      t.references :product, foreign_key: { on_delete: :nullify }
      t.string :path, null: false
      t.string :visitor_hash, null: false # daily-rotating, salted hash; no IPs or cookies stored
      t.date :visited_on, null: false
      t.datetime :created_at, null: false
    end
    add_index :page_visits, [ :store_id, :visited_on ]
  end
end
