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

  test "single-line and multiline display math render in display mode" do
    statement = "Single $$\\sum_i x_i$$ line.\n\n$$\n\\int_0^1 x\\,dx\n$$\n\nAfter."
    document = create_document(statement)

    visit project_research_document_path(document.project, document)

    within "#statement" do
      assert_selector "span[data-math-style=display] .katex-display"
      assert_selector "div[data-math-style=display] .katex-display"
      assert_selector ".katex-mathml annotation", text: "\\int_0^1 x\\,dx", visible: :all
      assert_text "After."
    end
  end

  test "invalid LaTeX shows an inline error while the rest renders" do
    document = create_document("Bad $\\frac{1}{$ but good $y^2$ and text.")

    visit project_research_document_path(document.project, document)

    within "#statement" do
      assert_selector ".katex-error"
      assert_selector ".katex-mathml annotation", text: "y^2", visible: :all
      assert_text "and text."
    end
  end

  test "HTML-looking text inside math renders as math" do
    document = create_document("We have $a<b$ and $x < y > z$.")

    visit project_research_document_path(document.project, document)

    within "#statement" do
      assert_selector ".katex", count: 2
      assert_no_selector ".katex-error"
      assert_selector ".katex-mathml annotation", text: "a<b", visible: :all
      assert_selector ".katex-mathml annotation", text: "x < y > z", visible: :all
    end
  end

  test "injected script does not execute" do
    document = create_document(
      "<script>document.title = 'pwned'; window.pwned = true</script>\n\n" \
      "Safe <img src=x onerror=\"window.pwned = true\"> text with $x^2$."
    )

    visit project_research_document_path(document.project, document)

    within "#statement" do
      assert_selector ".katex"
      assert_text "Safe"
      assert_no_selector "script, img", visible: :all
    end
    assert_not_equal "pwned", page.title
    assert_nil page.evaluate_script("window.pwned")
  end

  test "math survives Turbo restoring the page from its cache" do
    document = create_document("Let $x^2 + y$ hold.")

    visit project_research_document_path(document.project, document)
    assert_selector "#statement .katex", count: 1
    click_on "Edit"
    assert_text "Edit document"
    page.go_back

    within "#statement" do
      assert_selector ".katex", count: 1
      assert_selector ".katex-mathml annotation", exact_text: "x^2 + y", visible: :all
    end
  end

  private
    def create_document(statement)
      projects(:goldbach).research_documents.create!(title: "Rendering", statement: statement)
    end
end
