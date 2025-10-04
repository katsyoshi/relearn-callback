class User < ApplicationRecord
  belongs_to :role, optional: true
  belongs_to :organization, optional: true

  before_validation :before_validation_callback
  after_validation :after_validation_callback
  before_save :before_save_callback
  around_save :around_save_callback
  before_create :before_create_callback
  after_create :after_create_callback
  around_create :around_create_callback
  after_save :after_save_callback
  after_commit :after_commit_callback
  after_rollback :after_rollback_callback

  def change_organization_and_role(new_organization, new_role)
    org_name, role_name = new_organization, new_role
    Rails.logger.info "Starting change_roles method"
    old_role_id = ActiveRecord::Base.transaction do
      ori = role.with_lock do
        old_role_id = role.id
        Rails.logger.info "Lock acquired on role"
        Rails.logger.info "Old Role ID inside with_lock: #{old_role_id}"
        self.organization = new_organization(name: org_name)
        Rails.logger.info "New Role ID before save: #{role.id}"
        Rails.logger.info "Previous changes before save: #{previous_changes.keys}"
        replace_organization_with(role_name)
        Rails.logger.info "Previous changes after inner transaction: #{previous_changes.keys}"
        Rails.logger.info "Inside transaction with with_lock"
        old_role_id
      end
      Rails.logger.info "After with_lock block"
      Rails.logger.info "Previous changes after outer transaction: #{previous_changes.keys}"
      ori
    end
    Rails.logger.info "Previous changes after transaction: #{previous_changes.keys}"
  end

  private
  def new_role(name:, organization:) = Role.find_or_initialize_by(name:, organization:)
  def new_organization(name:) = Organization.find_or_initialize_by(name:)
  def replace_organization_with(role_name)
    current_role = self.role
    save!
    transaction do
      self.role = new_role(name: role_name, organization: organization)
      Rails.logger.info "Previous changes before save: #{previous_changes.keys}"
      role.save!
      save!
      Rails.logger.info "Previous changes after save: #{previous_changes.keys}"
      current_role&.destroy if current_role&.persisted?
    end
  end
  def before_save_callback = log_callback('before save callback method')
  def after_save_callback = log_callback('after save callback method')
  def around_save_callback
    log_callback('around save callback method - before yield')
    yield
    log_callback('around save callback method - after yield')
  end
  def before_create_callback = log_callback('before create callback method')
  def after_create_callback = log_callback('after create callback method')
  def around_create_callback
    log_callback('around create callback method - before yield')
    yield
    log_callback('around create callback method - after yield')
  end
  def after_commit_callback = log_callback('after commit callback method')
  def before_validation_callback = log_callback('before validation callback method')
  def after_validation_callback = log_callback('after validation callback method')
  def after_rollback_callback = log_callback('after rollback callback method')
  def log_callback(message) = Rails.logger.info(message)
end
