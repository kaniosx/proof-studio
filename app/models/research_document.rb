class ResearchDocument < ApplicationRecord
  belongs_to :project

  validates :title, :statement, presence: true
end
