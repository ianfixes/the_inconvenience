module TheInconvenience

  # data class for project data
  class ProjectData
    attr_reader :groups, :modules

    def self.load(config_dir:, module_dir:)
      ProjectDataLoader.new(config_dir: config_dir, module_dir: module_dir).load
    end

    def initialize(groups:, modules:)
      @groups = groups
      @modules = modules
    end
  end
end
