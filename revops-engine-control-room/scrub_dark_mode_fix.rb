#!/usr/bin/env ruby
# frozen_string_literal: true
# encoding: UTF-8

ARTIFACTS_DIR = "/Users/joe/Documents/Claude/Artifacts"

FIXES = [
  # First scrub replaced #fff with a dark surface everywhere; undo for text color.
  [/color\s*:\s*rgba\(12,22,40,\.92\)\s*;/i, "color:#f0f6ff;"],
  [/color\s*:\s*rgba\(12,22,40,\.92\)\s*/i, "color:#f0f6ff "],

  # And for common inline `style="color:rgba(12,22,40,.92);"`
  [/\"color:\s*rgba\(12,22,40,\.92\)\s*;\"/i, "\"color:#f0f6ff;\""]
].freeze

def each_artifact_index
  Dir.glob(File.join(ARTIFACTS_DIR, "*", "index.html")).sort.each do |path|
    next if path.include?("/_shared/")
    yield path
  end
end

changed = 0
each_artifact_index do |path|
  original = File.read(path, encoding: "UTF-8")
  html = original.dup
  FIXES.each { |(re, rep)| html.gsub!(re, rep) }
  next if html == original

  bak = path + ".bak2"
  File.write(bak, original) unless File.exist?(bak)
  File.write(path, html)
  changed += 1
end

puts "Fix pass complete. Updated #{changed} files. Backups saved as *.bak2"

