# launchpad-kpi

[![abap2UI5-addons](https://img.shields.io/badge/abap2UI5--addons-connector-1873b4)](https://github.com/abap2UI5-addons)
[![ABAP](https://img.shields.io/badge/ABAP-Standard%20%E2%89%A5%207.50-blue)](#installation)
[![abap2UI5](https://img.shields.io/badge/requires-abap2UI5-blue)](https://github.com/abap2UI5/abap2UI5)
[![License](https://img.shields.io/github/license/abap2UI5-addons/launchpad-kpi)](LICENSE)
<br>
[![CI](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/launchpad-kpi/ci.yaml?branch=standard&label=CI)](https://github.com/abap2UI5-addons/launchpad-kpi/actions/workflows/ci.yaml)
[![ABAP 7.02](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/launchpad-kpi/ci-702.yaml?branch=standard&label=ABAP%207.02)](https://github.com/abap2UI5-addons/launchpad-kpi/actions/workflows/ci-702.yaml)

**Send KPIs of your abap2UI5 apps to the SAP Fiori Launchpad.** Implement a
single interface with a single method that returns the KPI value, and the
OData service `Z2UI5_PROXY_KPI_SRV` of this repository hands it to a launchpad
tile. For developers who want their abap2UI5 apps to show a live number on
the launchpad.

> Part of [abap2UI5-addons](https://github.com/abap2UI5-addons) - addons and apps for [abap2UI5](https://github.com/abap2UI5/abap2UI5), installed with [abapGit](https://abapgit.org).

## Why

A launchpad tile reads its number from an OData `$count` call - but an
abap2UI5 app has no OData service of its own. launchpad-kpi brings one generic
OData service that creates the class named in the filter and asks it for the
count, so every app only has to implement one method.

## Installation

**Requirements**

- S/4 Private Cloud or On-Premise, or R/3 NetWeaver AS ABAP 7.50 or higher
  (Standard ABAP)
- NetWeaver 7.02 - 7.40: the branch `702`, downported automatically from
  `standard` on every push - pull abap2UI5 from its `702` branch as well
- [abap2UI5](https://github.com/abap2UI5/abap2UI5)

**Renamed (2026-11).** The generated OData classes follow the abap2UI5 naming now: `ZCL_Z2UI5_PROXY_KPI_MPC(_EXT)` and `_DPC(_EXT)` are `Z2UI5_CL_LP_KPI_MPC(_EXT)` and `Z2UI5_CL_LP_KPI_DPC(_EXT)`; the model and the service point to the new classes. After the pull abapGit lists the old classes as deleted in the repository - delete them.

**Sample renamed (2026-12).** The sample class `Z2UI5_CL_LP_KPI_HELLO_WORLD` is `Z2UI5_CL_LP_KPI_HELLO` now: with 27 characters its name did not fit the namespace rename (below), which puts up to 5 more in front of it. After the pull abapGit lists the old class as deleted in the repository - delete it, and point a tile that counts the sample to the new name.

**Package renamed (2026-11).** The sub-package of the Gateway objects is `<your package>_01` now, not `<your package>_1` - the folder `src/1` is `src/01`, as in the other addons. On a system that has the addon, abapGit creates the new sub-package with the pull; move the Gateway objects into it (or uninstall and install again) and delete the empty `_1` package.

**Filterable in `$metadata` (2026-11).** `CLASS` and `FILTER`, the two properties the tile URL filters on, are marked `sap:filterable="true"` now (`Z2UI5_CL_LP_KPI_MPC_EXT`); SEGW had generated them as not filterable, which a metadata-driven consumer takes at its word. The model reports a newer change time, so Gateway builds the `$metadata` again; should a hub still serve the old one, clear its cache with `/IWFND/CACHE_CLEANUP`.

**Steps** - with [abapGit](https://abapgit.org), in this order:

1. [abap2UI5](https://github.com/abap2UI5/abap2UI5)
2. this repository (branch `standard`) - the interface `Z2UI5_IF_LP_KPI`, the
   sample `Z2UI5_CL_LP_KPI_HELLO` and the OData service
   `Z2UI5_PROXY_KPI_SRV`
3. Activate the service in `/IWFND/MAINT_SERVICE` (system alias `LOCAL`) if
   its ICF node is not active yet. The repository carries no ICF node for it:
   the service name has 19 characters and an ICF node at most 15, so the
   system creates the node under `/sap/opu/odata/sap/` with a short name of
   its own (system ID plus a counter) - a name that differs from system to
   system.

**Start** - call the count of the sample class:
`.../sap/opu/odata/sap/Z2UI5_PROXY_KPI_SRV/ENTITYCollection/$count?$filter=CLASS eq 'z2ui5_cl_lp_kpi_hello'`

## Usage

1. The launchpad-kpi addon is accessed via a single interface and method:
```abap
INTERFACE z2ui5_if_lp_kpi
  PUBLIC.

  METHODS count
    IMPORTING
      filter        TYPE string
    RETURNING
      VALUE(result) TYPE i.

ENDINTERFACE.
```
2. Implement it in your app to return the KPI, as shown here:
```abap
CLASS zcl_my_app DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES z2ui5_if_lp_kpi.
    INTERFACES z2ui5_if_app.

ENDCLASS.

CLASS zcl_my_app IMPLEMENTATION.

  METHOD z2ui5_if_lp_kpi~count.
    "kpi calculation....
    result = 10.
  ENDMETHOD.

  METHOD z2ui5_if_app~main.
    "abap2UI5 app logic here...
  ENDMETHOD.

ENDCLASS.
```

3. Maintain the KPI tile in the launchpad with the following endpoint:
`.../sap/opu/odata/sap/Z2UI5_PROXY_KPI_SRV/ENTITYCollection/$count?$filter=CLASS eq 'zcl_my_app'`

The sample `z2ui5_cl_lp_kpi_hello` also shows how to pass a second
`FILTER` condition (a JSON string) to `count` for different calculations:
`...$filter=CLASS eq 'z2ui5_cl_lp_kpi_hello' and FILTER eq '{ "PROP1" : "B", "PROP2" : "VAL2" }'`
The `FILTER` value reaches `count` exactly as it was sent - its case is kept,
so a JSON value `"b"` is not `"B"`. Only the class name is case-insensitive.

A call the service cannot answer - no `CLASS` condition, a class that does not
exist or does not implement `Z2UI5_IF_LP_KPI`, or an exception raised in
`count` - is answered with an OData error (HTTP 400) that names the reason,
never with a number, so a broken tile shows an error instead of a wrong KPI.

## Namespace rename

Every object can be renamed to a name of your own, for a parallel
installation in the same system - the
[namespace rename of abap2UI5](https://abap2ui5.github.io/docs/advanced/renaming.html):
the manual workflow `build-rename` pushes the branch `rename_<name>` (a
customer name `ZMYUI5` or a registered namespace `/CA2UI5/`, at most 10
characters), `build-namespace` the `/Z2UI5/` variants `standard-#z2ui5#` and
`702-#z2ui5#`. Install it on abap2UI5 renamed with the same name.

The Gateway project, model and service are renamed as well, so the service
has a new name, and with it the URL a tile calls:
`.../sap/opu/odata/sap/ZMYUI5_PROXY_KPI_SRV/ENTITYCollection/$count?$filter=CLASS eq 'zmyui5_cl_lp_kpi_hello'`
(`/CA2UI5/PROXY_KPI_SRV` is addressed as `/sap/opu/odata/ca2ui5/PROXY_KPI_SRV/...`).
Activate it in `/IWFND/MAINT_SERVICE` under its new name. The schema
namespace in `$metadata` stays `Z2UI5_PROXY_KPI_SRV` - text that no request
addresses.

## Features

* KPI Connector: Send KPIs of your abap2UI5 apps to the SAP Fiori Launchpad
* User-Friendly: Implement just a single interface and method to return the KPI value
* Project Consistency: Easy to integrate with your abap2UI5 apps

## Demo

### Idea
<img width="600" alt="image" src="https://github.com/abap2UI5/abap2UI5-connector_launchpad_kpi/assets/102328295/c7db9e46-6876-40d8-a632-be79e2fbcb91">

### Preview
<img width="300" alt="Pasted Graphic 3" src="https://github.com/abap2UI5/abap2UI5-connector_launchpad_kpi/assets/102328295/1b24c31e-5570-4324-92d0-5db915394ceb">

## Limitations

* Implement a CDS/SADL based OData Service for `ABAP for Cloud` compatibility

## Development

```sh
npm ci
npm run check
```

`npm run check` runs abaplint, the 7.02 downport and the abap2UI5-linter the way CI does
(`ci.yaml`, from the shared CI template of abap2UI5-addons). `npm run rename`
is the namespace rename check (CI: `check / rename`).

## Contributing

Issues and pull requests are welcome - see [CONTRIBUTING.md](CONTRIBUTING.md) for what CI checks. Whether you're fixing bugs, adding new functionality, or improving documentation, your contributions are highly appreciated.

## License

MIT - see [LICENSE](LICENSE).
