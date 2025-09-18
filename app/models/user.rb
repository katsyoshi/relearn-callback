class User < ApplicationRecord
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
  private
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
  def log_callback(message) = Rails.logger.info(message)
end
