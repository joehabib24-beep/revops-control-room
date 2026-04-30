#!/usr/bin/env ruby
# frozen_string_literal: true
# encoding: UTF-8

require "fileutils"

ARTIFACTS_DIR = "/Users/joe/Documents/Claude/Artifacts"

# Lightweight, opinionated palette rewrite:
# - Keeps structure intact
# - Updates typical Tailwind-ish light colors to the suite dark palette
# - Adds shared brand CSS and html.lytx-fleet class when absent

PALETTE = [
  # color-scheme
  [/\bcolor-scheme\s*:\s*light\b/i, "color-scheme:dark"],

  # backgrounds (light -> dark)
  [/#f8fafc\b/i, "#050a14"], # slate-50
  [/#f1f5f9\b/i, "rgba(30,53,88,.35)"], # slate-100 used for dividers/tracks
  [/#e2e8f0\b/i, "rgba(30,53,88,.85)"], # slate-200 borders
  [/#fff7ed\b/i, "rgba(251,191,36,.10)"], # warning bg
  [/#fed7aa\b/i, "rgba(251,191,36,.28)"], # warning border

  # pure white backgrounds
  [/#ffffff\b/i, "rgba(12,22,40,.92)"],
  [/#fff\b/i, "rgba(12,22,40,.92)"],

  # text (dark -> light)
  [/#1e293b\b/i, "#f0f6ff"], # slate-800
  [/#334155\b/i, "rgba(240,246,255,.85)"], # slate-700
  [/#64748b\b/i, "#8aaccc"], # slate-500
  [/#94a3b8\b/i, "#8aaccc"], # slate-400
  [/#9a3412\b/i, "rgba(251,191,36,.95)"], # warn text

  # hover rows
  [/#fafbff\b/i, "rgba(0,156,222,.07)"]
].freeze

def each_artifact_index
  Dir.glob(File.join(ARTIFACTS_DIR, "*", "index.html")).sort.each do |path|
    next if path.include?("/_shared/")
    yield path
  end
end

def ensure_brand_css(html)
  return html if html.include?("../_shared/lytx-brand.css")

  # Insert right after <title>... if present; else after <head>
  link = %(<link rel="stylesheet" href="../_shared/lytx-brand.css">)
  if html =~ /<title>.*?<\/title>/i
    html.sub(/(<title>.*?<\/title>)/i, "\\1\n#{link}")
  elsif html =~ /<head[^>]*>/i
    html.sub(/(<head[^>]*>)/i, "\\1\n#{link}")
  else
    html
  end
end

def ensure_html_class(html)
  return html if html =~ /<html[^>]*\blytx-fleet\b/i
  html.sub(/<html\b([^>]*)>/i) do
    attrs = Regexp.last_match(1)
    if attrs =~ /\bclass\s*=\s*["'][^"']*["']/i
      attrs.sub(/\bclass\s*=\s*(["'])([^"']*)(["'])/i) { %(class="#{$2} lytx-fleet") }
      "<html#{attrs}>"
    else
      "<html#{attrs} class=\"lytx-fleet\">"
    end
  end
end

def rewrite_palette(html)
  out = html.dup
  PALETTE.each { |(re, rep)| out.gsub!(re, rep) }
  out
end

def inject_scrub_block(html)
  return html if html.include?("/* lytx dark scrub */")
  block = <<~CSS
    <style>
    /* lytx dark scrub */
    html.lytx-fleet, html{background:#050a14;}
    body{background:#050a14;color:#f0f6ff;}
    a{color:#4BBEE3;}
    input,select,textarea{background:rgba(12,22,40,.92);color:#f0f6ff;border-color:rgba(30,53,88,.85);}
    </style>
  CSS

  if html =~ /<\/head>/i
    html.sub(/<\/head>/i, "#{block}\n</head>")
  else
    html + "\n" + block
  end
end

changed = 0
each_artifact_index do |path|
  original = File.read(path, encoding: "UTF-8")
  html = original.dup

  html = ensure_brand_css(html)
  html = ensure_html_class(html)
  html = rewrite_palette(html)
  html = inject_scrub_block(html)

  next if html == original

  bak = path + ".bak"
  File.write(bak, original) unless File.exist?(bak)
  File.write(path, html)
  changed += 1
end

puts "Scrub complete. Updated #{changed} files. Backups saved as *.bak"

