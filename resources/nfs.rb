# frozen_string_literal: true

resource_name :nfs
provides :nfs
unified_mode true

property :export, String
property :fstype, String, default: 'nfs4'
property :key, String, default: '/-'
property :location, String, default: lazy {
  raise ArgumentError, 'NFS requires a location or both server and export' if server.to_s.strip.empty? || export.to_s.strip.empty?

  host = server.include?(':') && !server.start_with?('[') ? "[#{server}]" : server
  "#{host}:#{export}"
}
property :map, String, default: '/etc/auto.nfs'
property :mount_point, String, name_property: true
property :options, [String, Array]
property :server, String
property :master_path, String, default: '/etc/auto.master'
property :master_options, [String, Array]
property :manage_master, [true, false], default: true
property :manage_service, [true, false], default: true
property :manage_packages, [true, false], default: true

action :create do
  map_entry new_resource.mount_point do
    fstype new_resource.fstype
    location new_resource.location
    map new_resource.map
    mount_point new_resource.key
    options new_resource.options if new_resource.options
    master_path new_resource.master_path
    master_options new_resource.master_options if new_resource.master_options
    manage_master new_resource.manage_master
    manage_service new_resource.manage_service
    manage_packages new_resource.manage_packages
  end
end

action :delete do
  map_entry new_resource.mount_point do
    map new_resource.map
    manage_service new_resource.manage_service
    action :delete
  end
end
