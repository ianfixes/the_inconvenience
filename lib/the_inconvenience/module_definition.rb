module TheInconvenience

  # Module data class and validator
  class ModuleDefinition
    attr_reader :name, :description, :items, :exclusions

    EXPECTED_KEYS = ["description", "items", "exclusions"].freeze

    def self.fail!(path, message)
      raise ValidationError, "#{path}: #{message}"
    end

    def self.validate_structure!(data, path)
      self.fail!(path, "must contain a YAML mapping") unless data.is_a?(Hash)
      self.fail!(path, "has wrong keys: #{unexpected_keys.join(', ')}") unless (data.keys - EXPECTED_KEYS).empty?
      self.fail!(path, "must contain a string description") unless data["description"].is_a?(String)
      self.fail!(path, "must contain a non-empty description") if data["description"].empty?
      self.fail!(path, "items must be a mapping from group names to item lists") unless data["items"].is_a?(Hash)
      self.fail!(path, "item headings must be strings") unless data["items"].keys.all? { |g| g.is_a?(String) }
      data["items"].each do |group, g_items|
        next if g_items.nil?

        self.fail!(path, "items for #{group.inspect} must be an array") unless g_items.is_a?(Array)
        self.fail!(path, "items for #{group.inspect} must be strings") unless g_items.all? { |it| it.is_a?(String) }
        self.fail!(path, "items for #{group.inspect} must be non-empty") if g_items.any?(&:empty?)
      end
    end

    def self.from_yaml(name:, data:, groups:, path:)
      self.validate_structure!(data, path)

      raw_items = data["items"]
      item_groups = raw_items.keys
      missing_groups = groups - item_groups
      unexpected_groups = item_groups - groups
      bad = []
      bad << "missing: #{missing_groups.join(', ')}" unless missing_groups.empty?
      bad << "unexpected: #{unexpected_groups.join(', ')}" unless unexpected_groups.empty?
      self.fail!(path, "item headings must match config/groups.yaml (#{bad.join('; ')})") unless bad.empty?

      items = groups.each_with_object({}) do |group, normalized|
        group_items = raw_items[group]
        normalized[group] = group_items.freeze
      end

      new(name: name, description: data["description"], items: items.freeze, exclusions: data["exclusions"] || "")
    end

    def initialize(name:, description:, items:, exclusions:)
      @name = name
      @description = description
      @items = items
      @exclusions = exclusions
    end
  end
end
