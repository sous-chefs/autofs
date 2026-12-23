# frozen_string_literal: true

require 'spec_helper'

describe 'autofs map lifecycle' do
  platform 'debian', '12'
  step_into :map_entry, :automaster_entry, :nfs

  context 'when an explicit direct map has options' do
    recipe do
      automaster_entry '/-' do
        map '/etc/auto.top'
        options ['--timeout', '120']
      end
      map_entry 'top' do
        map '/etc/auto.top'
        location 'files:/top'
        options %w(ro sync)
      end
      nfs '/other' do
        map '/etc/auto.other'
        server '2001:db8::7'
        export '/other'
        fstype 'nfs'
      end
    end

    it { is_expected.to install_package('nfs-common') }
    it { is_expected.to edit_replace_or_add('/- /etc/auto.top').with(line: '/- /etc/auto.top --timeout 120') }
    it { is_expected.not_to edit_replace_or_add('/top /etc/auto.top') }
    it { is_expected.to edit_replace_or_add('top').with(line: 'top -fstype=nfs4,ro,sync files:/top') }
    it { is_expected.to edit_replace_or_add('/- /etc/auto.other') }
    it { is_expected.to edit_replace_or_add('/other').with(line: '/other -fstype=nfs [2001:db8::7]:/other') }
  end

  context 'with a custom master and a map without a dot' do
    recipe do
      map_entry 'a.b' do
        master_path '/tmp/master'
        map '/tmp/config.d/users'
        location 'files:/users'
        master_options '--timeout=60'
        manage_service false
        manage_packages false
      end
    end

    it { is_expected.not_to start_service('autofs') }
    it { is_expected.not_to install_package('autofs') }
    it { is_expected.not_to install_package('nfs-common') }
    it { is_expected.to edit_replace_or_add('/users /tmp/config.d/users').with(path: '/tmp/master', line: '/users /tmp/config.d/users --timeout=60') }

    it 'matches only the literal key in the first field' do
      pattern = chef_run.find_resource(:replace_or_add, 'a.b').pattern
      expect(" a.b\tfiles:/old").to match(pattern)
      ['# a.b files', 'axb files', 'other a.b files', 'a.b2 files'].each { |line| expect(line).not_to match(pattern) }
    end
  end

  context 'with external master management' do
    recipe do
      map_entry 'users' do
        map '/etc/auto.users'
        location 'server:/home'
        manage_master false
        fstype 'nfs'
      end
    end
    it { is_expected.to install_package('nfs-common') }
    it { is_expected.not_to create_file('/etc/auto.master') }
  end

  context 'with an incomplete server and export pair' do
    recipe do
      nfs '/missing' do
        server 'files'
      end
    end

    it 'rejects an incomplete endpoint before writing files' do
      expect { chef_run }.to raise_error(ArgumentError, /both server and export/)
    end
  end

  context 'with no map location' do
    recipe do
      map_entry 'missing' do
        map '/etc/auto.users'
      end
    end

    it 'rejects a missing target before installing packages' do
      expect { chef_run }.to raise_error(ArgumentError, /map location is required/)
    end
  end

  context 'when deleting entries' do
    recipe do
      automaster_entry '/-' do
        map '/etc/auto.top'
        action :delete
      end
      nfs '/top' do
        map '/etc/auto.top'
        action :delete
      end
    end
    it { is_expected.to edit_delete_lines('/top').with(path: '/etc/auto.top') }
    it { is_expected.not_to install_package('autofs') }

    it 'only deletes matching mount and map pairs' do
      pattern = chef_run.find_resource(:delete_lines, '/- /etc/auto.top').pattern
      expect(" /-\t/etc/auto.top --timeout 120").to match(pattern)
      ['# /- /etc/auto.top', '/- /etc/auto.top2', '/- /etc/auto.top.old'].each { |line| expect(line).not_to match(pattern) }
    end
  end
end
