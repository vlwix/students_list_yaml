require_relative 'lib/version'

Gem::Specification.new do |spec|
  spec.name          = "students_list_yaml"
  spec.version       = StudentsListYAML::VERSION
  spec.authors       = ["Vlwix"]
  spec.email         = ["vladislava.karpenko.00@mail.ru"]

  spec.summary       = "YAML-based student data management library"
  spec.description   = "A Ruby gem for managing student data with YAML file storage, providing full CRUD operations and data persistence."
  spec.homepage      = "https://github.com/vlwix/students_list_yaml"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/vlwix/students_list_yaml"

  spec.files = Dir.chdir(File.expand_path('..', __FILE__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^(test|spec|features)/}) }
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "psych", "~> 3.0" 

  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
end