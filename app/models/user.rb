class User < ApplicationRecord
  belongs_to :role, optional: true
  belongs_to :organization, optional: true

  after_commit :notify, if: -> { previous_changes.keys.map(&:to_sym).include?(:organization_id) }

  def change_organization_and_role(new_organization, new_role)
    org_name, role_name = new_organization, new_role
    ActiveRecord::Base.transaction do
      if self.role.nil?
        self.role = new_role(name: role, organization: new_organization(name: new_organization))
        save!
      end
      role&.with_lock do
        old_role_id = role.id
        replace_organization_with(org_name, role_name)
      end
    end
  end

  private
  def new_role(name:, organization:) = Role.find_or_initialize_by(name:, organization:)
  def new_organization(name:) = Organization.find_or_initialize_by(name:)
  def replace_organization_with(org_name, role_name)
    current_role = self.role
    self.organization = new_organization(name: org_name)    
    save!
    transaction do
      self.role = new_role(name: role_name, organization: organization)
      role.save!
      save!
    end
  end
  def notify
    old_org_id = previous_changes[:organization_id]&.first
    new_org_id = previous_changes[:organization_id]&.last
    old_org_name = Organization.find_by(id: old_org_id)&.name || "なし"
    new_org_name = Organization.find_by(id: new_org_id)&.name || "なし"

    message = "Organization変更: #{old_org_name} → #{new_org_name}"
    title = "User ##{id}: #{name}"

    if RUBY_PLATFORM.match?(/darwin/)
      system("terminal-notifier", "-message", "display notification \"#{message}\" with title \"#{title}\"")
    else
      system("notify-send", title, message)
    end

    Rails.logger.info "===== NOTIFY: #{message} ====="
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
