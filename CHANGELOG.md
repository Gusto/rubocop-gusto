## 10.8.0

- Remove redundant `Rails: Enabled: true` from `config/rails.yml` (already set by rubocop-rails' own defaults)
- Enable `Rails/DefaultScope` cop (disabled by default in rubocop-rails)

## [12.5.1](https://github.com/Gusto/rubocop-gusto/compare/v12.5.0...v12.5.1) (2026-12-30)


### Bug Fixes

* follow class-method resolvers in Gusto/Graphql/ResolverIgnoresObject ([#238](https://github.com/Gusto/rubocop-gusto/issues/238)) ([4f01338](https://github.com/Gusto/rubocop-gusto/commit/4f01338116a90fc20a785894bc715c3bdd9f5558))

## [12.5.0](https://github.com/Gusto/rubocop-gusto/compare/v12.4.0...v12.5.0) (2026-12-22)


### Features

* add Gusto/NotionLinkFormat cop ([#207](https://github.com/Gusto/rubocop-gusto/issues/207)) ([c0db6ef](https://github.com/Gusto/rubocop-gusto/commit/c0db6efd96ea2f4c52c0cef3682da8ce96082dca))
* discourage the pdfkit and wicked_pdf gems ([#236](https://github.com/Gusto/rubocop-gusto/issues/236)) ([5a7e0ba](https://github.com/Gusto/rubocop-gusto/commit/5a7e0ba152bf79a35fe445f06d03fe556c417c9c))

## [12.4.0](https://github.com/Gusto/rubocop-gusto/compare/v12.3.0...v12.4.0) (2026-12-15)


### Features

* discourage the rest-client gem ([#233](https://github.com/Gusto/rubocop-gusto/issues/233)) ([d2c0236](https://github.com/Gusto/rubocop-gusto/commit/d2c02367f46c00268cad4d55bd83f727dcc7ee0d))

## [12.3.0](https://github.com/Gusto/rubocop-gusto/compare/v12.2.2...v12.3.0) (2026-12-08)


### Features

* add Gusto/Sorbet/ForbidUntypedAssertion cop ([#231](https://github.com/Gusto/rubocop-gusto/issues/231)) ([82dca89](https://github.com/Gusto/rubocop-gusto/commit/82dca89e0bf596453f55d12b40663c56bb6333af))

## [12.2.2](https://github.com/Gusto/rubocop-gusto/compare/v12.2.1...v12.2.2) (2026-12-07)


### Bug Fixes

* pin rubygems/release-gem back to v1.4.1 so releases publish ([#229](https://github.com/Gusto/rubocop-gusto/issues/229)) ([03bdd2d](https://github.com/Gusto/rubocop-gusto/commit/03bdd2d5a148c1eee1e4e0ec9fbd365129f7c8c5))

## [12.2.1](https://github.com/Gusto/rubocop-gusto/compare/v12.2.0...v12.2.1) (2026-12-07)


### Bug Fixes

* restore Ruby 3.3 support ([#227](https://github.com/Gusto/rubocop-gusto/issues/227)) ([67fae06](https://github.com/Gusto/rubocop-gusto/commit/67fae06657879e6acbc1d8fb2357daf59d3781cb))

## [12.2.0](https://github.com/Gusto/rubocop-gusto/compare/v12.1.1...v12.2.0) (2026-12-05)


### Features

* add InternalAffairs/AllocationFirst for hooks that run on every node ([#222](https://github.com/Gusto/rubocop-gusto/issues/222)) ([414e3b5](https://github.com/Gusto/rubocop-gusto/commit/414e3b5da8967d1b2ed518518ee44917a0a6efd1))


### Bug Fixes

* pin rubygems/release-gem to v1.4.1 so releases publish again ([#224](https://github.com/Gusto/rubocop-gusto/issues/224)) ([3190597](https://github.com/Gusto/rubocop-gusto/commit/3190597d94e7e706bef29f116d489e398c8fa703))
* RequireRestrictOnSend recognizes department base classes and csend hooks ([#223](https://github.com/Gusto/rubocop-gusto/issues/223)) ([2a91a93](https://github.com/Gusto/rubocop-gusto/commit/2a91a93128d324d11b34b7242e6d4d0fb6182513))

## [12.1.1](https://github.com/Gusto/rubocop-gusto/compare/v12.1.0...v12.1.1) (2026-12-05)


### Performance Improvements

* avoid per-call allocations in Gusto/HardcodedId ([#220](https://github.com/Gusto/rubocop-gusto/issues/220)) ([1477db1](https://github.com/Gusto/rubocop-gusto/commit/1477db181c3f8efd32188129066e8f02de4ff136))
* compare the bare name first in Gusto/DatadogConstant ([#219](https://github.com/Gusto/rubocop-gusto/issues/219)) ([3128407](https://github.com/Gusto/rubocop-gusto/commit/3128407f8b2196e0302b111f02ece87ecd0142df))
* skip per-node allocations in Gusto/HardcodedAbsentRecordId ([#218](https://github.com/Gusto/rubocop-gusto/issues/218)) ([7ddd40f](https://github.com/Gusto/rubocop-gusto/commit/7ddd40f92ae022d2a26a8eaeedb5b4934ca3430b))
* test the pair before reading the source in Gusto/VcrRecordings ([#217](https://github.com/Gusto/rubocop-gusto/issues/217)) ([6bd95b5](https://github.com/Gusto/rubocop-gusto/commit/6bd95b508a74236a1e4ddd8ca3306215fdbbe39a))

## [12.1.0](https://github.com/Gusto/rubocop-gusto/compare/v12.0.0...v12.1.0) (2026-12-03)


### Features

* Add response, serialization, and exception logging checks ([#186](https://github.com/Gusto/rubocop-gusto/issues/186)) ([a0acf0d](https://github.com/Gusto/rubocop-gusto/commit/a0acf0db1db9a2bd453caa3fab4d7725c2f59af6))
* add time helper cops for RSpec ([#216](https://github.com/Gusto/rubocop-gusto/issues/216)) ([9198253](https://github.com/Gusto/rubocop-gusto/commit/91982536095759bc33b31f2b123f2d29e8cea541))


### Performance Improvements

* walk the file once in Gusto/UnreferencedLet ([#210](https://github.com/Gusto/rubocop-gusto/issues/210)) ([9c88820](https://github.com/Gusto/rubocop-gusto/commit/9c88820bec9ccba036dc49f97f5b832fd7da19f0))

## [12.0.0](https://github.com/Gusto/rubocop-gusto/compare/v11.12.0...v12.0.0) (2026-11-24)


### ⚠ BREAKING CHANGES

* drop Ruby 3.3 support ([#204](https://github.com/Gusto/rubocop-gusto/issues/204))

### Features

* drop Ruby 3.3 support ([#204](https://github.com/Gusto/rubocop-gusto/issues/204)) ([eaf21a7](https://github.com/Gusto/rubocop-gusto/commit/eaf21a7c29615339fc264f1353568ab3365112d5))

## [11.12.0](https://github.com/Gusto/rubocop-gusto/compare/v11.11.0...v11.12.0) (2026-11-12)


### Features

* add Gusto/Graphql/ResourceFromContext cop ([#182](https://github.com/Gusto/rubocop-gusto/issues/182)) ([b8dbb7d](https://github.com/Gusto/rubocop-gusto/commit/b8dbb7d36714748acb0e3c39215fcbd495c6fa1c))

## [11.11.0](https://github.com/Gusto/rubocop-gusto/compare/v11.10.0...v11.11.0) (2026-10-27)


### Features

* add Gusto/Sorbet/StructDefaultEvaluatedOnce cop ([#194](https://github.com/Gusto/rubocop-gusto/issues/194)) ([e58c907](https://github.com/Gusto/rubocop-gusto/commit/e58c907195fd589cf94c1ab67fbd89fbc603102b))
* Flag PII accessors and raw params in logs ([#119](https://github.com/Gusto/rubocop-gusto/issues/119)) ([c9f5342](https://github.com/Gusto/rubocop-gusto/commit/c9f53428b2d99bfb31091f066395d3c896155f4e))
* move the Rack and Sidekiq cops under the Gusto department ([#192](https://github.com/Gusto/rubocop-gusto/issues/192)) ([acd6a2c](https://github.com/Gusto/rubocop-gusto/commit/acd6a2c65a51abf81f74ab1072dbb8de03af2238))

## [11.10.0](https://github.com/Gusto/rubocop-gusto/compare/v11.9.1...v11.10.0) (2026-10-22)


### Features

* add Gusto/TimeoutTimeout cop ([#195](https://github.com/Gusto/rubocop-gusto/issues/195)) ([ef28938](https://github.com/Gusto/rubocop-gusto/commit/ef28938194582f3e7f804694a6a9fa7f6b005b99))
* per-group scoping for Gusto/UnreferencedLet ([de8504c](https://github.com/Gusto/rubocop-gusto/commit/de8504c66110dea8d2ab1a57ea66870a181ce633))
* per-group UnreferencedLet scoping ([#187](https://github.com/Gusto/rubocop-gusto/issues/187)) ([de8504c](https://github.com/Gusto/rubocop-gusto/commit/de8504c66110dea8d2ab1a57ea66870a181ce633))

## [11.9.1](https://github.com/Gusto/rubocop-gusto/compare/v11.9.0...v11.9.1) (2026-09-28)


### Features

* flag transitive discouraged gems via the lockfile and discourage ostruct ([#188](https://github.com/Gusto/rubocop-gusto/issues/188)) ([3fb0a2c](https://github.com/Gusto/rubocop-gusto/commit/3fb0a2c825777d768c4d2d92b8504eae44723d5a))

### Bug Fixes

* port upstream review of Gusto/HardcodedAbsentRecordId ([#180](https://github.com/Gusto/rubocop-gusto/issues/180)) ([6198928](https://github.com/Gusto/rubocop-gusto/commit/6198928187db6920c18c882c3167a1cf8edeccf1))

## [11.9.0](https://github.com/Gusto/rubocop-gusto/compare/v11.8.1...v11.9.0) (2026-09-24)


### Features

* add Gusto/HardcodedAbsentRecordId cop ([#166](https://github.com/Gusto/rubocop-gusto/issues/166)) ([f38282a](https://github.com/Gusto/rubocop-gusto/commit/f38282af1034a9d286a77ff8291bb551c91239ea))
* add Gusto/HardcodedId cop ([#167](https://github.com/Gusto/rubocop-gusto/issues/167)) ([4cf3fff](https://github.com/Gusto/rubocop-gusto/commit/4cf3fff30192582cc7f19542172ab435b39c4839))
* enforce with_fixed_indentation for Layout/ArgumentAlignment ([#165](https://github.com/Gusto/rubocop-gusto/issues/165)) ([2e4d8e7](https://github.com/Gusto/rubocop-gusto/commit/2e4d8e73c3f4f50b0a7ea1c32261beccac1bc4d5))
* flag have_received and allow and_raise in Sidekiq/PerformAsyncStub ([#174](https://github.com/Gusto/rubocop-gusto/issues/174)) ([f6e2289](https://github.com/Gusto/rubocop-gusto/commit/f6e2289f2052a41d9387a481616e6c22b45004f2))

## [11.8.1](https://github.com/Gusto/rubocop-gusto/compare/v11.8.0...v11.8.1) (2026-09-22)


### Bug Fixes

* allow typographic characters in Style/AsciiComments ([#175](https://github.com/Gusto/rubocop-gusto/issues/175)) ([534b51e](https://github.com/Gusto/rubocop-gusto/commit/534b51ef484867d3efdfd864927f7c8e63f3c7b8))

## [11.8.0](https://github.com/Gusto/rubocop-gusto/compare/v11.7.1...v11.8.0) (2026-09-02)


### Features

* add the Gusto/Graphql cop department, backed by rubocop-graphql ([#170](https://github.com/Gusto/rubocop-gusto/issues/170)) ([98cd994](https://github.com/Gusto/rubocop-gusto/commit/98cd99467d1c50a4c3fb50f48f1dfa0e2905f6b4))

## [11.7.1](https://github.com/Gusto/rubocop-gusto/compare/v11.7.0...v11.7.1) (2026-08-17)


### Bug Fixes

* scope Gusto/VcrRecordings to specs ([#161](https://github.com/Gusto/rubocop-gusto/issues/161)) ([923d1b1](https://github.com/Gusto/rubocop-gusto/commit/923d1b1ab4b2af56a6e786afe13755aefdff502e))

## [11.7.0](https://github.com/Gusto/rubocop-gusto/compare/v11.6.1...v11.7.0) (2026-08-11)


### Features

* add Gusto/Sorbet/PredicateBooleanReturn (opt-in) and Gusto/SuddenAssociations cops ([#157](https://github.com/Gusto/rubocop-gusto/issues/157)) ([f123bbb](https://github.com/Gusto/rubocop-gusto/commit/f123bbbcafdf5b2e38339fa6c541444b4902eb9c))

## [11.6.1](https://github.com/Gusto/rubocop-gusto/compare/v11.6.0...v11.6.1) (2026-07-27)


### Bug Fixes

* allow serialize/from_hash/insert_record overrides in Style/OptionalBooleanParameter ([#152](https://github.com/Gusto/rubocop-gusto/issues/152)) ([28e5a3e](https://github.com/Gusto/rubocop-gusto/commit/28e5a3eaa78b592d724a8d3b3044ef847d81e3dc))

## [11.6.0](https://github.com/Gusto/rubocop-gusto/compare/v11.5.0...v11.6.0) (2026-07-22)


### Features

* enable Sorbet/RedundantTLetForLiteral and bump rubocop-sorbet for RedundantTLet cops ([#154](https://github.com/Gusto/rubocop-gusto/issues/154)) ([3098b7e](https://github.com/Gusto/rubocop-gusto/commit/3098b7e413c53831354c4c9e8e5337ab743d2a27))
* enable Sorbet/RedundantTLetForLiteral, bump rubocop-sorbet for RedundantTLet cops ([3098b7e](https://github.com/Gusto/rubocop-gusto/commit/3098b7e413c53831354c4c9e8e5337ab743d2a27))


### Bug Fixes

* remove git dependency from Gusto/UnreferencedLet ([#153](https://github.com/Gusto/rubocop-gusto/issues/153)) ([933f5b0](https://github.com/Gusto/rubocop-gusto/commit/933f5b0ec86b422caf0d6e6d460c468e8c00c408))

## [11.5.0](https://github.com/Gusto/rubocop-gusto/compare/v11.4.0...v11.5.0) (2026-07-14)


### Features

* add Gusto/RedundantSpecHelperRequire cop (ADR 116, with autofix) ([#149](https://github.com/Gusto/rubocop-gusto/issues/149)) ([83c22c9](https://github.com/Gusto/rubocop-gusto/commit/83c22c9ee4fb0bc8a5faff11769570009892cccd))

## [11.4.0](https://github.com/Gusto/rubocop-gusto/compare/v11.3.0...v11.4.0) (2026-07-13)


### Features

* add Gusto/ConstantSafety cop ([#148](https://github.com/Gusto/rubocop-gusto/issues/148)) ([7ee7925](https://github.com/Gusto/rubocop-gusto/commit/7ee7925094a7df531d1a9eb078e474fa89b3c133))

## [11.3.0](https://github.com/Gusto/rubocop-gusto/compare/v11.2.0...v11.3.0) (2026-06-29)


### Features

* add Gusto/FeatureFlagConstants cop (RR-890) ([#144](https://github.com/Gusto/rubocop-gusto/issues/144)) ([9058e0e](https://github.com/Gusto/rubocop-gusto/commit/9058e0e3055445a6be1818f2c142013239773bb5))

## [11.2.0](https://github.com/Gusto/rubocop-gusto/compare/v11.1.1...v11.2.0) (2026-06-26)


### Features

* add Gusto/PluckOnSelect cop ([#137](https://github.com/Gusto/rubocop-gusto/issues/137)) ([d87a5cc](https://github.com/Gusto/rubocop-gusto/commit/d87a5ccf45f3f0fca89ed6b6e28cd6f61fc8b023))
* add Gusto/SmartTodoTeam cop enforcing valid team in TODOs (RR-866) ([#143](https://github.com/Gusto/rubocop-gusto/issues/143)) ([8d36bf5](https://github.com/Gusto/rubocop-gusto/commit/8d36bf58983c32d48ff90b3862eb273f543e60a7))
* Ensure rubocop-gusto has access to CodeTeams everywhere it runs (RR-880) ([#141](https://github.com/Gusto/rubocop-gusto/issues/141)) ([b2184ba](https://github.com/Gusto/rubocop-gusto/commit/b2184ba3430359e1210206a09746c979f3826ce3))
* replace Gusto/RailsEnv with upstream Rails/Env ([#106](https://github.com/Gusto/rubocop-gusto/issues/106)) ([7e00033](https://github.com/Gusto/rubocop-gusto/commit/7e0003347dcbed728e4346a7ec2b4f215923a69d))


### Bug Fixes

* use UTF-8 encoding when reading support files in UnreferencedLet ([#136](https://github.com/Gusto/rubocop-gusto/issues/136)) ([651dd25](https://github.com/Gusto/rubocop-gusto/commit/651dd252843a5cfd81dc72bab0abc4b57143c138))

## [11.1.1](https://github.com/Gusto/rubocop-gusto/compare/v11.1.0...v11.1.1) (2026-06-18)


### Bug Fixes

* update ExecuteMigration cop to recommend backfill sidekiq job ([#121](https://github.com/Gusto/rubocop-gusto/issues/121)) ([a29cfcc](https://github.com/Gusto/rubocop-gusto/commit/a29cfcc121fb78b290314500f79ca3150479fa0a))

## [11.1.0](https://github.com/Gusto/rubocop-gusto/compare/v11.0.0...v11.1.0) (2026-06-17)


### Features

* add `Sidekiq/PerformAsyncStub` in a separate config ([#131](https://github.com/Gusto/rubocop-gusto/issues/131)) ([22670d4](https://github.com/Gusto/rubocop-gusto/commit/22670d4a34487417bdb50b8be25e82fb0cac3614))
* add cops-only entrypoints for selective adoption ([#132](https://github.com/Gusto/rubocop-gusto/issues/132)) ([f0911c2](https://github.com/Gusto/rubocop-gusto/commit/f0911c2f9fc6d272bc8ccb5af830daf659c6ba62))

## [11.0.0](https://github.com/Gusto/rubocop-gusto/compare/v10.10.0...v11.0.0) (2026-06-08)


### ⚠ BREAKING CHANGES

* rubocop-gusto now requires Ruby >= 3.4.

### Features

* add Gusto/DescribedClassConstantReference cop ([#127](https://github.com/Gusto/rubocop-gusto/issues/127)) ([f7cf636](https://github.com/Gusto/rubocop-gusto/commit/f7cf6362f3f522f322251da0fdf5c8affa35bc0f))
* add Gusto/UnreferencedLet cop (requires Ruby &gt;= 3.4) ([#128](https://github.com/Gusto/rubocop-gusto/issues/128)) ([99a2df7](https://github.com/Gusto/rubocop-gusto/commit/99a2df761b52ce11f4f6bf65a5c8e414153efa53))

## [10.10.0](https://github.com/Gusto/rubocop-gusto/compare/v10.9.4...v10.10.0) (2026-06-01)


### Features

* Set EnforcedShorthandSyntax to 'always' ([#116](https://github.com/Gusto/rubocop-gusto/issues/116)) ([650a8aa](https://github.com/Gusto/rubocop-gusto/commit/650a8aa26ee5af6d7558976dce6df18f053e1925))

## [10.9.4](https://github.com/Gusto/rubocop-gusto/compare/v10.9.3...v10.9.4) (2026-06-01)


### Bug Fixes

* tighten Sorbet sigil config and allow RBS inline annotations ([#120](https://github.com/Gusto/rubocop-gusto/issues/120)) ([0e9eef6](https://github.com/Gusto/rubocop-gusto/commit/0e9eef619b3123fc78004ee8466cf3b4137dd0b8))

## [10.9.3](https://github.com/Gusto/rubocop-gusto/compare/v10.9.2...v10.9.3) (2026-05-27)


### Bug Fixes

* stop overriding AllCops scope in shared configs ([#117](https://github.com/Gusto/rubocop-gusto/issues/117)) ([6e1f5db](https://github.com/Gusto/rubocop-gusto/commit/6e1f5db6b6e12147c2d09f06f6a680c32eba36e7))

## [10.9.2](https://github.com/Gusto/rubocop-gusto/compare/v10.9.1...v10.9.2) (2026-05-22)


### Bug Fixes

* upload gem from pkg/ to GitHub release ([#114](https://github.com/Gusto/rubocop-gusto/issues/114)) ([de0530e](https://github.com/Gusto/rubocop-gusto/commit/de0530e65acfc9a8ab789ea89011e089dda5072e))

## [10.9.1](https://github.com/Gusto/rubocop-gusto/compare/v10.9.0...v10.9.1) (2026-05-22)


### Bug Fixes

* remove redundant config entries ([#112](https://github.com/Gusto/rubocop-gusto/issues/112)) ([e3dab8d](https://github.com/Gusto/rubocop-gusto/commit/e3dab8d3f96907a4b4be955fd3407926aa47b5a7))

## [10.9.0](https://github.com/Gusto/rubocop-gusto/compare/v10.8.1...v10.9.0) (2026-05-22)


### Features

* make rubocop-rspec move/scatter cops Sorbet-sig-aware ([#107](https://github.com/Gusto/rubocop-gusto/issues/107)) ([b3f1449](https://github.com/Gusto/rubocop-gusto/commit/b3f14491b74548adbd05738b90484ba6ccb5ea67))

## [10.8.1](https://github.com/Gusto/rubocop-gusto/compare/v10.8.0...v10.8.1) (2026-03-30)


### Bug Fixes

* Change runner configuration to use custom group ([#95](https://github.com/Gusto/rubocop-gusto/issues/95)) ([87af85d](https://github.com/Gusto/rubocop-gusto/commit/87af85d17c150d689ca73448e0d2b5372968f21b))
* correct release-please-action pinned SHA ([#89](https://github.com/Gusto/rubocop-gusto/issues/89)) ([87db13a](https://github.com/Gusto/rubocop-gusto/commit/87db13ad17f60d0398a84dc7957515cac623efee))
* pin GitHub Actions to commit SHAs to prevent supply-chain attacks ([#85](https://github.com/Gusto/rubocop-gusto/issues/85)) ([bc85834](https://github.com/Gusto/rubocop-gusto/commit/bc85834d5fbed70278f9cd67eff6e564fb4e9925))
* remove extra empty line at block body end in execute_migration_spec ([87af85d](https://github.com/Gusto/rubocop-gusto/commit/87af85d17c150d689ca73448e0d2b5372968f21b))
* use GitHub App token in release-please to trigger CI on PRs ([#98](https://github.com/Gusto/rubocop-gusto/issues/98)) ([a2d3171](https://github.com/Gusto/rubocop-gusto/commit/a2d3171909ee8fe04be233b13adb8aaac48e0bef))

## 10.7.0

- Improve `Rack/LowercaseHeaderKeys` for Rack 3 migration
- Change `Style/StringLiterals` `EnforcedStyle` from `always` to `always_true`

## 10.6.0

- Add `Rack/LowercaseHeaderKeys` cop to detect and autocorrect uppercase HTTP response header keys
- Enable Style/StringLiterals with double quotes enforced

## 10.5.0

- Delete Object#in? cop

## 10.4.0

- Add Gusto/DiscouragedGem cop with `timecop` as the first discouraged gem
- Update Gusto/PolymorphicTypeValidation settings to be scoped to `**/models/*.rb`

## 10.3.0

- Add Gusto/RspecDateTimeMock cop

## 10.2.0

- Fix Sorbet sigil exclusions, exclude specs from strict, and add rubocop-sorbet dependency
- Add ActiveSupportExtensionsEnabled to rails config
- Fix infinite loop and splitting problem in init command
- Use default Style/InverseMethods configuration

## 10.1.1

- Opt in to Rails/IgnoredColumnsAssignment
- Revert "Add Gusto/IgnoredColumnAssignment"
- Update rubocop dependency from 1.79.0 to 1.79.1

## 10.1.0

- Add Gusto/IgnoredColumnAssignment cop

## 10.0.1

- Require rubocop >= 1.76 to ensure Naming/PredicatePrefix is available.

## 10.0.0
- First open source release of style template, tools, and custom rules
