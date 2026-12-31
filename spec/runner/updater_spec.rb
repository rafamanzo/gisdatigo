require 'spec_helper'

describe Gisdatigo::Runner::Updater do
  let!(:git_manager) { mock('git_manager') }

  before :each do
    Gisdatigo::GitManager.expects(:new).returns(git_manager)
  end

  describe 'methods' do
    describe 'update' do
      let(:conservative_options) { ['--conservative'] }

      it 'is expected to try to update the outdated gem list twice with both conservative and default options' do
        subject.expects(:update_gems_with_options).with(conservative_options)
        subject.expects(:update_gems_with_options).with([])

        expect { subject.update }.to output("Running conservative updates:\n\nRunning default updates:\n").to_stdout
      end
    end
  end

  describe 'private method' do

    describe 'update_gems_with_options' do
      let(:outdated_gem_name){ 'outdated1' }
      let(:outdated_gems_list) { [outdated_gem_name] }
      let(:options) { [] }

      it 'is expected to call the BundlerManager#update, print status and commit' do
        expected_out = "\t1/1 - Updating #{outdated_gem_name}\n"
        Gisdatigo::BundlerManager.expects(:locked_version).with(outdated_gem_name).returns('1.7.2')
        Gisdatigo::BundlerManager.expects(:update_gem).with(outdated_gem_name, options)
        subject.expects(:commit).with(outdated_gem_name, '1.7.2')
        subject.expects(:fetch_outdated_list).returns(outdated_gems_list)

        expect { subject.send(:update_gems_with_options, options) }.to output(expected_out).to_stdout
      end
    end

    describe 'commit' do
      let(:gem_name) { 'outdated42' }

      it 'is expected to check for changes, test them and commit' do
        subject.expects(:test).with("ERROR: Failed to update #{gem_name}! Tests were broken!")
        git_manager.expects(:has_changes?).returns(true)
        git_manager.expects(:commit).with(gem_name)

        subject.send(:commit, gem_name, nil)
      end

      it 'includes the actual version change after the tests pass' do
        git_manager.expects(:has_changes?).returns(true)
        subject.expects(:test)
        Gisdatigo::BundlerManager.expects(:locked_version).with(gem_name).returns('1.7.9')
        git_manager.expects(:commit).with("#{gem_name} (1.7.2 -> 1.7.9)")

        subject.send(:commit, gem_name, '1.7.2')
      end

      it 'omits the range if only a dependency changed' do
        git_manager.expects(:has_changes?).returns(true)
        subject.expects(:test)
        Gisdatigo::BundlerManager.expects(:locked_version).with(gem_name).returns('1.7.2')
        git_manager.expects(:commit).with(gem_name)

        subject.send(:commit, gem_name, '1.7.2')
      end
    end

    describe 'fetch_outdated_list' do
      it 'is expected to invoke the BundlerManager#gem_name_list' do
        outdated_gems_list = mock('outdated_gems_list')
        Gisdatigo::BundlerManager.expects(:gem_name_list).returns(outdated_gems_list)

        expected_out = "\tFetching outdated list...OK!\n"

        expect { expect(subject.send(:fetch_outdated_list)).to eq(outdated_gems_list) }.to output(expected_out).to_stdout
      end
    end
  end
end
