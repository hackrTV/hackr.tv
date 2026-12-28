require "rails_helper"

RSpec.describe "Codex references" do
  let(:entries) do
    YAML.load_file(Rails.root.join("data/content/codex.yml"))["codex_entries"].select { |entry| entry["published"] }
  end
  let(:slugs) { entries.map { |entry| entry["slug"] } }

  def strings_in(node, key = nil, &block)
    case node
    when Hash then node.each { |k, v| strings_in(v, k, &block) }
    when Array then node.each { |v| strings_in(v, key, &block) }
    when String then yield key, node
    end
  end

  it "resolve to a published entry in the public views" do
    unresolved = Rails.root.glob("app/views/**/*.erb").reject { |path| path.to_s.include?("/app/views/admin/") }.flat_map do |path|
      path.each_line.with_index(1).flat_map do |line, number|
        wiki = line.scan(CodexLinker::WIKI_LINK).map(&:first).grep_v(/["']/).map { |name| CodexLinker.generate_slug(name) }
        hrefs = line.scan(%r{/codex/([a-z0-9-]+)}).flatten
        (wiki + hrefs - slugs).map { |slug| "#{path.relative_path_from(Rails.root)}:#{number} → /codex/#{slug}" }
      end
    end

    expect(unresolved).to eq([])
  end

  it "resolve to a published entry in the seed data" do
    unresolved = Rails.root.glob("data/**/*.yml").flat_map do |path|
      lines = path.readlines
      found = []
      strings_in(YAML.load_file(path, permitted_classes: [Date, Time], aliases: true)) do |key, text|
        text.scan(CodexLinker::WIKI_LINK) do |name, _|
          found << [CodexLinker.generate_slug(name), "[[#{name}"]
        end
        found << [text, "codexSlug: #{text}"] if key == "codexSlug"
      end
      found.uniq.filter_map do |slug, source|
        next if slugs.include?(slug)
        number = lines.index { |line| !line.lstrip.start_with?("#") && line.include?(source) }&.succ
        "#{path.relative_path_from(Rails.root)}:#{number} → /codex/#{slug}"
      end
    end

    expect(unresolved).to eq([])
  end

  it "keep the 16 region entries findable through the handbook's /codex?q=regional+location link" do
    regions = entries.select { |entry| entry.dig("metadata", "type").to_s.downcase.include?("regional location") }

    expect(regions.size).to eq(16)
  end
end
