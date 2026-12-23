module TheInconvenience

  # data class for project data
  class ProjectData
    attr_reader :groups, :modules, :missions

    def self.load(config_dir:, module_dir:, mission_dir:)
      ProjectDataLoader.new(config_dir: config_dir, module_dir: module_dir, mission_dir: mission_dir).load
    end

    def initialize(groups:, modules:, missions:)
      @groups = groups
      @modules = modules
      @missions = missions
    end

    def total_kits
      @modules.length + @missions.length
    end
  end
end
