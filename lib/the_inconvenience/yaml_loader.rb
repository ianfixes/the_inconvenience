require "yaml"
require_relative "validation_error"

module TheInconvenience
  class YamlLoader
    def self.from_text(text)
      YAML.safe_load(text)
    rescue Psych::Exception => error
      raise ValidationError, "Invalid YAML in #{path}: #{error.message}"
    end

    def self.from_file(path)
      self.from_text(File.read(path))
    rescue Errno::ENOENT
      raise ValidationError, "YAML file not found: #{path}"
    end
  end
end
