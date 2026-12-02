require "optparse"

module TheInconvenience
  class ValidationCLI
    def self.run(arguments, output: $stdout, error: $stderr)
      options = {
        config_dir: "config",
        module_dir: "modules"
      }

      parser = OptionParser.new do |opts|
        opts.banner = "Usage: validate [options]"
        opts.on("--config-dir DIR", "Directory containing groups.yaml") { |value| options[:config_dir] = value }
        opts.on("--module-dir DIR", "Directory containing module YAML files") { |value| options[:module_dir] = value }
      end
      parser.parse!(arguments)

      ProjectValidator.validate(**options)
      output.puts "YAML validation passed"
      0
    rescue OptionParser::ParseError, ValidationError => cli_error
      error.puts "Validation failed: #{cli_error.message}"
      1
    end
  end
end
