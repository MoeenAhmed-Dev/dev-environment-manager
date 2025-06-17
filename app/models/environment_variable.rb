class EnvironmentVariable < ApplicationRecord
  belongs_to :project

  validates :key, presence: true
  validates :value, presence: true

  scope :public_vars, -> { where(is_secret: false) }
  scope :secrets, -> { where(is_secret: true) }

  before_save :encrypt_secret_value, if: :is_secret?

  private

  def encrypt_secret_value
    # Simple encryption - use Rails credentials or a proper encryption gem
    self.value = Base64.encode64(value) if value_changed?
  end
end