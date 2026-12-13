# test/gemspec_test.rb

require_relative './helper'

describe 'mms.gemspec' do
  let(:spec){Gem::Specification.load(File.expand_path('../mms.gemspec', __dir__))}

  it "is a valid specification" do
    _(spec.validate).must_equal(true)
  end

  it "takes its version from MMS::VERSION" do
    _(spec.version.to_s).must_equal(MMS::VERSION)
  end

  it "is named mms" do
    _(spec.name).must_equal('mms')
  end

  it "ships its own gemspec and not the other" do
    _(spec.files.grep(/\.gemspec\z/)).must_equal(['mms.gemspec'])
  end

  it "ships the fixtures its tests read" do
    _(spec.files).must_include('test/fixtures/PUBLIC_DISPATCHIS_202610281940_0000000545378883.CSV')
  end

  it "depends on bigdecimal, dsv and rubyzip" do
    _(spec.runtime_dependencies.collect(&:name)).must_equal(['bigdecimal', 'dsv', 'rubyzip'])
  end
end

describe 'mms.rb.gemspec' do
  it "is mms.gemspec under the other name" do
    bare = File.read(File.expand_path('../mms.gemspec', __dir__))
    dotted = File.read(File.expand_path('../mms.rb.gemspec', __dir__))
    _(dotted).must_equal(bare.gsub('mms.gemspec', 'mms.rb.gemspec').sub("spec.name = 'mms'", "spec.name = 'mms.rb'"))
  end
end
