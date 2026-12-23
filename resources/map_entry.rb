# frozen_string_literal: true

resource_name :map_entry
provides :map_entry
unified_mode true

property :fstype, String, default: 'nfs4'
property :key, String, name_property: true
property :location, String
property :map, String, required: true
property :mount_point, String, default: lazy { '/' + ::File.basename(map).sub(/\A[^.]+\./, '') }
property :options, [String, Array]
property :master_path, String, default: '/etc/auto.master'
property :master_options, [String, Array]
property :manage_master, [true, false], default: true
property :manage_service, [true, false], default: true
property :manage_packages, [true, false], default: true

action_class do
  def entry_pattern
    /^\s*#{Regexp.escape(new_resource.key)}(?:\s|$)/
  end

  # Respect an explicit master entry even if its mount differs from the
  # inferred map basename. Direct maps can share /- while using distinct files.
  def declared_master?
    explicit_mount = new_resource.property_is_set?(:mount_point)
    run_context.root_run_context.resource_collection.any? do |entry|
      entry.resource_name == :automaster_entry && Array(entry.action).include?(:create) &&
        entry.master_path == new_resource.master_path && entry.map == new_resource.map &&
        (!explicit_mount || entry.mount_point == new_resource.mount_point)
    end
  end
end

action :create do
  raise ArgumentError, 'A map location is required' if new_resource.location.to_s.strip.empty?

  if new_resource.manage_packages && %w(nfs nfs4).include?(new_resource.fstype)
    package(platform_family?('debian') ? 'nfs-common' : 'nfs-utils')
  end

  if new_resource.manage_master && !declared_master?
    automaster_entry new_resource.mount_point do
      map new_resource.map
      master_path new_resource.master_path
      options new_resource.master_options if new_resource.master_options
      manage_service new_resource.manage_service
      manage_packages new_resource.manage_packages
    end
  end

  file new_resource.map

  if new_resource.manage_service
    service 'autofs' do
      action :nothing
    end
  end

  opts = ([new_resource.fstype] + Array(new_resource.options)).reject(&:empty?).join(',')
  replace_or_add new_resource.key do
    line "#{new_resource.key} -fstype=#{opts} #{new_resource.location}"
    path new_resource.map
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

  delete_lines new_resource.key do
    path new_resource.map
    pattern entry_pattern
    notifies :reload, 'service[autofs]' if new_resource.manage_service
  end
end
