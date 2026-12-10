# test/gemspec_test.rb

require_relative './helper'

['mms.gemspec', 'mms.rb.gemspec'].each do |filename|
  describe filename do
    let(:spec){Gem::Specification.load(File.expand_path("../#{filename}", __dir__))}

    it "is a valid specification" do
      _(spec.validate).must_equal(true)
    end

    it "takes its version from MMS::VERSION" do
      _(spec.version.to_s).must_equal(MMS::VERSION)
    end

    it "names the gem after its own file" do
      _(spec.name).must_equal(filename.delete_suffix('.gemspec'))
    end

    it "ships its own gemspec and not the other" do
      _(spec.files.grep(/\.gemspec\z/)).must_equal([filename])
    end

    it "ships the fixtures its tests read" do
      _(spec.files).must_include('test/fixtures/PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV')
    end

    it "depends on bigdecimal, dsv and rubyzip" do
      _(spec.runtime_dependencies.collect(&:name)).must_equal(['bigdecimal', 'dsv', 'rubyzip'])
    end
  end
end
