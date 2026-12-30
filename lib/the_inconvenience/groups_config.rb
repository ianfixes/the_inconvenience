module TheInconvenience

  # Validator for the configuration of the group names for packing
  class GroupsConfig
    attr_reader :names

    def self.from_yaml(data, path:)
      unless data.is_a?(Array) && data.all? { |name| name.is_a?(String) && !name.empty? }
        raise ValidationError, "#{path} must contain a YAML list of non-empty group names"
      end

      duplicates = data.group_by(&:itself).select { |_name, entries| entries.length > 1 }.keys

      raise ValidationError, "#{path} contains duplicate group names: #{duplicates.join(', ')}" unless duplicates.empty?

      new(data)
    end

    def initialize(names)
      @names = names.freeze
    end
  end
end
