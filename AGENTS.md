# AGENTS.md

launchpad-kpi sends KPIs of abap2UI5 apps to the SAP Fiori Launchpad: an app
implements `z2ui5_if_lp_kpi~count( )`, and the generic OData service
`Z2UI5_PROXY_KPI_SRV` creates the class named in the `$filter` and answers
its count to a launchpad tile. README.md is the user documentation; keep it
and this file in step.

## Layout

| Path | Purpose |
| --- | --- |
| `src/z2ui5_if_lp_kpi.intf.abap` | The one interface an app implements - its contract, never change the signature of `count( )` |
| `src/z2ui5_cl_lp_kpi_hello.clas.abap` | The sample app with a KPI |
| `src/01/` | The Gateway project `Z2UI5_PROXY_KPI` (IWPR), its model and service (IWMO, IWOM, IWSV, IWSG) and the generated classes `Z2UI5_CL_LP_KPI_MPC(_EXT)` / `_DPC(_EXT)` |

The default branch is **`standard`**, not `main`; `702` is downported from it
on every push (`ci-702.yaml`).

## Rules

- **The SEGW objects are generated.** Change the model in SEGW on a system
  and pull it back with abapGit; never edit the IWPR/IWMO XML or the
  `_MPC` / `_DPC` classes by hand. Code of our own goes into `_DPC_EXT`,
  model changes into `_MPC_EXT` (`define( )` marks `CLASS` and `FILTER`
  filterable; raise its `c_changed_at` with every model change there, so a
  cached `$metadata` is built again).
- **No ICF node in the repository.** The service name has 19 characters and
  an ICF node at most 15 - the system creates the node under
  `/sap/opu/odata/sap/` with a name of its own when the service is activated
  in `/IWFND/MAINT_SERVICE`.
- **Standard ABAP only.** Gateway (`/IWBEP/`) does not exist on ABAP Cloud;
  there is no cloud lint here (abaplint for Cloud reports 12 issues, every
  one of them the missing `/IWBEP/` super classes and interfaces), and the
  transpiler cannot build the SEGW
  classes (their super classes are void) - abap2UI5's backlog
  `transpiler-void-superclass`.
- **Namespace rename.** `npm run rename` (CI: `check / rename`), the manual
  `build-rename` (branch `rename_<name>`) and `build-namespace` (the
  `/Z2UI5/` variants) are abap2UI5's namespace rename -
  `.github/scripts/rename.mjs`, byte-identical to abap2UI5's
  `.github/shared/rename.mjs` (change it there, never here). Every object is
  renamed, the Gateway project, model and service with their registrations
  included (abaplint renames IWPR, IWMO, IWOM, IWSV and IWSG with
  @abaplint/cli 2.120.141) - so the OData service name, and the URL a tile
  calls, changes with the name (README.md, "Namespace rename"). The
  generated model provider names its structures in literals
  (`bind_structure`), so `config.renameLiteralsRewrite` in `package.json`
  lets abaplint rewrite literals as well; the schema namespace
  `Z2UI5_PROXY_KPI_SRV` stays (`config.renameLiterals`). Hand-written code
  names no object in a literal: `implements_kpi` takes the interface from a
  typed reference. Nothing is in `renameSkip`.
- **Names fit the rename.** A 10-character name puts 5 more characters in
  front of every object: keep a class or interface name at 25 characters
  (the sample is `z2ui5_cl_lp_kpi_hello` for that). `npm run rename` fails
  on a name that would be too long.

## Commands

```sh
npm ci
npm run check   # abaplint, the 7.02 downport and the abap2UI5-linter, what CI runs
npm run rename  # the namespace rename with the longest name (10 characters)
```

## CI

CI comes from the shared CI template of abap2UI5-addons (reusable workflows in
[rap-runtime](https://github.com/abap2UI5-addons/rap-runtime/blob/main/.github/ci/README.md),
pinned by commit in the `uses:` lines and moved by `bump-deps`), triggered
from `standard`:

* `ci` - on every push to `standard`, every pull request, weekly and by
  hand: `check / abaplint (./abaplint.jsonc)` and `check / abap2ui5lint`
  (`abap2ui5lint.jsonc`: every class, no render gate - there is no view; it
  checks what is used from abap2UI5). These are the required status checks
  of the branch protection. Also `check / npm run check:702`, the 7.02 gate
  of a pull request (`.github/scripts/check-702.sh` downports a scratch copy
  of `src/` in `build/702` and lints it with `.github/abaplint/abap_702.jsonc`;
  `src/` is never rewritten). The call passes `branch: standard`, the branch
  the template publishes badges from. And `check / rename`
  (`npm run rename`, above). The linter's baseline holds one finding in the
  generated `z2ui5_cl_lp_kpi_mpc` (`default-key-table`), which is never
  edited by hand.
* `ci-702` - on every push to `standard` `npm run auto_downport`, a
  force-push to the branch `702`, then abaplint on that branch
  (`.github/abaplint/abap_702.jsonc`). Never commit to `702` by hand.
* `build-namespace` - on every push to `standard` and after every
  `ci-702`: the `/Z2UI5/` variants `standard-#z2ui5#` (from `standard`) and
  `702-#z2ui5#` (from `702`). Never commit to those branches by hand.
* `build-rename` - by hand: the branch `rename_<name>`, every object
  renamed to a name of the customer's (shared CI template,
  `addon-build-rename.yaml`). Never commit to those branches by hand.
* `bump-deps` (monthly; the template pin moves only with the `DEPS_TOKEN`
  secret).

No ABAP Cloud lint (Gateway, above), no unit tests, no `.github/deps.json`.

English for code, comments, commit messages and pull requests. The wider
rules live in abap2UI5's
[CONVENTIONS.md](https://github.com/abap2UI5/abap2UI5/blob/main/.github/shared/CONVENTIONS.md).
