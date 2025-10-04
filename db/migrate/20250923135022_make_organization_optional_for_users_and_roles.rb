class MakeOrganizationOptionalForUsersAndRoles < ActiveRecord::Migration[8.0]
  def change
    change_column_null :users, :organization_id, true
    change_column_null :roles, :organization_id, true
  end
end
