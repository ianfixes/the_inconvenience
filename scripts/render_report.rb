#!/usr/bin/env ruby

require_relative "../lib/the_inconvenience"


# Keep the original Ruby API available while the canonical CLI lives in bin/.
class ReportRenderer
  def self.render(config_dir:, module_dir:, output_file:)
    project_data = TheInconvenience::ProjectData.load(
      config_dir: config_dir,
      module_dir: module_dir
    )
    TheInconvenience::HtmlReportRenderer.render(
      project_data: project_data,
      output_file: output_file
    )
  end
end

exit TheInconvenience::RenderCLI.run(ARGV) if $PROGRAM_NAME == __FILE__
