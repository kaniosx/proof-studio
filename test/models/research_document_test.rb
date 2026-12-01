require "test_helper"

class ResearchDocumentTest < ActiveSupport::TestCase
  test "is valid with a project, title and statement" do
    document = ResearchDocument.new(project: projects(:goldbach), title: "Lemma", statement: "$x^2$")

    assert document.valid?
  end

  test "requires a title" do
    document = ResearchDocument.new(project: projects(:goldbach), title: "", statement: "$x^2$")

    assert_not document.valid?
    assert_includes document.errors[:title], "can't be blank"
  end

  test "rejects a blank or whitespace-only statement" do
    [ nil, "", " \n\t " ].each do |statement|
      document = ResearchDocument.new(project: projects(:goldbach), title: "Lemma", statement: statement)

      assert_not document.valid?, "expected #{statement.inspect} to be rejected"
      assert_includes document.errors[:statement], "can't be blank"
    end
  end

  test "requires a project" do
    document = ResearchDocument.new(title: "Lemma", statement: "$x^2$")

    assert_not document.valid?
    assert_includes document.errors[:project], "must exist"
  end
end
