module TheInconvenience

  # validate the project data
  class ProjectValidator
    def self.validate(config_dir:, module_dir:, mission_dir:)
      ProjectData.load(config_dir: config_dir, module_dir: module_dir, mission_dir: mission_dir)
      true
    end
  end
end
