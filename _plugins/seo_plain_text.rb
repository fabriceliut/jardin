# frozen_string_literal: true

require 'nokogiri'

module SeoPlainText
  def seo_plain_text(value, limit)
    html = Nokogiri::HTML::DocumentFragment.parse(value.to_s)
    html.css('script, style').remove
    html.css('br').each { |node| node.replace(' ') }
    html.css('p, h1, h2, h3, h4, h5, h6, li, blockquote').each { |node| node.add_next_sibling(' ') }

    text = html.text.gsub(/[[:space:]]+/, ' ').gsub(BidirectionalLinksGenerator::WIKILINK) do
      embed, target = Regexp.last_match.captures
      reference, label = target.split(/\\?\|/, 2)
      next '' if embed == '!'

      name, fragment = reference.split('#', 2)
      label || (name.empty? ? fragment : name)
    end.gsub(/[[:space:]]+/, ' ').strip
    return text if text.length <= limit

    prefix = text[0, limit - 1]
    prefix = prefix.sub(/[[:space:]]+[^[:space:]]*\z/, '') unless text[limit - 1].match?(/[[:space:]]/)
    "#{prefix.rstrip}…"
  end
end

Liquid::Template.register_filter(SeoPlainText)
