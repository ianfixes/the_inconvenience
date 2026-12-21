# coding: utf-8
lib = File.expand_path("../lib", __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)

Gem::Specification.new do |spec|
  spec.name          = "the_inconvenience"
  spec.version       = "0.1.0"
  spec.licenses      = ['Apache-2.0']
  spec.authors       = ["Ian Katz"]
  spec.summary       = "Packing lists for emergency preparedness and scripts to visualize them"

  rejection_regex    = %r{^(test|spec|features)/}
  libfiles           = Dir['lib/**/*.*'].reject { |f| f.match(rejection_regex) }
  binfiles           = Dir[File.join(spec.bindir, '/**/*.*')].reject { |f| f.match(rejection_regex) }
  spec.files         = ['README.md', 'REFERENCE.md', '.yardopts'] + libfiles + binfiles

  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
end
