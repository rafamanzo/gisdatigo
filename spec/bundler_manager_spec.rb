require 'spec_helper'

describe Gisdatigo::BundlerManager do
  describe 'methods' do
    describe 'locked_version' do
      it 'reads only the requested gem from the lockfile' do
        require 'tmpdir'
        require 'bundler'
        Dir.mktmpdir do |dir|
          lock = Pathname.new(dir).join('Gemfile.lock')
          Bundler.stubs(:default_lockfile).returns(lock)
          expect(described_class.locked_version('rack')).to be_nil
          lock.write("GEM\n  remote: https://rubygems.org/\n  specs:\n    rack (1.7.2)\n    rack-test (2.0.0)\n")
          expect(described_class.locked_version('rack')).to eq('1.7.2')
          expect(described_class.locked_version('other')).to be_nil
        end
      end
    end

    describe 'update_gem' do
      let(:gem_name) { 'gisdatigo' }
      let(:options) { ['--conservative'] }

      it 'is expected to call the test command in the system' do
        Gisdatigo::BundlerManager.expects(:system).with("bundle update #{options.join(' ')} #{gem_name} > /dev/null 2>&1").returns(true)

        Gisdatigo::BundlerManager.update_gem(gem_name, options)
      end
    end

    describe 'gem_name_list' do
      before :each do
        Gisdatigo::BundlerManager.expects(:`).with('bundle outdated').returns("
Fetching gem metadata from https://rubygems.org/.........
Fetching version metadata from https://rubygems.org/..
Resolving dependencies....

  * gisdatigo"
        )
      end

      it 'is expected to parse the bundle outdated command output into a gem list' do
        expect(Gisdatigo::BundlerManager.gem_name_list).to eq(['gisdatigo'])
      end
    end
  end
end
