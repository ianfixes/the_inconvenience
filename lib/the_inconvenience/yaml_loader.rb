require "yaml"
require_relative "validation_error"

module TheInconvenience

  # Wrap basic YAML functions into a single operation
  class YamlLoader
    def self.from_text(text, path = nil)
      YAML.safe_load(text)
    rescue Psych::Exception => e
      path_str = path.nil? ? "" : " in #{path}"
      raise ValidationError, "Invalid YAML#{path_str}: #{e.message}"
    end

    def self.from_file(path)
      self.from_text(File.read(path), path)
    rescue Errno::ENOENT
      raise ValidationError, "YAML file not found: #{path}"
    end
  end
end
