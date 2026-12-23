# AutoFS Cookbook

[![Cookbook Version](https://img.shields.io/cookbook/v/autofs.svg?style=flat)](https://supermarket.chef.io/cookbooks/autofs)
[![CI State](https://github.com/sous-chefs/autofs/workflows/ci/badge.svg)](https://github.com/sous-chefs/autofs/actions?query=workflow%3Aci)
[![OpenCollective](https://opencollective.com/sous-chefs/backers/badge.svg)](#backers)
[![OpenCollective](https://opencollective.com/sous-chefs/sponsors/badge.svg)](#sponsors)
[![License](https://img.shields.io/badge/License-Apache%202.0-green.svg)](https://opensource.org/licenses/Apache-2.0)

## Description

The AutoFS cookbook is a resource cookbook.

This cookbook configures clients that use autofs
See: <http://linux.die.net/man/8/automount>

This cookbook does not concern itself with managing an NFS server.

## Requirements

- Chef Infra Client 15.3 or higher

## Platforms

See `metadata.rb`

## Usage

### Resources

Add entries directly to auto.master

```ruby
automaster_entry '/smb' do
  map '/etc/auto.smb'
  options '--timeout 600'
end
```

Add entries to custom autofs map file

```ruby
map_entry 'homes' do
  location '://smb-server:directory'
  fstype 'smb'
  options 'rw'
  map '/etc/auto.smb'
end
```

Nfs resource with default entries for map & auto.master

```ruby
nfs '/mnt/nfs' do
  server 'nfsserver'
  export '/example/remote_path/'
  options 'sync'
end
```

### Map lifecycle

Use `automaster_entry` to declare the master options for a shared map.
When a `map_entry` omits `mount_point`, the cookbook respects an explicit
master entry for that file. Otherwise it derives the mount from the map
basename, for example `/home` for both `/etc/auto.home` and `/etc/home`.
Multiple direct maps may share `/-`. Matching ignores leading whitespace,
accepts tabs and leaves comments and similar names alone. Repeated lines for
a managed key or master pair collapse into one entry.

```ruby
automaster_entry '/-' do
  map '/etc/auto.top'
  options ['--timeout', '120']
end

map_entry '/top' do
  map '/etc/auto.top'
  options %w(ro sync)
  location 'files:/top'
end

nfs '/backup' do
  map '/etc/auto.backup'
  server '2001:db8::7'
  export '/backup'
  master_options '--timeout=60'
end
```

- All three resources accept `master_path` (default `/etc/auto.master`).
  The parent directories for map and master files must exist.
- Set `manage_service false` to skip service startup, enablement and reloads.
  Set `manage_packages false` to skip package installation. Both default to true.
- For `map_entry` and `nfs`, use `manage_master false` for an externally
  maintained master file. Set `master_options` for an automatically generated
  master entry. Specify the same options for every key sharing a map.
- Map options use commas. Master options use spaces. Both accept strings
  or arrays. Both `nfs` and `nfs4` install the client utilities. Provide
  `location` directly or supply the NFS `server` and `export` separately.
- Use `action :delete` on `map_entry` or `nfs` with the original key and map
  to remove just that key. Use `action :delete` on `automaster_entry` to
  remove a mount and map pair. Deletion leaves other entries and files in place.

## Original Authors

- Author: Dan Webb (<dan.webb@damacus.io>)
- Author: Luke Bradbury (<luke@nqyr.io>)
- Author: Richard Lock (<r.j.lock@derby.ac.uk>)
- Author: James E. Flemer (<james.flemer@ndpgroup.com>)

## Contributors

This project exists thanks to all the people who [contribute.](https://opencollective.com/sous-chefs/contributors.svg?width=890&button=false)

### Backers

Thank you to all our backers!

![https://opencollective.com/sous-chefs#backers](https://opencollective.com/sous-chefs/backers.svg?width=600&avatarHeight=40)

### Sponsors

Support this project by becoming a sponsor. Your logo will show up here with a link to your website.

![https://opencollective.com/sous-chefs/sponsor/0/website](https://opencollective.com/sous-chefs/sponsor/0/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/1/website](https://opencollective.com/sous-chefs/sponsor/1/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/2/website](https://opencollective.com/sous-chefs/sponsor/2/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/3/website](https://opencollective.com/sous-chefs/sponsor/3/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/4/website](https://opencollective.com/sous-chefs/sponsor/4/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/5/website](https://opencollective.com/sous-chefs/sponsor/5/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/6/website](https://opencollective.com/sous-chefs/sponsor/6/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/7/website](https://opencollective.com/sous-chefs/sponsor/7/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/8/website](https://opencollective.com/sous-chefs/sponsor/8/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/9/website](https://opencollective.com/sous-chefs/sponsor/9/avatar.svg?avatarHeight=100)
