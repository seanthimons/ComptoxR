

# ComptoxR NEWS

## v4.0.11 (2026-12-14)

#### Release notes

- **Reissued v4.0.11.** If you installed the original v4.0.11, reinstall
  from the updated archive to receive these corrections.
- Fixed the three CTX OPSIN conversions for responses where EPA labels plain
  InChI, InChIKey and SMILES strings as JSON.
- Temporarily withdrew `ct_chemical_all()` and `ct_chemical_file_image_generate()`
  because EPA's pagination skips and duplicates records and image generation
  returns HTTP 500 ([#409](https://github.com/seanthimons/ComptoxR/issues/409)).
  For registered structures, use `ct_chemical_detail_search_by_smiles()` followed
  by `ct_chemical_file_image_search_by_dtxsid()` to retrieve a stored PNG.
- CTX can reorder bulk GHS and Wikipedia results. Use `dtxsid` to match
  results to inputs.
- Added nine CTX chemical wrappers for MRV structure files, OPSIN conversions,
  and GHS and Wikipedia lookups.

<!-- end release notes -->

#### New features

- sync main and generate 11 chemical wrappers with Specmill 0.5.4
  ([d708fd9](https://github.com/seanthimons/ComptoxR/tree/d708fd9297a674254f2341ae1f6ea63a93e7c342))

#### Bug fixes

- defer chemical pagination and image generation in Specmill
  ([e5c93b7](https://github.com/seanthimons/ComptoxR/tree/e5c93b7cc08d333982aada9fcc7daf0b40f6c1cc))
- decode unquoted OPSIN results from the chemical API
  ([395623f](https://github.com/seanthimons/ComptoxR/tree/395623f0670e40b51222a66f944b4897a6060cbf))

#### CI

- exempt the verified OPSIN InChIKey checksum from Gitleaks
  ([d785858](https://github.com/seanthimons/ComptoxR/tree/d785858069bc0941dc558692336259bb4015e5fe))

#### Docs

- flag the v4.0.11 reissue for existing installations
  ([8ddb656](https://github.com/seanthimons/ComptoxR/tree/8ddb656f95f0db3bad4bc4bc59242e4d9ac1643a))
- update NEWS.md for v4.0.11 \[skip ci\]
  ([6ec69d4](https://github.com/seanthimons/ComptoxR/tree/6ec69d493baf1a5ce466551973f2f6bf0714cf57))

#### Other changes

- bump version to 4.0.11 \[skip ci\]
  ([54ecac3](https://github.com/seanthimons/ComptoxR/tree/54ecac3158f8fc28c63f3c5ed0e466dd5a717cfd))

Full set of changes:
[`v4.0.10...v4.0.11`](https://github.com/seanthimons/ComptoxR/compare/v4.0.10...v4.0.11)

## v4.0.10 (2026-12-08)

#### Release notes

- Generated wrappers now send whole-number arguments as exact digits
  (`3000000000`, not `3e+09`) in query strings, paths and form bodies.
- With `timeout = Inf`, a request that cannot connect now says that curl's
  connect timeout still applies, instead of a generic connection error.
- The Specmill toolkit is pinned to the v0.5.4 release. Pin bumps and CI now
  accept only Specmill release tags, not bare commits.

<!-- end release notes -->

#### Docs

- update NEWS.md for v4.0.10 \[skip ci\]
  ([17ef91b](https://github.com/seanthimons/ComptoxR/tree/17ef91b33cb9958d82ff60ed0d59179a74f49ef2))

#### Other changes

- bump version to 4.0.10 \[skip ci\]
  ([d598ad0](https://github.com/seanthimons/ComptoxR/tree/d598ad0e8c82704e10ad9e08af103c38d06f88ef))
- pin specmill v0.5.4 release; release-tag-only pins in bump and CI
  (#410)
  ([fc0b63c](https://github.com/seanthimons/ComptoxR/tree/fc0b63c275f67464fb6b834cb25fd0df9ad57efb))
- update API schemas, regenerate Specmill wrappers and tests
  ([a2a7f81](https://github.com/seanthimons/ComptoxR/tree/a2a7f8106d12436d842721c533d22f39e39e6d71))
- remove unused dev scripts and stale ignore rules (#408)
  ([6018781](https://github.com/seanthimons/ComptoxR/tree/6018781e475bedf5f8fc1112ff67082a4870a32e))

Full set of changes:
[`v4.0.9...v4.0.10`](https://github.com/seanthimons/ComptoxR/compare/v4.0.9...v4.0.10)

## v4.0.9 (2026-11-27)

#### Release notes

- Restore the EPA CTS metabolizer endpoints. `cts_metabolizer_run()` accepts
  one SMILES or DTXSID and raises an R error when CTS reports a failed calculation.

<!-- end release notes -->

#### New features

- restore CTS metabolizer endpoints (#406)
  ([791dd6b](https://github.com/seanthimons/ComptoxR/tree/791dd6b01d49936e52b33997f719b3d635da2512))

#### Docs

- update NEWS.md for v4.0.9 \[skip ci\]
  ([951a852](https://github.com/seanthimons/ComptoxR/tree/951a85243eac43f8e2e59a359cffe40aa647f7cc))

#### Other changes

- bump version to 4.0.9 \[skip ci\]
  ([809e053](https://github.com/seanthimons/ComptoxR/tree/809e053ba335fa427b5caf634d2360fd61db240a))

Full set of changes:
[`v4.0.8...v4.0.9`](https://github.com/seanthimons/ComptoxR/compare/v4.0.8...v4.0.9)

## v4.0.8 (2026-11-25)

#### Release notes

- `ct_chemical_search_equal()` now sends up to 16 requests at once, and a
  vector of 351 names finishes in about half the time. Pass the whole vector
  in one call to benefit. To lower the ceiling for a session, use
  `options(comptoxr_native.ct_request.batching = list(concurrency = n))`;
  `n = 1` turns it off, and values above 16 are capped. Setting
  `max_retries` in `options(comptoxr_native.request = ...)` sends batches
  one at a time so retries still apply.
- HTTP errors that the server returns as `application/problem+json` now
  include the server's title, detail and request id in the error message.
- ComptoxR now requires httr2 1.3.0 or later.
- specmill 0.5.1 is now the pinned generator. The three
  `ct_hazard_toxref_*_search_by_study_type()` wrappers stop with a clear
  error when `all_pages = TRUE` and `pageNumber` is `NULL`.

<!-- end release notes -->

#### New features

- parallel batches for ct_chemical_search_equal (#404)
  ([0e5563f](https://github.com/seanthimons/ComptoxR/tree/0e5563fc1bd4a77bc1d59a9985845b814b00b0b8))

#### CI

- add new issues to the Tooling project (#403)
  ([0d6cd1d](https://github.com/seanthimons/ComptoxR/tree/0d6cd1d04ed6571a476a986a66ccda1759076885))

#### Docs

- update NEWS.md for v4.0.8 \[skip ci\]
  ([1e3e8e4](https://github.com/seanthimons/ComptoxR/tree/1e3e8e407f2728a14206cd4266dd549804261999))

#### Other changes

- bump version to 4.0.8 \[skip ci\]
  ([6e042ea](https://github.com/seanthimons/ComptoxR/tree/6e042ea11ee3ed278281661f384b9f70a05d28fd))
- sync integration with main v4.0.7 and set dev version 4.0.7.9000
  ([d7bac25](https://github.com/seanthimons/ComptoxR/tree/d7bac2564173b5da77a55574a3e4619a07a0f5a9))

Full set of changes:
[`v4.0.7...v4.0.8`](https://github.com/seanthimons/ComptoxR/compare/v4.0.7...v4.0.8)

## v4.0.7 (2026-11-24)

#### Release notes

- `dss_resolve()` gains three options. `ignore_case = TRUE` matches preferred
  names, IUPAC names and synonyms without regard to case; CAS numbers,
  formulas, InChIKeys, SMILES and DTXSIDs are still matched exactly.
  `fields` limits which fields may match, so a name lookup can leave out
  formulas and SMILES (`"CO"` then matches only as a name).
  `best_match = TRUE` returns one row per input and DTXSID when an input
  matches the same substance under several fields. The defaults return the
  same rows and columns as before.

<!-- end release notes -->

#### New features

- add ignore_case, fields and best_match options to dss_resolve() (#400)
  ([2dea292](https://github.com/seanthimons/ComptoxR/tree/2dea292d292b92111176d6c09507fbe60eae3a7e))

#### CI

- bump peter-evans/create-pull-request
  ([1a20dd6](https://github.com/seanthimons/ComptoxR/tree/1a20dd64f1169dcce392f2fe6877bc7884d0bb08))

#### Docs

- update NEWS.md for v4.0.7 \[skip ci\]
  ([c63ff7d](https://github.com/seanthimons/ComptoxR/tree/c63ff7d98f398386f04cdd68b1bdeb8946e4e113))

#### Other changes

- bump version to 4.0.7 \[skip ci\]
  ([25f7a5c](https://github.com/seanthimons/ComptoxR/tree/25f7a5cf2feb4860edbe16557d8ddb420524b017))
- set integration to dev version 4.0.6.9000
  ([e07a0ca](https://github.com/seanthimons/ComptoxR/tree/e07a0ca92fe7c4f134229e05f6bba556b90fcd82))

Full set of changes:
[`v4.0.6...v4.0.7`](https://github.com/seanthimons/ComptoxR/compare/v4.0.6...v4.0.7)

## v4.0.6 (2026-11-17)

#### Release notes

- The bulk classifier wrappers (`chemi_amnb_nate_bulk()` and the other four),
  the descriptor wrappers and the WebTEST prediction wrappers no longer drop
  an identifier when another input names the same substance, for example a
  DTXSID and its CASRN in one call. The resolver marks the second one
  `DUPLICATE`, which was treated as unresolved and reported with a
  "could not resolve" warning (#387). Resolver results marked `CONVERTED`
  (a structure that isn't in DSSTox) are now used too.
- The same wrappers now match resolver results to the right input when one
  identifier returns several matches or the resolver echoes it back in a
  normalized form (for example `0000080-05-7` as `80-05-7`). Before, later
  inputs in the call could be given another input's structure.

<!-- end release notes -->

#### Bug fixes

- map resolver results to the right inputs (#388)
  ([657cba1](https://github.com/seanthimons/ComptoxR/tree/657cba1df7b30e325f48b2233c781941d88fda26))

#### Docs

- update NEWS.md for v4.0.6 \[skip ci\]
  ([96a384c](https://github.com/seanthimons/ComptoxR/tree/96a384ca3b7012fd66cd6149a973dcfdcb84f886))

#### Other changes

- bump version to 4.0.6 \[skip ci\]
  ([2c4ce1b](https://github.com/seanthimons/ComptoxR/tree/2c4ce1b22745282032a8a3970df7fe55896758c8))

Full set of changes:
[`v4.0.5...v4.0.6`](https://github.com/seanthimons/ComptoxR/compare/v4.0.5...v4.0.6)

## v4.0.5 (2026-11-16)

#### Release notes

- The cheminformatics (CIM) services moved to `https://cim.epa.gov`, so the
  default `chemi_burl` is now `https://cim.epa.gov/api`. The old
  `hcd.rtpnc.epa.gov` host is being retired. If you set `chemi_burl` or
  `ComptoxR.chemi_burl` to the old host, switch it to the new one or unset it.
  Until you do, the RDKit descriptor fallback stays off, because it only
  applies on the default server.

<!-- end release notes -->

#### Docs

- update NEWS.md for v4.0.5 \[skip ci\]
  ([a49f788](https://github.com/seanthimons/ComptoxR/tree/a49f788bf0df12b6c7d05c0e8b135f9a4043a44f))
- restore Unreleased NEWS section for CIM host migration
  ([dfe8e0f](https://github.com/seanthimons/ComptoxR/tree/dfe8e0f14fbe20562ff8b5ec74d54122fb1145bc))

#### Other changes

- bump version to 4.0.5 \[skip ci\]
  ([8baa72e](https://github.com/seanthimons/ComptoxR/tree/8baa72e5e8198571a7730d708b1a058350553706))
- migrate CIM base URL from hcd.rtpnc.epa.gov to cim.epa.gov
  ([7a10ec3](https://github.com/seanthimons/ComptoxR/tree/7a10ec30dd975fc373677ed572d45a352853d4ce))
- set integration to dev version 4.0.4.9000
  ([d0bcd89](https://github.com/seanthimons/ComptoxR/tree/d0bcd8999f9a6efd7b703c85d9b96a3a529f83a5))

Full set of changes:
[`v4.0.4...v4.0.5`](https://github.com/seanthimons/ComptoxR/compare/v4.0.4...v4.0.5)

## v4.0.4 (2026-11-16)

#### Release notes

- Updated the Specmill toolkit to 0.4.0. The request helper is unchanged; the
  generated authentication file gains OAuth sign-in support, which ComptoxR
  does not configure.
- Fixed `chemi_amnb_nate_bulk()`, `chemi_arn_cats_bulk()`, `chemi_ncc_cats_bulk()`,
  `chemi_pfas_atlas_bulk()` and `chemi_pfas_cats_bulk()`, which the services
  rejected with HTTP 400. They now send the request body the services define:
  `chemicals` takes a character vector (optionally named with ids), a data
  frame, or a list of `id`/`smiles` records, and `smiles` takes a character
  vector. Character input may hold SMILES or DTXSID, DTXCID or CASRN
  identifiers; identifiers are resolved to SMILES first, and duplicates are
  dropped.
- `chemi_webtest_predict_bulk()` no longer fails when WebTEST returns failed
  models without an endpoint object; those entries are skipped (#381).

<!-- end release notes -->

#### Bug fixes

- skip endpoint-less failed models in predictions (#381)
  ([9632432](https://github.com/seanthimons/ComptoxR/tree/9632432fb673baf40a616962eae00f6b59b18181))
- send schema bodies from bulk classifier wrappers
  ([260fe05](https://github.com/seanthimons/ComptoxR/tree/260fe057a3535a6d84627185c1c6c0bd4244ff37))

#### Tests

- archived production orphans now yield LC50 rows (#381)
  ([6e54413](https://github.com/seanthimons/ComptoxR/tree/6e54413a7a35598d72af14c9b1b61032ceafea86))

#### CI

- make Windows and macOS check jobs opt-in
  ([1d74c72](https://github.com/seanthimons/ComptoxR/tree/1d74c72ca59722ca250fa34a2b5797e414a06d67))

#### Docs

- update NEWS.md for v4.0.4 \[skip ci\]
  ([f2ce3fb](https://github.com/seanthimons/ComptoxR/tree/f2ce3fb50841fbcf96386ce7f5c392523990d7b6))
- move classifier fix entry to Unreleased
  ([4472836](https://github.com/seanthimons/ComptoxR/tree/4472836168f07e0aadbcbad4b9b5f2eecd0703dd))

#### Other changes

- bump version to 4.0.4 \[skip ci\]
  ([1a4b4d1](https://github.com/seanthimons/ComptoxR/tree/1a4b4d1a4df83001e341ad9c11cf53d7af1680b1))
- bump toolkit to 0.4.0
  ([5ea0785](https://github.com/seanthimons/ComptoxR/tree/5ea0785f78041e32985670da9a2905dbf8eeb640))

Full set of changes:
[`v4.0.3...v4.0.4`](https://github.com/seanthimons/ComptoxR/compare/v4.0.3...v4.0.4)

## v4.0.3 (2026-11-10)

#### Release notes

- Updated the Specmill toolkit to 0.2.3 and regenerated the request helper.
  The helper now supports bounded parallel batches and decodes responses before
  running completion hooks. Existing ComptoxR batches remain sequential.

<!-- end release notes -->

#### CI

- refresh specmill manifest on release and share specmill setup
  ([a7b1257](https://github.com/seanthimons/ComptoxR/tree/a7b12574c4492fdabdb01c7b244c08ad05f77339))

#### Docs

- update NEWS.md for v4.0.3 \[skip ci\]
  ([eef85b5](https://github.com/seanthimons/ComptoxR/tree/eef85b50864c91f2c0fe1eba530d7d0e5692acf4))

#### Other changes

- bump version to 4.0.3 \[skip ci\]
  ([8fb0c86](https://github.com/seanthimons/ComptoxR/tree/8fb0c860a9fdc88c9110e64b21a2b780c96544fb))
- adopt 0.2.3 request helper
  ([1fb40b6](https://github.com/seanthimons/ComptoxR/tree/1fb40b69fc8ce71b1cf6c2201aa830087029a9a8))
- add dev/bump_specmill.R for one-command Specmill pin bumps
  ([23e0367](https://github.com/seanthimons/ComptoxR/tree/23e0367966d77456ead502dddfafcab83d1e4018))

Full set of changes:
[`v4.0.2...v4.0.3`](https://github.com/seanthimons/ComptoxR/compare/v4.0.2...v4.0.3)

## v4.0.2 (2026-11-05)

#### Release notes

- Updated the Specmill toolkit to 0.2.2. Generated requests now reword only
  transport failures (such as connection errors, TLS errors or timeouts); other
  errors raised while performing a request pass through unchanged. ComptoxR now
  requires httr2 1.0.0 or later.

<!-- end release notes -->

#### Bug fixes

- refresh manifest for 4.0.1 DESCRIPTION; keep 0.2.2 note unreleased
  ([650e014](https://github.com/seanthimons/ComptoxR/tree/650e01469ee15bb33ff81d6b1ae9ef6bc49e77a3))
- update generated request runtime to 0.2.2
  ([65a5bd9](https://github.com/seanthimons/ComptoxR/tree/65a5bd92548d179210ab388567ab1c3df3539c09))

#### Tests

- raise httr2_failure in probe transport-error mocks
  ([4eda771](https://github.com/seanthimons/ComptoxR/tree/4eda7716611cea3d5f8c9ee331d8c03d34edfe75))

#### Docs

- update NEWS.md for v4.0.2 \[skip ci\]
  ([313bea3](https://github.com/seanthimons/ComptoxR/tree/313bea3789f7835b063b71a7e71f3e442c6019b0))
- note Specmill 0.2.2 update in NEWS
  ([e5753a5](https://github.com/seanthimons/ComptoxR/tree/e5753a578ba4eece2c1b5e941faa8b78b5c14190))

#### Other changes

- bump version to 4.0.2 \[skip ci\]
  ([80be1bc](https://github.com/seanthimons/ComptoxR/tree/80be1bc5c7d52e2d93bad9140d61831a47ef2b6a))

Full set of changes:
[`v4.0.1...v4.0.2`](https://github.com/seanthimons/ComptoxR/compare/v4.0.1...v4.0.2)

## v4.0.1 (2026-11-05)

#### Release notes

- `run_debug()` and `run_verbose()` now control generated requests as well as
  legacy wrappers. Disabling or invalidating a flag resets both settings;
  explicitly disabling debug mode overrides the native dry-run environment flag.

- Removed the Natural Products service configuration and diagnostics, including
  `np_server()` and the exported `util_classyfire()` integration. Cheminformatics
  classification wrappers remain available.

- The verbose startup header now uses the same service checks as sitrep, with
  compact summaries and names of failed checks. Local databases appear once,
  and development builds no longer show the current date as their build date.

- `ComptoxR_package_sitrep()` now names individual endpoint failures and reports
  Cheminformatics endpoint-list health separately. When discovery fails, it probes
  the last component list seen for that server in the current session, or shipped
  endpoints. CTX domains and other HTTP services receive named checks too; EPI
  specification failures do not stop its search check.

- New `db_installed_version()` reports, offline, the upstream release recorded inside
  the installed ECOTOX, ToxValDB or DSSTox database (for example
  `"ecotox_ascii_09_15_2026.zip"`).

- `eco_install()`, `toxval_install()` and `dss_install()` now rewrite the `<db>.version`
  file from the installed database on every install path, and remove it when no version
  is recorded. Before, downloads and `source =` installs left an older build's file in
  place, so it could name the wrong release. They also close the session's cached
  connection before replacing the file, and stop if `source =` cannot be copied.
  `toxval_install()` now errors, like the other two, when no database file is produced.

<!-- end release notes -->

#### New features

- probe fallback endpoints and name sitrep failures
  ([9bd1056](https://github.com/seanthimons/ComptoxR/tree/9bd105669bd82f75e19e76cd3ad7bc73b46ab2b9))

#### Bug fixes

- connect public flags to generated request controls
  ([771a606](https://github.com/seanthimons/ComptoxR/tree/771a6065e7e359a3a38fbf62d775799b3e657d60))
- keep the .version sidecar in sync on every install path
  ([e0640b5](https://github.com/seanthimons/ComptoxR/tree/e0640b5da467db5530dda06e3f4709d653080372))

#### Refactorings

- retire Natural Products endpoint and classifier integration
  ([66f90ab](https://github.com/seanthimons/ComptoxR/tree/66f90ab7c70173686dc49ce6fba1383d894fff83))
- share sitrep checks and simplify startup header
  ([37637f1](https://github.com/seanthimons/ComptoxR/tree/37637f198ab1d6d6c3c7753eda7041dca448c120))

#### CI

- bump GitHub Actions and build only the source package for integration
  ([6881bef](https://github.com/seanthimons/ComptoxR/tree/6881bef602fe12f6ad66282868bbb44985e2bd4a))

#### Docs

- update NEWS.md for v4.0.1 \[skip ci\]
  ([054dbfb](https://github.com/seanthimons/ComptoxR/tree/054dbfb99628e439ec506f34f23f5875a4e3b853))

#### Other changes

- bump version to 4.0.1 \[skip ci\]
  ([72d0029](https://github.com/seanthimons/ComptoxR/tree/72d00293d573dcacbad1a573aaf332ce44375d4f))
- leave patch versioning to the release workflow
  ([d661349](https://github.com/seanthimons/ComptoxR/tree/d6613498b0ba46fa133d0639fb35f6e7b9e84c61))
- prepare 4.0.1 patch release
  ([6bfdeb2](https://github.com/seanthimons/ComptoxR/tree/6bfdeb25addfe48a08df8331b94e690cba0a2c3a))
- refresh unit test readiness audit
  ([af65f86](https://github.com/seanthimons/ComptoxR/tree/af65f866134f1c0705e04d84dce2d6c72295214c))
- update Specmill to 0.2.0 and improve Chemi diagnostics
  ([5ccd0c8](https://github.com/seanthimons/ComptoxR/tree/5ccd0c8e2598abc38988260c88ff99a643b6b729))
- bump integration to development version 4.0.0.9000
  ([f162fca](https://github.com/seanthimons/ComptoxR/tree/f162fcafca2e87aa370ea1cff4415996c639fad1))

Full set of changes:
[`v4.0.0...v4.0.1`](https://github.com/seanthimons/ComptoxR/compare/v4.0.0...v4.0.1)

## v4.0.0 (2026-10-30)

#### Release notes

- The `format` argument of `chemi_descriptors()`, `chemi_descriptors_bulk()` and
  `chemi_webtest_bulk()` is deprecated. `"CSV"` and `"TSV"` never worked end to end
  (descriptor parsing failed and WebTEST answered 406), so requests are always sent as
  JSON and return the same tibble. A delimited parser is deferred until someone needs
  one (#343).

- **Breaking:** API configuration is now one `apis/<schema>.yml` file per schema, with a
  `# why:` note on every operation that is renamed, changed or hooked. Wrappers follow
  path naming (`naming: path`; POST siblings of a GET get `_bulk`) and are written one
  per file. Behaviour is unchanged, but the wrappers below are renamed. `chemi_classyfire()`
  keeps its name. Moving owned wrappers between files is blocked by
  [specmill#213](https://github.com/seanthimons/specmill/issues/213), so the old
  generated files were purged with Specmill's `prune = "all"` and regenerated.

  | Old name | New name |
  | --- | --- |
  | `chemi_amos()` | `chemi_amos_search()` |
  | `chemi_amos_all_similarities()` | `chemi_amos_all_similarities_by_dtxsid()` |
  | `chemi_amos_by_text()` | `chemi_amos_search_by_text()` |
  | `chemi_amos_database()` | `chemi_amos_database_summary()` |
  | `chemi_amos_formula()` | `chemi_amos_formula_search()` |
  | `chemi_amos_functional_class()` | `chemi_amos_functional_class_search()` |
  | `chemi_amos_get_substances_for_term()` | `chemi_amos_get_substances_for_search_term()` |
  | `chemi_amos_inchikey_first_block()` | `chemi_amos_inchikey_first_block_search()` |
  | `chemi_amos_mass_range()` | `chemi_amos_mass_range_search()` |
  | `chemi_amos_mass_spectrum_similarity()` | `chemi_amos_mass_spectrum_similarity_search()` |
  | `chemi_amos_max_similarity()` | `chemi_amos_max_similarity_by_dtxsid()` |
  | `chemi_amos_record_counts()` | `chemi_amos_record_counts_by_dtxsid()` |
  | `chemi_amos_record_id()` | `chemi_amos_record_id_search()` |
  | `chemi_amos_substring()` | `chemi_amos_substring_search()` |
  | `chemi_chet_curators_libraries_by_lib_id()` | `chemi_chet_curators_libraries()` |
  | `chemi_chet_reaction()` | `chemi_chet_reaction_search()` |
  | `chemi_chet_reaction_editor_by_reaction_id()` | `chemi_chet_reaction_editor()` |
  | `chemi_chet_reaction_mapfix_by_map_id()` | `chemi_chet_reaction_mapfix()` |
  | `chemi_hazard_reports_export_by_id()` | `chemi_hazard_reports_export()` |
  | `chemi_resolver_ghs_list_count_post()` | `chemi_resolver_ghs_list_count_bulk()` |
  | `chemi_resolver_lookupCASRN()` | `chemi_resolver_lookup_casrn()` |
  | `chemi_resolver_orderBySimilarity()` | `chemi_resolver_order_by_similarity()` |
  | `chemi_search_download_sdf()` | `chemi_search_download_search_result_as_sdf()` |
  | `chemi_stdizer_protocol_export_post()` | `chemi_stdizer_protocol_export()` |
  | `chemi_stdizer_protocols_by_id_changes()` | `chemi_stdizer_protocols_changes()` |
  | `chemi_stdizer_protocols_by_id_export_post()` | `chemi_stdizer_protocols_export()` |
  | `chemi_stdizer_protocols_by_id_get()` | `chemi_stdizer_protocols_by_id()` |
  | `chemi_stdizer_protocols_by_id_issues()` | `chemi_stdizer_protocols_issues()` |
  | `chemi_stdizer_protocols_by_id_post()` | `chemi_stdizer_protocols_by_id_bulk()` |
  | `ct_bioactivity_analyticalqc_search()` | `ct_bioactivity_analyticalqc_search_by_dtxsid()` |
  | `ct_bioactivity_data_aed_search()` | `ct_bioactivity_data_aed_search_by_dtxsid()` |
  | `ct_bioactivity_data_aed_search_bulk()` | `ct_bioactivity_data_aed_search_by_dtxsid_bulk()` |
  | `ct_bioactivity_data_search_bulk()` | `ct_bioactivity_data_search_by_dtxsid_bulk()` |
  | `ct_bioactivity_data_search_by_tissue()` | `ct_bioactivity_data_summary_search_by_tissue()` |
  | `ct_chemical_detail_search()` | `ct_chemical_detail_search_by_dtxsid()` |
  | `ct_chemical_detail_search_bulk()` | `ct_chemical_detail_search_by_dtxsid_bulk()` |
  | `ct_chemical_extra_data_search()` | `ct_chemical_extra_data_search_by_dtxsid()` |
  | `ct_chemical_extra_data_search_bulk()` | `ct_chemical_extra_data_search_by_dtxsid_bulk()` |
  | `ct_chemical_fate_experimental_search()` | `ct_chemical_fate_summary_experimental_search()` |
  | `ct_chemical_fate_predicted_search()` | `ct_chemical_fate_summary_predicted_search()` |
  | `ct_chemical_fate_search_bulk()` | `ct_chemical_fate_search_by_dtxsid_bulk()` |
  | `ct_chemical_file_image_search()` | `ct_chemical_file_image_search_by_dtxsid()` |
  | `ct_chemical_file_mol_search()` | `ct_chemical_file_mol_search_by_dtxsid()` |
  | `ct_chemical_list_search()` | `ct_chemical_list_search_by_dtxsid()` |
  | `ct_chemical_property_experimental_search_bulk()` | `ct_chemical_property_experimental_search_by_dtxsid_bulk()` |
  | `ct_chemical_property_predicted_search_bulk()` | `ct_chemical_property_predicted_search_by_dtxsid_bulk()` |
  | `ct_chemical_synonym_search()` | `ct_chemical_synonym_search_by_dtxsid()` |
  | `ct_chemical_synonym_search_bulk()` | `ct_chemical_synonym_search_by_dtxsid_bulk()` |
  | `ct_exposure_ccd_chem_weight_fractions_search()` | `ct_exposure_ccd_chem_weight_fractions_search_by_dtxsid()` |
  | `ct_exposure_ccd_functional_use_search()` | `ct_exposure_ccd_functional_use_search_by_dtxsid()` |
  | `ct_exposure_ccd_keywords_search()` | `ct_exposure_ccd_keywords_search_by_dtxsid()` |
  | `ct_exposure_ccd_monitoring_data_search()` | `ct_exposure_ccd_monitoring_data_search_by_dtxsid()` |
  | `ct_exposure_ccd_production_volume_search()` | `ct_exposure_ccd_production_volume_search_by_dtxsid()` |
  | `ct_exposure_ccd_puc_search()` | `ct_exposure_ccd_puc_search_by_dtxsid()` |
  | `ct_exposure_functional_use_probability_search()` | `ct_exposure_functional_use_probability_search_by_dtxsid()` |
  | `ct_exposure_functional_use_search()` | `ct_exposure_functional_use_search_by_dtxsid()` |
  | `ct_exposure_functional_use_search_bulk()` | `ct_exposure_functional_use_search_by_dtxsid_bulk()` |
  | `ct_exposure_httk_search()` | `ct_exposure_httk_search_by_dtxsid()` |
  | `ct_exposure_httk_search_bulk()` | `ct_exposure_httk_search_by_dtxsid_bulk()` |
  | `ct_exposure_list_presence_search()` | `ct_exposure_list_presence_search_by_dtxsid()` |
  | `ct_exposure_list_presence_search_bulk()` | `ct_exposure_list_presence_search_by_dtxsid_bulk()` |
  | `ct_exposure_mmdb_aggregate()` | `ct_exposure_mmdb_aggregate_by_dtxsid()` |
  | `ct_exposure_mmdb_single_sample()` | `ct_exposure_mmdb_single_sample_by_dtxsid()` |
  | `ct_exposure_product_data_search()` | `ct_exposure_product_data_search_by_dtxsid()` |
  | `ct_exposure_product_data_search_bulk()` | `ct_exposure_product_data_search_by_dtxsid_bulk()` |
  | `ct_exposure_seem_demographic_search()` | `ct_exposure_seem_demographic_search_by_dtxsid()` |
  | `ct_exposure_seem_demographic_search_bulk()` | `ct_exposure_seem_demographic_search_by_dtxsid_bulk()` |
  | `ct_exposure_seem_general_search()` | `ct_exposure_seem_general_search_by_dtxsid()` |
  | `ct_exposure_seem_general_search_bulk()` | `ct_exposure_seem_general_search_by_dtxsid_bulk()` |
  | `ct_hazard_adme_ivive_search()` | `ct_hazard_adme_ivive_search_by_dtxsid()` |
  | `ct_hazard_cancer_search()` | `ct_hazard_cancer_summary_search_by_dtxsid()` |
  | `ct_hazard_cancer_search_bulk()` | `ct_hazard_cancer_summary_search_by_dtxsid_bulk()` |
  | `ct_hazard_genetox_details_search()` | `ct_hazard_genetox_details_search_by_dtxsid()` |
  | `ct_hazard_genetox_details_search_bulk()` | `ct_hazard_genetox_details_search_by_dtxsid_bulk()` |
  | `ct_hazard_genetox_search()` | `ct_hazard_genetox_summary_search_by_dtxsid()` |
  | `ct_hazard_genetox_search_bulk()` | `ct_hazard_genetox_summary_search_by_dtxsid_bulk()` |
  | `ct_hazard_hawc_search()` | `ct_hazard_hawc_search_by_dtxsid()` |
  | `ct_hazard_iris_search()` | `ct_hazard_iris_search_by_dtxsid()` |
  | `ct_hazard_pprtv_search()` | `ct_hazard_pprtv_search_by_dtxsid()` |
  | `ct_hazard_skin_eye_search()` | `ct_hazard_skin_eye_search_by_dtxsid()` |
  | `ct_hazard_skin_eye_search_bulk()` | `ct_hazard_skin_eye_search_by_dtxsid_bulk()` |
  | `ct_hazard_toxref_data_search()` | `ct_hazard_toxref_data_search_by_dtxsid()` |
  | `ct_hazard_toxref_effects_search()` | `ct_hazard_toxref_effects_search_by_dtxsid()` |
  | `ct_hazard_toxref_observations_search()` | `ct_hazard_toxref_observations_search_by_dtxsid()` |
  | `ct_hazard_toxref_search()` | `ct_hazard_toxref_summary_search_by_dtxsid()` |
  | `ct_hazard_toxref_search_by_study_id()` | `ct_hazard_toxref_summary_search_by_study_id()` |
  | `ct_hazard_toxref_search_by_study_type()` | `ct_hazard_toxref_summary_search_by_study_type()` |
  | `ct_hazard_toxval_search()` | `ct_hazard_toxval_search_by_dtxsid()` |
  | `ct_hazard_toxval_search_bulk()` | `ct_hazard_toxval_search_by_dtxsid_bulk()` |
  | `ct_hazard_toxval_supercategory_search()` | `ct_hazard_toxval_supercategory_search_by_dtxsid()` |
  | `epi_api()` | `epi()` |

- **Breaking:** remove three hand-written duplicates of generated wrappers:
  `chemi_functional_use()` (use `chemi_amos_functional_uses_for_dtxsid()`),
  `chemi_predict()` (use `chemi_webtest_predict_bulk()`) and
  `chemi_safety_section()` (use `chemi_resolver_pubchem_section()`).

- **Breaking:** stop wrapping eight write, export or duplicated endpoints and remove
  `chemi_chet_chemicals_chemical_dl_post()`, `chemi_chet_curators_libraries()` (the name now belongs to the renamed `GET /curators/libraries/{lib_id}` wrapper),
  `chemi_chet_curators_units_create()`, `chemi_chet_reaction_editor_by_reaction_id_create()`,
  `chemi_hazard_reports_create()`, `chemi_resolver_export_post()`,
  `chemi_resolver_export_section_post()` and `chemi_stdizer_protocols_post()`. The routes are
  banned in `specmill.yml`.
- **Breaking (#330):** remove the ChET legacy database-old wrappers
  `chemi_chet_chemicals_database_old()`, `chemi_chet_reaction_database_old()` and
  `chemi_chet_reaction_database_old_by_pagenum_and_searchterm()` (use
  `chemi_chet_chemicals_database()` and `chemi_chet_reaction_database()`), and
  `chemi_toxprints_assays_bulk()`, which created assays. The routes are banned in
  `specmill.yml`.
- **Breaking (#330):** `chemi_chet_reaction_searchcounts()` now requires `search_type`, one
  of `"lib_id"`, `"reaction_process"`, `"reaction_type"`, `"reaction_scheme"` or
  `"reaction_phase"`. The service returns 404 without a type and an empty list for an
  unknown one. A vector `search_input` now fans out with a type.
- **Breaking (#330):** `chemi_stdizer_records()` takes one `body` argument holding the
  schema request (`records`, `options`, `full`), for example
  `list(options = list(workflow = "qsar-ready"), records = list(list(rid = "a", chemical = list(smiles = "CCO"))))`.
  The old `full`/`options`/`records` arguments built a `chemicals` payload that the
  service always rejected with HTTP 500. It now returns the decoded service response
  and raises standard HTTP errors.
- Schema files are now named `chemi_<x>_prod.json`, `ctx_<x>_prod.json` and
  `epi_suite_prod.json` so the names are valid R identifiers; the downloader writes them.

- **Breaking:** remove `ct_api_key()`. Wrappers and the startup/sitrep checks read the
  `ctx_api_key` environment variable directly.
- **Breaking:** remove the exported legacy transport helpers `generic_request()`
  and `generic_chemi_request()` (and the unexported `generic_search_request()` and
  `generic_pubchem_request()`). `ct_related()` and `ct_similar()` now call the
  native `.ct_request()` directly with unchanged signatures and output. Shared
  response helpers moved to `R/response_helpers.R`; `batch_limit()` is kept.
- **Breaking:** most bulk CTX wrappers name their input after the identifier they
  take (`dtxsid`, `dtxcid`, `aeid`, `spid`, `formula`) instead of `query`, for
  example `ct_hazard_toxval_search_by_dtxsid_bulk(dtxsid = ids)`. Calls that pass
  the IDs by position are unaffected. `ct_chemical_detail_search_by_dtxsid_bulk()`,
  `ct_chemical_detail_search_by_dtxcid_bulk()` and `ct_chemical_search_equal_bulk()`
  still take `query`; `ct_chemical_msready_search_by_mass_bulk()` takes `body`.

- Remove `chemi_toxprint()`. Its operation (`POST /api/toxprints/calculate`) is
  covered by `chemi_toxprints_calculate_bulk()`, which takes Chemical records.

- Rebuild `chemi_toxprints_bulk(query)` with Specmill against the canonical
  Cheminformatics object request, without CTX authentication. Preserve input
  cleanup and environment-controlled chunks. Results have one row per chemical,
  with numeric descriptor vectors retained in a list-column (#353).

- Remove six AMOS wrappers whose production schema is defective (`chemi_amos_dtxsids`,
  `chemi_amos_substances_for_ids`, `chemi_amos_retrieve_fact_sheets`,
  `chemi_amos_retrieve_product_declarations`, `chemi_amos_retrieve_safety_data_sheets`,
  `chemi_amos_for_document_ids`). They are deferred in Specmill until the upstream
  schema is fixed; no hand-edited schema overlays are kept for them.

- Remove `chemi_chet_chemicals_chemical_dl()`. The production schema marks the GET body
  optional but the deployed service rejects a bodyless GET, so it is deferred in Specmill.
  `chemi_chet_chemicals_chemical_dl_post()` is removed too (see below).

- Remove `chemi_services_preflight()` and `chemi_services_universalpreflight()`. The production
  schema describes their multipart `files[]` upload as a binary query parameter, so they are
  deferred in Specmill until upstream corrects it. The hand-edited preflight overlay schemas are
  deleted. `schema/pubchem-reviewed.json` stays as the first-party PubChem schema.

- Remove `chemi_resolver_getsimilaritylist`: the production schema's request body
  is not compliant, so the operation is deferred in Specmill until upstream
  fixes it (seanthimons/specmill#165). No wrapper is generated meanwhile.

- Exclude resolver `getpubchemlist` and remove its public wrapper pending an
  established end-user purpose (#358).

- Exclude the two AMOS XLSX batch exports pending a concrete end-user need,
  removing `chemi_amos_batch` and `chemi_amos_analytical_qc_batch` (#357).
  JSON substance search and analytical QC pagination remain available.

- Exclude server-side file standardization at `POST /api/stdizer` and remove
  `chemi_stdizer_bulk`. GET standardization and JSON chemical/record inputs
  remain available. All eleven #356 endpoint decisions are now resolved as bans.

- Exclude saved standardizer rule-group management under `/api/stdizer/groups`,
  removing five wrappers. Calculation, workflow lookup and protocol-result APIs
  remain available.

- Limit alerts to `POST /api/alerts`, metadata and version. Remove eight
  wrappers for library management, exports and rendering, including the held
  `chemi_alerts_groups_bulk` facade.

- Exclude `/add` and `/replace` routes plus resolver `casharvest` and
  `universalharvest` and service `caspreflight` and `files` endpoints from
  client generation.

- Exclude every CheT `/auth/*`, `/admin/*` and `/chemicals/chemdelete` route,
  removing 18 generated wrappers and resolving the eight endpoint decisions in #355.

- Remove 21 generated wrappers using PUT, PATCH, DELETE or OPTIONS. Client
  generation now permits only GET and POST and excludes the five AMOS `add_*`
  uploads tracked in #354.

<!-- end release notes -->

#### Breaking changes

- move interim Specmill overrides into Specmill-owned apis/<schema>.yml
  ([331c628](https://github.com/seanthimons/ComptoxR/tree/331c62893c68ec61b3c8d7a43ba7301cb5dfa966))
- underscore schema names, ban eight write/export endpoints
  ([25a62cc](https://github.com/seanthimons/ComptoxR/tree/25a62cce6c256654fd6302cc71813643eeb91a5c))
- remove ct_api_key(); read ctx_api_key from the environment directly
  ([9c1ce01](https://github.com/seanthimons/ComptoxR/tree/9c1ce016d0a54dda883fbc9f28ccb801a7ade0ef))
- remove generic_request helpers, port ct_related/ct_similar to
  .ct_request
  ([b5b220c](https://github.com/seanthimons/ComptoxR/tree/b5b220cff793358bf7bab1845ae372025aafb261))
- migrate four CTX query and mass-search wrappers to native requests
  ([8daebed](https://github.com/seanthimons/ComptoxR/tree/8daebed24cd1d71bb7ac86254cbf3430b0da1b7d))
- send CTX structure image and mol downloads through Specmill
  ([f7d445c](https://github.com/seanthimons/ComptoxR/tree/f7d445cb6135d8dd924ec77654f0eccc1bf827ed))
- send the 23 CTX bulk POSTs through the native Specmill helper
  ([c677da1](https://github.com/seanthimons/ComptoxR/tree/c677da1c75a82ec6ea8e05129bfe26fa48e9c660))
- remove the legacy stub generator
  ([be4f5f6](https://github.com/seanthimons/ComptoxR/tree/be4f5f6cbb81b13d3acbc8658f7febc418c334fa))
- send the toxval DTXSID wrappers through the native Specmill helper
  ([c567d92](https://github.com/seanthimons/ComptoxR/tree/c567d9258939121bf2adfdf40d217219f8aa7647))

#### New features

- adopt 0.1.53 method-qualified exclude and unclaimed selection
  ([578acd2](https://github.com/seanthimons/ComptoxR/tree/578acd2e85febd3a9533e00eb550d1b71bcfc964))
- opt-out endpoint selection with deferral passthrough
  ([f0fbc7d](https://github.com/seanthimons/ComptoxR/tree/f0fbc7d43f27ee292b9358d0fd7cb8e249f8d1dd))
- rebuild bulk wrapper with Specmill
  ([3b49067](https://github.com/seanthimons/ComptoxR/tree/3b49067d530b905b8779eddad2476b0a1d4db019))
- adopt released portable safety response ownership
  ([64943f5](https://github.com/seanthimons/ComptoxR/tree/64943f529c802e97de46e2238ab885668fc6cdb5))
- generate descriptor and PubChem clients with Specmill v50
  ([dbaafea](https://github.com/seanthimons/ComptoxR/tree/dbaafea25834dfcc4ddf708a50b596157f69a88a))
- generate search pagination and CheT form bindings
  ([253c38a](https://github.com/seanthimons/ComptoxR/tree/253c38a2e50bce1ddaf9580772167d606af4138d))
- adopt released boolean bindings and protocol reads
  ([354401c](https://github.com/seanthimons/ComptoxR/tree/354401ceb76f24d1647e0eab4082978c359c1c50))
- generate reviewed standardizer protocol search endpoint
  ([ca02237](https://github.com/seanthimons/ComptoxR/tree/ca02237f98bfa3f056b3c06967b2584c6959bb77))
- generate reviewed standardizer group preflight
  ([b53685b](https://github.com/seanthimons/ComptoxR/tree/b53685bd825c5150835beb58efd54cb69f6b50e3))
- migrate eleven safety, facade and WebTEST operations
  ([3a3fd61](https://github.com/seanthimons/ComptoxR/tree/3a3fd61ae2b5298bc5cc0712e192fe406ab0bdd7))
- adopt released Specmill v42 and migrate 22 operations
  ([3ea6140](https://github.com/seanthimons/ComptoxR/tree/3ea6140c10af5a589aabf28fa86d588aa9acbcbf))
- migrate 39 search, resolver and CheT bindings
  ([cd34efb](https://github.com/seanthimons/ComptoxR/tree/cd34efb464a0d370c5c30dcd9db2886737adc317))
- migrate 65 validated Specmill endpoint bindings
  ([810d688](https://github.com/seanthimons/ComptoxR/tree/810d688fcec26f9e8ba4f0901452c227743eb93c))
- adopt 53 native Specmill endpoints on released v41
  ([0935bb8](https://github.com/seanthimons/ComptoxR/tree/0935bb802321aca8631ab5a4fbdd78fb95871f67))
- adopt released native keyset and page pagers
  ([f796264](https://github.com/seanthimons/ComptoxR/tree/f7962644622c6af091b36308f7f2dafc276beea5))
- adopt released deferred native resolver lookup
  ([9ade2e9](https://github.com/seanthimons/ComptoxR/tree/9ade2e9e01d537c023cfb3f4c7d9fb2abf34fa15))
- adopt released native line and batch failure policies
  ([286f5e5](https://github.com/seanthimons/ComptoxR/tree/286f5e52ab023fd9d6628622421ced98ef338c72))
- adopt released Specmill toxprint JSON visibility contract
  ([ac93100](https://github.com/seanthimons/ComptoxR/tree/ac9310052a7609455a9cdeafeb28566c035afd51))
- migrate evidenced AMOS identifier reads and select native tests
  ([ee88910](https://github.com/seanthimons/ComptoxR/tree/ee8891081ad72372217e85c5ac5fdf549dabfe94))
- adopt released Specmill AMOS JSON read contracts
  ([0a904f8](https://github.com/seanthimons/ComptoxR/tree/0a904f8306e93ee4b86ca91aebdd9c4a1cae91af))
- adopt Specmill 0.1.18; page toxref study types per item, no page
  timeout
  ([3cd6e3b](https://github.com/seanthimons/ComptoxR/tree/3cd6e3b3235fd71a1f97515d938e91b58a071556))
- page the two mmdb by-medium GETs through the native Specmill helper
  ([05e6cae](https://github.com/seanthimons/ComptoxR/tree/05e6caed187628d20dda74c240fd1c535d83a1c2))
- send 53 fan-out CTX GETs through the native Specmill helper
  ([1208f5b](https://github.com/seanthimons/ComptoxR/tree/1208f5bcc0bfb9a36aa0e061162fe2607f38ab49))
- adopt Specmill 0.1.17 and its typed tables, paging and body names
  ([b6e6f0b](https://github.com/seanthimons/ComptoxR/tree/b6e6f0b7dee6fe98c428ef524756b2a74b14753e))
- send the single-request CTX GET wrappers through the native Specmill
  helper
  ([c07bacf](https://github.com/seanthimons/ComptoxR/tree/c07bacf8f90a5be71492af97242b6b71f57dc0d9))
- send the single-ID hazard GET wrappers through the native Specmill
  helper
  ([7960a1a](https://github.com/seanthimons/ComptoxR/tree/7960a1a18adf164b8e4b7052233599a139304b48))
- send the ChET libraries wrapper through the native Specmill helper
  ([c0be48d](https://github.com/seanthimons/ComptoxR/tree/c0be48d53b27918ab4e5e4ed99c721fe107aea2d))
- add offline CTX identifier mock backed by the local DSSTox database
  ([e7bae2f](https://github.com/seanthimons/ComptoxR/tree/e7bae2ffd6f656383578e879ca45e7420d2920c6))
- adopt pinned Specmill request helpers and verify compatibility (#342)
  ([b18e687](https://github.com/seanthimons/ComptoxR/tree/b18e68738a2a9dae96a1c1533c7130d516e5dbc9))
- verify retained resolver and safety transformations (#337)
  ([7d10d98](https://github.com/seanthimons/ComptoxR/tree/7d10d98fea29dbbd348783bf02cc85740e255e62))
- verify retained bulk resolver specmill mapping (#337)
  ([7cfeeaf](https://github.com/seanthimons/ComptoxR/tree/7cfeeafb3233eb05dc4dff1e11579a1aec33d932))
- migrate verified explicit request-body builders (#337)
  ([b53fd06](https://github.com/seanthimons/ComptoxR/tree/b53fd06307769ccd5b9b4f36371debb997e07561))
- complete four verified specmill migration waves (#337)
  ([8838470](https://github.com/seanthimons/ComptoxR/tree/8838470ce9ea0e9846ad5d9f99a1de6f3477ea3d))
- generate ten fixed-route hook-owned wrappers (#340)
  ([5bab21b](https://github.com/seanthimons/ComptoxR/tree/5bab21b5b1390ac6cba1cef992a1b1a8ef6e05d8))
- generate 14 vector-example wrappers in the vector-examples wave
  ([30a4dc4](https://github.com/seanthimons/ComptoxR/tree/30a4dc4912ae67cc655807c05796acf84e36c404))
- map literal c() vector examples as sequence examples
  ([4c5755e](https://github.com/seanthimons/ComptoxR/tree/4c5755e93a51e6ecdd9d002824b895017ee9bc91))
- map literal c() vector examples as sequence examples
  ([469b559](https://github.com/seanthimons/ComptoxR/tree/469b559b55a1251e5fcaeb809834945cd7b2e262))
- generate 52 optional-options wrappers in the options-batch wave
  ([b851a6c](https://github.com/seanthimons/ComptoxR/tree/b851a6cd7d8af1c133a74c98fbe8ba8e548dfbd8))
- disposition ledger script for #310-#314 checklist exports
  ([ed7b468](https://github.com/seanthimons/ComptoxR/tree/ed7b468cb5af4b0fc430aaa26f307e225183d7dc))
- map optional-options preludes to compact_object in rebuild waves
  ([9856b69](https://github.com/seanthimons/ComptoxR/tree/9856b692916f1c2833c41191f47df009788b7562))
- generate 67 stable ctx wrappers with specmill (#310 stable-batch wave)
  ([0fb6f4d](https://github.com/seanthimons/ComptoxR/tree/0fb6f4d5abd87b9a166caf477b2c825d6a9551a0))
- generate five stable hazard wrappers with specmill (#310 hazard-pilot
  wave)
  ([77de2d6](https://github.com/seanthimons/ComptoxR/tree/77de2d69da2dd4d3fd858ba605797fe6f78d3f87))
- add rebuild-wave verification script
  ([a06a840](https://github.com/seanthimons/ComptoxR/tree/a06a8402ef97b06b91aea01dc896832f6a58ed83))
- include rebuild-wave cases in the localhost runtime verifier
  ([772c8d1](https://github.com/seanthimons/ComptoxR/tree/772c8d1444ad12d8b5af6d0ee3ebd9db964d8441))
- add lifecycle-preserving specmill wave staging script
  ([3134232](https://github.com/seanthimons/ComptoxR/tree/3134232f48eda1311bbd8a15f5d616aa6423fa14))
- add specmill preservation inventory and removal allowlist (#326)
  ([71ca167](https://github.com/seanthimons/ComptoxR/tree/71ca1678615e8bdbaac855b91df080e17e251a54))
- adopt 89 verified wrappers from whole-client specmill pass
  ([1444ca5](https://github.com/seanthimons/ComptoxR/tree/1444ca5f7ac4c519f8a6b723c766bc7ea67c61a0))
- migrate ten additional Alerts and AMOS lookups
  ([73ffb2d](https://github.com/seanthimons/ComptoxR/tree/73ffb2d618918accbe8a4a07acdfa4228bcac68b))
- migrate a six-operation maintenance pilot to pinned specmill
  ([0cba7cd](https://github.com/seanthimons/ComptoxR/tree/0cba7cda4e9701c950ae7afedd50bb8b8fcc849c))

#### Bug fixes

- force LF in the specmill source archive so the checksum matches on
  Windows
  ([8dfc2d3](https://github.com/seanthimons/ComptoxR/tree/8dfc2d3e0a78d6dd3fd0e9807681965aacaaa5ac))
- drop volatile x-epi-health block from the saved schema (#332)
  ([c51daf9](https://github.com/seanthimons/ComptoxR/tree/c51daf9b0a42f3dc9801f0297e0d6b766d6dadeb))
- deprecate CSV and TSV response formats
  ([ca1b401](https://github.com/seanthimons/ComptoxR/tree/ca1b40129621089603e27eb92f7256a1200915a2))
- preserve assay contract and isolate WebTEST fixture responses
  ([c544320](https://github.com/seanthimons/ComptoxR/tree/c544320763cb122ff79ea647213e73bd29e31749))
- validate hooks from every parsed package function
  ([e6cf6cd](https://github.com/seanthimons/ComptoxR/tree/e6cf6cd190bc0a2350f5fbee811c90df2aeaceb4))
- use the pinned versioned specmill library in development callers
  ([7b0e526](https://github.com/seanthimons/ComptoxR/tree/7b0e5263ba2c974bb1dbd9c81cc9e44d2935b2ac))
- give the toxref data-by-study-type pages a 300 s timeout
  ([c9de4fd](https://github.com/seanthimons/ComptoxR/tree/c9de4fdb1a6fcd760ff2d7932a41fed6d2923829))
- let probe_api_function observe responses from native wrappers
  ([5556a5f](https://github.com/seanthimons/ComptoxR/tree/5556a5f0ba0ed7334fab94beff01ca16cd6429df))
- send ChET mapped requests below the schema's /chet server path (#339)
  ([e1a32e2](https://github.com/seanthimons/ComptoxR/tree/e1a32e202883ea198b0efdf1e13858edb9ba8af7))
- verify complete ChET pagination through production service routes
  (#331)
  ([c9aa874](https://github.com/seanthimons/ComptoxR/tree/c9aa874af7f790f0d3e6c52be0f8fe758f81490d))
- refresh schemas for specmill offline validation (#344)
  ([080fc7e](https://github.com/seanthimons/ComptoxR/tree/080fc7ea860a4b0a085a338b608b25b4fad0baf9))
- map retained ToxPrint contract with reviewed diagnostics (#337)
  ([d996565](https://github.com/seanthimons/ComptoxR/tree/d996565e9a8ae91e499e6c0a818cdf80173d0703))
- supply chemi query input for observed option wrappers
  ([47ca892](https://github.com/seanthimons/ComptoxR/tree/47ca892b66aa6558c7a2bef3caa4c5a8f4055a8b))
- type-aware explicit option values and runtime probes on omitted inputs
  ([f826410](https://github.com/seanthimons/ComptoxR/tree/f826410f6d546ead64e600a9a63ab6d667b8dd59))
- compare no-argument errors when screening wave candidates
  ([17d555c](https://github.com/seanthimons/ComptoxR/tree/17d555c2f39346b3775cc53be0b86508444adb11))
- replace option-bound inputs by name and reject shadowed options
  arguments
  ([a8eb738](https://github.com/seanthimons/ComptoxR/tree/a8eb73834308c1816438a2fc3f9d3fe96d2e41d2))
- empty sample inputs and skip batch probes for paginated wrappers
  ([867eba0](https://github.com/seanthimons/ComptoxR/tree/867eba04fcc393b3a41e21bab2718fa21a81fa06))
- distinct sample inputs and bounded pagination probes only when exposed
  ([ffb92f2](https://github.com/seanthimons/ComptoxR/tree/ffb92f22de7a521bbe78a05fb3c76cbcc02fbcdc))
- keep single schema file as a sequence when extending a rebuild service
  ([09b8c05](https://github.com/seanthimons/ComptoxR/tree/09b8c05f9506693ac41ac1b67486ddd58680ff05))
- restore DESCRIPTION after wave roxygen checks
  ([dccbe50](https://github.com/seanthimons/ComptoxR/tree/dccbe50758743ffd867ef0473527d5067d6e5856))
- hash only Rd files in wave documentation check
  ([18696a4](https://github.com/seanthimons/ComptoxR/tree/18696a47b60f092ce3fd0b922d74fbc548eb3150))
- compare wave documentation against a roxygen baseline
  ([01b6a1f](https://github.com/seanthimons/ComptoxR/tree/01b6a1f721b1983b488aa235b1dce2b7a385cfca))
- keep wave review configs inside the project root
  ([15d2cf0](https://github.com/seanthimons/ComptoxR/tree/15d2cf0b2181d91efec55e8419a8b9a6f816bd64))
- align schema and publication workflows with production APIs (#309)
  ([4fd720b](https://github.com/seanthimons/ComptoxR/tree/4fd720b97fb2f7f2abf131925e9270b0c11b057a))

#### Refactorings

- remove chemi_toxprint, move toxprints service to unclaimed selection
  ([bf43009](https://github.com/seanthimons/ComptoxR/tree/bf43009eb5d13a9df81712f4c1386a96b7aa573a))
- defer services preflight on prod schema, drop preflight overlays
  ([af4c0f7](https://github.com/seanthimons/ComptoxR/tree/af4c0f71caa13c918cb8a783106a86de8cf40251))
- defer CheT GET chemical_DL on prod schema, drop overlay
  ([bee83c4](https://github.com/seanthimons/ComptoxR/tree/bee83c4a587b3bc6d0003a14263dd7605fa4ef7f))
- move AMOS to prod schema, defer six defective ops, drop overlays
  ([5a809f9](https://github.com/seanthimons/ComptoxR/tree/5a809f97dc855feee35d30589789a491c4a31c5b))

#### Performance

- backport vectorized is_cas and as_cas from concert
  ([be9b8fd](https://github.com/seanthimons/ComptoxR/tree/be9b8fd463ea97a54be556fc50476723df6b6a6b))

#### Build

- pin Specmill 0.1.12 and emit shared request validators
  ([01eaccb](https://github.com/seanthimons/ComptoxR/tree/01eaccbc12c752e48869c0a97ab767910bbadb56))
- install the pinned specmill source in place of the wrapmaint toolkit
  ([4f6101a](https://github.com/seanthimons/ComptoxR/tree/4f6101abe90c23beffe1a9bfa923a4f8c1d723b5))
- re-pin specmill to v0.1.8 for data-literal rendering and adoption
  tooling
  ([304cb18](https://github.com/seanthimons/ComptoxR/tree/304cb18db15a76ccc2f3a0b70202dabee401db5d))
- re-pin specmill to v0.1.6 for manifest-owned stable wrappers
  ([ab76ba6](https://github.com/seanthimons/ComptoxR/tree/ab76ba6cdeaf2d0260a510aacef345454251bbd2))

#### Tests

- skip source-checkout tests under R CMD check
  ([45fb889](https://github.com/seanthimons/ComptoxR/tree/45fb8897e9d55cb3c7f310d793d402a27c2831bc))
- retire dormant native_services_legacy test via generator test_args
  ([bea4210](https://github.com/seanthimons/ComptoxR/tree/bea42103b45b143d4ae22d30f432f61a440e0fa1))
- repoint native\_\* fixtures at underscore schemas and drop banned
  wrappers
  ([0499401](https://github.com/seanthimons/ComptoxR/tree/0499401fee5d0941731035a32d5864bbd1c11691))
- mark ct_related/ct_similar tests hand-written so generate_tests –check
  passes
  ([040de0a](https://github.com/seanthimons/ComptoxR/tree/040de0a3ed52a93ac605c780f4051c978fffe6cd))
- verify safety RQ input contract for issue 352
  ([c224265](https://github.com/seanthimons/ComptoxR/tree/c224265ca6ea003fc92b2cd38184b806b5f8c15a))
- validate v50 migration checkpoint and record remaining holds
  ([8710d77](https://github.com/seanthimons/ComptoxR/tree/8710d770db69dca6923f85358f0926f691df23fe))
- revalidate positive AMOS batch workbook contracts
  ([b80b886](https://github.com/seanthimons/ComptoxR/tree/b80b886c3a86bf99fa262d0d9d81179997a97bf8))
- record clean full migration behavior suite
  ([bb77a33](https://github.com/seanthimons/ComptoxR/tree/bb77a330dad3189ceef7532521e471ccab869372))
- record independent held Specmill contract replays
  ([84d5c05](https://github.com/seanthimons/ComptoxR/tree/84d5c05c8ba056b40b9080d7e1096927564760ce))
- record corrected file and list review blocked by specmill 154
  ([fa93f64](https://github.com/seanthimons/ComptoxR/tree/fa93f64b5dae45e23598f0a4c11f50c8b230bf1b))
- verify final integrated fourteen-pager candidate
  ([7b4707e](https://github.com/seanthimons/ComptoxR/tree/7b4707e8c05b0d563e71975671ddcabda232a472))
- verify combined line batching warnings and failure policies
  ([b16a29f](https://github.com/seanthimons/ComptoxR/tree/b16a29fe901dc1459733318100a6848a5ebbc32e))
- mock req_perform for the paging probe so it stays offline
  ([0f6553c](https://github.com/seanthimons/ComptoxR/tree/0f6553ce38c9bec7c56085188297b7aad3666e0a))
- check specmill#101 pagination against the CTX page envelope
  ([44bbd31](https://github.com/seanthimons/ComptoxR/tree/44bbd3126ef90f723af48b47532870ff5432725e))
- add acceptance checks for specmill#100-#102
  ([4d1fd4d](https://github.com/seanthimons/ComptoxR/tree/4d1fd4da42deb7d76cc406d8bab18697e23e4859))
- record byte-identical ToxPrint wave verification (#337)
  ([551e3ee](https://github.com/seanthimons/ComptoxR/tree/551e3ee58d1560c8dc83cd3d0ef96ba82bbd14f8))
- retain prediction and classifier contracts, exclude related scraper
  (#337)
  ([cef28d1](https://github.com/seanthimons/ComptoxR/tree/cef28d1d5caeb87c521fa07713aa00dfde8df165))
- map retained direct transformations and record ToxPrint blocker (#337)
  ([3ddbe3f](https://github.com/seanthimons/ComptoxR/tree/3ddbe3f3df100c22cf51c91ba7e66a71e66f4e05))
- verify specmill pilot compatibility and document rollback
  ([62cb6b7](https://github.com/seanthimons/ComptoxR/tree/62cb6b77eec563e48e912f0d3ca2ce54cffc6f06))

#### CI

- install specmill's R dependencies in coverage, pipeline and CRAN
  readiness workflows
  ([7f0f355](https://github.com/seanthimons/ComptoxR/tree/7f0f355ebec57f8bfa3cf2147a4d75e3193bfd1b))
- install Quick Tests dependencies with setup-r-dependencies
  ([17a7f15](https://github.com/seanthimons/ComptoxR/tree/17a7f157ae140685e500f8df44cc73d3c8d9e2bc))
- load the package before running Quick Tests
  ([86cbcdc](https://github.com/seanthimons/ComptoxR/tree/86cbcdca1c6887fce380dba6eed4f31267a362bd))
- pin Air 0.11.0 in every workflow to match specmill.yml
  ([bb6ff02](https://github.com/seanthimons/ComptoxR/tree/bb6ff02f13d4d7e526f05ad0535d0fe0966e8585))
- commit manifest and apis from schema updates, drop stub-era PR body
  ([a36c0ee](https://github.com/seanthimons/ComptoxR/tree/a36c0eeb94954cdd170d9aebb4890a0651e2aa2d))
- gate native Specmill behavior and public artifacts
  ([a7986f9](https://github.com/seanthimons/ComptoxR/tree/a7986f989d8eb247ecdc2489e0cf5d1eb390bf0f))
- defer package checks while pull requests are drafts
  ([e5995b6](https://github.com/seanthimons/ComptoxR/tree/e5995b6ca1cfb9e978db5c7f0a0f8d2dd49c19cc))
- install Specmill validation dependencies and record checksum scan
  exceptions
  ([4576094](https://github.com/seanthimons/ComptoxR/tree/45760949c25c915834fc20f76fb764f23a1abc15))
- verify specmill migration freshness and fixed contracts
  ([418128b](https://github.com/seanthimons/ComptoxR/tree/418128bd81573adadbbe59b520a5e68106fe581a))

#### Docs

- update NEWS.md for v4.0.0 \[skip ci\]
  ([bff04f5](https://github.com/seanthimons/ComptoxR/tree/bff04f585268e536b13ccce314a490f7b1d8ce33))
- keep hand-written NEWS across releases, add 4.0 migration article
  ([62773ff](https://github.com/seanthimons/ComptoxR/tree/62773ff722e2797da2fa8bd159e9a0c78c14487c))
- add 'Building ComptoxR from schemas' maintainer article
  ([77b68b7](https://github.com/seanthimons/ComptoxR/tree/77b68b745bfb3f6cf2b895bf1b60ca458a4ced00))
- record unresolved schema contracts and remaining legacy generator
  (#328)
  ([36d388c](https://github.com/seanthimons/ComptoxR/tree/36d388c95089305c71219d99c967903fe2d92218))
- fix stale pubchem report, skip message and chemical_DL deferral reason
  ([5c3669d](https://github.com/seanthimons/ComptoxR/tree/5c3669d9694947ab48252ce2b74bdeb412472b60))
- track remaining migration contract groups in dedicated issues
  ([a52e4b2](https://github.com/seanthimons/ComptoxR/tree/a52e4b243b16190e8ecdacc4b57fa6783828ee49))
- record v51 migration checkpoint comment
  ([9d89f78](https://github.com/seanthimons/ComptoxR/tree/9d89f78b62da822d94ac20f5c99cbcbd3d447085))
- preserve deferred diagnostic logs as compressed evidence
  ([8dd6e51](https://github.com/seanthimons/ComptoxR/tree/8dd6e513d54bd4d54278874dee4063ab87e5f846))
- defer AMOS workbook migration for specialized behavior review
  ([cfbf970](https://github.com/seanthimons/ComptoxR/tree/cfbf9706384d64ab6e73f9519c61056daa765517))
- record newly evidenced AMOS batch candidate
  ([78b82de](https://github.com/seanthimons/ComptoxR/tree/78b82deae4b1fa0dddcf3dfd097cf2a1f834071f))
- plan upstream schema mirroring
  ([83a96ec](https://github.com/seanthimons/ComptoxR/tree/83a96ec7aebba3d8d29e9e0c683a3a48a06713c0))
- file Specmill gaps upstream without asking first
  ([4aebcfd](https://github.com/seanthimons/ComptoxR/tree/4aebcfdcfb97dfc3226830f2b216b79cb561dcf2))
- give the toxval by-category example a valid category
  ([07f7c2b](https://github.com/seanthimons/ComptoxR/tree/07f7c2be93daa319d2f7a5479a6f7ec21dfdabc7))
- record Specmill issue closeout and retained maintenance policies
  ([fc8360f](https://github.com/seanthimons/ComptoxR/tree/fc8360fce6b96250c75a956db1ca3a3caaeec8e6))
- record specmill 0.1.8 re-pin, vector-examples wave and 212-file
  rebuild rehearsal
  ([912eae8](https://github.com/seanthimons/ComptoxR/tree/912eae89bbaa63952e303c4b0fe8277814e152c8))
- disposition ledger after vector-examples adoption
  ([ee7a80c](https://github.com/seanthimons/ComptoxR/tree/ee7a80c6b7144d1f5d26ed25750b4d5e17862df8))
- refresh preservation inventory after vector-examples adoption
  ([ce70261](https://github.com/seanthimons/ComptoxR/tree/ce7026122b5d9b6d1fe8dd0b9fdf46a9c74fc26b))
- record screening before vector-examples adoption at specmill 0.1.8
  ([151ad6c](https://github.com/seanthimons/ComptoxR/tree/151ad6c68219a3bddcc49a9c3e98f2cd07f58465))
- link client defect issues
  ([4ccba11](https://github.com/seanthimons/ComptoxR/tree/4ccba110b1b6f7a3254684bd117af75f37e7346b))
- restore full rebuild rehearsal section
  ([04fc7c5](https://github.com/seanthimons/ComptoxR/tree/04fc7c5f0a8fa5afde95b738fb9d2b6329f913d6))
- correct hook blocker analysis and link specmill issues
  ([b84bf40](https://github.com/seanthimons/ComptoxR/tree/b84bf407577c186f6486c85429c6f85c2a2e64c5))
- record v0.1.6 waves, defects, dispositions and full rebuild rehearsal
  ([99fb506](https://github.com/seanthimons/ComptoxR/tree/99fb50644b7be5fcd608461d9d841eaf12fe9ae0))
- disposition ledger for #310-#314 after options-batch
  ([a542bb4](https://github.com/seanthimons/ComptoxR/tree/a542bb405b9bf025fcbadee4ae0800a23f3305a4))
- record screening with vector examples
  ([be54be2](https://github.com/seanthimons/ComptoxR/tree/be54be23990a2a64e2d57d0abc15650b025386ca))
- record screening after options-batch adoption
  ([a503da3](https://github.com/seanthimons/ComptoxR/tree/a503da3a98891d725afc0849c8908db3e0c71088))
- refresh preservation inventory after options-batch adoption
  ([ec28687](https://github.com/seanthimons/ComptoxR/tree/ec28687bf865299fede84821c33c7dd8d0ee695d))
- record screening before options-batch adoption
  ([013ad1b](https://github.com/seanthimons/ComptoxR/tree/013ad1b4666019da9b951526a09789bde6a60566))
- record screening after stable-batch adoption
  ([ad219d0](https://github.com/seanthimons/ComptoxR/tree/ad219d0bb485c57b26b55f78449635c9e08fcf81))
- record screening after hazard-pilot adoption
  ([3e3f222](https://github.com/seanthimons/ComptoxR/tree/3e3f2227121df3580b56e5145f31edcf33754795))
- record lifecycle-aware screening of 246 unmapped wrappers
  ([e9e723f](https://github.com/seanthimons/ComptoxR/tree/e9e723f0aa4c714ae8dc9ff68e5af0835a544a87))
- record preservation inventory and 101-wrapper rebuild rehearsal (#326,
  #327)
  ([9e31b76](https://github.com/seanthimons/ComptoxR/tree/9e31b76610a2357bd9ec582335519369f1161dbd))
- track specmill migration review categories in GitHub issues
  ([b67790c](https://github.com/seanthimons/ComptoxR/tree/b67790cdb93993bd5226755fdc35e77124d8ab8b))
- record whole-client migration results and remaining work
  ([6e7b02a](https://github.com/seanthimons/ComptoxR/tree/6e7b02a37428b3842269598d40e95d9cbb9a1cc5))
- audit all production schemas and explain migration results
  ([697f15c](https://github.com/seanthimons/ComptoxR/tree/697f15c9ecd009abfac3cb0957af9cf795d65279))
- record completed migration releases and verification (#308)
  ([8bda3d6](https://github.com/seanthimons/ComptoxR/tree/8bda3d623a2b926269bc7eee7772c6040956c3ba))

#### Other changes

- bump version to 4.0.0 \[skip ci\]
  ([b63f244](https://github.com/seanthimons/ComptoxR/tree/b63f24437e8c1f7e6e4d200cdc996f47bab7c829))
- drop staging-era build scripts and dev triggers; fix lifecycle docs
  ([05d692d](https://github.com/seanthimons/ComptoxR/tree/05d692dfc51944a8c3e3c73aefd6f30ba7f6dd88))
- refresh manifest input hash for R/util_cas.R
  ([1879011](https://github.com/seanthimons/ComptoxR/tree/18790110a1d336296a22ad0ecb56cceaf6e10ba4))
- remove .planning and stale root planning/handoff docs
  ([83beb37](https://github.com/seanthimons/ComptoxR/tree/83beb37a1abc4f5f11e25961b4bc3e069e886e86))
- refresh manifest hash for hooks_descriptors.R
  ([bca5148](https://github.com/seanthimons/ComptoxR/tree/bca51486b58a14536b7c18cc64113155b9a3856d))
- pin 0.1.59, exclude pubchem from coverage, refresh badges
  ([ec6e678](https://github.com/seanthimons/ComptoxR/tree/ec6e678c289c79c653fba5d4e13314e341d60bb8))
- clean dev/ down to maintainer-facing scripts, fix cran-readiness smoke
  tests
  ([8cf345b](https://github.com/seanthimons/ComptoxR/tree/8cf345b3c76ee3b4f991cf0d4329a2a28ca8b81d))
- pin 0.1.57
  ([0b2a274](https://github.com/seanthimons/ComptoxR/tree/0b2a2740ce7209dbe4d7b93edcc73f8f8bd6e53e))
- refresh manifest input hash for ct_related
  ([5ac34e7](https://github.com/seanthimons/ComptoxR/tree/5ac34e7360b33aa73443c24fc33b214c810db836))
- opt resolver and stdizer into unclaimed selection
  ([1383a45](https://github.com/seanthimons/ComptoxR/tree/1383a450eca1fbe84fc5182dbf1006f5cc14aebf))
- adopt 0.1.56, add –prune, drop stale ownership records
  ([08cd96d](https://github.com/seanthimons/ComptoxR/tree/08cd96db8c9975183bdf55baacae02c43f38e9af))
- adopt 0.1.55, drop stdizer overlays, defer resolver getsimilaritylist
  ([9e5a297](https://github.com/seanthimons/ComptoxR/tree/9e5a297a36bced828c9153fa779095fe45a8049b))
- adopt 0.1.54 and opt chet and services out of include lists
  ([0f54d16](https://github.com/seanthimons/ComptoxR/tree/0f54d1614bcca84e9ec331add3ad6e46541913bc))
- adopt released 0.1.52
  ([bd7149b](https://github.com/seanthimons/ComptoxR/tree/bd7149bb5179ce73d4fdd66f1fe641402d32f8c1))
- refresh adoption provenance
  ([a812abf](https://github.com/seanthimons/ComptoxR/tree/a812abfb54b80a86048f6b78f077ae85103d1431))
- pin specmill v0.1.37 and retire reviewed ownership
  ([beffc07](https://github.com/seanthimons/ComptoxR/tree/beffc072d035bcb241cce397671c3082af8ceaeb))
- pin specmill v0.1.33 and verify final batch policies
  ([e500d1c](https://github.com/seanthimons/ComptoxR/tree/e500d1c4443a4b02a591c071001049303469dd1c))
- pin released line runtime and retain bulk failure-policy hold
  ([c5e58ec](https://github.com/seanthimons/ComptoxR/tree/c5e58ecfd87256047105091da9bafbd11a55ccb7))
- regenerate validators with released Specmill whitespace fix
  ([f7cf844](https://github.com/seanthimons/ComptoxR/tree/f7cf84465e89f5d62da795de0c6774d086064298))
- send Specmill gaps upstream and compute coverage with Specmill
  ([8fa2fb2](https://github.com/seanthimons/ComptoxR/tree/8fa2fb2d146c618030abcae6836c94e8626aa168))
- refresh rebuild inventory after stable-batch wave
  ([840e9ee](https://github.com/seanthimons/ComptoxR/tree/840e9ee2b9dbf3a2456272327bb5311463464685))
- refresh rebuild inventory after hazard-pilot wave
  ([8842f71](https://github.com/seanthimons/ComptoxR/tree/8842f71c15609c4717843d519cdc8c1e4408009e))

Full set of changes:
[`v3.0.0...v4.0.0`](https://github.com/seanthimons/ComptoxR/compare/v3.0.0...v4.0.0)

## v3.0.0 (2026-09-08)

#### Breaking changes

- restrict public APIs to production and extract development tooling
  (#307)
  ([35e0d0c](https://github.com/seanthimons/ComptoxR/tree/35e0d0c952429a9bf2ae24ff9097e5df985ccd85))

#### Docs

- update NEWS.md for v3.0.0 \[skip ci\]
  ([e2de0aa](https://github.com/seanthimons/ComptoxR/tree/e2de0aa9a39380990bbda446838bf888448469ac))

#### Other changes

- bump version to 3.0.0 \[skip ci\]
  ([cf323b7](https://github.com/seanthimons/ComptoxR/tree/cf323b75e9a93d2d995461476395b96ed0c6a168))

Full set of changes:
[`v2.0.0...v3.0.0`](https://github.com/seanthimons/ComptoxR/compare/v2.0.0...v3.0.0)

## v2.0.0 (2026-09-08)

#### Breaking changes

- transfer lifestage mapping and publish source-only databases
  ([1f61423](https://github.com/seanthimons/ComptoxR/tree/1f61423b4469ff7de39bb6f9459d33d8806f771b))

#### CI

- publish live test coverage badge
  ([8f055b8](https://github.com/seanthimons/ComptoxR/tree/8f055b8ad143a4db8d6faead254c5e19fbd04671))

#### Docs

- update NEWS.md for v2.0.0 \[skip ci\]
  ([b55949c](https://github.com/seanthimons/ComptoxR/tree/b55949c3036a7fae0b6b869f3581ce205c39c7ff))

#### Other changes

- bump version to 2.0.0 \[skip ci\]
  ([9e0281f](https://github.com/seanthimons/ComptoxR/tree/9e0281fbf411bc1b2a86b2f47996ec349b588d7c))

Full set of changes:
[`v1.7.1...v2.0.0`](https://github.com/seanthimons/ComptoxR/compare/v1.7.1...v2.0.0)

## v1.7.1 (2026-08-28)

#### Bug fixes

- escape bare brackets in generated docs
  ([ffc7c5a](https://github.com/seanthimons/ComptoxR/tree/ffc7c5a1cfcaf6bfb6d9e0952b748a239726693f))
- preserve generated wrapper contracts
  ([8ec018a](https://github.com/seanthimons/ComptoxR/tree/8ec018a09cb3b6e57d66aeb815f4cb08b947cfae))
- rebuild wrappers from current API schemas
  ([ca27c1b](https://github.com/seanthimons/ComptoxR/tree/ca27c1b2f96877c74fd4ee2e0ef8f2a0d59d1213))

#### Tests

- support native WebTEST identifier type
  ([caae01d](https://github.com/seanthimons/ComptoxR/tree/caae01d00ad512befd34d1d172da293df3ab8e80))

#### Docs

- update NEWS.md for v1.7.1 \[skip ci\]
  ([b196409](https://github.com/seanthimons/ComptoxR/tree/b196409273c7b7af7c90b21a9a0fa9671bfccf52))

#### Other changes

- bump version to 1.7.1 \[skip ci\]
  ([7faf85f](https://github.com/seanthimons/ComptoxR/tree/7faf85f38652cdf145f0007e9724783e131191af))
- update API schemas, generate function stubs and tests
  ([1fd69f6](https://github.com/seanthimons/ComptoxR/tree/1fd69f67bf6d7d786d6ca9e9fb4c314170d4bedf))
- start 1.7.0 development
  ([f3a2d97](https://github.com/seanthimons/ComptoxR/tree/f3a2d975440977dac62ed6778ce29591f16b5e7c))
- synchronize v1.7.0 release
  ([62b5121](https://github.com/seanthimons/ComptoxR/tree/62b5121374ba982588029fb059ed31a01f861828))

Full set of changes:
[`v1.7.0...v1.7.1`](https://github.com/seanthimons/ComptoxR/compare/v1.7.0...v1.7.1)

## v1.7.0 (2026-08-27)

#### New features

- persist verbose mode with package option
  ([6990027](https://github.com/seanthimons/ComptoxR/tree/6990027846b09046c81ca287a4131ee3c13b2d50))
- ping four CTX domains for health and defer hook config load
  (#feat/ctx-health-endpoints)
  ([f148ae5](https://github.com/seanthimons/ComptoxR/tree/f148ae5273711bf8e81be12f4cb4b230da2316c2))
- ping four CTX domains for health and defer hook config load
  ([02f6c5e](https://github.com/seanthimons/ComptoxR/tree/02f6c5eab1a20c87a99826b464e6256c91c6c731))
- ingest EPI Suite schema into stub-generation pipeline
  ([4480d85](https://github.com/seanthimons/ComptoxR/tree/4480d8563a5d83fe6a3e9f959e9cce3995cde4f2))

#### Bug fixes

- remove duplicate articles navigation
  ([ac88ae7](https://github.com/seanthimons/ComptoxR/tree/ac88ae76d03c878362d01a6f2cfbe89dd9c77460))
- keep untested staging wrappers internal
  ([ba391f1](https://github.com/seanthimons/ComptoxR/tree/ba391f1c87fee4717e8f872c849f6097e364a019))
- synchronize generated function documentation
  ([80c7fb2](https://github.com/seanthimons/ComptoxR/tree/80c7fb2623a4c3dd1077ccec42569418ad7bc14a))
- skip maintainer tests in source packages
  ([131869b](https://github.com/seanthimons/ComptoxR/tree/131869bc2093f96c36e79ef8c7b1489cbb7a306b))
- normalize equivalent schema contracts
  ([2fe4c06](https://github.com/seanthimons/ComptoxR/tree/2fe4c06c6cbff7c4a281cb6181aa66ec6f6caa33))
- extend DuckDB release download timeout
  ([bbaa805](https://github.com/seanthimons/ComptoxR/tree/bbaa8059267bfc9f71bd80df4ea79efbe595bac9))
- skip free-form request bodies
  ([f44c99b](https://github.com/seanthimons/ComptoxR/tree/f44c99b2aae7813921647fb152d01de8da6bbb75))
- generate oneof request wrappers
  ([4a519b5](https://github.com/seanthimons/ComptoxR/tree/4a519b5ec91308731ecee6898c933869b29e857e))
- detect missing wrappers by operation
  ([2f6f6cf](https://github.com/seanthimons/ComptoxR/tree/2f6f6cf3ea26f87c3ba52b1ebc6a4a750c184cf9))
- merge AMOS pagination rebuild
  ([84556ac](https://github.com/seanthimons/ComptoxR/tree/84556ac421427aba66b69f16092c8b0adfac02cb))
- restore endpoint filtering in experimental remover
  ([534d8ab](https://github.com/seanthimons/ComptoxR/tree/534d8abacd237efb60440b112874d08543996178))
- rebuild cheminformatics wrappers across schema stages
  ([22f5159](https://github.com/seanthimons/ComptoxR/tree/22f51597efab72add3c4ae13637ae82101cb50d8))
- report successful EPI Suite downloads
  ([048ab95](https://github.com/seanthimons/ComptoxR/tree/048ab9560b71b74a7d7be50378c7da5ecde65d5e))
- preserve EPI Suite numeric precision
  ([ea03480](https://github.com/seanthimons/ComptoxR/tree/ea03480ca3a653a2aafee41fa5475e0fa97b5e89))
- refresh EPI Suite schema in scheduled checks
  ([fef5d9f](https://github.com/seanthimons/ComptoxR/tree/fef5d9f7ba5a6a4e4afb5d6bf84b99a59fb62ab9))

#### CI

- link macOS coverage libraries
  ([dc7be08](https://github.com/seanthimons/ComptoxR/tree/dc7be084228b8e6c96db2222601356c474d8d00c))
- install macOS coverage libraries
  ([18c4502](https://github.com/seanthimons/ComptoxR/tree/18c45020970f99a06e4209ae4f5217909ec3c402))
- install coverage test dependencies
  ([29bb0f2](https://github.com/seanthimons/ComptoxR/tree/29bb0f2232350a5d57a2943903be30a3ba1318fd))
- skip package tests for documentation changes
  ([650c05d](https://github.com/seanthimons/ComptoxR/tree/650c05d5dd14a8bc5efe28aef61f6193ae1f7f8d))
- publish integration rolling binaries
  ([647fd6f](https://github.com/seanthimons/ComptoxR/tree/647fd6f5a559e5aff5c2283c4ced29975720271c))
- surface EPI Suite coverage in schema-check PR body
  ([c7e5132](https://github.com/seanthimons/ComptoxR/tree/c7e5132c52a58b86962c26c83ffcbfa14d61f5ce))

#### Docs

- update NEWS.md for v1.7.0 \[skip ci\]
  ([9a79d48](https://github.com/seanthimons/ComptoxR/tree/9a79d48ce88af1e2ea9da6dda571a1e7db6709fa))
- add task-oriented evidence workflow articles
  ([2d3fb08](https://github.com/seanthimons/ComptoxR/tree/2d3fb08052b9ac27ee9f0343e89200dbce0f5926))
- order articles and clarify bulk search
  ([dc1a209](https://github.com/seanthimons/ComptoxR/tree/dc1a209894d8371ff1f16e983b5b7eb5aa470af5))
- add package site documentation
  ([fee4449](https://github.com/seanthimons/ComptoxR/tree/fee4449269de000eaef499f9419874e98cabac7c))
- add README and package site documentation
  ([35977d0](https://github.com/seanthimons/ComptoxR/tree/35977d0af386dcda62ac92cc5d0cca92f16ce758))
- document Cheminformatics API research
  ([5d824a2](https://github.com/seanthimons/ComptoxR/tree/5d824a20d8ba3f5a1b6e1d324f4544606d44f3cf))
- add ECOTOX lifestage reseed plan
  ([80ae932](https://github.com/seanthimons/ComptoxR/tree/80ae932508a196387287e8eb3c1f51fca67a4fc9))

#### Other changes

- bump version to 1.7.0 \[skip ci\]
  ([efc6b02](https://github.com/seanthimons/ComptoxR/tree/efc6b02727fc43b64483afa537fc3ad50d648f39))
- regenerate experimental wrappers
  ([2145568](https://github.com/seanthimons/ComptoxR/tree/2145568d173a5c210fde878fc072018b767ee5a4))
- update API schemas, generate function stubs and tests
  ([aebc28d](https://github.com/seanthimons/ComptoxR/tree/aebc28d7648588aaac311b758b026c0555c9641f))
- sync main into integration
  ([bbf94b8](https://github.com/seanthimons/ComptoxR/tree/bbf94b8c07b071286877fd41153d22257e7e961d))
- updated documenation generation
  ([580c274](https://github.com/seanthimons/ComptoxR/tree/580c2746111a3f4bc7cf34861df9f7c54fb66f51))
- update API schemas, generate function stubs and tests
  ([f9112f8](https://github.com/seanthimons/ComptoxR/tree/f9112f8e47f96824fea9f45ad4c751729abd70e5))

Full set of changes:
[`v1.6.0...v1.7.0`](https://github.com/seanthimons/ComptoxR/compare/v1.6.0...v1.7.0)

## v1.6.0 (2026-08-07)

#### Breaking changes

- replace cluster helpers with similarity map hooks
  ([7401a9a](https://github.com/seanthimons/ComptoxR/tree/7401a9a8ea3005e2617bea892267701d421039e2))

#### New features

- remove harvest resolver wrappers
  ([939a654](https://github.com/seanthimons/ComptoxR/tree/939a6546bcf99fb397acdce7575175b5a9793fc7))
- expand cheminformatics search support
  ([aae62ff](https://github.com/seanthimons/ComptoxR/tree/aae62ff61f3569e4bedbb93616c21ef3dced3a00))
- add cross-server API function probe
  ([3d892e5](https://github.com/seanthimons/ComptoxR/tree/3d892e516108abe5d3f08eef57d509533cb1f8ad))
- stamp @apiStage stage on wrappers, wire non-prod server-swap, filter
  public build
  ([bbf7ce3](https://github.com/seanthimons/ComptoxR/tree/bbf7ce3cbba6ea876a90158cfeafac736971a219))
- add @apiStage provenance tag and non-prod server-swap wiring
  ([e616832](https://github.com/seanthimons/ComptoxR/tree/e616832e04e8724931abbbcf102fd0d5d23972d2))

#### Bug fixes

- integrate hooks-webtest release-blocker fix (#272)
  ([525c339](https://github.com/seanthimons/ComptoxR/tree/525c3399a25a62dc4fe00308e0990f7e57b3de42))
- read loaded function body instead of package source in hooks-webtest
  (#272)
  ([f5adb04](https://github.com/seanthimons/ComptoxR/tree/f5adb048bbe8c388ee8f474315cd2f8fe6f08fe1))
- repair chemi_amos Rd cross-reference and refresh generated contract
  tests
  ([9768806](https://github.com/seanthimons/ComptoxR/tree/9768806befdb41bd428f73d97563afb60e200b08))
- reseed patch for ecotox_ascii_06_11_2026
  ([4fcc8f2](https://github.com/seanthimons/ComptoxR/tree/4fcc8f20bebda5e5a3200b9677ef12dcbe387387))
- merge descriptor wrapper contracts
  ([ef675a8](https://github.com/seanthimons/ComptoxR/tree/ef675a8a0011bd1ca054457f7b3bd17fe0490ff0))
- normalize JSON prediction rows
  ([82a6177](https://github.com/seanthimons/ComptoxR/tree/82a617758a7a8581692df20c8538640067f8b7bc))
- make schema diff counting robust to empty/error results
  ([da505e3](https://github.com/seanthimons/ComptoxR/tree/da505e342c55eda3344ac1b9e92908ce46950108))
- support non-mutating URL lookup
  ([906ff52](https://github.com/seanthimons/ComptoxR/tree/906ff52824f9c9b170c3053b76d2e3866d310c0e))
- restore generic hook workflow
  ([ac3f315](https://github.com/seanthimons/ComptoxR/tree/ac3f3150f34b424a15b701d229132eadff23e18c))
- restore generic prediction workflow
  ([c4ec7bd](https://github.com/seanthimons/ComptoxR/tree/c4ec7bdf9bdcd113fb4de8ee5c10bbc3150a31a3))
- repair descriptor and WebTEST wrapper contracts
  ([6881479](https://github.com/seanthimons/ComptoxR/tree/6881479d3bff64604d612b49eb0658624f4e87f6))

#### Refactorings

- operation-level API coverage via shared stub specs
  ([d986165](https://github.com/seanthimons/ComptoxR/tree/d9861659354fcc6c233568488afd7f433522122d))

#### Performance

- index response row mapping
  ([3624b5b](https://github.com/seanthimons/ComptoxR/tree/3624b5b09e1f5b07f26b4629fba1a6665fa2cf8f))

#### Tests

- require bespoke wrapper contract suites
  ([8d917a5](https://github.com/seanthimons/ComptoxR/tree/8d917a5c251f5c76fcc7be116baeaad18db4bbea))

#### CI

- build full and stable package artifacts
  ([73a28b5](https://github.com/seanthimons/ComptoxR/tree/73a28b59f38adc26ac6cbded0301010c84b04015))
- add weekly API compatibility probe
  ([576e8e5](https://github.com/seanthimons/ComptoxR/tree/576e8e59a9f798ef01fa1ad274ec024cf699d348))

#### Docs

- update NEWS.md for v1.6.0 \[skip ci\]
  ([075a231](https://github.com/seanthimons/ComptoxR/tree/075a231e19617319791b5de0e5575bee8b6d8bad))
- document development lifecycle and CI/release workflows
  ([a55c702](https://github.com/seanthimons/ComptoxR/tree/a55c702bffdeb33ab115633fe3325197859080ad))

#### Other changes

- bump version to 1.6.0 \[skip ci\]
  ([e6f93e6](https://github.com/seanthimons/ComptoxR/tree/e6f93e61a01dcc04e85d62bbc5cf317fd22ad997))
- sync main v1.5.1 release into integration
  ([64dc38a](https://github.com/seanthimons/ComptoxR/tree/64dc38abeb78c8a41f8add7ff5a98a9cd8708d0d))
- remove stray regen artifact
  ([e031ddf](https://github.com/seanthimons/ComptoxR/tree/e031ddf08f6ee184082c71849e3a163927019139))
- add bespoke wrapper inventory tool
  ([df30b40](https://github.com/seanthimons/ComptoxR/tree/df30b404749241330c87edea96d8bbfbc9cc1bd2))
- merge remote integration updates
  ([1d5b182](https://github.com/seanthimons/ComptoxR/tree/1d5b18244d1748f0391aeb57a3a9aa67940365c5))
- update API schemas, generate function stubs and tests
  ([107d36a](https://github.com/seanthimons/ComptoxR/tree/107d36a1af5a50021242acc27ab4cbe1de858c2e))

Full set of changes:
[`v1.5.1...v1.6.0`](https://github.com/seanthimons/ComptoxR/compare/v1.5.1...v1.6.0)

## v1.5.1 (2026-07-13)

#### New features

- add hook-based wrapper customizations
  ([916508c](https://github.com/seanthimons/ComptoxR/tree/916508c103f3f3d4dee1189a7fedc5a44024147d))
- show progress for database release downloads
  ([c41a5c1](https://github.com/seanthimons/ComptoxR/tree/c41a5c173d77df000cdb8adfaa233144a4ee26aa))
- add rolling database publish pipeline
  ([64c4cf4](https://github.com/seanthimons/ComptoxR/tree/64c4cf4452fa7766a0593cf3b8703452d847c38b))

#### Bug fixes

- check for empty render result before running spec post hook
  ([b15291f](https://github.com/seanthimons/ComptoxR/tree/b15291f39fd40930e8b439e5195cc2c930e17a74))
- remove dead sysdata regeneration step from schema check
  ([b44ec11](https://github.com/seanthimons/ComptoxR/tree/b44ec111c72ac9ef6baa53de21c73da945d4af5c))
- read ECOTOX version date from \_metadata in health checks
  ([32dccc8](https://github.com/seanthimons/ComptoxR/tree/32dccc8b7a65285ed3e8631f2fd979c94be014de))
- harden server helpers, db workflows, and ecotox endpoint filter
  ([df07be3](https://github.com/seanthimons/ComptoxR/tree/df07be36798ff83563b584553a09913c251ec1a5))
- stabilize hazard tidy field types
  ([e4729dc](https://github.com/seanthimons/ComptoxR/tree/e4729dc9398238808eff6c49238268ab2b5e2bfa))
- restore ct_related legacy response parsing
  ([5576b5e](https://github.com/seanthimons/ComptoxR/tree/5576b5ee38d86a45f2af102775c72728c68c9873))
- allow maintainer seed reuse for asset builds
  ([84da58f](https://github.com/seanthimons/ComptoxR/tree/84da58f10d51bf1549e1945ab522c47981708f55))
- stabilize release asset workflows
  ([ac329b7](https://github.com/seanthimons/ComptoxR/tree/ac329b7b8d144ee7133b4f0fc880cdfd97f3a75e))
- repair v1.5.0 NEWS publishing
  ([caed38d](https://github.com/seanthimons/ComptoxR/tree/caed38db152a03cf6e079141fd51eb30580a16fd))

#### Tests

- unblock CRAN readiness gate (exclude untestable toxval_diag_freshness,
  correct stale ct_related/chemi_resolver tests)
  ([d074521](https://github.com/seanthimons/ComptoxR/tree/d074521077fdc57ba0566618110aa2eec670cb79))
- regenerate stale ct_related generated test for server param
  ([df991b7](https://github.com/seanthimons/ComptoxR/tree/df991b7e234724eab690d745fb194c2ef68fa42c))
- add sitrep, local-db policy, and generic_request edge-case coverage
  (#232, #227, #231)
  ([85b19ac](https://github.com/seanthimons/ComptoxR/tree/85b19acb5409c248d1249c0e3a54cdfb4db3bf08))

#### CI

- separate package build and publishing workflows
  ([f018714](https://github.com/seanthimons/ComptoxR/tree/f0187147757edb9aadb0242bfd305543c80112da))
- separate package build and publishing workflows
  ([25d02f1](https://github.com/seanthimons/ComptoxR/tree/25d02f11f56de541313d1bd586290cc807cae7c0))
- bump the actions group with 7 updates (#255)
  ([2ed9bd2](https://github.com/seanthimons/ComptoxR/tree/2ed9bd2b4ab328ff541f5c48a663cc8d927daebb))
- bump the actions group with 7 updates
  ([32e9db8](https://github.com/seanthimons/ComptoxR/tree/32e9db82beba6750e61a98d4afba98125669404e))
- align GitHub Actions across R package repos (#254)
  ([e08f783](https://github.com/seanthimons/ComptoxR/tree/e08f783663fdf1c5d9689e0b90fd82dc7ff7d685))
- run CRAN readiness tests sequentially with a 30-min timeout (#253)
  ([0d87e7f](https://github.com/seanthimons/ComptoxR/tree/0d87e7feb99330d2f35473a5fc1971ecd801bfd8))
- remove dead sysdata regeneration step from schema check
  ([baabbf5](https://github.com/seanthimons/ComptoxR/tree/baabbf50f8a0047bba179d66f99efedcb935dcf2))

#### Docs

- update NEWS.md for v1.5.1 \[skip ci\]
  ([fb1ea73](https://github.com/seanthimons/ComptoxR/tree/fb1ea73a2520fd57dda123475d030268113477e7))

#### Other changes

- bump version to 1.5.1 \[skip ci\]
  ([c40d3b0](https://github.com/seanthimons/ComptoxR/tree/c40d3b0feb7b72de48ee36da1abf0d2f02af02d5))
- update API schemas, generate function stubs and tests
  ([15cd572](https://github.com/seanthimons/ComptoxR/tree/15cd5723499763a1e6f1bd4d2a64189d289be588))
- exclude CHET curation endpoints and non-GET/POST methods from stub
  generation
  ([0f1dddc](https://github.com/seanthimons/ComptoxR/tree/0f1dddcf33089fb31e3f8809813fccb1bf3734f1))
- Update NEWS.md
  ([2587ed5](https://github.com/seanthimons/ComptoxR/tree/2587ed5455f2a751e07d739e8e54f5fe6a765c5a))
- Update NEWS.md
  ([3de0a3a](https://github.com/seanthimons/ComptoxR/tree/3de0a3a8654e5a71b267b9863a8f931479177e15))
- Update NEWS.md
  ([da14226](https://github.com/seanthimons/ComptoxR/tree/da142267e424dfa36f96251a748698b626cc3ccd))
- Update NEWS.md
  ([d43ce71](https://github.com/seanthimons/ComptoxR/tree/d43ce71670932150bbfed6da65902e316d224061))
- Update NEWS.md
  ([7c8e90c](https://github.com/seanthimons/ComptoxR/tree/7c8e90c397e4edce27bd41c0600e50210f7d7013))
- Update NEWS.md
  ([636ac7a](https://github.com/seanthimons/ComptoxR/tree/636ac7a6640ce0766abe47a9f3bad732e7d37d9e))
- rebuild pt dataset
  ([00a28e9](https://github.com/seanthimons/ComptoxR/tree/00a28e91874dd0a9639aadf4170d9580be01d05e))

Full set of changes:
[`v1.5.0...v1.5.1`](https://github.com/seanthimons/ComptoxR/compare/v1.5.0...v1.5.1)

## v1.5.0 (2026-07-02)

#### Breaking changes

- relocate CAS/unicode/formula/mixture primitives to concert
  ([b700c38](https://github.com/seanthimons/ComptoxR/tree/b700c38ef6653cda92be34f041949e8f85b57c10))
- migrate from httr to httr2 across all API functions
  ([6d96532](https://github.com/seanthimons/ComptoxR/tree/6d9653248790fa8e50b0345e8b2585f699b71e03))

#### New features

- add CTS functions, new cassettes, and infrastructure updates
  ([91b2baa](https://github.com/seanthimons/ComptoxR/tree/91b2baa22a38cd96b9eab4fa26ca6cb1c7f2b455))
- implement GenRA read-across prediction workflow
  ([32597d7](https://github.com/seanthimons/ComptoxR/tree/32597d70f2b4c9f911a247f9f538713ae8f5371e))
- rename tox\_\* functions to toxval\_\* and add ToxValDB integration
  ([628636d](https://github.com/seanthimons/ComptoxR/tree/628636dd2aedd4b18031f382110f4fc3a85f8927))
- add GitHub Release download, harden build pipeline, add diagnostics
  ([9740cba](https://github.com/seanthimons/ComptoxR/tree/9740cbadd71f8e749fbde455b302ccc2df97b875))
- add ToxValDB integration with local DuckDB + Plumber modes
  ([cdba585](https://github.com/seanthimons/ComptoxR/tree/cdba585832e0fa0de170196d1ee5731c51e5f558))
- add build-from-source ETL pipeline
  ([6bbeebb](https://github.com/seanthimons/ComptoxR/tree/6bbeebb7c6cf0fa580fbec7a88207fe15907608b))
- add core query functions for ECOTOX database
  ([7bd28b7](https://github.com/seanthimons/ComptoxR/tree/7bd28b748644c378aa221bac0839bde1fa3ad5bf))
- add server config, connection management, and install stub
  ([268e287](https://github.com/seanthimons/ComptoxR/tree/268e2870f157ef9b7e62469faaa22eee53152932))
- add local DSSTox database query layer with hardened SQL
  ([76a4108](https://github.com/seanthimons/ComptoxR/tree/76a4108b84b007e7a47c61ee7c32c2bf3c7da192))
- add documentation, tests, and NAMESPACE exports
  ([65247f2](https://github.com/seanthimons/ComptoxR/tree/65247f2dc9c2acbe146adf5f9c090408e57dab48))
- add util_pubchem_resolve_dtxsid with CAS fallback
  ([8edb60d](https://github.com/seanthimons/ComptoxR/tree/8edb60d403c23260d5b8d9fdb7dbd7845e596ac2))
- add pubchem_search, pubchem_properties, pubchem_synonyms
  ([425a526](https://github.com/seanthimons/ComptoxR/tree/425a5260309b4fd10248fe7f19f3accd3e9c655b))
- add PubChem PUG REST infrastructure
  ([73499b3](https://github.com/seanthimons/ComptoxR/tree/73499b393cf7f643480a53d2e5a2d2f1e5dc2ce9))
- use coverage delta outputs in schema PR body
  ([e9f93bb](https://github.com/seanthimons/ComptoxR/tree/e9f93bb0a31b5dfa8e651f3c78485d6ee7643961))
- add coverage deltas to schema automation PR body
  ([abc3997](https://github.com/seanthimons/ComptoxR/tree/abc3997c6634ce27a677e78e3dceba80c7149db5))
- add retry with exponential backoff to all generic request templates
  (#75)
  ([0888eb3](https://github.com/seanthimons/ComptoxR/tree/0888eb3facdc97208a41417f192b9ad5e38ee5d8))
- collapse list-columns to semicolon-separated strings in safe_tidy_bind
  ([07a1dce](https://github.com/seanthimons/ComptoxR/tree/07a1dcec0f7267788e98a04fbe295a3a0c0755b2))
- warn when pagination hits max_pages limit
  ([c55a739](https://github.com/seanthimons/ComptoxR/tree/c55a73979e8b5273731c5819311250c6aab506f9))
- integrate pagination metadata into stub generation pipeline
  ([81de76d](https://github.com/seanthimons/ComptoxR/tree/81de76d79289694b62ddb40517c196c1974a8564))
- added package_sitrep function for portable + safe diagnostics
  ([d67a774](https://github.com/seanthimons/ComptoxR/tree/d67a774a0cb53cf9eaaa42ad210c86102746b716))
- add new cheminformatics API wrapper stubs
  ([5cd22a8](https://github.com/seanthimons/ComptoxR/tree/5cd22a8394fd9f58e38039b20c3bcb43cb58aff5))
- integrate function stub generation into schema update workflow
  ([3eb9c39](https://github.com/seanthimons/ComptoxR/tree/3eb9c39227bf7af9935d19e80e09645c353ec3d2))
- add 'none' option to release workflow for creating releases without
  version bump
  ([614524e](https://github.com/seanthimons/ComptoxR/tree/614524e7fec993ab6b0ed5ab18d6df322dd1f75b))
- update to 1.4.0 with new functions and features
  ([e2a6cdf](https://github.com/seanthimons/ComptoxR/tree/e2a6cdf0858e64ec1cd03b09bca02046324b714c))
- updated common_chemistry functions, promoted some to `stable`
  ([73276bc](https://github.com/seanthimons/ComptoxR/tree/73276bc30d24408ab9857ca82b38ac103da6c3ec))
- added Common Chemistry auth, schema, and loading functions. Updated
  workflow to also check for schema updates.
  ([05a176f](https://github.com/seanthimons/ComptoxR/tree/05a176fd2e49848b40fb35fc07e3ff004695fef9))
- stable promotion for chemi_resolver functions (they work as-is).
  ([c40cd94](https://github.com/seanthimons/ComptoxR/tree/c40cd9415f0db3b44002df8fa44769475e707ffb))
- complete Phase 6 stub generation with flattened query parameters -
  Generate 117 chemi function stubs with proper query parameter
  handling - Add 2 new stubs: chemi_amos_get_classification_for_dtxsid,
  chemi_toxprints_calculate - Fix extract_query_params_with_refs() to
  correctly flatten nested schemas - Update ENDPOINT_EVAL_UTILS_GUIDE.md
  with Phase 1-5 documentation: - Add Schema Preprocessing section
  (preprocess_schema, filter_components_by_refs) - Add resolution docs
  (resolve_schema_ref, extract_query_params_with_refs) - Document new
  tibble columns (request_type, body_schema_full, body_item_type) -
  Update mermaid diagrams with preprocessing and resolution flows -
  Expand Key Functions Reference and Quick Reference tables - Restore
  chemi_endpoint_eval.R to production state - Update progress.md with
  Phase 6 completion status
  ([40b4b77](https://github.com/seanthimons/ComptoxR/tree/40b4b77a75d1511b88c1b0ce60b0f294315ccb34))
- Phase 5 - Query parameter $ref resolution
  ([23ab8c8](https://github.com/seanthimons/ComptoxR/tree/23ab8c888bdd8d562fad361b984adbad0bdd8991))
- Phase 4 - Code generation updates using request_type classification
  ([87414cf](https://github.com/seanthimons/ComptoxR/tree/87414cf1d764c67c61b7f4d5ecb250a3f16148cc))
- RQ codes now return tidy data or NULL, deprecated chemi_rq function.
  ([83c52fe](https://github.com/seanthimons/ComptoxR/tree/83c52fe1b48dcdcaef5b71d9b4bf36b72229bd14))
- added stubbed out chemi\_ functions + documentation
  ([5298683](https://github.com/seanthimons/ComptoxR/tree/529868315f7dcc7f5592fb29467eb49fa403e1f9))
- updated chemi_search
  ([f725a88](https://github.com/seanthimons/ComptoxR/tree/f725a88c882a418247f958dee74a821ab29525e8))
- updated chemi_search
  ([77b7f76](https://github.com/seanthimons/ComptoxR/tree/77b7f764e2e32ad4a2fb7f1762c0f0da24dd45c5))
- finished scaffolding other functions
  ([60f7d4c](https://github.com/seanthimons/ComptoxR/tree/60f7d4c415386714183619019252e445f1824b90))
- built out chemi scaffolding
  ([7b123a3](https://github.com/seanthimons/ComptoxR/tree/7b123a3ce5e8b025896720d5247f830c0993d070))
- added endpoint evaluation + stubbing functions.
  ([b0bbd13](https://github.com/seanthimons/ComptoxR/tree/b0bbd13ebd101f2a3d5c1bcbd43c3e2c6fea7f72))
- added unicode cleaning function
  ([6ec5451](https://github.com/seanthimons/ComptoxR/tree/6ec545108cfcc07800bd6d3e64d413fc37acbbc8))
- added support files and hashes for file age on schema
  ([ff3d3ba](https://github.com/seanthimons/ComptoxR/tree/ff3d3bacad98edb9ed584f2e1d7a275d05579788))
- adds schema updates and initial loading behavior based upon status.
  ([4bab173](https://github.com/seanthimons/ComptoxR/tree/4bab17365d820d9cf32764409d6a81d8f8ca7163))
- added two compounds to testing set, and rebuilt ct_details.
  ([168bf99](https://github.com/seanthimons/ComptoxR/tree/168bf999c27db26f0c49601b70a21cd6782b2092))
- server pathing updates, documentation updates
  ([df27133](https://github.com/seanthimons/ComptoxR/tree/df2713341bca2182a9830bf506741c4717548930))
- fixed ct_env_fate(), now should return more informative errors and
  final data as tibble.
  ([effcca2](https://github.com/seanthimons/ComptoxR/tree/effcca2ff7d47712b79d39fbe899ce9dbf03c16e))
- update to schema and servers; will now try all servers and allows for
  fallback to development to generate endpoint lists.
  ([e1f50f8](https://github.com/seanthimons/ComptoxR/tree/e1f50f80a8c78f8f19401f2556943e89725a1dca))
- schema now checks latest server for all endpoints, removed hardcoded
  endpoint list.
  ([a3970d5](https://github.com/seanthimons/ComptoxR/tree/a3970d576a7aafc685385743331753758f28994d))
- updated older functions
  ([52b19e9](https://github.com/seanthimons/ComptoxR/tree/52b19e94b89994720b6578e25062269be7c23ef4))
- added global POST request limit, now sets on initial load
  ([c8d6245](https://github.com/seanthimons/ComptoxR/tree/c8d6245773642f761f24dbf0ec7160e63aed2264))
- added ct_bioactivity_models for grabbing ToxCast model outputs.
  ([625eeea](https://github.com/seanthimons/ComptoxR/tree/625eeea00a4a7d5b3440fe7d7e12332c36aa234a))
- added chemi\_ schema downloading
  ([10d5b0f](https://github.com/seanthimons/ComptoxR/tree/10d5b0fd67a228209455dae058783b08e59013ca))
- added chemi_functional_use for export
  ([676afe6](https://github.com/seanthimons/ComptoxR/tree/676afe6637d42d571e1920ec1847a085a58c92b6))

#### Bug fixes

- complete policy cleanup gates
  ([8d12412](https://github.com/seanthimons/ComptoxR/tree/8d12412e0835f58255364e59c25ceddb5b6e5522))
- resolve CRAN check blockers
  ([beee086](https://github.com/seanthimons/ComptoxR/tree/beee08686b344df6861cd1b3f24347bdae66e3f6))
- skip maintainer-only source checks in CRAN tarballs
  ([6b9fa2d](https://github.com/seanthimons/ComptoxR/tree/6b9fa2db9d0c63702feab1d5580c5e84346d5eea))
- qualify purrr::discard_at in cc_detail
  ([16ab9a8](https://github.com/seanthimons/ComptoxR/tree/16ab9a80aa97bb848f021976cf4daa7dbdeb7a4f))
- skip suite-level reload when ComptoxR namespace already loaded
  ([7b56785](https://github.com/seanthimons/ComptoxR/tree/7b56785618490112098f9645509e5bb56046f475))
- guard generated-contract helper against mid-suite namespace reload
  ([3f1dc49](https://github.com/seanthimons/ComptoxR/tree/3f1dc49d1314354471b6aa57d8605fab340cecfc))
- disambiguate generated wrapper name collisions and seed example
  sampler (#214)
  ([5d54ccf](https://github.com/seanthimons/ComptoxR/tree/5d54ccfe9ed1f07d20eff203d565417c3b87f965))
- use bulk resolver POST for chemi\_\*\_bulk stubs
  ([e62e3b4](https://github.com/seanthimons/ComptoxR/tree/e62e3b4cb23acafe174802d29b890dcad1f1d3e8))
- WR-01 add regression test for GO:0040007 contamination in lifestage
  baseline
  ([41a18dd](https://github.com/seanthimons/ComptoxR/tree/41a18dd08fe24475aa7a4a4fc2d0ed431eef39d4))
- WR-02 add skip_if_not_installed(readr) guard to lifestage tests
  ([902e912](https://github.com/seanthimons/ComptoxR/tree/902e912c5d5d08777a22f3d56cc05bd7d4c6fda2))
- revise plans based on checker feedback
  ([f633df2](https://github.com/seanthimons/ComptoxR/tree/f633df2861fbe03db4c1d4ae4d99d3b8d451d152))
- NVS error paths return typed empty tibble instead of zero-column
  tibble
  ([90ff818](https://github.com/seanthimons/ComptoxR/tree/90ff818eb8bccebcbfcfb2752657beece936513b))
- add DuckDB connection validity guard in confirm_gate.R
  ([42adcda](https://github.com/seanthimons/ComptoxR/tree/42adcda6ead7334e67777807cd3bf4265a720f4b))
- WR-02 align classifier patterns with dictionary for 6 disagreeing
  terms
  ([d71c262](https://github.com/seanthimons/ComptoxR/tree/d71c262cd399039c79b184ccd5b4b697746ce3f1))
- WR-01 move alevin from Juvenile to Larva classifier pattern
  ([906be38](https://github.com/seanthimons/ComptoxR/tree/906be38d5aabdecc24df525755906be8b49defb5))
- add connection validity fallback with read_only safety
  ([a50b37d](https://github.com/seanthimons/ComptoxR/tree/a50b37d6b54d5fe024dab134825236ec39922cc2))
- store DuckDB driver reference to prevent GC invalidation
  ([3fea98d](https://github.com/seanthimons/ComptoxR/tree/3fea98d4ea02a48aa24bd6bec815868843b048b8))
- move environment setup from .onAttach to .onLoad
  ([807f2a0](https://github.com/seanthimons/ComptoxR/tree/807f2a0b3685519cc4f7c4b5d28449b69c5d8ab2))
- dsstox + package sitrep adjustment
  ([ad692d9](https://github.com/seanthimons/ComptoxR/tree/ad692d94fcd738590ba9adff3f31a062ad22435d))
- change to build process for DSSTOX
  ([9ed0181](https://github.com/seanthimons/ComptoxR/tree/9ed0181eaf73aa27884a83394e987ca3b582c3b6))
- variable name update
  ([084814c](https://github.com/seanthimons/ComptoxR/tree/084814c7bbb9f74266cf67ee38111ad3d9815351))
- adjustments for PR review
  ([d9c72fe](https://github.com/seanthimons/ComptoxR/tree/d9c72fe28f10433b196b742f227cdab419e5c1cf))
- remove remaining toxval_server()/toxval_path() double-call patterns in
  test files
  ([1d087a0](https://github.com/seanthimons/ComptoxR/tree/1d087a04c693fcee788fe46934cb3e224a9e2cca))
- resolve HIGH/MEDIUM findings from PR review (env var, test names,
  human_eco, plumber, dss/eco fallback)
  ([b202379](https://github.com/seanthimons/ComptoxR/tree/b202379dca95bc4b90deb2b969ca1ab7133a3789))
- add permissions, TAG validation, and staleness guard to db-\*.yml
  workflows
  ([991cf2f](https://github.com/seanthimons/ComptoxR/tree/991cf2f1a87efb81638e44ea20259674496a887c))
- fix build pipeline invocation, Clowder endpoint, and test gaps
  ([8169954](https://github.com/seanthimons/ComptoxR/tree/81699544d50d9f6db1a2f116755a9b49698a947b))
- resolve PR #136 round 2 review findings
  ([f761078](https://github.com/seanthimons/ComptoxR/tree/f7610781f783b234f00d9889843953689018140e))
- address remaining PR review issues
  ([a42777e](https://github.com/seanthimons/ComptoxR/tree/a42777ee863781d40bc11bd32580f72b88de64c2))
- address PR #136 review findings (HIGHs + MEDIUMs)
  ([f05317f](https://github.com/seanthimons/ComptoxR/tree/f05317f1aabf49ceefb23c12a40520904ef8c91e))
- plumber defaults, startup display, and test robustness
  ([3e0b424](https://github.com/seanthimons/ComptoxR/tree/3e0b42446af6ae090be0a20795cafe7d41987d07))
- use existing is_cas() instead of duplicate is_valid_cas()
  ([a7e2511](https://github.com/seanthimons/ComptoxR/tree/a7e2511e6b938054dffe67462b77b84a9d441b38))
- add tidyr and tibble to badge workflow dependencies
  ([13be782](https://github.com/seanthimons/ComptoxR/tree/13be78284805b8d3f32710822da406cf25261587))
- add tidyr and tibble to badge workflow dependencies
  ([a391d8a](https://github.com/seanthimons/ComptoxR/tree/a391d8a559d5f8fd642efa0be907dd126d6a49ce))
- add tidyr and tibble to badge workflow dependencies
  ([8f00848](https://github.com/seanthimons/ComptoxR/tree/8f0084830f64e0685cbb86356059b95945123c61))
- run badge coverage calculation from integration branch
  ([0cd8236](https://github.com/seanthimons/ComptoxR/tree/0cd8236ba4d6588acf47f6831b4ca9ae2536b661))
- run badge coverage calculation from integration branch
  ([52a6d73](https://github.com/seanthimons/ComptoxR/tree/52a6d73146b62aaeb514983d17ed094671c8c8f5))
- run badge coverage calculation from integration branch
  ([1eb1662](https://github.com/seanthimons/ComptoxR/tree/1eb166245b7abbdad2da49270b4eeccc4b694b0c))
- add missing R dependencies for coverage badge workflow
  ([452cbec](https://github.com/seanthimons/ComptoxR/tree/452cbecb0a7b6c49b6516e5191696b21308a44c3))
- add missing R dependencies for coverage badge workflow
  ([46324d4](https://github.com/seanthimons/ComptoxR/tree/46324d491246267d13b6fdd5756ccd6df8d3b5e3))
- add missing R dependencies for coverage badge workflow
  ([55f5901](https://github.com/seanthimons/ComptoxR/tree/55f5901e11aad5d4aabeebbda067c2cc8ad97050))
- add missing coverage script and bump actions for Node.js 24
  ([a75ba3d](https://github.com/seanthimons/ComptoxR/tree/a75ba3d6da4177215f18b73ccad123452adb9769))
- resolve GHA failures and bump action versions
  ([3c8d033](https://github.com/seanthimons/ComptoxR/tree/3c8d0335e5ffe144e30a9fdc62e20d76701b1b93))
- resolve GHA failures and bump action versions
  ([fb7388b](https://github.com/seanthimons/ComptoxR/tree/fb7388bd14dd42e58b48e2dde16efb71ee3b7740))
- strip 'ccd' slug and hyphens from ct\_\* function name generation
  ([3bcbefe](https://github.com/seanthimons/ComptoxR/tree/3bcbefeab6132d0fb8d42a9ed0f78aa5397b648d))
- add skip and protected counts to PR body template
  ([241fec4](https://github.com/seanthimons/ComptoxR/tree/241fec461826d907c0fafc2a3ba1d85e77e3497d))
- align coverage calculator with shared utilities and surface skip
  counts
  ([4345452](https://github.com/seanthimons/ComptoxR/tree/434545238039b090d17423241b3ebcd70573236b))
- handle schema filenames with non-standard hyphen counts
  ([eea5e68](https://github.com/seanthimons/ComptoxR/tree/eea5e683434e2de5fccb347ee4b7ed6d88786343))
- exclude non-API endpoints and non-schema files from diff
  ([20fff3d](https://github.com/seanthimons/ComptoxR/tree/20fff3da1a21bf2a4838585e25ed15bcc1ffb3d9))
- exclude non-API endpoints and non-schema files from diff
  ([500d8de](https://github.com/seanthimons/ComptoxR/tree/500d8de366a2448b43745a36e0a7fd02ec1f2598))
- use string comparison for stubs_generated gating
  ([a69ff56](https://github.com/seanthimons/ComptoxR/tree/a69ff56e32284ed8ea89d29071bfd2c81cecaa4a))
- gate devtools::document() on stubs_generated output
  ([cefc14c](https://github.com/seanthimons/ComptoxR/tree/cefc14c0988034055c553c8c7dd16f994227088b))
- gate devtools::document() on actual stub generation
  ([04fd081](https://github.com/seanthimons/ComptoxR/tree/04fd081138cc7199b3812a761043798bf9fa6b7a))
- fix test params, add cassette error checker, create testing guide
  ([197ffee](https://github.com/seanthimons/ComptoxR/tree/197ffeea531aa4a3d0ee6089001de1ab561914b6))
- clarify CLI output for candidate vs API wrapper file counts
  ([8ce42ae](https://github.com/seanthimons/ComptoxR/tree/8ce42ae7098dbc0fcb266850c23f192966b6f6fa))
- protect stable functions from stub generator overwrite (#95)
  ([1d0bdad](https://github.com/seanthimons/ComptoxR/tree/1d0bdad559c3eaf8d123ce4dce8232c5c26bcf93))
- replace non-existent ct_bio_assay_all() with ct_bioactivity_assay()
  ([8854d2d](https://github.com/seanthimons/ComptoxR/tree/8854d2d0a60016d106afb1e518f605b0eaf7e90a))
- pre-scan list fields in safe_tidy_bind to prevent type conflicts
  ([41b0909](https://github.com/seanthimons/ComptoxR/tree/41b090913f7cd7534187da3ae63c9b1e46d94ba6))
- unwrap named response containers in offset_limit pagination callback
  ([0028957](https://github.com/seanthimons/ComptoxR/tree/00289578a32217b771fd5571ae4fbe3a722732ad))
- remove schema_old from tracking and prevent stale diff baselines
  ([869b489](https://github.com/seanthimons/ComptoxR/tree/869b489a67a3368fdde7d95c9b4e11a409297111))
- regenerate paginated stubs with correct defaults
  ([d6ef344](https://github.com/seanthimons/ComptoxR/tree/d6ef344ff18c2aee1d574f20bdfbb521796f253f))
- clean up schema_old directory after diff step
  ([b08444f](https://github.com/seanthimons/ComptoxR/tree/b08444f4a4524501cfbd022b9c56767c2119fa87))
- restore full schema-check workflow from integration \[skip ci\]
  ([5b8ec8b](https://github.com/seanthimons/ComptoxR/tree/5b8ec8b680ccf2a8ea6fe800041ecda44bd5bcdc))
- gracefully skip body-only endpoints with no extractable params
  ([1f3ac60](https://github.com/seanthimons/ComptoxR/tree/1f3ac60dc7cb5cbd5ec9c0090fddd739ecaf66de))
- pretty-print chemi schemas at download time
  ([1a6dd9d](https://github.com/seanthimons/ComptoxR/tree/1a6dd9d0f4d4283ca6cd1484fd1bd9f4c7aa25f5))
- source diff_schemas.R without pre-loading parser
  ([6bd3c52](https://github.com/seanthimons/ComptoxR/tree/6bd3c52105b2843255f9cf170bd521351a28d49c))
- pretty-print schemas and list changed files in PR body
  ([519c629](https://github.com/seanthimons/ComptoxR/tree/519c629146915711dd9ec97ffe923284aa0982b2))
- correct test expectations for pipeline functions
  ([2edef01](https://github.com/seanthimons/ComptoxR/tree/2edef01a05e5b06688b82a8d862a58d99a741de9))
- handle vector primary_example in stub generation
  ([204ca5d](https://github.com/seanthimons/ComptoxR/tree/204ca5de33d5ca340d99b4b24278eb6045e6fb45))
- remove aggressive schema component filtering
  ([b24131f](https://github.com/seanthimons/ComptoxR/tree/b24131f198416159e1420bf1ae10f94a8d425d28))
- add object_array body type support for inline object arrays
  ([be45e0f](https://github.com/seanthimons/ComptoxR/tree/be45e0f8dcda8b3c0b95cbf73bc63c364b24259a))
- changed production URL for tests.
  ([3ed7718](https://github.com/seanthimons/ComptoxR/tree/3ed77184b0a1d5c9e88b1bee4e5da18ab4b2898e))
- Suppress startup messages for CRAN compliance
  ([ab8124c](https://github.com/seanthimons/ComptoxR/tree/ab8124c6a5aa2e5ce0949dd2a03d476b49372c58))
- updated workflows to not infinite-trigger
  ([83a0856](https://github.com/seanthimons/ComptoxR/tree/83a08563689a5bad5ccdab1bf44ed335142e125e))
- disabled workflows while debuggingg building errors
  ([f56d6b3](https://github.com/seanthimons/ComptoxR/tree/f56d6b36bdb0315621ab4cf00acfa8031506ec6c))
- workflow updates
  ([ce1ce0b](https://github.com/seanthimons/ComptoxR/tree/ce1ce0bcd574614199d1c284980c8e218763890a))
- Phase 5 bug fixes and circular reference detection
  ([ab24b92](https://github.com/seanthimons/ComptoxR/tree/ab24b922d041933f26bba5af5d463055ac25f631))
- update DESCRIPTION + promote some functions to stable
  ([96d91e3](https://github.com/seanthimons/ComptoxR/tree/96d91e3953c1b71c2fc8886279da1f37bf1804b4))
- update workflow to only run on dev branch
  ([fef0f97](https://github.com/seanthimons/ComptoxR/tree/fef0f97413c2aedfa9e966d54137fcba56eac63e))
- adjusted search regex for not yet built functions
  ([f785f81](https://github.com/seanthimons/ComptoxR/tree/f785f81e58797adf8439a32d71e4bc487b7231c9))
- fixed logic and stubbing generation
  ([045ec10](https://github.com/seanthimons/ComptoxR/tree/045ec10cd6142312d803b334496818d97cccb294))
- Add CRAN mirror to Install dependencies step
  ([c4ecce6](https://github.com/seanthimons/ComptoxR/tree/c4ecce65c755470e798ec322a9d434c44dc3638e))
- add permissions and fetch-depth for schema PR creation
  ([db1a3f1](https://github.com/seanthimons/ComptoxR/tree/db1a3f1bdf42cd2fc82e3772e861b4de17fb5a6d))
- add permissions and fetch-depth for schema PR creation
  ([e485842](https://github.com/seanthimons/ComptoxR/tree/e485842eaeb869a5aaff577e0d2111d842058db8))
- add permissions and fetch-depth for schema PR creation
  ([51b8df5](https://github.com/seanthimons/ComptoxR/tree/51b8df56e3d1bca202e27070b94a520adfa9ee6b))
- adjusted stubbing for content type
  ([440ef09](https://github.com/seanthimons/ComptoxR/tree/440ef09c510749188a2cc9bc8b6490197286fa4e))
- adjustment to test YAML
  ([db94f63](https://github.com/seanthimons/ComptoxR/tree/db94f63b0bfc1c7b95b8255bee5bd8366b1f8c83))
- updated misc functions feat: Adjusted functional usage / exposure
  functions
  ([ff921e7](https://github.com/seanthimons/ComptoxR/tree/ff921e7a1d6abf20992a685294d43935dfd89ace))
- adjusted the generic functions to handle things like projections.
  ([60d42f6](https://github.com/seanthimons/ComptoxR/tree/60d42f6612355a5c56402958d1baab6e523519fe))
- updated the loading logic for run\_\* flags
  ([21c8690](https://github.com/seanthimons/ComptoxR/tree/21c86909eb5c0be728b9be5fcd07870938aaa181))
- added latency calculations to ping test to diagnose routing issues.
  ([08eb2a3](https://github.com/seanthimons/ComptoxR/tree/08eb2a3560e519a3d54e207bc615be95fff28d69))
- updated generic request to strip out empty strings and NAs
  ([95b0a6b](https://github.com/seanthimons/ComptoxR/tree/95b0a6bb5f6c39136830575823b82ea1d1fe3530))
- minor update to generic request: now asserts type of query request
  better.
  ([80d5e3b](https://github.com/seanthimons/ComptoxR/tree/80d5e3be9cbd077b1bdf04e29c091e6a0a089beb))
- type on server pathing
  ([725f552](https://github.com/seanthimons/ComptoxR/tree/725f552bb838bcaeae1ebc077383f96b9a662c56))
- for smaller queries under batch limit, enclose them into a list.
  ([55bcb36](https://github.com/seanthimons/ComptoxR/tree/55bcb36fd423c13c69806c3cf2debea38cf392c7))
- updated schema generation and initial load testing for API key
  ([570d513](https://github.com/seanthimons/ComptoxR/tree/570d5137d895ab70f6b7be0b6f7908911ef2095b))
- updated clustering + resolver services.
  ([7eb455d](https://github.com/seanthimons/ComptoxR/tree/7eb455d8249f782985ddf85358a1696e08d8f3ab))
- server update
  ([efba09b](https://github.com/seanthimons/ComptoxR/tree/efba09b6d89a82a5822eb279a44af95df19dcb8f))
- update chemi_classyfire for error message
  ([6d5545c](https://github.com/seanthimons/ComptoxR/tree/6d5545cfd098d7c30fe2791c3c86130fbf1eeff1))
- update to ct_related
  ([e35fa1a](https://github.com/seanthimons/ComptoxR/tree/e35fa1ad569ceec4dcbb6e2cc8f13bda6d355f92))

#### Refactorings

- merge curation primitive relocation into integration
  ([91e85a7](https://github.com/seanthimons/ComptoxR/tree/91e85a7ef0e2fd325d84d8c947988f3324acd3ea))
- drop non-idiomatic helper-sourcing preamble from chemi_predict test
  (#218)
  ([ee7b6cb](https://github.com/seanthimons/ComptoxR/tree/ee7b6cb7b441371770eac89dd18058ed1c0fba4c))
- collapse four stub generators into one config-driven runner
  ([c54b52c](https://github.com/seanthimons/ComptoxR/tree/c54b52c0c4d0d85627acf4ccd288f9aba90a1fed))
- overhaul pipeline scripts, add test fixtures, and clean up legacy
  files
  ([7111076](https://github.com/seanthimons/ComptoxR/tree/7111076b96005b35833c043d7d9651fde4952133))
- ship lifestage patch seed
  ([5218eab](https://github.com/seanthimons/ComptoxR/tree/5218eab2e1214b9c2c7a8e371688136ba9b35686))
- add safe_tidy_bind() helper for robust list-to-tibble conversion
  ([c26aab2](https://github.com/seanthimons/ComptoxR/tree/c26aab25e8f930bf9e0fce2000a10c6e23f50412))
- standardize API requests and migrate to httr2
  ([e107a94](https://github.com/seanthimons/ComptoxR/tree/e107a944b7e5fe421158aa449301b0aacfab296c))

#### Tests

- cover resolve-then-POST resolver cluster against branch contract
  (#219)
  ([a0507c3](https://github.com/seanthimons/ComptoxR/tree/a0507c3ee4628bde82cf95d69914e6e23aca5eb0))
- cover pubchem properties, search, and synonyms branching and shaping
  (#221)
  ([af52ca3](https://github.com/seanthimons/ComptoxR/tree/af52ca3eee80ac9b68a34a5486f4f58291adb761))
- cover cc_detail single and multi result response shaping (#220)
  ([0e92b38](https://github.com/seanthimons/ComptoxR/tree/0e92b382bf90bbe9d9d9bda8ce53b5cd80be5c99))
- cover chemi_resolver_lookup_bulk validation boundary (#219)
  ([9867cc3](https://github.com/seanthimons/ComptoxR/tree/9867cc341f23228d893d9c46a4e9cb07eda6ec25))
- cover chemi_predict resolution, report, and error branches (#218)
  ([24e085e](https://github.com/seanthimons/ComptoxR/tree/24e085ed8ff4684b7f363fdf722d1f64bff94349))
- retire stale vcr test infrastructure
  ([93313b8](https://github.com/seanthimons/ComptoxR/tree/93313b852def1c0be52245b283283a027d750aa6))
- persist verification, review, and human UAT items
  ([24698dc](https://github.com/seanthimons/ComptoxR/tree/24698dcd15ee32a0e6e9dadb592a1b611a8fdf1f))
- Phase 6 integration testing with documentation
  ([5d042b2](https://github.com/seanthimons/ComptoxR/tree/5d042b2780086bd1ff16bbf7c06b3f86c711c149))

#### CI

- remove obsolete coverage badge workflow
  ([e857e34](https://github.com/seanthimons/ComptoxR/tree/e857e3472b37ac1dd658c85cf0a0cd987c5c9d20))
- generate NEWS.md on pull requests; skip heavy checks on non-package
  changes
  ([66d51e8](https://github.com/seanthimons/ComptoxR/tree/66d51e87443a8c3aebfb83bc9859ac4cabe06e87))
- add gitleaks secret scanning
  ([d7f0d35](https://github.com/seanthimons/ComptoxR/tree/d7f0d351031524094eeb7b5b3f72d0f18b571191))
- allowlist EPA NEPIS fixture doc IDs
  ([f2cd01f](https://github.com/seanthimons/ComptoxR/tree/f2cd01f4d18b156ff210af6143cab4496e8ea87a))
- remove build-databases.yml, superseded by per-DB workflows
  ([fafb1ae](https://github.com/seanthimons/ComptoxR/tree/fafb1aea60b0d1804a5278dc217513f11a31f283))
- add per-DB release asset workflows with staleness checks
  ([9e83ed2](https://github.com/seanthimons/ComptoxR/tree/9e83ed2e3ec03dbf509614af2c54aca2249ff8e2))
- expand gitleaks workflow triggers - Add scheduled runs (Mon, Wed, Fri
  at 9am UTC) - Include integration branch in push/PR triggers
  ([8aa7806](https://github.com/seanthimons/ComptoxR/tree/8aa78068040bc48525eeecd8cf0038e694c7e785))
- add schema update check workflow
  ([7e06f89](https://github.com/seanthimons/ComptoxR/tree/7e06f895ab71eb740edd2282f093470332eab0b8))
- add schema update check workflow
  ([7338942](https://github.com/seanthimons/ComptoxR/tree/7338942c95322d87a946395ca205aca3e6e4d7d2))
- add schema update check workflow
  ([edd3bb3](https://github.com/seanthimons/ComptoxR/tree/edd3bb399f315f1d6efff4fd1fc1e5ee7c098b69))

#### Docs

- record release signoff evidence
  ([97e5635](https://github.com/seanthimons/ComptoxR/tree/97e5635b23fb63bb756ce5fce4f2ef7e10a30585))
- add CRAN readiness signoff evidence
  ([24521dc](https://github.com/seanthimons/ComptoxR/tree/24521dc396a483f332186957da3b76dd72005698))
- add wrapper test rubric and contributor pointers (#212)
  ([74bd4b9](https://github.com/seanthimons/ComptoxR/tree/74bd4b971e86546e9b10c4972386a24fb02397ac))
- add CompToxR hex sticker logo
  ([0119ab0](https://github.com/seanthimons/ComptoxR/tree/0119ab0a8803a05b288c0a01aad0971e350c764f))
- record phase 36.2 context session
  ([0b2952b](https://github.com/seanthimons/ComptoxR/tree/0b2952b3a10b4ce960efa1976868aba34edbf73d))
- create phase plan for bootstrap data artifacts
  ([f759198](https://github.com/seanthimons/ComptoxR/tree/f759198d852be121de1bdc14634a55a63584a881))
- capture phase context
  ([baafecb](https://github.com/seanthimons/ComptoxR/tree/baafecb4fc56d2514e034d99c44ad4608ad8ad3a))
- capture phase context
  ([a66d7bc](https://github.com/seanthimons/ComptoxR/tree/a66d7bc830a1791861ff8148f4dbc5413c95ab4c))
- record phase 34 context session
  ([7d44e0b](https://github.com/seanthimons/ComptoxR/tree/7d44e0b45265c47f9152da99d403465aafa4e90e))
- capture phase context
  ([f80cb3f](https://github.com/seanthimons/ComptoxR/tree/f80cb3f53707a8bfdcfa27cbdcbc31f9d6c45518))
- complete v2.4 lifestage resolution research
  ([25fdd55](https://github.com/seanthimons/ComptoxR/tree/25fdd5564a979ed48445c0fd403a6129623434b8))
- create phase plan for build confirmation
  ([0cc5de1](https://github.com/seanthimons/ComptoxR/tree/0cc5de1378d38fb914461166e1a398088ceed97d))
- create phase plan for build pipeline integration
  ([c6c7ea6](https://github.com/seanthimons/ComptoxR/tree/c6c7ea63477f23b04f59675bc0be67c69503547f))
- create phase 31 standalone validation plans
  ([13cc790](https://github.com/seanthimons/ComptoxR/tree/13cc7906f5dec078b3320bc845679f11bc18fd16))
- create phase plan for build quality validation
  ([8ffb500](https://github.com/seanthimons/ComptoxR/tree/8ffb500578787f0baa94acb150cde1719bdce5d1))
- record phase 30 context session
  ([2ce709e](https://github.com/seanthimons/ComptoxR/tree/2ce709e062da34fbe08312b39a2d0c815d9c9381))
- capture phase context
  ([7c457db](https://github.com/seanthimons/ComptoxR/tree/7c457db4564a4ce080d415bc7415d6c8db9445b3))
- create phase plan for direct template migration
  ([33da222](https://github.com/seanthimons/ComptoxR/tree/33da2222eb523e854cac88c6a73b95430a2dc94e))
- record phase 29 context session
  ([1e2d05d](https://github.com/seanthimons/ComptoxR/tree/1e2d05d87a2e876f701186f8d237b83461568c16))
- capture phase context for direct template migration
  ([9c7694f](https://github.com/seanthimons/ComptoxR/tree/9c7694fd078dd6de80d43cfb407bdecbf2a75d9d))
- create phase plan for thin wrapper migration
  ([11d4d21](https://github.com/seanthimons/ComptoxR/tree/11d4d211cb71ad9a67c7174f54f612ad0ceb548c))
- record phase 28 context session
  ([9e47a3c](https://github.com/seanthimons/ComptoxR/tree/9e47a3c1390c372d5d3405aede939b6e81d067df))
- capture phase context for thin wrapper migration
  ([6dd74c8](https://github.com/seanthimons/ComptoxR/tree/6dd74c8fa7ed272584c57aec1f5e91c2ed8bfd34))
- create phase plan for test infrastructure stabilization
  ([b1ba67a](https://github.com/seanthimons/ComptoxR/tree/b1ba67a603f6b470bf5e5118967118272888d182))
- complete project research synthesis
  ([05f1a92](https://github.com/seanthimons/ComptoxR/tree/05f1a92b9cb342bad47cf12e20748e4064d338ee))
- create phase plan for pagination tests and coverage hardening
  ([b88e817](https://github.com/seanthimons/ComptoxR/tree/b88e8173489361dce6b5f6c21b3f1099605ee2b9))
- create phase plan for automated test generation pipeline
  ([ca65db7](https://github.com/seanthimons/ComptoxR/tree/ca65db7b32de1bb71a1e1f804d4a83c56074aa52))
- create phase plan for VCR cassette cleanup
  ([29c660c](https://github.com/seanthimons/ComptoxR/tree/29c660c0e11df57cd5a2fe90e867b6922f8b902e))
- create phase plan for build fixes and test generator core
  ([c3ff4f9](https://github.com/seanthimons/ComptoxR/tree/c3ff4f98b83dcd16b8320a36dc06b74a3f667bf6))
- initialize milestone v2.1 Test Infrastructure (4 phases, 30
  requirements)
  ([16d6fd2](https://github.com/seanthimons/ComptoxR/tree/16d6fd2f3886968067fb3bdc8dccba4dc57eb0f8))
- complete project research
  ([0ea4cae](https://github.com/seanthimons/ComptoxR/tree/0ea4caef7df940e1979cec2d063f56ca2e1145a6))
- add blocking build/test issues to TODO and pause feature work
  ([68a657b](https://github.com/seanthimons/ComptoxR/tree/68a657b759f5b3ec3ff97c59e2894420ab84292b))
- sync TODO.md with GitHub Issues #97-#110
  ([55108b1](https://github.com/seanthimons/ComptoxR/tree/55108b10c4318933918c3596604f44b04fe83257))
- add inline TODO comments as separate issues to TODO.md
  ([3d913c8](https://github.com/seanthimons/ComptoxR/tree/3d913c88b2b1b1e8851b013a6869d0137c7eaa31))
- create phase plan for stub generation integration
  ([9c5fab0](https://github.com/seanthimons/ComptoxR/tree/9c5fab015e6af232e0ab04c3e490c25adaba265d))
- create phase plan for reliability improvements
  ([b9107e2](https://github.com/seanthimons/ComptoxR/tree/b9107e281cc60c6a316271010bffaf97f6e17967))
- create phase plan for schema diffing
  ([074fc33](https://github.com/seanthimons/ComptoxR/tree/074fc33563a12f10eea0df2f902f4f3057978794))
- Update progress document with Phase 6 blocking issue
  ([312cadd](https://github.com/seanthimons/ComptoxR/tree/312caddc13cc24fe1d19358162b0accc0e277625))
- Update Phase 5 status with test results
  ([b2cba71](https://github.com/seanthimons/ComptoxR/tree/b2cba715b22d4d7f8baac0d4f2d68e0c06dfe877))
- Update progress document with Phase 5 completion
  ([5fe3b25](https://github.com/seanthimons/ComptoxR/tree/5fe3b256a17331c9bb965012d006d8c47c7825f8))
- progress update
  ([72f0e14](https://github.com/seanthimons/ComptoxR/tree/72f0e1419f8ade41606df5528293e9db93362928))

#### Other changes

- merge integration for v1.5.0 release
  ([efc3e21](https://github.com/seanthimons/ComptoxR/tree/efc3e2136dc730310b6049fd41b904050dded9aa))
- enhance schema pretty-printing and update PR creation conditions
  ([07c62af](https://github.com/seanthimons/ComptoxR/tree/07c62af18328c25714a53717a6a8190059ce808c))
- integrate origin/integration NEWS-on-PR pipeline (#242)
  ([185ff6e](https://github.com/seanthimons/ComptoxR/tree/185ff6e8a7621be946576dff619e15e4dbb4e482))
- bump version to 1.5.0
  ([ba540ff](https://github.com/seanthimons/ComptoxR/tree/ba540ff15b19128dcaf646de36858c2584a89fd5))
- Refactor test files for improved readability and consistency
  ([298262b](https://github.com/seanthimons/ComptoxR/tree/298262bdbc6efcbde8aff29d457767562cb5a0c5))
- update coverage badges and improve release workflow
  ([a93f8ed](https://github.com/seanthimons/ComptoxR/tree/a93f8ed89ece25e389131a3a6631b882ebd7cd30))
- Update NEWS.md
  ([fd6cd2c](https://github.com/seanthimons/ComptoxR/tree/fd6cd2c0ce20de1cae861a618803af6c32fb499f))
- defer cts and common chemistry wrappers
  ([6dccace](https://github.com/seanthimons/ComptoxR/tree/6dccace40429b88bf37feb5223085bf20801e261))
- removed old planning docs
  ([25165f9](https://github.com/seanthimons/ComptoxR/tree/25165f930d374bdb52b7d8807a430ac5a2089b95))
- add CompToxR hex logo
  ([fad93a9](https://github.com/seanthimons/ComptoxR/tree/fad93a99ce27c4bc419ff42d6a36ee82d982652a))
- regenerate wrappers/tests/docs; restore shadowed endpoint variants
  (#214)
  ([c94ca9a](https://github.com/seanthimons/ComptoxR/tree/c94ca9a4610f23e80b0d092d69b2b30b12107784))
- remove inert annotate_assay_if_requested hook and dead config (#214)
  ([a6700eb](https://github.com/seanthimons/ComptoxR/tree/a6700eb0e23aabe5960952aa83ef9c2d7b6938a0))
- refresh unit-test readiness inventory (#184)
  ([32c7e40](https://github.com/seanthimons/ComptoxR/tree/32c7e40b67d9360c78e72507f35ab2133f82768f))
- update API schemas and generate function stubs
  ([bfba81c](https://github.com/seanthimons/ComptoxR/tree/bfba81cf2083befd073f794b58b4c4ec77dcd7ea))
- update API schemas and generate function stubs
  ([0a37488](https://github.com/seanthimons/ComptoxR/tree/0a37488ceb2190dda5c3997ad549c7623bed8b90))
- update schema coverage badges \[skip ci\]
  ([1741ce8](https://github.com/seanthimons/ComptoxR/tree/1741ce892e50224d2a9d3aeefddc15fa7e5f07ce))
- Update NEWS.md \[skip ci\]
  ([8cf8bac](https://github.com/seanthimons/ComptoxR/tree/8cf8bacea39c2c0a620742df17c3d28c7db0da56))
- Update NEWS.md \[skip ci\]
  ([c21a52c](https://github.com/seanthimons/ComptoxR/tree/c21a52c1d65ec153be9e89d4d5a8b14cfd59221f))
- update API schemas and generate function stubs
  ([324e959](https://github.com/seanthimons/ComptoxR/tree/324e9596c5eb115f780fc2c9b1211b3e0c542066))
- update API schemas and generate function stubs
  ([febab55](https://github.com/seanthimons/ComptoxR/tree/febab55337f4cc76ac6f6d3fcf43f8014488dc98))
- update API schemas and generate function stubs
  ([76ba3d2](https://github.com/seanthimons/ComptoxR/tree/76ba3d21cb8619eb5b425f78675d6391043d235d))
- update API schemas and generate function stubs
  ([6269621](https://github.com/seanthimons/ComptoxR/tree/6269621f0664e27146364bce8d911cee41e0638f))
- archive phase directories from completed milestones
  ([8038b57](https://github.com/seanthimons/ComptoxR/tree/8038b57cc765953f9aa1df9f9ee4bdd658cf3528))
- archive v2.4 milestone
  ([b85befc](https://github.com/seanthimons/ComptoxR/tree/b85befc228f091fed500fe2cadb9b8dde92282f1))
- remove abandoned phase 36.2
  ([549d4bd](https://github.com/seanthimons/ComptoxR/tree/549d4bdaa98b90cfae66bdf487b81b1073aa7de1))
- update API schemas and generate function stubs
  ([6f03254](https://github.com/seanthimons/ComptoxR/tree/6f03254561c0d859761739713930e5520f237544))
- merge executor worktree (worktree-agent-a638f45f)
  ([a8bf901](https://github.com/seanthimons/ComptoxR/tree/a8bf901aa2319a3488d8f04d7ac00c97f259cab8))
- update API schemas and generate function stubs
  ([529c477](https://github.com/seanthimons/ComptoxR/tree/529c477e562ff5a463b038c38c5346bf88a299d4))
- updated PT dataset
  ([9c2c725](https://github.com/seanthimons/ComptoxR/tree/9c2c725db5ecc09f1880e8489cf11ab517eeed89))
- update API schemas and generate function stubs
  ([7fcfff2](https://github.com/seanthimons/ComptoxR/tree/7fcfff2d5e46ade37accca11b7240c54237e8c1b))
- update API schemas and generate function stubs
  ([a3cd0c3](https://github.com/seanthimons/ComptoxR/tree/a3cd0c369dce2c04076d5013909d48ef17a3ae78))
- update to pubchem features
  ([fd14f34](https://github.com/seanthimons/ComptoxR/tree/fd14f3453b6fe419b0f72fc6dc86540efa33303a))
- update API schemas and generate function stubs
  ([672a49d](https://github.com/seanthimons/ComptoxR/tree/672a49d671d26452b7964fa3b93b4caf7252de75))
- update API schemas and generate function stubs
  ([56e3ead](https://github.com/seanthimons/ComptoxR/tree/56e3ead7ac38604e6a7b0aa72bfc65cd856063f5))
- update API schemas and generate function stubs
  ([7ab6a7b](https://github.com/seanthimons/ComptoxR/tree/7ab6a7b826017cb6b7bf7e16c9f2d66710d05fd2))
- update API schemas and generate function stubs
  ([9410781](https://github.com/seanthimons/ComptoxR/tree/94107812b2bd9a3ff826c20e2f0bac0e31a67298))
- update API schemas and generate function stubs
  ([2e445ba](https://github.com/seanthimons/ComptoxR/tree/2e445ba42043da9247d28e547695e85be8be8b3c))
- update API schemas and generate function stubs
  ([e4e0be4](https://github.com/seanthimons/ComptoxR/tree/e4e0be41940889be34be061c40882d6eed4d0dd3))
- update schema coverage badges \[skip ci\]
  ([ed5b2b9](https://github.com/seanthimons/ComptoxR/tree/ed5b2b90aa38d1e97176ae5231cba3b817c3bab7))
- function regeneration
  ([7a0f43b](https://github.com/seanthimons/ComptoxR/tree/7a0f43bf75f36eaff6b10c00483e40d5b35e9798))
- update API schemas and generate function stubs
  ([4d0adbf](https://github.com/seanthimons/ComptoxR/tree/4d0adbf8a65342e28fafaf4d07937cbad4ae62b4))
- update schema coverage badges \[skip ci\]
  ([f6a3b7a](https://github.com/seanthimons/ComptoxR/tree/f6a3b7a1ee1ac065aad7b222f9ccf92adf795d1c))
- Update NEWS.md \[skip ci\]
  ([a191604](https://github.com/seanthimons/ComptoxR/tree/a191604090345eb1ab724ade2039291127664823))
- Update NEWS.md \[skip ci\]
  ([440e326](https://github.com/seanthimons/ComptoxR/tree/440e3262716516018e7f4db212841af39f202eb8))
- Update NEWS.md \[skip ci\]
  ([87b6f11](https://github.com/seanthimons/ComptoxR/tree/87b6f11e382f88dfa7f459b55640af22e0d57708))
- update API schemas and generate function stubs
  ([bb29d83](https://github.com/seanthimons/ComptoxR/tree/bb29d835677971bb2f36a98a9da516c1ecf15be8))
- Update NEWS.md \[skip ci\]
  ([63ffc8f](https://github.com/seanthimons/ComptoxR/tree/63ffc8fb47f4fe768b08c94d1c8cc82569872d90))
- Update NEWS.md \[skip ci\]
  ([0d9f380](https://github.com/seanthimons/ComptoxR/tree/0d9f3802507c76e0eb00fad684e1e56819ab6431))
- Update NEWS.md \[skip ci\]
  ([8f65db0](https://github.com/seanthimons/ComptoxR/tree/8f65db012868a337d869bbf200e8434cd2fcfb96))
- Update NEWS.md \[skip ci\]
  ([88d7054](https://github.com/seanthimons/ComptoxR/tree/88d7054d357701174d311e6b1cd1c8398bf9e5ca))
- update API schemas and generate function stubs
  ([7dab1cc](https://github.com/seanthimons/ComptoxR/tree/7dab1cc3bad5a66fda1af096e2d0a9db43d14219))
- update TODO checkboxes and fix pagination tidy flag
  ([08d8d44](https://github.com/seanthimons/ComptoxR/tree/08d8d447893854b5915049453e52694835c9fb17))
- update API schemas and generate function stubs
  ([135488c](https://github.com/seanthimons/ComptoxR/tree/135488c19c067db4ca260c5c63377e81027f8ebc))
- start v2.0 milestone for paginated requests
  ([78a6357](https://github.com/seanthimons/ComptoxR/tree/78a6357e296641fcd07f7134310d5061c21182c0))
- update API schemas and generate function stubs
  ([a4ffbe3](https://github.com/seanthimons/ComptoxR/tree/a4ffbe30d5ca8c0fe82744168fdbf91fd5d3cd42))
- update API schemas and generate function stubs
  ([659f5e2](https://github.com/seanthimons/ComptoxR/tree/659f5e27e4bb7007c1604f7babfe9bbb0fc0a4f9))
- update API schemas
  ([015a679](https://github.com/seanthimons/ComptoxR/tree/015a679dc432580d87f162d918cfb5296bd8111a))
- sync TODO.md with GitHub Issues and add #86
  ([9ce84ea](https://github.com/seanthimons/ComptoxR/tree/9ce84eaba01e258953133cae03f3c5a3acf73bec))
- update API schemas and generate function stubs
  ([2c3f5b5](https://github.com/seanthimons/ComptoxR/tree/2c3f5b5aaadda2e2bd065b36ad86fded417311fc))
- update API schemas and generate function stubs
  ([7d3ef54](https://github.com/seanthimons/ComptoxR/tree/7d3ef543e804103aa16ca779de4202c2252f1bc6))
- schema update + new functions
  ([befd21d](https://github.com/seanthimons/ComptoxR/tree/befd21d68e90f180cb90010c518fea111e859703))
- Update NEWS.md \[skip ci\]
  ([48bba0a](https://github.com/seanthimons/ComptoxR/tree/48bba0ab8793cb50e21331392c81656a7f98eca7))
- update API schemas
  ([8e82e7f](https://github.com/seanthimons/ComptoxR/tree/8e82e7f84d58e1eb7abfee7b7f9c77f5124a6434))
- pipe replacement
  ([2645d93](https://github.com/seanthimons/ComptoxR/tree/2645d933fb74cf6a2a58dc3ddc4f8862f3e3f76e))
- added tests for ct\_\* functions
  ([56c09ec](https://github.com/seanthimons/ComptoxR/tree/56c09ecfd99a4bd531e90d778ce6a7a64181a7d4))
- fixed function and doc rendering
  ([c04b57d](https://github.com/seanthimons/ComptoxR/tree/c04b57d36b73e35ad136530f1900fde33449bdcb))
- update API schemas
  ([1ea7754](https://github.com/seanthimons/ComptoxR/tree/1ea77546650443baf71ab1d9c78ca06714a9a984))
- Update NEWS.md \[skip ci\]
  ([5d1970a](https://github.com/seanthimons/ComptoxR/tree/5d1970a81ea2ccf0b0e839d4c966c045c038b6fa))
- Update NEWS.md \[skip ci\]
  ([042d25e](https://github.com/seanthimons/ComptoxR/tree/042d25eb6efa3e3c5a4fda65bee2a41eecf34e56))
- Update NEWS.md \[skip ci\]
  ([f7e0fef](https://github.com/seanthimons/ComptoxR/tree/f7e0fef9d8aae756c4177a05151fa86716e6be0d))
- docs update for generic functions
  ([a12cb29](https://github.com/seanthimons/ComptoxR/tree/a12cb292f073f5b59128a8907ff5ede235976e32))
- docs update
  ([4c6f03e](https://github.com/seanthimons/ComptoxR/tree/4c6f03e7917dc8ad854e24bd2d1af977e8305255))
- regeneration of docs and wrappers
  ([3b3cb10](https://github.com/seanthimons/ComptoxR/tree/3b3cb102b96d5ec92aa04565cd64692063429a5a))
- broke up large parsing script into smaller scripts
  ([cd4a3b4](https://github.com/seanthimons/ComptoxR/tree/cd4a3b4f11e77845537f9cddb910e51da7b94ddf))
- docs update
  ([a47fa01](https://github.com/seanthimons/ComptoxR/tree/a47fa015da24438eeda2f99560fae133ca0b8bf2))
- update API schemas (#46)
  ([2edf4dc](https://github.com/seanthimons/ComptoxR/tree/2edf4dc9ea97943456b7bfa3ad8dcb5e0aef29ce))
- update API schemas (#45)
  ([f10c535](https://github.com/seanthimons/ComptoxR/tree/f10c535c3336566eaa371260886b2a9cd469cb12))
- deleted old testing files
  ([d134fc1](https://github.com/seanthimons/ComptoxR/tree/d134fc12c52b67c8e7b0530310c12b0cbf3b9456))
- updated NAMESPACE for new functions
  ([8285cda](https://github.com/seanthimons/ComptoxR/tree/8285cdad8f516fa473fe9c5a20409a0f46ef693a))
- Reorganize repository structure: move dev scripts and test utilities
  to appropriate directories
  ([7668d98](https://github.com/seanthimons/ComptoxR/tree/7668d9837a8f19d3157aec63ba36b57b285b744a))
- deleted old testing files
  ([95a02ad](https://github.com/seanthimons/ComptoxR/tree/95a02ad727b70f2031e68cd847047977488d5039))
- updated build process
  ([6180906](https://github.com/seanthimons/ComptoxR/tree/6180906795041a84327291e85d95c21a2ab583e3))
- updated tests
  ([bab2c46](https://github.com/seanthimons/ComptoxR/tree/bab2c468c92c32b43ac02fabf6d1b29b8d403694))
- added unit testing boilerplate for offline + live testing.
  ([e429f22](https://github.com/seanthimons/ComptoxR/tree/e429f22edc2cc0cd4fe7edf472a98422626f6ac6))
- updates to unit testing harness
  ([c6ddbbb](https://github.com/seanthimons/ComptoxR/tree/c6ddbbb9c9e3a92a31628ca0b2cf4caa2a4a895a))
- Add test infrastructure and tests for ct_env_fate function
  ([de08440](https://github.com/seanthimons/ComptoxR/tree/de08440ce6c952fc7b2a01b9bc73d5bfde12cfbb))

Full set of changes:
[`v1.3.0...v1.5.0`](https://github.com/seanthimons/ComptoxR/compare/v1.3.0...v1.5.0)

## v1.3.0 (2025-10-02)

#### New features

- updated NEWS.md
  ([d965e6b](https://github.com/seanthimons/ComptoxR/tree/d965e6bd3fb601353beb9ec7a6eb4c41dcf914d6))
- update input component styles and add new features
  ([f75d782](https://github.com/seanthimons/ComptoxR/tree/f75d7829dcc04473df3f563b82fcf097deac9b00))
- updated ct_hazard to new endpoints and added GET / POST methods.
  ([f7f94e5](https://github.com/seanthimons/ComptoxR/tree/f7f94e5f0bc82e6a03543472a47351c93db5a13a))
- added schema download feature
  ([2183b24](https://github.com/seanthimons/ComptoxR/tree/2183b2437c0ecd3a198d778920f53d896cb24360))
- enhance chemi_resolver output and documentation
  ([0875d41](https://github.com/seanthimons/ComptoxR/tree/0875d41ae313fc8dddba02ba6b530f340f18f4bd))
- add batch processing for large chemical queries
  ([7289df3](https://github.com/seanthimons/ComptoxR/tree/7289df3cad6f49b6a723698479320ec8fbf55bc7))
- Add TODO comment for batched query preparation
  ([45244a8](https://github.com/seanthimons/ComptoxR/tree/45244a80e6ef26a3a9e3dc6ad23ee9ea14f346ad))
- improve parameter validation and error handling in chemi_resolver
  ([27113e4](https://github.com/seanthimons/ComptoxR/tree/27113e471bcf661dd6f95d28137b42ec2e62fc61))
- enhance chemi_resolver with ID type and fuzzy search options
  ([e341d7d](https://github.com/seanthimons/ComptoxR/tree/e341d7deb3e5cb9c9af850ac2030f449a78829ec))

#### Bug fixes

- updated documentation
  ([ef36bf9](https://github.com/seanthimons/ComptoxR/tree/ef36bf96fb3c94adab3541dda6a86561d8ffdcff))
- updated file path for ct_file to reflect new directory structure.
  Began to update chemi_search for updated documentation and new
  features.
  ([dee9f0f](https://github.com/seanthimons/ComptoxR/tree/dee9f0ff77b3d0e75d69c134062970bb769d0650))
- minor adjustment to server ping test
  ([d69a45d](https://github.com/seanthimons/ComptoxR/tree/d69a45df49a61c782501440b09ef86ed2f63b273))
- Update server path and added schema download
  ([91c4cc5](https://github.com/seanthimons/ComptoxR/tree/91c4cc586612f0f149690f8bbc9013b42ee4a522))

#### Refactorings

- simplify column renaming in chemi_resolver using rename_with
  ([f6b9548](https://github.com/seanthimons/ComptoxR/tree/f6b954831e731a5f98b8d069dc0e72ef90a0f7fd))
- simplify chemi_resolver query handling and response processing
  ([a1b3de4](https://github.com/seanthimons/ComptoxR/tree/a1b3de4d27591f50a5279c75758702035e60217d))

#### Docs

- Update NEWS.md for release
  ([f7978d4](https://github.com/seanthimons/ComptoxR/tree/f7978d45d14ae885bf331f3afa8927960458c026))
- improve chemi_resolver function documentation
  ([631ca5d](https://github.com/seanthimons/ComptoxR/tree/631ca5d9aedc0a8eb69d3c7745172883d262bd5a))

#### Other changes

- update build script and bump minor version
  ([8554127](https://github.com/seanthimons/ComptoxR/tree/85541272044c1732a01ed8421060afd0666a354a))

Full set of changes:
[`v1.2.2.9009...v1.3.0`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9009...v1.3.0)

## v1.2.2.9009 (2025-08-27)

#### New features

- remove exposure and production volume endpoints
  ([33e8d5b](https://github.com/seanthimons/ComptoxR/tree/33e8d5b1ffde1eb5caf5786ab2c8ccf8ac07fedf))
- reduce POST request chunk size and standardize pipe operators
  ([8cf27a5](https://github.com/seanthimons/ComptoxR/tree/8cf27a5f994ccf1f221a1b7fbf6dd7c40fd9d717))
- add base request class implementation
  ([2d7eb89](https://github.com/seanthimons/ComptoxR/tree/2d7eb89b270a7295fec39011611c75724517d1a5))

#### Bug fixes

- clean up server setup and error messages
  ([ef52836](https://github.com/seanthimons/ComptoxR/tree/ef528360d95f792393e77fc337752487cafd2304))

#### Docs

- update NEWS.md format and build process
  ([ff29ce3](https://github.com/seanthimons/ComptoxR/tree/ff29ce3a6e835db1d749c663eeeb5a1968086942))

#### Other changes

- remove unused/ old R functions, now available through stable/ staging
  documentation.
  ([546df8f](https://github.com/seanthimons/ComptoxR/tree/546df8fcfb9336c31ccc352e8caced2f0b78fd90))
- update GitHub Actions workflow with changelog builder
  ([53177fc](https://github.com/seanthimons/ComptoxR/tree/53177fc68bad7d342a6e77294095ec3ee0a68cbc))

Full set of changes:
[`v1.2.2.9008...v1.2.2.9009`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9008...v1.2.2.9009)

## v1.2.2.9008 (2025-08-18)

#### Style

- replace pipe operator |\> with %\>% for consistency
  ([80a899b](https://github.com/seanthimons/ComptoxR/tree/80a899bdc3701f5c01ce9a4ff3ebbfdde8d7c554))

Full set of changes:
[`v1.2.2.9007...v1.2.2.9008`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9007...v1.2.2.9008)

## v1.2.2.9007 (2025-07-16)

Full set of changes:
[`v1.2.2.9006...v1.2.2.9007`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9006...v1.2.2.9007)

## v1.2.2.9006 (2025-06-18)

Full set of changes:
[`v1.2.2.9005...v1.2.2.9006`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9005...v1.2.2.9006)

## v1.2.2.9005 (2025-06-17)

Full set of changes:
[`v1.2.2.9004...v1.2.2.9005`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9004...v1.2.2.9005)

## v1.2.2.9004 (2025-06-10)

Full set of changes:
[`v1.2.2.9003...v1.2.2.9004`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9003...v1.2.2.9004)

## v1.2.2.9003 (2024-08-21)

Full set of changes:
[`v1.2.2.9002...v1.2.2.9003`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9002...v1.2.2.9003)

## v1.2.2.9002 (2024-06-04)

Full set of changes:
[`v1.2.2.9001...v1.2.2.9002`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9001...v1.2.2.9002)

## v1.2.2.9001 (2024-05-23)

Full set of changes:
[`v1.2.2.9000...v1.2.2.9001`](https://github.com/seanthimons/ComptoxR/compare/v1.2.2.9000...v1.2.2.9001)

## v1.2.2.9000 (2024-05-14)

Full set of changes:
[`v1.2.0...v1.2.2.9000`](https://github.com/seanthimons/ComptoxR/compare/v1.2.0...v1.2.2.9000)

## v1.2.0 (2023-12-19)

Full set of changes:
[`v1.1.0...v1.2.0`](https://github.com/seanthimons/ComptoxR/compare/v1.1.0...v1.2.0)

## v1.1.0 (2023-12-06)

Full set of changes:
[`v1.0.0...v1.1.0`](https://github.com/seanthimons/ComptoxR/compare/v1.0.0...v1.1.0)

## v1.0.0 (2023-07-18)

Full set of changes:
[`d95fcd1...v1.0.0`](https://github.com/seanthimons/ComptoxR/compare/d95fcd1...v1.0.0)
