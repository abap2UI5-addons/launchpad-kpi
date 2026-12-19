CLASS /z2ui5/cl_lp_kpi_hello DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES /z2ui5/if_lp_kpi.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS /z2ui5/cl_lp_kpi_hello IMPLEMENTATION.


  METHOD /z2ui5/if_lp_kpi~count.
        DATA lr_val TYPE REF TO data.
        FIELD-SYMBOLS <prop1> TYPE any.

    "way1 - simple version, just use the classname
    "https://<<system>>/sap/opu/odata/sap/Z2UI5_PROXY_KPI_SRV/ENTITYCollection/$count?$filter=CLASS eq 'z2ui5_cl_lp_kpi_hello'
    result = 12.

    " no FILTER condition in the request - nothing to parse
    IF filter IS INITIAL.
      RETURN.
    ENDIF.

    "way2 - use the importing parameter for different calculations and results
    "https://<<system>>/sap/opu/odata/sap/Z2UI5_PROXY_KPI_SRV/ENTITYCollection/$count?$filter=CLASS eq 'z2ui5_cl_lp_kpi_hello' and FILTER eq '{ "PROP1" : "B", "PROP2" : "VAL2" }'
    TRY.
        /ui2/cl_json=>deserialize(
          EXPORTING
            json             = filter                 " JSON string
          CHANGING
            data             = lr_val                 " deserialized data
        ).

        ASSIGN ('LR_VAL->PROP1->*') TO <prop1>.
        IF <prop1> IS NOT ASSIGNED.
          RETURN.
        ENDIF.

        CASE <prop1>.
          WHEN `A`.
            result = 10.
          WHEN `B`.
            result = 20.
        ENDCASE.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
