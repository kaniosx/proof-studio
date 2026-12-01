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
end
