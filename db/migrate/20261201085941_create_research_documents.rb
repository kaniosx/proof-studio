class CreateResearchDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :research_documents do |t|
      t.references :project, null: false, foreign_key: { on_delete: :cascade }
      t.string :title, null: false
      t.text :statement, null: false
      t.text :description

      t.timestamps
    end
  end
end
