module MarkdownHelper
  require 'redcarpet'
  require 'rouge'
  require 'rouge/plugins/redcarpet'
  require 'nokogiri'
  
  class HTMLWithRouge < Redcarpet::Render::HTML
    include Rouge::Plugins::Redcarpet
    
    # Override image renderer to add responsive attributes
    def image(link, title, alt_text)
      %(<img src="#{link}" title="#{title}" alt="#{alt_text}" loading="lazy" class="max-w-full h-auto" />)
    end
  end
  
  def markdown(text)
    return "" if text.blank?
    
    renderer = HTMLWithRouge.new(
      filter_html: true,
      hard_wrap: true,
      link_attributes: { target: "_blank", rel: "noopener noreferrer" }
    )
    
    extensions = {
      autolink: true,
      fenced_code_blocks: true,
      lax_spacing: true,
      no_intra_emphasis: true,
      strikethrough: true,
      superscript: true,
      tables: true,
      highlight: true
    }
    
    markdown = Redcarpet::Markdown.new(renderer, extensions)
    content = markdown.render(text)

    processed_content = process_content(content)
    sanitized_content = sanitize(processed_content, tags: allowed_tags, attributes: allowed_attributes)
    
    content_tag(:div, sanitized_content.html_safe, class: "markdown-content")
  end
  
  private

  def allowed_tags
    %w[p br pre code em strong a ul ol li h1 h2 h3 h4 h5 h6 blockquote img table thead tbody tr th td span div hr]
  end

  def allowed_attributes
    %w[href target rel src alt title class]
  end
  
  def process_content(content)
    doc = Nokogiri::HTML.fragment(content)
    
    # Process all images to ensure they're responsive
    doc.css('img').each do |img|
      img['loading'] = 'lazy' unless img['loading']
      img['class'] = [img['class'], 'max-w-full h-auto'].compact.join(' ')
      img['alt'] = img['alt'] || 'Lesson image'
    end
    
    # Process tables to make them responsive
    doc.css('table').each do |table|
      # Wrap table in a div for overflow handling if not already wrapped
      if table.parent.name != 'div' || !table.parent['class']&.include?('table-wrapper')
        wrapper = Nokogiri::HTML::DocumentFragment.parse('<div class="table-wrapper overflow-x-auto"></div>').at_css('div')
        table.replace(wrapper)
        wrapper.add_child(table)
      end
    end
    
    # Process code blocks to handle overflow properly
    doc.css('pre').each do |pre|
      pre['class'] = [pre['class'], 'overflow-x-auto max-w-full'].compact.join(' ')
    end
    
    doc.to_html
  end
end 
