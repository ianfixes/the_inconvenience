require "pathname"
require_relative "yaml_loader"

module TheInconvenience

  # Fetcher of structured data
  class ProjectDataLoader
    def initialize(config_dir:, module_dir:, mission_dir:)
      @config_dir = Pathname(config_dir)
      @module_dir = Pathname(module_dir)
      @mission_dir = Pathname(mission_dir)
    end

    def load_yaml_dir(dirname, label, groups_config)
      yaml_paths = dirname.glob("*.yaml").sort_by do |path|
        path.basename(".yaml").to_s.downcase
      end

      raise ValidationError, "#{dirname} does not contain any YAML #{label} files" if dirname.empty?

      yaml_paths.map do |path|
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
    end

    def load
      groups_path = @config_dir.join("groups.yaml")
      groups_config = GroupsConfig.from_yaml(
        YamlLoader.from_file(groups_path),
        path: groups_path
      )

      module_definitions = self.load_yaml_dir(@module_dir, "module", groups_config)
      mission_definitions = self.load_yaml_dir(@mission_dir, "mission", groups_config)

      ProjectData.new(groups: groups_config.names, modules: module_definitions, missions: mission_definitions)
    end
  end
end
