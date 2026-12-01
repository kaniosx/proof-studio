module StatementRenderingHelper
  # math_dollars turns $…$ / $$…$$ into spans; math_dollars_block turns
  # multiline $$ blocks into <div data-math-style="display">. Passing extension:
  # replaces commonmarker's defaults, so the GFM extensions are listed explicitly.
  MARKDOWN_OPTIONS = {
    render: { unsafe: false },
    extension: { math_dollars: true, math_dollars_block: true, table: true, strikethrough: true, autolink: true }
  }.freeze

  ALLOWED_TAGS = %w[
    p br hr em strong del a code pre span div blockquote ul ol li
    h1 h2 h3 h4 h5 h6 table thead tbody tr th td
  ].freeze

  # data-math-style marks the math spans the KaTeX Stimulus controller renders;
  # Rails' default sanitize allowlist would strip it. align carries table column alignment.
  ALLOWED_ATTRIBUTES = %w[data-math-style href title align].freeze

  def render_statement(markdown)
    # Guards nil and nil.to_s (US-ASCII ""), which commonmarker rejects; empty forms preview blank.
    return "".html_safe if markdown.blank?

    html = Commonmarker.to_html(markdown, options: MARKDOWN_OPTIONS)
    sanitize(html, tags: ALLOWED_TAGS, attributes: ALLOWED_ATTRIBUTES)
  end
end
