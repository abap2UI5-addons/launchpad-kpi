INTERFACE /z2ui5/if_lp_kpi
  PUBLIC.

  "! The KPI of an app for a launchpad tile. The OData service of this
  "! repository creates the class named in the $filter condition CLASS and
  "! answers $count with the result. An exception raised here is answered
  "! as an OData error (HTTP 400), never as a number.
  "!
  "! @parameter filter | the value of the $filter condition FILTER exactly as
  "!                     it was sent (case kept) - initial when there is none
  "! @parameter result | the KPI the tile shows
  METHODS count
    IMPORTING
      filter        TYPE string
    RETURNING
      VALUE(result) TYPE i.

ENDINTERFACE.
