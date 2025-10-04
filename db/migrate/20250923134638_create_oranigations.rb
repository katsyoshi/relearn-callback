class CreateOranigations < ActiveRecord::Migration[8.0]
  def change
    create_table :oranigations do |t|
      t.string :name

      t.timestamps
    end
  end
end
