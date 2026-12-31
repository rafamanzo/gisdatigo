module Gisdatigo
  module Runner
    class Updater < Base
      def update
        puts "Running conservative updates:"
        update_gems_with_options(['--conservative'])

        puts "\nRunning default updates:"
        update_gems_with_options([])
      end

      private

      def update_gems_with_options(options)
        current_package = 1
        outdated_list = fetch_outdated_list

        outdated_list.each do |gem_name|
          puts "\t#{current_package}/#{outdated_list.count} - Updating #{gem_name}"
          previous_version = BundlerManager.locked_version(gem_name)
          BundlerManager.update_gem(gem_name, options)
          commit(gem_name, previous_version)
          current_package = current_package + 1
        end
      end

      def fetch_outdated_list
        print "\tFetching outdated list..."
        outdated_list = BundlerManager.gem_name_list
        print "OK!\n"

        outdated_list
      end

      def commit(gem_name, previous_version)
        if @git_manager.has_changes?
          test("ERROR: Failed to update #{gem_name}! Tests were broken!")
          current_version = BundlerManager.locked_version(gem_name) if previous_version
          if current_version && current_version != previous_version
            gem_name = "#{gem_name} (#{previous_version} -> #{current_version})"
          end
          @git_manager.commit(gem_name)
        end
      end
    end
  end
end
