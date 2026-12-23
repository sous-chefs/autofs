# AutoFS Cookbook CHANGELOG

## [3.2.0](https://github.com/sous-chefs/autofs/compare/v3.1.1...v3.2.0) (2026-12-23)


### Features

* manage direct autofs maps independently and remove individual entries ([#675](https://github.com/sous-chefs/autofs/issues/675)) ([b46f7b8](https://github.com/sous-chefs/autofs/commit/b46f7b868439492cb272d1bf4861b146c679ca8b))

## [3.1.1](https://github.com/sous-chefs/autofs/compare/v3.1.0...v3.1.1) (2026-03-19)


### Bug Fixes

* add frozen_string_literal, update EOL platforms, add apt_update to test recipes ([#572](https://github.com/sous-chefs/autofs/issues/572)) ([cc117a1](https://github.com/sous-chefs/autofs/commit/cc117a1c79e25c811e960c5f6fcea630cfc7ab28))

## [3.1.0](https://github.com/sous-chefs/autofs/compare/3.0.10...v3.1.0) (2025-10-15)


### Features

* **ci:** migrate to reusable workflows v4.1.0 ([#76](https://github.com/sous-chefs/autofs/issues/76)) ([09877d6](https://github.com/sous-chefs/autofs/commit/09877d6ce31fd726107c4ce6a56ab45f6eff5ec6))

## 3.0.7 - *2024-05-06*

* Standardise files with files in sous-chefs/repo-management

## 3.0.5 - *2023-03-01*

* Update workflows to 2.0.1
* Remove mdl and replace with markdownlint-cli2

## 3.0.3 - *2023-02-14*

* Remove delivery folder

## 3.0.2 - *2021-08-17*

* Standardise files with files in sous-chefs/repo-management

## 3.0.0 - *2021-05-26*

* Unpin the line cookbook so we use the latest version
* Add unified_mode true to all resources
* Require Chef 15.3 for unified mode and Chef 17 support

## 2.3.0

* Transfered cookbook to Sous-Chefs
* Standardised files
* Run latest cookstyle on cookbook
* Added Github Actions for testing
* Added support for Centos-8
* Removed support for Centos-6
* Added Dokken testing
* Min Chef version is now 12.21

## 2.2.2 (2020-02-03)

* In map_entry use find_resource to conditionally create the automaster_entry.

## 2.2.1 (2019-12-30)

* Removed dependency on chef-sugar.

## 2.2.0 (2019-08-22)

* Support for Chef 14.

## 2.1.0 (2018-02-08)

* Support wildcard maps and improve robustness (regex matching)

## 2.0.2 (2017-12-13)

* Updated cookbook versions in metadata and fixed rubocop warnings.

## 2.0.1 (2017-05-24)

* Updated nfs resource to use fstype property.

## 2.0.0 (2016-09-05)

* Refactored to use new resource model with compat_resource (#18).

## 1.0.3 (2015-05-11)

* Bug: #9 duplicate entries for the same mountpoint.

## 1.0.2 (2015-04-24)

* Bug: line matching does not work.

## 1.0.1 (2015-04-20)

* Refactored NFS block to change order at which packages are installed.

## 0.2.2 (2015-03-12)

* Bugs #4 & #5 fixed and small amount of rubocop.

## 0.2.0 (2015-02-27)

* Refactored entire cookbook to a resource model <https://github.com/chef-cookbooks/resource>.
* Cookbook now supports less platforms as there are currently no tests for SmartOS and Solaris2. If you would like support for these platform, please submit a PR respective tests.
