require "test_helper"

class ProjectTest < ActiveSupport::TestCase
  test "is valid with a name" do
    assert Project.new(name: "Collatz").valid?
  end

  test "requires a name" do
    project = Project.new(name: "  ")

    assert_not project.valid?
    assert_includes project.errors[:name], "can't be blank"
  end

  test "destroying a project destroys its documents" do
    project = projects(:goldbach)

    assert_difference -> { ResearchDocument.count }, -project.research_documents.count do
      project.destroy
    end
  end
end
