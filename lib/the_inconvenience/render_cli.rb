require "optparse"

module TheInconvenience

  # Command line tool for rendering
  class RenderCLI
    def self.run(arguments, output: $stdout, error: $stderr)
      options = {
        config_dir: "config",
        module_dir: "modules",
        mission_dir: "missions",
        output_file: "output/example_rendered.html"
      }

      parser = OptionParser.new do |opts|
        opts.banner = "Usage: render_report [options]"
        opts.on("--config-dir DIR", "Directory containing groups.yaml") { |value| options[:config_dir] = value }
        opts.on("--module-dir DIR", "Directory containing module YAML files") { |value| options[:module_dir] = value }
        opts.on("--mission-dir DIR", "Directory containing mission YAML files") { |value| options[:mission_dir] = value }
        opts.on("--output-file FILE", "Path for the generated HTML file") { |value| options[:output_file] = value }
      end
      parser.parse!(arguments)

      project_data = ProjectData.load(
        config_dir: options[:config_dir],
        module_dir: options[:module_dir],
        mission_dir: options[:mission_dir]
      )
      HtmlReportRenderer.render(project_data: project_data, output_file: options[:output_file])
      output.puts "Wrote #{options[:output_file]}"
      0
    rescue OptionParser::ParseError, ValidationError => e
      error.puts "Error: #{e.message}"
      error.puts parser if parser
      1
    end
  end
end
