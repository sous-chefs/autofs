# frozen_string_literal: true

file '/tmp/master' do
  content "  /-\t/tmp/auto.top --timeout 10\n/- /tmp/auto.top\n/- /tmp/auto.old\n# /- /tmp/auto.old\n"
  action :create_if_missing
end

file '/tmp/auto.top' do
  content " /a.b\told\n/axb keep\n/old remove\n"
  action :create_if_missing
end

automaster_entry '/-' do
  master_path '/tmp/master'
  map '/tmp/auto.top'
  options ['--timeout', '120']
  manage_service false
  manage_packages false
end

map_entry '/a.b' do
  master_path '/tmp/master'
  map '/tmp/auto.top'
  location 'files:/top'
  options %w(ro sync)
  manage_service false
  manage_packages false
end

nfs '/other' do
  master_path '/tmp/master'
  map '/tmp/auto.other'
  server '2001:db8::7'
  export '/other'
  manage_service false
  manage_packages false
end

nfs '/old' do
  map '/tmp/auto.top'
  manage_service false
  action :delete
end

automaster_entry 'obsolete' do
  master_path '/tmp/master'
  mount_point '/-'
  map '/tmp/auto.old'
  manage_service false
  action :delete
end
