class ResearchDocumentsController < ApplicationController
  before_action :set_project

  def show
    @research_document = @project.research_documents.find(params[:id])
  end

  def new
    @research_document = @project.research_documents.build
  end

  def create
    @research_document = @project.research_documents.build(research_document_params)

    if @research_document.save
      redirect_to [ @project, @research_document ], notice: "Document created."
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def set_project
      @project = Project.find(params[:project_id])
    end

    def research_document_params
      params.expect(research_document: %i[title statement description])
    end
end
