require "cgi"
require "fileutils"
require "pathname"

module TheInconvenience

  KitCharacteristics = Struct.new(:project_data_member, :css_class, keyword_init: true)

  # Render HTML reports
  class HtmlReportRenderer
    def self.render(project_data:, output_file:)
      new(output_file: output_file).render(project_data)
    end

    def initialize(output_file:)
      @output_file = Pathname(output_file)
    end

    def render(project_data)
      FileUtils.mkdir_p(@output_file.dirname)
      File.write(@output_file, document(project_data))
      @output_file.to_s
    end

    private

    def document(project_data)
      grid_columns = if project_data.total_kits == 1
        "minmax(16rem, 1.3fr)"
      else
        "repeat(#{project_data.total_kits - 1}, minmax(12rem, 1fr)) minmax(16rem, 1.3fr)"
      end
      print_grid_columns = grid_columns.gsub("minmax(12rem, 1fr)", "minmax(0, 1fr)")
                                       .gsub("minmax(16rem, 1.3fr)", "minmax(0, 1.3fr)")

      html = <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <title>Packing Matrix</title>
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
              word-break: keep-all;
            }
            .cell h2 { margin: 0; font-size: .96rem; line-height: 1.3; }
            .cell h3 { margin: 0; font-size: .76rem; line-height: 1.3; }
            .column-heading {
              display: flex;
              flex-direction: column;
              justify-content: center;
            }
            .kit-heading {
              background: #222;
              color: #fff;
              border-color: #222;
            }
            .mission-heading {
              background: #422;
              color: #fff;
              border-color: #222;
            }
            .column-heading small { margin-top: 5px; color: #ddd; font-size: .72rem; }
            .corner, .row-heading { align-items: center; background: #e5e5e5; border-color: #aaa; }
            .items { display: flex; flex-wrap: wrap; align-content: flex-start; gap: 7px; }
            .item-prefix {
              color: #777;
              font-size: .58rem;
              overflow-wrap: normal;
            }
            .item-prefix .qty {
              color: #222;
              font-variant: italic;
            }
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
            .exclusions {
              font-size: .58rem;
            }

            @media (max-width: 700px) { body { padding: 24px 16px; } }
            @media print {
              @page { size: landscape; margin: .4in; }
              body { padding: 0; background: #fff; }
              .matrix-frame { overflow: visible; }
              .matrix { min-width: 0; grid-template-columns: 6rem #{print_grid_columns}; gap: 3px; }
              .cell { padding: 7px; break-inside: avoid; }
              .item { font-size: .62rem; padding: 3px 5px; }
            }
          </style>
        </head>
        <body>
          <main>
            <h1>"The Inconvenience" Packing Matrix</h1>
            <p class="intro">
              Each column represents a kit and each row represents a container.
            </p>
            <div class="matrix-frame" role="region" aria-label="Conceptual grouping matrix" tabindex="0">
              <div class="matrix">
                <div class="cell corner"><h2>Kit &rarr;</h2><br /><br /><h2>Container</h2><h2>&darr;</h2></div>
      HTML

      sections = [
        KitCharacteristics.new(project_data_member: :modules, css_class: "kit-heading"),
        KitCharacteristics.new(project_data_member: :missions, css_class: "mission-heading"),
      ]

      sections.each do |section|
        data_source = project_data.send(section.project_data_member)
        data_source.each do |kit|
          html << <<~HTML
                  <div class="cell column-heading #{section.css_class}"><h2>#{escape(kit.name)}</h2><small>#{escape(kit.description)}</small></div>
          HTML
        end
      end

      project_data.groups.each do |group|
        html << <<~HTML
                <div class="cell row-heading"><h2>#{escape(group)}</h2></div>
        HTML
        sections.each do |section|
          data_source = project_data.send(section.project_data_member)
          data_source.each do |kit|
            group_items_raw = kit.items.fetch(group)
            group_items = group_items_raw.nil? ? [] : group_items_raw
            if group_items.empty?
              html << "              <div class=\"cell empty\">No items</div>\n"
            else
              html << "              <div class=\"cell\"><div class=\"items\">"
              group_items.each do |item|
                # extract quantity and format
                match = item.match(/\A(?:(\d+)x )?(?:\(([^()]*)\) )?(.+)\z/)
                quantity = match[1]&.to_i
                format   = match[2]
                item     = match[3]

                q_str = quantity.nil? ? "" : "<span class=\"qty\">#{quantity}&times;</span>&nbsp;"
                f_str = format.nil? ? "" : escape(format)
                prefix = q_str.nil? && f_str.nil? ? "" : "<span class=\"item-prefix\">#{q_str}#{f_str}</span>&nbsp;"
                html << "<span class=\"item\">#{prefix}#{escape(item)}</span>"
              end
              html << "</div></div>\n"
            end
          end
        end
      end

      html << <<~HTML

              <div class="cell row-heading"><h2>Exclusions</h2>
              <h3>(Leave at home)</h3></div>
      HTML
      sections.each do |section|
        data_source = project_data.send(section.project_data_member)

        data_source.each do |kit|
          html << if kit.exclusions.empty?
            "              <div class=\"cell empty\">None</div>\n"
          else
            "              <div class=\"cell exclusions\">#{escape(kit.exclusions)}</div>\n"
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
end
