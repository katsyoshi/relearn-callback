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
end
