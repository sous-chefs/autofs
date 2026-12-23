# frozen_string_literal: true

resource_name :automaster_entry
provides :automaster_entry
unified_mode true

property :map, String, required: true
property :mount_point, String, name_property: true
property :options, [String, Array]
property :master_path, String, default: '/etc/auto.master'
property :manage_service, [true, false], default: true
property :manage_packages, [true, false], default: true

action_class do
  def entry_pattern
    /^\s*#{Regexp.escape(new_resource.mount_point)}\s+#{Regexp.escape(new_resource.map)}(?:\s|$)/
  end
end

action :create do
  package 'autofs' if new_resource.manage_packages

  if new_resource.manage_service
    service 'autofs' do
      action %i(enable start)
    end
  end

  file new_resource.master_path

  pair = "#{new_resource.mount_point} #{new_resource.map}"
  replace_or_add pair do
    line ([pair] + Array(new_resource.options)).join(' ').strip
    path new_resource.master_path
    pattern entry_pattern
    remove_duplicates true
    notifies :reload, 'service[autofs]' if new_resource.manage_service
  end
end

action :delete do
  if new_resource.manage_service
    service 'autofs' do
      action :nothing
    end
  end

  delete_lines "#{new_resource.mount_point} #{new_resource.map}" do
    path new_resource.master_path
    pattern entry_pattern
    notifies :reload, 'service[autofs]' if new_resource.manage_service
  end
end
