#!/usr/bin/env ruby
# frozen_string_literal: true
# encoding: UTF-8

require "json"

ROOT = File.expand_path("..", __dir__) # Artifacts/
CONTROL_ROOM_SLUG = "revops-engine-control-room"
OUT_PATH = File.join(__dir__, "catalog.json")
OVERRIDES_PATH = File.join(__dir__, "catalog.overrides.json")

def read_utf8(path)
  File.read(path, encoding: "UTF-8")
rescue ArgumentError
  # Fallback if file has odd encoding
  File.read(path).encode("UTF-8", invalid: :replace, undef: :replace, replace: "�")
end

def extract_cowork_meta(html)
  m = html.match(/id="cowork-artifact-meta"[^>]*>\s*(\{[\s\S]*?\})\s*<\/script>/)
  return {} unless m

  JSON.parse(m[1])
rescue JSON::ParserError
  {}
end

def title_from_slug(slug)
  slug.split("-").map { |w| w.empty? ? w : (w[0].upcase + w[1..]) }.join(" ")
end

overrides = if File.exist?(OVERRIDES_PATH)
  JSON.parse(read_utf8(OVERRIDES_PATH))
else
  {}
end

systems = []

Dir.glob(File.join(ROOT, "*", "index.html")).sort.each do |index_path|
  slug = File.basename(File.dirname(index_path))
  next if slug == CONTROL_ROOM_SLUG

  html = read_utf8(index_path)
  meta = extract_cowork_meta(html)

  base = {
    "slug" => slug,
    "title" => meta["name"] || title_from_slug(slug),
    "description" => meta["description"],
    "path" => "../#{slug}/index.html"
  }

  o = overrides[slug].is_a?(Hash) ? overrides[slug] : {}
  systems << base.merge(o)
end

payload = {
  "generatedAt" => Time.now.utc.iso8601,
  "artifactsRoot" => "Artifacts/",
  "systems" => systems
}

File.write(OUT_PATH, JSON.pretty_generate(payload) + "\n")
puts "Wrote #{systems.size} tools to #{OUT_PATH}"
