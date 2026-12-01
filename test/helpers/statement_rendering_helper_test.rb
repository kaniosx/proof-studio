require "test_helper"

class StatementRenderingHelperTest < ActionView::TestCase
  test "renders Markdown" do
    html = render_statement("*em* and **strong**\n\n- one\n- two")

    assert_includes html, "<em>em</em>"
    assert_includes html, "<strong>strong</strong>"
    assert_includes html, "<li>one</li>"
  end

  test "emits inline and display math spans" do
    html = render_statement("Inline $x^2$ and display $$\\sum_i x_i$$.")

    assert_includes html, '<span data-math-style="inline">x^2</span>'
    assert_includes html, '<span data-math-style="display">\sum_i x_i</span>'
  end

  test "emits a multiline $$ block as a display div" do
    html = render_statement("Before\n\n$$\n\\int_0^1 x\\,dx\n$$\n\nAfter")

    assert_match %r{<div data-math-style="display">\s*\\int_0\^1 x\\,dx\s*</div>}, html
  end

  test "keeps underscores and backslashes intact inside math" do
    html = render_statement("$a_1 \\\\ b_2$ and $c_1 + d_1$")

    assert_includes html, '<span data-math-style="inline">a_1 \\\\ b_2</span>'
    assert_includes html, '<span data-math-style="inline">c_1 + d_1</span>'
    assert_not_includes html, "<em>"
  end

  test "data-math-style survives sanitising" do
    assert_includes render_statement("$x$"), 'data-math-style="inline"'
  end

  test "escapes HTML-looking text inside math" do
    html = render_statement("$a<b$ and $x < y > z$")

    assert_includes html, '<span data-math-style="inline">a&lt;b</span>'
    assert_includes html, '<span data-math-style="inline">x &lt; y &gt; z</span>'
  end

  test "strips raw HTML" do
    html = render_statement(
      "<script>document.title = 'pwned'</script>\n\n" \
      "hi <img src=x onerror=alert(1)> <b onclick=\"steal()\">bold</b>"
    )

    assert_not_includes html, "<script"
    assert_not_includes html, "pwned"
    assert_not_includes html, "<img"
    assert_not_includes html, "onerror"
    assert_not_includes html, "onclick"
    assert_includes html, "bold"
  end

  test "neutralises javascript: links" do
    html = render_statement("[click](javascript:alert(1)) [safe](https://example.com)")

    assert_not_includes html, "javascript:"
    assert_includes html, '<a href="https://example.com">safe</a>'
  end

  test "renders nil or blank input as an empty string" do
    [ nil, nil.to_s, "", "  \n " ].each do |markdown|
      assert_equal "", render_statement(markdown)
    end
  end

  test "renders GFM tables, strikethrough and autolinks alongside math" do
    html = render_statement("| n | $n^2$ |\n|:--|--:|\n| 2 | $4$ |\n\n~~wrong~~ see https://example.com")

    assert_includes html, "<table>"
    assert_includes html, %(<th align="right"><span data-math-style="inline">n^2</span></th>)
    assert_includes html, "<del>wrong</del>"
    assert_includes html, %(<a href="https://example.com">https://example.com</a>)
  end
end
