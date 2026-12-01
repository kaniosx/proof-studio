class ResearchDocumentsController < ApplicationController
  before_action :set_project
  before_action :set_research_document, only: %i[show edit update]

  def show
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

  def edit
  end

  def update
    if @research_document.update(research_document_params)
      redirect_to [ @project, @research_document ], notice: "Document updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  # Renders an unsaved statement through the same renderer as #show; persists nothing.
  def preview
    statement = params[:statement]
    statement = "" unless statement.is_a?(String)
    render partial: "statement", locals: { statement: }
  end

  private
    def set_project
      @project = Project.find(params[:project_id])
    end

    def set_research_document
      @research_document = @project.research_documents.find(params[:id])
    end

    def research_document_params
      params.expect(research_document: %i[title statement description])
    end
end
