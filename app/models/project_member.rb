class ProjectMember < ApplicationRecord
  belongs_to :project
  belongs_to :user

  enum role: { viewer: 0, developer: 1, admin: 2 }

  validates :user_id, uniqueness: { scope: :project_id }
end 