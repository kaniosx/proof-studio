require "application_system_test_case"

class StatementPreviewTest < ApplicationSystemTestCase
  test "typing a statement in the new form updates the preview with rendered math" do
    visit new_project_research_document_path(projects(:goldbach))
    page.execute_script("window.notReloaded = true")

    fill_in "Statement", with: "We have $x^2$ here."

    within "#statement_preview" do
      assert_selector "span[data-math-style=inline] .katex"
      assert_selector ".katex-mathml annotation", text: "x^2", visible: :all
      assert_text "here."
    end
    assert page.evaluate_script("window.notReloaded")
    assert_equal 0, ResearchDocument.where(statement: "We have $x^2$ here.").count
  end

  test "typing in the edit form updates the preview with rendered math" do
    document = research_documents(:square)
    visit edit_project_research_document_path(document.project, document)
    page.execute_script("window.notReloaded = true")

    within "#statement_preview" do
      assert_selector ".katex-mathml annotation", text: "x^2 \\geq 0", visible: :all
    end

    fill_in "Statement", with: "Now $$\\sum_i y_i$$ instead."

    within "#statement_preview" do
      assert_selector "span[data-math-style=display] .katex-display"
      assert_selector ".katex-mathml annotation", text: "\\sum_i y_i", visible: :all
      assert_no_selector ".katex-mathml annotation", text: "x^2 \\geq 0", visible: :all
    end
    assert page.evaluate_script("window.notReloaded")
    assert_equal "For every real $x$, $x^2 \\geq 0$.", document.reload.statement
  end
end
