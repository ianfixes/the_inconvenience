require "yaml"

module TheInconvenience
  class YamlLoader
    def self.load(path)
      YAML.safe_load(File.read(path))
    rescue Errno::ENOENT
      raise ValidationError, "YAML file not found: #{path}"
    rescue Psych::Exception => error
      raise ValidationError, "Invalid YAML in #{path}: #{error.message}"
    end
  end
end
