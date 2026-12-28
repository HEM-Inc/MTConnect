# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
For build level release notes see https://github.com/mtconnect/cppagent/

---

## Types of changes

### `Added` for new features.

### `Changed` for changes in existing functionality.

### `Deprecated` for soon-to-be removed features.

### `Removed` for now removed features.

### `Fixed` for any bug fixes.

### `Security` in case of vulnerabilities.

---

## [Unreleased]

## [2.8.0.9] - 2026/12/28 - Max Harris

Replaces 2.8.0.8, which cppagent withdrew because its MQTT support could crash the agent or stop publishing while the agent kept running. Upgrade any agent on 2.8.0.8.

### Changed

- Brought to parity with cppagent [v2.8.0.9](https://github.com/mtconnect/cppagent/releases/tag/v2.8.0.9).
- `Dockerfile` and `docker-compose.yml` pin `mtconnect/agent:2.8.0.9`.
- Base image moves from Alpine 3.24 to 3.25.

### Fixed

- MQTT sinks and adapters no longer crash the agent or silently stop publishing (introduced in 2.8.0.8). Each outbound MQTT connection now runs on its own thread.
- An agent using MQTT no longer hangs when it reloads `agent.cfg`. The MQTT sink could delay the restart by up to 10 minutes, and the MQTT adapters could block it completely.
- Ruby transforms keep working after `agent.cfg` is reloaded. Before, they could fail or crash the agent.

## [2.8.0.8] - 2026/12/25 - Max Harris

### Added

- Offline data downloads: `/current/mep` and `/sample/mep` (also per device, such as `/{device}/current/mep`) return an MTConnect Exchange Package, a ZIP with the Probe and Streams XML, a manifest and SHA-256 hashes. Select data with `at`, `from`/`to` and `path`, and add `includeAssets=true` for assets. The agent builds the ZIP in memory, so limit the range on large buffers.
- The upstream image includes a list of its software components (CycloneDX SBOM) at `/usr/share/mtconnect/agent.cdx.json`.

### Changed

- Brought to parity with cppagent [v2.8.0.8](https://github.com/mtconnect/cppagent/releases/tag/v2.8.0.8).
- `Dockerfile` and `docker-compose.yml` pin `mtconnect/agent:2.8.0.8`.
- MQTT sinks and adapters use a new library (`async_mqtt` in place of the unsupported `mqtt_cpp`). No configuration options changed. Outbound MQTT connections use MQTT 3.1.1.
- Base image moves from Alpine 3.23 to 3.24, and Boost from 1.88.0 to 1.91.0.

### Fixed

- Adapter data with a timestamp but no values no longer crashes the agent.
- Requests for an earlier state (`at`) could return the wrong state once the oldest data had rolled out of the buffer.
- Plugins are unloaded last at shutdown, which prevents a possible crash on exit.

## [2.8.0.7] - 2026/12/15 - Max Harris

### Changed

- README: the Quick Start is the single `mtc_agent` service (no bundled Mosquitto) on `hemsaw/mtconnect:2.8`, which follows the newest 2.8.x release, and the release steps use `W.X.Y.Z` placeholders, so the README changes only for a new minor.
- `2.8` and `latest` move only when the release is the highest in that minor or overall (`.github/scripts/release_tags.sh`, the same rule as the adapter). A hotfix to an older minor such as `2.7.0.14` no longer takes `latest` and the fleet back to 2.7, and a pre-release tag such as `2.9.0.0-rc.1` now gets only its own tag instead of `latest` and `2.9`.
- Brought to parity with cppagent [v2.8.0.7](https://github.com/mtconnect/cppagent/releases/tag/v2.8.0.7).
- `Dockerfile` and `docker-compose.yml` pin `mtconnect/agent:2.8.0.7`.

### Fixed

- MQTT broker related issues.
- Smart Saw viewer brought up to date with the upstream viewer: it fits the window, keeps keyboard focus across autorefresh, stays on Sample when fetching a path, works when browser storage is blocked, and the Raw dialog is readable with syntax coloring. `mtc-app.js`, `mtc-views.js`, `viewer.css` and `bootstrap.min.css` match upstream; `viewer.html` keeps the Smart Saw branding.
- `Dockerfile` `ENTRYPOINT` was a single string, so the image failed to start without an entrypoint override. It now runs `mtcagent run /mtconnect/config/agent.cfg`, the same as the upstream image and `docker-compose.yml`.

### Security

- Smart Saw viewer sets a content security policy (`default-src 'self'`), so the page only loads scripts, styles and images from the agent.
- The XML button in the XSLT view (`styles/script.js` `showXml()`) wrote device data into a new tab as HTML, so a data value such as `</textarea><img onerror=...>` from an adapter or asset ran as script with the agent's access. It now shows the XML as plain text.
- Release workflow (`dockerpublish.yml`) only publishes `X.X.X.X` tags on commits that are on `main`, and no longer pastes the tag name into a shell command. Both Docker workflows run with a read-only `GITHUB_TOKEN`.
- WebSocket JSON nesting depth is now limited, so a deeply nested request can no longer exhaust the stack and crash the agent ([GHSA-vw7q-qc2r-cf92](https://github.com/mtconnect/cppagent/security/advisories/GHSA-vw7q-qc2r-cf92)).
- A WebSocket close no longer crashes the agent ([GHSA-5qr8-cfvx-c7vx](https://github.com/mtconnect/cppagent/security/advisories/GHSA-5qr8-cfvx-c7vx)).

## [2.8.0.6] - 2026/12/03 - Max Harris

Re-released on 2026/12/03 with the viewer fix below; first released 2026/11/27.

### Added

- Ubuntu 26.04 ARM build in the cppagent deb package.

### Changed

- Brought to parity with cppagent [v2.8.0.6](https://github.com/mtconnect/cppagent/releases/tag/v2.8.0.6).
- In the config file, a trailing `#` at the end of a line with no leading space is now part of the value instead of starting a comment.

### Fixed

- Localhost binding to IPv6 and IPv4 addresses.
- Agent web viewer showed "Response is not well formed XML". cppagent 2.8.0.6 embeds the document in the page as base64; `styles/mtc-transport.js` now decodes it, matching upstream (#25).
- `Dockerfile` and `docker-compose.yml` pin `mtconnect/agent:2.8.0.6` instead of the untagged image, so the build matches this version (#25).

## [2.8.0.5] - 2026/11/17 - Max Harris

### Added

- MQTT broker support. See MQTT-Embedded Broker for details.
- `DisconnectRemovesAllAssets` configuration option. Set it on one adapter, or at the top level for all adapters, to remove all of an adapter's assets when it disconnects.

### Changed

- Brought to parity with cppagent [v2.8.0.5](https://github.com/mtconnect/cppagent/releases/tag/v2.8.0.5).

### Security

- The browser view HTML document now encodes the XML it embeds, which prevents script injection through a raw asset posted to the agent. This only matters when `BrowserView` is enabled and HTTP asset posting is allowed without restriction.

## [2.8.0.4] - 2026/10/13 - Max Harris

### Added

- Smart Saw Connect browser view (`styles/viewer.html`, `theme.css`, `mtc-*.js`), based on the cppagent JavaScript viewer (mtconnect/cppagent#621). Replaces `styles.xsl` once Chrome removes XSLT and the agent runs with `BrowserView = styles/viewer.html`.

### Removed

- Unused MTConnect logo files from `styles/`. MTConnect is credited in text only.

## [2.8.0.3] - 2026/09/28 - Max Harris

### Fixed
- Fix issues with ruby transforms and return objects
- Refactored some of the larger modules to separate out functionality to make them more maintainable.
- Fixed issue with alpine Linux and small stack size when processing long URLs and recursion.

## [2.8.0.1] - 2026/09/05 - Max Harris

### Added
- Added resource monitoring for file descriptors and memory
    - MonitorResources=yes

### Fixed
- Fixed resource leak
- Addressed issue 617 with creation time now having microsecond accuracy.

## [2.7.0.13] - 2026/08/05 - Max Harris

### Added

- Test coverage, mruby logging issues, VS 2026 test package. @wsobel
- Added additional tests to improve test coverage

### Fixed

- Fixed some possible issues with some test frameworks
- Fixed logging issues in the mruby implementation
- Fixed VS 2026 support with the tests because of legacy cmake requirements

## [2.7.0.12] - 2026/06/09 - Max Harris

### Fixed

- Fixed recovery bug when the agent adapter disconnects from the upstream agent and tries to reconnect.
- Fixed base URL for swagger server.

## [2.7.0.11] - 2026/05/30 - Max Harris

### Added

- JSON Schema Support
    - Agent now adds $schema property to the json document
    - JSON Schema documents are present for versions 2.0 to 2.7
    - Some testing is still required to validate all combinations of documents and extensions

### Fixed

- Fixed some event type formatting for events with count units in JSON

## [2.7.0.10] - 2026/05/17 - Max Harris

### Added

- Added more detailed host logging in the REST sink
- Added support for adapter → Agent Device files with <MTConnectDevices> root element

### Changed

- Default REST sink to bind to :: instead of 0.0.0.0 and ensure dual stack is enabled
- Made all test names descriptive

## [2.7.0.9] - 2026/04/30 - Max Harris

### Added

- Added swagger viewer if the user agent accepts html/text first
- Added Date to the http response header
- Added a json v2 test

### Fixed

- Fixed issues in docker agent config files
- Cleaned up json parser for entities
- Bug fixes related to an initial code review.
- Restored rotation_size as alias for max_size

## [2.7.0.7] - 2026/04/10 - Max Harris

### Added

- Add OPTIONS support for CORS by @wsobel in #599
    - Responds to the HTTP OPTIONS request for preflight on a PUT, POST, GET, or DELETE
    - Respects the available REST methods for a given URL.

### Fixed

- Reduce conan cache size in GitHub workflow to reduce build times
- Agent Adapter
    - Refactored and cleaned up session handling
- Configuration
    - Changed logging configuration settings to better match documentation
    - max_size is the maximum size a log file can get to before it rolls over
    - max_archive_size is the maximum size that all the archived log files can consume before they are removed
- Fix missing line break in usage text by @scottmwyant in #600
- Fixed logging directory determination when relative directories are given for the file:
    - The directory will be relative to the configuration file
    - All logging and archive directories are created if they do not exist
    - If a relative or absolute directory is given in the file name, then it will be used a the log directory
    - An archive directory, if given, will be used for the archive files.
    - use file_name instead of output = file  if there are spaces in the file name.

## [2.7.0.5] - 2026/03/24 - Max Harris

## Fixed 

- Exception when resolving addresses after a disconnect (see #597)

## [2.7.0.4] - 2026/02/25 - Max Harris

### Added

- Added support for 2.7 Assets

### Changed

- Updated the Readme file for CPP Agent
- Completed WebSocket Asset support and WebSocket testing
- Verify handling of Japanese characters
- Migrated to C++ 20


## [2.6.0.7] - 2025/11/21 - Max Harris

### Fixed

- Fixed validation attribute for samples
- Fixed MQTT Entity Sink tests to make them more deterministic
- Cleaned up localtime handling

### Added

- Added stream logging for entities
- For Docker Alpine build, added bash because of m4 and changed version to 3.22

### Removed

- Removed timezone db dependency–just using date library and local time

## [2.6.0.5] - 2025/11/06 - Max Harris

### Fixed

- Fixed a issue where the agent wouldnt shutdown properly with errors

### Added

- MQTTEntitySink to allow flat mqtt output

## [2.6.0.3] - 2025/10/05 - Max Harris

### Security

- This release upgrades the agent to C++ 20, Boost 1.88, and the latest versions of other libraries. The migration prevents us from dependency on unsupported versions of libraries that may have security vulnerabilities or bugs.
- The one caveat is the 32-bit version now targets Windows 10 since Windows Vista (8) is no longer supported by Windows or dependent libraries. I will test the agent with earlier versions of Windows in the near future.

## [2.6.0.2] - 2025/09/17 - Max Harris

### Fixed

- This is a bug fix to correct the content type for XML documents.
- Build issues that occurred when the platform for OS X was upgraded on GitHub actions for the regression tests.
- Now compatible with CMake version 4.0.
- Related Alpine build issues regarding the changes.

## [2.6.0.0] - 2025/08/31 - Max Harris

### Added 

- Added changes to support version 2.6 REST error response documents.
- Support for AssetAdded event that adds to AssetChanged and AssetRemoved.

### Fixed

- Fixed WebSocket error reporting and handling.
- All error handling is backwards compatible to support old error documents.

## [2.5.0.11] - 2025/07/31 - Max Harris

###  Fixed

- Fixed issue with double underscores in a data item type
- Fixed json V1 issues with empty streams
- Fixed issue with DeprecatedFilter occurring before the duplicate filter.

### Added

- MTConnect styles for demo with links for machines

## [2.5.0.9] - 2025/06/11 - Max Harris

### Added

- Added correct timestamps transform and added to loopback source

### Fixed

- Fixed bug in data set handling
- Fixed the Debian version number for the package
- Merged corrections to readme and MQTT documentation
- Switched docker builds back to Alpine since QEMU is working again
- Fixed WebSocket issues in release builds
- Upgraded build to Visual Studio 2022 because GitHub is deprecating 2019.
- Changes cause issues with Release builds and recursive DataSet/Table implementation

## [2.5.0.5] - 2025/05/21 - Max Harris

### Added
- Observation validation for all data types has been added.
    - Validate numeric values for samples and event types.
    - Validate controlled vocabularies (existing)
    - Validation must be turned on and the schema version must be >= 2.5.
- Added timestamp correction when an observation timestamp is before the previous observation
    - This is enabled with the CorrectTimestamps

## [2.5.0.4] - 2025/03/25 - Max Harris

### Fixed

- 533 Fixed Agent device data items for MQTT adapter changing on restart
- Fixed unit conversion issue when converting between kWh and Ws.
- Multipart conversions like: KILOWATT_HOUR to WATT_SECOND did not multiply the temporal component.

## [2.5.0.2] - 2025/03/10 - Max Harris

### Added

- Support for DataSets and tables in XML parsing for Configuration CoordinateSystem and Motion.
    - Support for validation of the MTConnect Streams document
    - In the configuration file set: Validation = true
- At present, it only validates controlled vocabulary (enumerations). In future releases, we will validate all types.
    - Added support for new asset models: Pallet and Fixture
- Supports WebSockets communication using the REST interface
    - See Wiki for more information (https://github.com/mtconnect/cppagent/wiki)

### Deprecated

- Deprecated the old MQTT Server, topics now mirror probe, current, and streams.
    - See wiki for more information (https://github.com/mtconnect/cppagent/wiki)

## [2.4.0.8] - 2025/01/06 - Max Harris

### Fixed

- Uuid in the configuration file for a specific adaptrer associated with a device.

## [2.4.0.7] - 2024/12/01 - Max Harris

### Added

- Added support for data sets and tables for sample category.

## [2.4.0.6] - 2024/11/27 - Max Harris

### Added

- Use log channel to divide traffic for various plugin logging by @simonyg

## [2.4.0.5] - 2024/11/21 - Max Harris

### Added

- Added addition hook after start to allow callback after all services have started.
- Added sink contract access to the hooks so they can have actions called after certain events in the agent.

## [2.4.0.4] - 2024/10/24 - Max Harris

### Fixed

- The agent now logs and exits if the adapter URL is malformed.@wsobel

## [2.4.0.3] - 2024/10/07 - Max Harris

### Fixed

- Fixed error handling when MQTT adapter json keys do not match any data item. Logs an error and continues.

## [2.4.0.2] - 2024/10/02 - Max Harris

### Fixed

- Device.xml dynamic loading where the file has not changed. It was causing a crash when a current was run.

## [2.4.0.1] - 2024/08/09 - Max Harris

### Added

- Added json schem for configuration files
- Added xpath to the `Mqtt2Service` to subselect what components and data items will be published.

### Fixed

- - Fixed documentation for the configuration in the readme.

## [2.3.0.16] - 2024/07/09 - Max Harris

### Added

- Added `MqttRetain` and `MqttQOS` options for the MqttSink2. See docs.

## [2.3.0.15] - 2024/07/02 - Max Harris

### Added

- `MqttRetain` and `MqttQOS` are now settable options in the configuration of Mqtt 2 Service (the latest).
- `MqttQOS` options are: at_least_once, at_most_once, and exactly_once. The default is at_least_once
- `MqttRetain` can be true or false.

### Fixed

- UUID device changes were not being pushed through to the Mqtt Service and were not reposting. This required redoing the UUID and device changed handling to better support changes in pub/sub services other than REST.

## [2.3.0.14] - 2024/06/20 - Max Harris

### Fixed

- Fixed issues with MQTT disconnect and options passing to the pipeline
- Fixed MQTT Host and Port in the URL

## [2.3.0.12] - 2024/06/19 - Max Harris

### Fixed

- Updated MTConnect schema files with fixes for condition ID.

## [2.3.0.11] - 2024/06/17 - Max Harris

### Fixed

- Fixed bug where observations were not set to unavailable when MQTT Source would disconnect from broker
- Fixed bug with topics being incorrectly set when parsing the path

## [2.3.0.10] - 2024/06/06 - Max Harris

### Fixed

- Fixes some unhandled exceptions relation to numeric conversions in the pipeline. @wsobel
- Fixes Windows Services with a configuration file other than agent.cfg @wsobel

## [2.3.0.9] - 2024/05/13 - Max Harris

### Changed

- The MQTT2 Sink now includes the MTConnectAssets and Header when publishing assets
- The MTConnect REST API correctly honors pretty parameter when publishing assets.
- MQTT2 Sink now publishes an empty Sample topic before data has come in to have the topic present for subscription.

## [2.3.0.8] - 2024/05/07 - Max Harris

### Added

- Support for initial value that sets the data item's observation whenever the device becomes available.

## [2.3.0.7] - 2024/04/16 - Max Harris

### Fixed

- Fixed port in url for the MQTT service @wsobel

## [2.3.0.6] - 2024/04/13 - Max Harris

### Fixed

- Fixed issues with respect to changing UUIDs @wsobel

## [2.3.0.4] - 2024/03/21 - Max Harris

### Changed

- Approved the release of the 2.3.0.4 agent.

### Fixed

- Fixed `* uuid` command handling in agent not as expected by @wsobel
- Reduced log level for config file search to debug @wsobel
- Crash when editing DataItem in Devices.xml file by @mnoomnoo

## [2.3.0.3] - 2024/03/13 - Max Harris

### Changed

- Approved the release of the 2.3.0.3 agent.

### Added

- Added deviceModel and uuid documentation for SHDR protocol.
- AgentConfiguration::monitorThread message reports wrong number of seconds
- Added websockets support to MQTT Adapter by @wsobel
- Websockets support added to common MQTT client. May add to MQTT sink as well.
- Configure using MqttWs = true in agent.cfg for the MQTT adapter.

### Fixed

- Fix for issue 420 by @mnoomnoo

## [2.3.0.2] - 2024/02/19 - Max Harris

### Changed

- Approved the release of the 2.3.0.2 agent.

### Added

- New condition Id for Condition observations and associated activations
- Added Sender configuration setting Sender = ... to override header
- README updates for MQTT, SHDR, and other fixes
- 2.3 schema files

## [2.2.0.17] - 2024/01/30 - Max Harris

### Changed

- Approved the release of the 2.2.0.17 mtconnect instutite version.

## [2.2.0.16] - 2023/11/28 - Max Harris

### Changed

- Approved the release of the 2.2.0.16 mtconnect instutite version.

## [2.2.0.14] - 2023/11/28 - Max Harris

### Changed

- Approved the release of the 2.2.0.14 mtconnect instutite version.

## Old Logs

- 2023/01/05 = Release version 2.1.0 using 2.1.0 agent
- 2022/05/31 = Release version 2.0.0 using 2.0.0 agent
- 2022/04/18 = Release version 1.8.0.3 using 1.8.0.3 agent
- 2021/12/30 = Release version 1.8.0.2 using 1.8.0.2 agent
- 2021/10/05 = Release version 1.7.0.7 using 1.7.0.7 agent
- 2021/09/29 = Release version 1.7.0.6 using 1.7.0.6 agent
- 2021/09/16 = Release version 1.7.0.5 using 1.7.0.5 agent
- 2021/09/16 = Release version 1.7.0.4 using 1.7.0.4 agent
- 2021/08/11 = Release version 1.7.0.3 using 1.7.0.3 agent
- 2021/04/16 = Release version 1.7.0.2 using 1.7.0.2 agent
- 2020/08/14 = Release Version 1.6.0 using 1.6.0.7 agent
- 2020/04/27 = Release Version 1.5.0 using 1.5.0.14 agent
