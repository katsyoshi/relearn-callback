require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "create user" do
    u = User.create!(name: "Test User")
    assert u.present?
  end

  test "save user" do
    u = User.new(name: "Test User")
    assert u.save
  end

  test "commit user with transaction" do
    result = User.transaction do
      u = User.build(name: "Test User")
      u.save
    end
    assert result
  end

  test "User with with_lock" do
    u = User.create!(name: "Test User")
    u.with_lock do
      u.name = "Locked User"
      u.save!
    end
    result = User.find_by(name: "Locked User")
    assert result
  end

  test "User with previous_changes" do
    u = User.create!(name: "Test User")
    u.name = "Updated User"
    Rails.logger.info "Previous changes before save: #{u.previous_changes}"
    u.save!
    Rails.logger.info "Previous changes after save: #{u.previous_changes}"
    assert u.previous_changes.key?("name")
  end

  test "User with transaction, with_lock, and nested transaction" do
    org = Organization.create!(name: "Initial Org")
    role = Role.create!(name: "Initial Role")
    u = User.create!(name: "Test User", role: role, organization: org)
    user = User.find(u.id)
    user.change_organization_and_role("katsyoshi", "New Role")
    assert true
  end
end
