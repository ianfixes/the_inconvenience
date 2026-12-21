# the_inconvenience
Natural disaster planning, minus fantasy

## Project layout

- `config/groups.yaml` defines the row headings.
- `modules/*.yaml` defines each column, its description, and the items in each group.
- `lib/` contains the shared YAML models, validation, and HTML renderer.
- `bin/` contains the command-line entry points.

## Render the report

The report is defined by `config/groups.yaml` and the module YAML files in
`modules/`. Each module's `items` mapping contains one list of item labels per
group.

```sh
ruby bin/render_report \
  --config-dir config \
  --module-dir modules \
  --output-file output/example_rendered.html
```

The renderer is separate from the command-line frontend and accepts already-loaded
project data:

```ruby
require "the_inconvenience"

project = TheInconvenience::ProjectData.load(
  config_dir: "config",
  module_dir: "modules"
)
TheInconvenience::HtmlReportRenderer.render(
  project_data: project,
  output_file: "output/example_rendered.html"
)
```

## Validate the project

Run the CI-facing validation command to check YAML structure and ensure every
module's item headings exactly match `config/groups.yaml`:

```sh
ruby bin/validate
```

The original `scripts/render_report.rb` path remains as a compatibility wrapper
for existing callers. It delegates to the same shared classes as `bin/render_report`.
