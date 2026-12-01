require "test_helper"

class ResearchDocumentsFlowTest < ActionDispatch::IntegrationTest
  test "creating a project and then a document" do
    get root_path
    assert_response :success

    assert_difference -> { Project.count }, 1 do
      post projects_path, params: { project: { name: "Riemann", description: "Zeros of zeta." } }
    end
    project = Project.order(:created_at).last
    assert_redirected_to project_path(project)

    assert_difference -> { project.research_documents.count }, 1 do
      post project_research_documents_path(project),
        params: { research_document: { title: "Squares", statement: "Then $x^2$ holds." } }
    end
    document = project.research_documents.last
    assert_redirected_to project_research_document_path(project, document)

    follow_redirect!
    assert_response :success
    assert_select "h1", "Squares"
    assert_select "#statement[data-controller=math] span[data-math-style=inline]", "x^2"
  end

  test "a blank project name is rejected" do
    assert_no_difference -> { Project.count } do
      post projects_path, params: { project: { name: " " } }
    end

    assert_response :unprocessable_content
    assert_select "#error_explanation", /Name can't be blank/
  end

  test "a blank or whitespace-only statement is rejected with a visible error and nothing saved" do
    project = projects(:goldbach)

    [ "", "   \n  " ].each do |statement|
      assert_no_difference -> { ResearchDocument.count } do
        post project_research_documents_path(project),
          params: { research_document: { title: "Empty", statement: statement } }
      end

      assert_response :unprocessable_content
      assert_select "#error_explanation", /Statement can't be blank/
    end
  end

  test "editing a document updates its title and statement" do
    document = research_documents(:square)

    get project_research_document_path(document.project, document)
    assert_select "a[href=?]", edit_project_research_document_path(document.project, document), "Edit"

    get edit_project_research_document_path(document.project, document)
    assert_response :success
    assert_select "#statement_preview [data-controller=math] span[data-math-style=inline]", "x"

    patch project_research_document_path(document.project, document),
      params: { research_document: { title: "Cubes", statement: "Then $y^3$ holds." } }
    assert_redirected_to project_research_document_path(document.project, document)

    document.reload
    assert_equal "Cubes", document.title
    assert_equal "Then $y^3$ holds.", document.statement

    follow_redirect!
    assert_select "h1", "Cubes"
    assert_select "#statement span[data-math-style=inline]", "y^3"
  end

  test "a blank or whitespace-only statement on edit is rejected and nothing changed" do
    document = research_documents(:square)

    [ "", "   \n  " ].each do |statement|
      assert_no_changes -> { document.reload.attributes } do
        patch project_research_document_path(document.project, document),
          params: { research_document: { title: "Changed", statement: statement } }
      end

      assert_response :unprocessable_content
      assert_select "#error_explanation", /Statement can't be blank/
    end
  end

  test "the preview endpoint renders a statement without persisting anything" do
    project = projects(:goldbach)
    document = research_documents(:square)

    assert_no_difference -> { ResearchDocument.count } do
      assert_no_changes -> { document.reload.attributes } do
        post preview_project_research_documents_path(project),
          params: { statement: "Then **$z_1$** holds." }
      end
    end

    assert_response :success
    assert_no_match(/<html/, response.body)
    assert_select "[data-controller=math] strong span[data-math-style=inline]", "z_1"

    post preview_project_research_documents_path(project)
    assert_response :success
  end

  test "the preview treats a non-string statement as empty instead of failing" do
    project = projects(:goldbach)

    post preview_project_research_documents_path(project), params: "statement[]=a&statement[]=b"
    assert_response :success
    assert_select "[data-math-style]", count: 0

    post preview_project_research_documents_path(project), params: { statement: { a: "b" } }
    assert_response :success
  end

  test "the new form shows an empty preview" do
    get new_project_research_document_path(projects(:goldbach))
    assert_response :success
    assert_select "#statement_preview [data-controller=math]"
  end
end
