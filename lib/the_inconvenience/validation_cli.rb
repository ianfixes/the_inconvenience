require "optparse"

module TheInconvenience

  # CLI interface for validating
  class ValidationCLI
    def self.run(arguments, output: $stdout, error: $stderr)
      options = {
        config_dir: "config",
        module_dir: "modules",
        mission_dir: "missions",
      }

      parser = OptionParser.new do |opts|
        opts.banner = "Usage: validate [options]"
        opts.on("--config-dir DIR", "Directory containing groups.yaml") { |value| options[:config_dir] = value }
        opts.on("--module-dir DIR", "Directory containing module YAML files") { |value| options[:module_dir] = value }
        opts.on("--mission-dir DIR", "Directory containing mission YAML files") { |value| options[:mission_dir] = value }
      end
      parser.parse!(arguments)

      ProjectValidator.validate(**options)
      output.puts "YAML validation passed"
      0
    rescue OptionParser::ParseError, ValidationError => e
      error.puts "Validation failed: #{e.message}"
      1
    end
  end
end
