module TheInconvenience
  class ModuleDefinition
    attr_reader :name, :description, :items

    def self.from_yaml(name:, data:, groups:, path:)
      unless data.is_a?(Hash)
        raise ValidationError, "#{path} must contain a YAML mapping"
      end

      unexpected_keys = data.keys - ["description", "items"]
      unless unexpected_keys.empty?
        raise ValidationError, "#{path} contains unsupported keys: #{unexpected_keys.join(', ')}"
      end

      description = data["description"]
      unless description.is_a?(String) && !description.empty?
        raise ValidationError, "#{path} must contain a non-empty string description"
      end

      raw_items = data["items"]
      unless raw_items.is_a?(Hash)
        raise ValidationError, "#{path} items must be a mapping from group names to item lists"
      end

      item_groups = raw_items.keys
      unless item_groups.all? { |group| group.is_a?(String) }
        raise ValidationError, "#{path} item headings must be strings"
      end

      missing_groups = groups - item_groups
      unexpected_groups = item_groups - groups
      unless missing_groups.empty? && unexpected_groups.empty?
        details = []
        details << "missing: #{missing_groups.join(', ')}" unless missing_groups.empty?
        details << "unexpected: #{unexpected_groups.join(', ')}" unless unexpected_groups.empty?
        raise ValidationError, "#{path} item headings must match config/groups.yaml (#{details.join('; ')})"
      end

      items = groups.each_with_object({}) do |group, normalized|
        group_items = raw_items[group]
        unless group_items.is_a?(Array) && group_items.all? { |item| item.is_a?(String) && !item.empty? }
          raise ValidationError, "#{path} items for #{group.inspect} must be a list of non-empty strings"
        end

        normalized[group] = group_items.freeze
      end

      new(name: name, description: description, items: items.freeze)
    end

    def initialize(name:, description:, items:)
      @name = name
      @description = description
      @items = items
    end
  end
end
