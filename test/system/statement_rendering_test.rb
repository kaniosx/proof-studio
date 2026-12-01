require "application_system_test_case"

class StatementRenderingTest < ApplicationSystemTestCase
  test "inline math in a statement is rendered with KaTeX" do
    project = projects(:goldbach)

    visit new_project_research_document_path(project)
    fill_in "Title", with: "Squares"
    fill_in "Statement", with: "We have $x^2$ here."
    click_on "Create document"

    assert_text "Document created."
    within "#statement" do
      assert_selector "span[data-math-style=inline] .katex"
      assert_selector ".katex-mathml annotation", text: "x^2", visible: :all
    end
  end
end
