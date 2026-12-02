# the_inconvenience
Natural disaster planning, minus fantasy

## Render the report

The report is defined by `config/groups.yaml` and the module YAML files in
`modules/`. Each module's `items` mapping contains one list of item labels per
group.

```sh
ruby scripts/render_report.rb \
  --config-dir config \
  --module-dir modules \
  --output-file output/example_rendered.html
```

The renderer also exposes a keyword-argument API for Ruby-based checks:

```ruby
require_relative "scripts/render_report"

ReportRenderer.render(
  config_dir: "config",
  module_dir: "modules",
  output_file: "output/example_rendered.html"
)
```
