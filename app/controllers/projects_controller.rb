class ProjectsController < ApplicationController
  def index
    @projects = Project.order(:name)
  end

  def show
    @project = Project.find(params[:id])
    @research_documents = @project.research_documents.order(:created_at)
  end

  def new
    @project = Project.new
  end

  def create
    @project = Project.new(project_params)

    if @project.save
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def project_params
      params.expect(project: %i[name description])
    end
end
