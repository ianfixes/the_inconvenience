#!/usr/bin/env ruby

require "cgi"
require "fileutils"
require "optparse"
require "pathname"
require "yaml"

class ReportRenderer
  def self.render(config_dir:, module_dir:, output_file:)
    new(
      config_dir: config_dir,
      module_dir: module_dir,
      output_file: output_file
    ).render
  end

  def initialize(config_dir:, module_dir:, output_file:)
    @config_dir = Pathname(config_dir)
    @module_dir = Pathname(module_dir)
    @output_file = Pathname(output_file)
  end

  def render
    groups = load_groups
    modules = load_modules(groups)

    FileUtils.mkdir_p(@output_file.dirname)
    File.write(@output_file, document(groups, modules))
    @output_file.to_s
  end

  private

  def load_groups
    path = @config_dir.join("groups.yaml")
    groups = read_yaml(path)
    unless groups.is_a?(Array) && groups.all? { |group| group.is_a?(String) && !group.empty? }
      raise ArgumentError, "#{path} must contain a YAML list of non-empty group names"
    end

    groups
  end

  def load_modules(groups)
    paths = @module_dir.glob("*.yaml").sort_by { |path| path.basename(".yaml").to_s.downcase }
    raise ArgumentError, "#{@module_dir} does not contain any YAML module files" if paths.empty?

    paths.map do |path|
      data = read_yaml(path)
      unless data.is_a?(Hash) && data["description"].is_a?(String)
        raise ArgumentError, "#{path} must contain a string description"
      end

      items = data.fetch("items", {})
      unless items.is_a?(Hash)
        raise ArgumentError, "#{path} items must be a mapping from group names to item lists"
      end

      unknown_groups = items.keys.map(&:to_s) - groups
      unless unknown_groups.empty?
        raise ArgumentError, "#{path} contains unknown groups: #{unknown_groups.join(', ')}"
      end

      normalized_items = groups.each_with_object({}) do |group, result|
        group_items = items.fetch(group, [])
        unless group_items.is_a?(Array) && group_items.all? { |item| item.is_a?(String) }
          raise ArgumentError, "#{path} items for #{group.inspect} must be a list of strings"
        end

        result[group] = group_items
      end

      {
        name: path.basename(".yaml").to_s,
        description: data["description"],
        items: normalized_items
      }
    end
  end

  def read_yaml(path)
    YAML.safe_load(File.read(path))
  rescue Errno::ENOENT
    raise ArgumentError, "YAML file not found: #{path}"
  rescue Psych::Exception => error
    raise ArgumentError, "Invalid YAML in #{path}: #{error.message}"
  end

  def document(groups, modules)
    grid_columns = if modules.length == 1
      "minmax(16rem, 1.3fr)"
    else
      "repeat(#{modules.length - 1}, minmax(12rem, 1fr)) minmax(16rem, 1.3fr)"
    end
    html = <<~HTML
      <!doctype html>
      <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Container Grouping Matrix</title>
        <style>
          :root {
            color-scheme: light;
            font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
            color: #222;
            background: #f4f4f4;
          }

          * { box-sizing: border-box; }

          body { margin: 0; padding: 40px; }
          main { max-width: 1800px; margin: 0 auto; }
          h1 { margin: 0 0 8px; font-size: clamp(1.6rem, 3vw, 2.4rem); }
          .intro { max-width: 72ch; margin: 0 0 24px; color: #555; line-height: 1.55; }
          .matrix-frame { overflow-x: auto; padding: 8px; margin: -8px; }
          .matrix {
            display: grid;
            grid-template-columns: 8rem #{grid_columns};
            grid-auto-rows: minmax(5rem, auto);
            gap: 6px;
            min-width: 112rem;
          }
          .cell {
            min-width: 0;
            padding: 12px;
            border: 1px solid #999;
            border-radius: 6px;
            background: #fff;
            overflow-wrap: anywhere;
          }
          .cell h2 { margin: 0; font-size: .96rem; line-height: 1.3; }
          .corner, .column-heading {
            display: flex;
            flex-direction: column;
            justify-content: center;
            background: #222;
            color: #fff;
            border-color: #222;
          }
          .column-heading small { margin-top: 5px; color: #ddd; font-size: .72rem; }
          .row-heading { display: flex; align-items: center; background: #e5e5e5; border-color: #aaa; }
          .items { display: flex; flex-wrap: wrap; align-content: flex-start; gap: 7px; }
          .item {
            display: inline-flex;
            max-width: 100%;
            padding: 5px 8px;
            border-radius: 999px;
            background: #eee;
            border: 1px solid #aaa;
            color: #222;
            font-size: .78rem;
            line-height: 1.25;
          }
          .empty { display: grid; place-items: center; background: #f8f8f8; color: #888; font-size: .8rem; font-style: italic; }
          @media (max-width: 700px) { body { padding: 24px 16px; } }
          @media print {
            @page { size: landscape; margin: .4in; }
            body { padding: 0; background: #fff; }
            .matrix-frame { overflow: visible; }
            .matrix { min-width: 0; grid-template-columns: 6rem #{grid_columns.gsub("minmax(12rem, 1fr)", "minmax(0, 1fr)").gsub("minmax(16rem, 1.3fr)", "minmax(0, 1.3fr)")}; gap: 3px; }
            .cell { padding: 7px; break-inside: avoid; }
            .item { font-size: .62rem; padding: 3px 5px; }
          }
        </style>
      </head>
      <body>
        <main>
          <h1>Conceptual item distribution</h1>
          <p class="intro">
            Each column represents a container and each row represents a conceptual group.
            Item labels wrap naturally inside their cells; scroll horizontally on narrow screens.
          </p>
          <div class="matrix-frame" role="region" aria-label="Conceptual grouping matrix" tabindex="0">
            <div class="matrix">
              <div class="cell corner"><h2>Group</h2></div>
    HTML

    modules.each do |mod|
      html << <<~HTML
              <div class="cell column-heading"><h2>#{escape(mod[:name])}</h2><small>#{escape(mod[:description])}</small></div>
      HTML
    end

    groups.each do |group|
      html << <<~HTML
              <div class="cell row-heading"><h2>#{escape(group)}</h2></div>
      HTML
      modules.each do |mod|
        group_items = mod[:items][group]
        if group_items.empty?
          html << "            <div class=\"cell empty\">No items</div>\n"
        else
          html << "            <div class=\"cell\"><div class=\"items\">"
          group_items.each do |item|
            html << "<span class=\"item\">#{escape(item)}</span>"
          end
          html << "</div></div>\n"
        end
      end
    end

    html << <<~HTML
            </div>
          </div>
        </main>
      </body>
      </html>
    HTML
    html
  end

  def escape(value)
    CGI.escapeHTML(value.to_s)
  end
end

if $PROGRAM_NAME == __FILE__
  options = {
    config_dir: "config",
    module_dir: "modules",
    output_file: "output/example_rendered.html"
  }

  OptionParser.new do |parser|
    parser.banner = "Usage: ruby scripts/render_report.rb [options]"
    parser.on("--config-dir DIR", "Directory containing groups.yaml") { |value| options[:config_dir] = value }
    parser.on("--module-dir DIR", "Directory containing module YAML files") { |value| options[:module_dir] = value }
    parser.on("--output-file FILE", "Path for the generated HTML file") { |value| options[:output_file] = value }
  end.parse!

  ReportRenderer.render(**options)
  puts "Wrote #{options[:output_file]}"
end
