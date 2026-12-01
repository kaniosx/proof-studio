class Project < ApplicationRecord
  has_many :research_documents, dependent: :destroy

  validates :name, presence: true
end
