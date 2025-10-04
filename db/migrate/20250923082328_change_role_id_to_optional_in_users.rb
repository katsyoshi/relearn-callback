class ChangeRoleIdToOptionalInUsers < ActiveRecord::Migration[8.0]
  def change
    change_column_null :users, :role_id, true
  end
end
