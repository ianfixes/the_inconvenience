require "pathname"
require_relative "yaml_loader"

module TheInconvenience

  # Fetcher of structured data
  class ProjectDataLoader
    def initialize(config_dir:, module_dir:)
      @config_dir = Pathname(config_dir)
      @module_dir = Pathname(module_dir)
    end

    def load
      groups_path = @config_dir.join("groups.yaml")
      groups_config = GroupsConfig.from_yaml(
        YamlLoader.from_file(groups_path),
        path: groups_path
      )

      module_paths = @module_dir.glob("*.yaml").sort_by do |path|
        path.basename(".yaml").to_s.downcase
      end

      raise ValidationError, "#{@module_dir} does not contain any YAML module files" if module_paths.empty?

      definitions = module_paths.map do |path|
        match   = path.basename(".yaml").to_s.match(/\A(?:(\d+)[ _])?(.+)\z/)
        # order = match[1]&.to_i
        name    = match[2]

        ModuleDefinition.from_yaml(
          name: name,
          data: YamlLoader.from_file(path),
          groups: groups_config.names,
          path: path
        )
      end

      ProjectData.new(groups: groups_config.names, modules: definitions)
    end
  end
end
