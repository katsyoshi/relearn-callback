class Role < ApplicationRecord
  has_many :users
  belongs_to :organization, optional: true
end
