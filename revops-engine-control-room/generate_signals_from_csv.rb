#!/usr/bin/env ruby
# frozen_string_literal: true
# encoding: UTF-8

require "csv"
require "json"
require "time"

# Usage:
#   ruby generate_signals_from_csv.rb signals.csv > signals.json
# Or:
#   ruby generate_signals_from_csv.rb signals.csv signals.json
#
# CSV columns (header required):
#   slug,status,severity,delta,why
#
# status: nominal|watch|critical (case-insensitive)
# severity: 0-100 (optional)
# delta: number (optional)

def read_rows(path)
  CSV.read(path, headers: true, return_headers: false).map(&:to_h)
rescue CSV::MalformedCSVError => e
  abort "CSV parse error: #{e.message}"
end

def norm_status(s)
  v = (s || "").strip.downcase
  return "nominal" if v.empty?
  return v if %w[nominal watch critical].include?(v)
  abort "Invalid status: #{s.inspect} (expected nominal|watch|critical)"
end

in_path = ARGV[0]
out_path = ARGV[1]

abort "Missing CSV path. Example: ruby generate_signals_from_csv.rb signals.csv signals.json" unless in_path
abort "CSV not found: #{in_path}" unless File.exist?(in_path)

rows = read_rows(in_path)

systems = {}
rows.each_with_index do |r, idx|
  slug = (r["slug"] || "").strip
  # Skip fully-empty rows (common if CSV has trailing blank lines).
  if slug.empty?
    any_value = r.values.any? { |v| !(v.nil? || v.to_s.strip.empty?) }
    next unless any_value
    abort "Row #{idx + 2}: missing slug" # +2 to account for header
  end

  obj = {
    "status" => norm_status(r["status"]),
    "why" => (r["why"] || "").strip
  }

  sev = (r["severity"] || "").strip
  obj["severity"] = Float(sev) if !sev.empty?

  d = (r["delta"] || "").strip
  obj["delta"] = Float(d) if !d.empty?

  systems[slug] = obj
end

payload = {
  "generatedAt" => Time.now.utc.iso8601,
  "window" => "daily",
  "notes" => "Generated from CSV: #{File.basename(in_path)}",
  "systems" => systems
}

json = JSON.pretty_generate(payload) + "\n"

if out_path
  File.write(out_path, json)
else
  print json
end

