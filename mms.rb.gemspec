# mms.rb.gemspec

require_relative './lib/MMS/VERSION'

class Gem::Specification
  def dependencies=(gems)
    gems.each{|gem| add_dependency(*gem)}
  end

  def development_dependencies=(gems)
    gems.each{|gem| add_development_dependency(*gem)}
  end
end

Gem::Specification.new do |spec|
  spec.name = 'mms.rb'
  spec.version = MMS::VERSION

  spec.summary = "Read AEMO's MMS C/I/D CSV files."
  spec.description = "Read AEMO's MMS C/I/D CSV files, as published on NEMWEB, zipped or not, into records typed by table."

  spec.author = 'thoran'
  spec.email = 'code@thoran.com'
  spec.homepage = "https://github.com/thoran/mms"
  spec.license = 'MIT'

  spec.required_ruby_version = '>= 3.2'
  spec.require_paths = ['lib']

  spec.files = [
    'mms.rb.gemspec',
    Dir['lib/**/*.rb'],
    Dir['test/**/*.rb'],
    Dir['test/fixtures/*'],
    'CHANGELOG',
    'Gemfile',
    'LICENSE',
    'Rakefile',
    'README.md',
  ].flatten

  spec.dependencies = [
    ['bigdecimal', '>= 3.1'],
    ['dsv', '~> 0.12'],
    ['rubyzip', '~> 3.0'],
  ]

  spec.development_dependencies = [
    ['minitest', '~> 6.0'],
    'rake',
  ]
end
