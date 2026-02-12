*&---------------------------------------------------------------------*
*& Report ZPP_FOUN_PROD_ORDR_RPT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
***********************************************************************************************
*Program name: ZPP_FOUN_PROD_ORDR_RPT
*Purpose: Production order dashboard
*Created on(DD/MM/YYYY): 20/10/2024
*Transaction Request:S4DK947330
*Author: Akash Gadakh
*Email: akash.gadakh@emergys.com
***********************************************************************************************
*Last Modified
*By         Date(DD/MM/YYYY)      Transport Request       Details
*MounikaV    03.07.2025           S4DK952001              added new columns
***********************************************************************************************

REPORT zpp_foun_prod_ordr_rpt.
TYPES : BEGIN OF ty_wrkct,
          aufnr        TYPE afko-aufnr, "Order no.
          wrkct        TYPE crhd-arbpl, "List of workcenter for the production order
          cap_hr       TYPE kapazit_h, "Define Capacity of Workcenter
          in_use       TYPE bedid, "Workcenter in Used (Assigned to prod order)
          rel_dt       TYPE dats, "Actual Release Date (Assigned Prod Order)
          rem_cap      TYPE cy_kbeares, "Estimated Remaining Capacity
          ord_compe_dt TYPE dats, "Estimated Order Completion Date
          rem_cap_day  TYPE cy_kbeares, "Remaining Capacity for the day
        END OF ty_wrkct,

        BEGIN OF ty_wrkcntr,
          aufnr            TYPE aufnr,
          wrkctr           TYPE arbpl,
          wrk_cnt_grp      TYPE zde_wrk_cnt_grp,
          aval_fr_7dy      TYPE zde_aval_fr_7_dy,
          uom_aval_7_dy    TYPE zde_aval_7_dy,
          cap_in_7_days    TYPE zde_cap_in_7_cp,
          uom_of_cap_7_dy  TYPE zde_uom_cap_7_dy,
          in_use           TYPE bedid,
          rel_dt           TYPE dats,
          rem_cap          TYPE qsollwertc,
          rem_cap_wrk      TYPE zde_cap_in_30_cp,
*          ord_compe_dt     TYPE dats,
          uom_of_cap_7_dys TYPE zde_uom_cap_30_dy,
          rem_cap_day      TYPE qsollwertc,
          rem_cap_day_wrk  TYPE zde_cap_in_30_cp,
          cellcolor        TYPE lvc_t_scol,
        END OF ty_wrkcntr.


********************SOC by Akash Sharma on 25.07.2025*************************************
TYPES:ty_aufnr TYPE RANGE OF aufnr,
      ty_inuse TYPE RANGE OF bedid.
DATA: lr_aufnr1 TYPE ty_aufnr,
      lr_inuse  TYPE ty_inuse.
********************EOC by Akash Sharma on 25.07.2025*************************************
*class lcl_handle_events definition deferred.
DATA: lo_gr_alv          TYPE REF TO cl_salv_table,
      lo_columns         TYPE REF TO cl_salv_columns,
      lo_column          TYPE REF TO cl_salv_column_table,
      lo_gr_functions    TYPE REF TO cl_salv_functions_list,
      lo_display         TYPE REF TO cl_salv_display_settings,
      lo_display_mm      TYPE REF TO cl_salv_display_settings,
      lo_display_wk      TYPE REF TO cl_salv_display_settings,
      lo_display_mat_lvl TYPE REF TO cl_salv_display_settings,
      lo_events          TYPE REF TO cl_salv_events_table,
      lo_selections      TYPE REF TO cl_salv_selections,
      lt_rows            TYPE salv_t_row,
      lt_cols            TYPE salv_t_column,
      ls_cell            TYPE salv_s_cell,
      l_row              TYPE i,
      l_col              TYPE lvc_fname,
      l_row_string       TYPE char128,
      l_col_string       TYPE char128,
      l_row_info         TYPE char128,
      l_col_info         TYPE char128,
      lr_aufnr           TYPE RANGE OF aufnr,
      ls_aufnr           LIKE LINE OF lr_aufnr.

DATA: lv_ltrmp          TYPE afpo-ltrmp,
      ra_ltrmp          TYPE RANGE OF afpo-ltrmp,
      ls_ltrmp          LIKE LINE OF ra_ltrmp,
      from_dt           TYPE datum,
      to_dt             TYPE datum,
      lv_pdate          TYPE afpo-ltrmp,
      gt_final          TYPE ztty_prod_ord,
      gt_final_sr       TYPE TABLE OF zpp_ppds_sr,
      gt_db_final       TYPE TABLE OF zpp_prod_ord,
      gs_db_final       TYPE zpp_prod_ord,
      gt_db_final_log   TYPE TABLE OF zpp_prod_ord_log,
      gs_db_final_log   TYPE zpp_prod_ord_log,
      gs_final          TYPE zstr_prod_ord,
      gt_final_mmetal   TYPE ztty_prod_ord,
      gt_final_back     TYPE ztty_prod_ord,
      gt_final_non_back TYPE ztty_prod_ord,
      gs_final_mmetal   TYPE zstr_prod_ord,
      gt_wrkctr         TYPE TABLE OF zstr_wrkctr,
      gt_ord_wrk        TYPE TABLE OF zstr_caufv,
      gt_wrkctr_final   TYPE TABLE OF zstr_wrkctr,
      gt_wrkctr_temp    TYPE STANDARD TABLE OF ty_wrkcntr,
      gs_wrkctr         TYPE zstr_wrkctr.
FIELD-SYMBOLS <fs_final2> TYPE zstr_prod_ord.
SELECT-OPTIONS so_ltrmp FOR lv_ltrmp.
PARAMETERS : p_bscsdt TYPE pm_ordgstrp.

DATA : row    TYPE salv_de_row,
       column TYPE salv_de_column.

DATA(lo_pro_ord) = NEW zcl_pp_foun_ppds_prod_ord_rpt( ).

CLASS local DEFINITION.
  PUBLIC SECTION.
    METHODS handle FOR EVENT double_click OF cl_salv_events_table IMPORTING row column.

    CLASS-METHODS : added_function FOR EVENT added_function OF cl_salv_events_table
      IMPORTING e_salv_function.
ENDCLASS.

CLASS lcl_event_handler DEFINITION.
*
  PUBLIC SECTION.
    METHODS:
      on_link_click FOR EVENT link_click OF cl_salv_events_table
        IMPORTING row column.
*
ENDCLASS.                    "lcl_event_handler DEFINITION
CLASS lcl_event_handler IMPLEMENTATION.
*
  METHOD on_link_click.
*
*   Get the value of the checkbox and set the value accordingly
*   Refersh the table
    DATA dref TYPE REF TO zstr_prod_ord.
    CREATE DATA dref TYPE zstr_prod_ord.
    ASSIGN dref->* TO FIELD-SYMBOL(<fs_final2>).
    TRY.
        <fs_final2> = gt_final[ row ].
        CHECK sy-subrc IS INITIAL.
        IF <fs_final2>-check IS INITIAL.
          <fs_final2>-check = 'X'.
        ELSE.
          CLEAR <fs_final2>-check.
        ENDIF.
        MODIFY gt_final FROM  <fs_final2> INDEX row.
        lo_gr_alv->refresh( ).
      CATCH cx_sy_itab_line_not_found.
    ENDTRY.
  ENDMETHOD.                    "on_link_click
*
ENDCLASS.
CLASS local IMPLEMENTATION.
  METHOD handle.
    CLEAR gs_final.
    TRY.
        gs_final = gt_final[ row ].
        IF column = 'AUFNR'.
          " Clear old value first (important!)
*          SET PARAMETER ID 'ANR' FIELD space.
          SET PARAMETER ID 'BR1' FIELD gs_final-aufnr.
          CALL TRANSACTION 'COR2'.     "AND SKIP FIRST SCREEN.
        ELSEIF column = 'MATNR'.
          SET PARAMETER ID 'MAT' FIELD gs_final-matnr.
          CALL TRANSACTION 'MM03'.
        ELSEIF column = 'VBELN'.
          SET PARAMETER ID 'AUN' FIELD gs_final-vbeln.
          CALL TRANSACTION 'VA03'.
        ENDIF.

      CATCH cx_sy_itab_line_not_found.

    ENDTRY.
  ENDMETHOD.

  METHOD added_function .


    IF sy-ucomm = 'MOLTAN'.
      "Display molten metal report.
      DATA: lo_gr_alv_mm       TYPE REF TO cl_salv_table,
            lo_columns_mm      TYPE REF TO cl_salv_columns,
            lo_column_mm       TYPE REF TO cl_salv_column_table,
            lo_gr_functions_mm TYPE REF TO cl_salv_functions_list,
            lo_display_mm      TYPE REF TO cl_salv_display_settings,
            lo_events_mm       TYPE REF TO cl_salv_events_table,
            lo_aggr_mm         TYPE REF TO cl_salv_aggregations.

      "     Create the ALV object
      TRY.
          CALL METHOD cl_salv_table=>factory
            IMPORTING
              r_salv_table = lo_gr_alv_mm
            CHANGING
              t_table      = gt_final_mmetal.
        CATCH cx_salv_msg.
      ENDTRY.


      lo_display_mm = lo_gr_alv_mm->get_display_settings( ).
      lo_display_mm->set_striped_pattern( cl_salv_display_settings=>true ).
      lo_display_mm->set_list_header('Molten Metal Material Dashboard').

      TRY.
*Total
          lo_aggr_mm = lo_gr_alv_mm->get_aggregations( ).
*                CALL METHOD lo_aggr_mm->add_aggregation
*                  EXPORTING
*                    columnname  =  'FUR_CAP'                            " ALV Control: Field Name of Internal Table Field
*                    aggregation = if_salv_c_aggregation=>total " Aggregation
**                  RECEIVING
**                    value       =                              " ALV: Aggregations
*                  .

          CALL METHOD lo_aggr_mm->add_aggregation
            EXPORTING
              columnname  = 'CAP_REQU'                            " ALV Control: Field Name of Internal Table Field
              aggregation = if_salv_c_aggregation=>total " Aggregation
*                  RECEIVING
*             value       =                              " ALV: Aggregations
            .

*          CALL METHOD lo_aggr_mm->add_aggregation
*            EXPORTING
*              columnname  = 'NO_HEAT'                            " ALV Control: Field Name of Internal Table Field
*              aggregation = if_salv_c_aggregation=>total " Aggregation
**                  RECEIVING
**             value       =                              " ALV: Aggregations
*            .
        CATCH cx_salv_data_error. " ALV: General Error Class (Checked in Syntax Check)
        CATCH cx_salv_not_found.  " ALV: General Error Class (Checked in Syntax Check)
        CATCH cx_salv_existing.   " ALV: General Error Class (Checked in Syntax Check)
      ENDTRY.

* Add subtotals.
      DATA lr_sort        TYPE REF TO cl_salv_sorts.
      CALL METHOD lo_gr_alv_mm->get_sorts
        RECEIVING
          value = lr_sort.
      TRY.
          DATA lr_sort_clm TYPE REF TO cl_salv_sort."column sort
          CALL METHOD lr_sort->add_sort
            EXPORTING
              columnname = 'PRIOR'                           " ALV Control: Field Name of Internal Table Field
              position   = 1
              sequence   = if_salv_c_sort=>sort_up    " Sort Sequence
              subtotal   = if_salv_c_bool_sap=>false  " Boolean Variable (X=True, Space=False)
*             group      = if_salv_c_sort=>group_none " Control Break
*             obligatory = if_salv_c_bool_sap=>false  " Boolean Variable (X=True, Space=False)
            RECEIVING
              value      = lr_sort_clm.                          " ALV Sort Settings
          CALL METHOD lr_sort->add_sort
            EXPORTING
              columnname = 'MOC'                           " ALV Control: Field Name of Internal Table Field
              position   = 2
              sequence   = if_salv_c_sort=>sort_up    " Sort Sequence
              subtotal   = if_salv_c_bool_sap=>false  " Boolean Variable (X=True, Space=False)
*             group      = if_salv_c_sort=>group_none " Control Break
*             obligatory = if_salv_c_bool_sap=>false  " Boolean Variable (X=True, Space=False)
            RECEIVING
              value      = lr_sort_clm.                          " ALV Sort Settings

          CALL METHOD lr_sort_clm->set_subtotal
            EXPORTING
              value = if_salv_c_bool_sap=>true. " Boolean Variable (X=True, Space=False)

        CATCH cx_salv_data_error. " ALV: General Error Class (Checked in Syntax Check)
        CATCH cx_salv_not_found.  " ALV: General Error Class (Checked in Syntax Check)
        CATCH cx_salv_existing.   " ALV: General Error Class (Checked in Syntax Check)
      ENDTRY.

      CALL METHOD lo_gr_alv_mm->get_event
        RECEIVING
          value = DATA(lo_event_mm).

*               Show all default buttons of ALV
      lo_gr_functions_mm = lo_gr_alv_mm->get_functions( ).
      lo_gr_functions_mm->set_all( abap_true ).

*               Fit the columns
      lo_columns_mm = lo_gr_alv_mm->get_columns( ).
      lo_columns_mm->set_optimize( 'X' ).
      lo_events_mm = lo_gr_alv_mm->get_event( ).
      TRY.


*                lo_gr_alv_mm->get_columns( )->set_color_column( value = 'CELLCOLOR' ).
          "MOC
          lo_column_mm ?= lo_columns_mm->get_column( 'MOC' ).
          lo_column_mm->set_long_text( 'MOC' ).
          lo_column_mm->set_medium_text( 'MOC' ).
          lo_column_mm->set_short_text( 'MOC' ).

          "LTRMP
          lo_column_mm ?= lo_columns_mm->get_column( 'LTRMP' ).
          lo_column_mm->set_long_text( 'Schedule line date' ).
          lo_column_mm->set_medium_text( 'Sche.LnDt' ).
          lo_column_mm->set_short_text( 'Sch.Ln.Dt' ).

          "DUE_DAYS
          lo_column_mm ?= lo_columns_mm->get_column( 'DUE_DAYS_SED' ).
          lo_column_mm->set_long_text( 'Due Days SED' ).
          lo_column_mm->set_medium_text( 'Due Days SED' ).
          lo_column_mm->set_short_text( 'DueDaysSED' ).


          lo_column_mm ?= lo_columns_mm->get_column( 'DUE_DAYS_SLD' ).
          lo_column_mm->set_long_text( 'Due Days SLD' ).
          lo_column_mm->set_medium_text( 'Due Days SLD' ).
          lo_column_mm->set_short_text( 'DueDaysSLD' ).

          "KDAUF
          lo_column_mm ?= lo_columns_mm->get_column( 'VBELN' ).
          lo_column_mm->set_long_text( 'Sales order no.' ).
          lo_column_mm->set_medium_text( 'Sales ord. no' ).
          lo_column_mm->set_short_text( 'SalesOrdNo' ).

          "OAMISI
          lo_column_mm ?= lo_columns_mm->get_column( 'OAMISI' ).
          lo_column_mm->set_long_text( 'OAMISI' ).
          lo_column_mm->set_medium_text( 'OAMISI' ).
          lo_column_mm->set_short_text( 'OAMISI' ).

          "AUART
          lo_column_mm ?= lo_columns_mm->get_column( 'AUART' ).
          lo_column_mm->set_long_text( 'Order identification' ).
          lo_column_mm->set_medium_text( 'Ord.Ident.' ).
          lo_column_mm->set_short_text( 'Ord.Idnet.' ).

          "Order status
          lo_column_mm ?= lo_columns_mm->get_column( 'ORD_STS' ).
          lo_column_mm->set_long_text( 'Production Order Status' ).
          lo_column_mm->set_medium_text( 'Prod. Ord. Sts' ).
          lo_column_mm->set_short_text( 'PrdOrdSts' ).

          "CAP_CHK
          lo_column_mm ?= lo_columns_mm->get_column( 'CAP_CHK' ).
          lo_column_mm->set_long_text( 'Capacity Check' ).
          lo_column_mm->set_medium_text( 'Capacity Check' ).
          lo_column_mm->set_short_text( 'CapChk' ).

          "ACTUAL_CAPACITY
          lo_column_mm ?= lo_columns_mm->get_column( 'ACTUAL_CAPACITY' ).
          lo_column_mm->set_sign( 'X' ).
          lo_column_mm->set_long_text( '7 Days Remaining Capacity' ).
          lo_column_mm->set_medium_text( '7 Days Remain.Cap' ).
          lo_column_mm->set_short_text( '7DysRmnCap' ).

          "UOM
          lo_column_mm ?= lo_columns_mm->get_column( 'UOM' ).
          lo_column_mm->set_long_text( 'UoM' ).
          lo_column_mm->set_medium_text( 'UoM' ).
          lo_column_mm->set_short_text( 'UoM' ).

          "UOM1
          lo_column_mm ?= lo_columns_mm->get_column( 'UOM1' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).
          lo_column_mm->set_long_text( 'UoM' ).
          lo_column_mm->set_medium_text( 'UoM' ).
          lo_column_mm->set_short_text( 'UoM' ).

          "UTILIZATION
          lo_column_mm ?= lo_columns_mm->get_column( 'UTILIZATION' ).
          lo_column_mm->set_long_text( 'Work center Utilization in %' ).
          lo_column_mm->set_medium_text( 'WrkCntr Utiliz in %' ).
          lo_column_mm->set_short_text( 'WrkCtrUtz%' ).

          "PRIOR
          lo_column_mm ?= lo_columns_mm->get_column( 'PRIOR' ).
          lo_column_mm->set_long_text( 'Priority' ).
          lo_column_mm->set_medium_text( 'Priority' ).
          lo_column_mm->set_short_text( 'Priority' ).

          "PSMNG
          lo_column_mm ?= lo_columns_mm->get_column( 'PSMNG' ).
          lo_column_mm->set_long_text( 'Prd.Ord.Tot.Qty' ).
          lo_column_mm->set_medium_text( 'Prd.Ord.Tot.Qty' ).
          lo_column_mm->set_short_text( 'PrdTotQty' ).

          "WEMNG
          lo_column_mm ?= lo_columns_mm->get_column( 'WEMNG' ).
          lo_column_mm->set_long_text( 'Prd.Ord.DelvQty' ).
          lo_column_mm->set_medium_text( 'Prd.Ord.DelvQty' ).
          lo_column_mm->set_short_text( 'PrdDelvQty' ).

          "Prod ord Remaining qty
          lo_column_mm ?= lo_columns_mm->get_column( 'REM_QTY' ).
          lo_column_mm->set_long_text( 'Prd.Ord.RemQty' ).
          lo_column_mm->set_medium_text( 'Prd.Ord.RemQty' ).
          lo_column_mm->set_short_text( 'PrdRemQty' ).

          "Production supervisior
          lo_column_mm ?= lo_columns_mm->get_column( 'FEVOR' ).
          lo_column_mm->set_long_text( 'Prod.Supervisior' ).
          lo_column_mm->set_medium_text( 'PrdSuprVisor' ).
          lo_column_mm->set_short_text( 'PrdSupVis' ).

          "Pour time
          lo_column_mm ?= lo_columns_mm->get_column( 'POUR_TIME' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          "Time_stamp
          lo_column_mm ?= lo_columns_mm->get_column( 'TIME_STAMP' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).
          lo_column_mm->set_long_text( 'Time stamp' ).
          lo_column_mm->set_medium_text( 'TimeStamp' ).
          lo_column_mm->set_short_text( 'TimeStmp' ).

          "Furnace Capacity
          lo_column_mm ?= lo_columns_mm->get_column( 'FUR_CAP' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).
          lo_column_mm->set_long_text( 'Furnace Capacity' ).
          lo_column_mm->set_medium_text( 'Furnace Capacity' ).
          lo_column_mm->set_short_text( 'Fur.Cap' ).

          "Capacity requirement
          lo_column_mm ?= lo_columns_mm->get_column( 'CAP_REQU' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).
          lo_column_mm->set_long_text( 'Capacity Requ./HR' ).
          lo_column_mm->set_medium_text( 'CapReq/HR' ).
          lo_column_mm->set_short_text( 'CapReq' ).

          "Number of heat required
          lo_column_mm ?= lo_columns_mm->get_column( 'NO_HEAT' ).
          lo_column_mm->set_long_text( 'No.Of.Heat' ).
          lo_column_mm->set_medium_text( 'No.Of.Heat' ).
          lo_column_mm->set_short_text( 'No.Of.Heat' ).

          "Planned start date
          lo_column_mm ?= lo_columns_mm->get_column( 'P_GSTRP' ).
          lo_column_mm->set_long_text( 'Planned Start Date' ).
          lo_column_mm->set_medium_text( 'Plnd Start Date' ).
          lo_column_mm->set_short_text( 'PlnStrtDt' ).

          "Planned finish date
          lo_column_mm ?= lo_columns_mm->get_column( 'P_GLTRP' ).
          lo_column_mm->set_long_text( 'Planned Finish Date' ).
          lo_column_mm->set_medium_text( 'Plnd Finish Date' ).
          lo_column_mm->set_short_text( 'PlnFinshDt' ).

          "comp_cap_day
          lo_column_mm ?= lo_columns_mm->get_column( 'COMP_CAP_DAY' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).
          lo_column_mm->set_long_text( 'Component capacity/day' ).
          lo_column_mm->set_medium_text( 'Component cap/day' ).
          lo_column_mm->set_short_text( 'Cmp.cap/dy' ).

          "qap_no
          lo_column_mm ?= lo_columns_mm->get_column( 'QAP_NO' ).
          lo_column_mm->set_long_text( 'QAP No.' ).
          lo_column_mm->set_medium_text( 'QAP No.' ).
          lo_column_mm->set_short_text( 'QAP No.' ).
***BOC by mounikaV 10.07.2025
          "Schedule Start Date
          lo_column_mm ?= lo_columns_mm->get_column( 'GSTRP' ).
          lo_column_mm->set_long_text( 'Schedule Start Date' ).
          lo_column_mm->set_medium_text( 'Schedule Start Date' ).
          lo_column_mm->set_short_text( 'SchStDt' ).

          "Schedule End Date
          lo_column_mm ?= lo_columns_mm->get_column( 'GLTRP' ).
          lo_column_mm->set_long_text( 'Schedule End Date' ).
          lo_column_mm->set_medium_text( 'Schedule End Date' ).
          lo_column_mm->set_short_text( 'SchEdDt' ).
***EOC by mounikaV 10.07.2025
***BOC by mounikaV 03.07.2025
          "Planned Order
          lo_column_mm ?= lo_columns_mm->get_column( 'PLNUM' ).
          lo_column_mm->set_long_text( 'Planned Order' ).
          lo_column_mm->set_medium_text( 'Planned Order' ).
          lo_column_mm->set_short_text( 'Plan Ord' ).

          "Set Number
          lo_column_mm ?= lo_columns_mm->get_column( 'ZSET' ).
          lo_column_mm->set_long_text( 'Set No.' ).
          lo_column_mm->set_medium_text( 'Set No.' ).
          lo_column_mm->set_short_text( 'Set No.' ).

          "Basic Start Date
          lo_column_mm ?= lo_columns_mm->get_column( 'PSTTR' ).
          lo_column_mm->set_long_text( 'Basic Start Date' ).  "'Planned Start Date'  changed by mounikaV 10.07.2025
          lo_column_mm->set_medium_text( 'Basic Start Date' ).
          lo_column_mm->set_short_text( 'BStDt' ).

          "Basic End Date
          lo_column_mm ?= lo_columns_mm->get_column( 'PEDTR' ).
          lo_column_mm->set_long_text( 'Basic Finish Date' ).  "'Planned End Date' changed by mounikaV 10.07.2025
          lo_column_mm->set_medium_text( 'Basic Finish Date' ).
          lo_column_mm->set_short_text( 'BEndDt' ).

          lo_column_mm ?= lo_columns_mm->get_column( 'CAP_IN_30_DAYS' ).    "added by mounikaV 18.06.2025
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'UOM_OF_CAP_30_DY' ).  "added by mounikaV 18.06.2025
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'ACTUAL_CAPACITY' ).    "added by mounikaV 18.06.2025
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'UOM' ).                "added by mounikaV 18.06.2025
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

***EOC by mounikaV 03.07.2025

          lo_column_mm ?= lo_columns_mm->get_column( 'COLR_NM' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'CHECK' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'CELLCOLOR' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'NO_HEAT' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'CORE_STOCK' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

          lo_column_mm ?= lo_columns_mm->get_column( 'CORE_RESV' ).
          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).

*          lo_column_mm ?= lo_columns_mm->get_column( 'DISPO' ).
*          lo_column_mm->set_visible( value = if_salv_c_bool_sap=>false ).
        CATCH cx_salv_not_found.
        CATCH cx_salv_existing.
        CATCH cx_salv_data_error.
      ENDTRY.
      "Display moltan metal report
      lo_gr_alv_mm->display( ).

    ELSEIF sy-ucomm = 'WORKCENTER'.

      lo_selections = lo_gr_alv->get_selections( ).
      lt_rows = lo_selections->get_selected_rows( ).

      SORT gt_wrkctr BY aufnr.
      IF lt_rows IS NOT INITIAL.
        TRY.
            DATA(gs_rows) = lt_rows[ 1 ].
            CLEAR gs_final.
            gs_final = gt_final[ gs_rows ].
            IF gs_final IS NOT INITIAL.
              CLEAR gs_wrkctr.
              TRY.

                  "Get all respected work center data
                  CLEAR gt_wrkctr_final.
                  LOOP AT gt_wrkctr ASSIGNING FIELD-SYMBOL(<fs_wrkctr1>) WHERE aufnr = gs_final-aufnr.
                    gs_wrkctr = <fs_wrkctr1>.
                    IF gs_wrkctr IS NOT INITIAL.
                      IF gs_wrkctr-rem_cap_day_wrk < 0.
                        gs_wrkctr-cellcolor = VALUE #( ( color-col = '6'"Red
                                                            color-int = '1'
                                                            color-inv = '0'
                                                        ) ).
                      ENDIF.
                      APPEND gs_wrkctr TO gt_wrkctr_final.
                      CLEAR gs_wrkctr.
                    ENDIF.
                  ENDLOOP.
                  SORT gt_wrkctr_final BY rem_cap_day_wrk DESCENDING.
                CATCH cx_sy_itab_line_not_found.
                  MESSAGE 'Workcenter data not found' TYPE 'I'.
              ENDTRY.
            ENDIF.
          CATCH cx_sy_itab_line_not_found.
            MESSAGE 'Workcenter data not found' TYPE 'I'.
        ENDTRY.
*****************SOC by Akash Sharma on 07.09.2025*********************
        lr_inuse = VALUE #( FOR ls_wkr IN gt_wrkctr_final
                             ( sign   = 'I'
                               option = 'EQ'
                               low    = ls_wkr-in_use ) ).

        IF gt_wrkctr_final[] IS NOT INITIAL.
          SELECT FROM caufv AS c
            INNER JOIN jest AS j
            ON c~objnr = j~objnr
            FIELDS
            c~aufnr,
            c~objnr,
            j~stat
*            FOR ALL ENTRIES IN @gt_wrkctr_final
            WHERE c~aufnr IN @lr_inuse
*         AND a~dwerk = '1041'
             AND j~stat IN ('I0076')
             AND j~inact = ''"Active status
*              AND u~auart IN @lt_range
*         AND t~spras = 'E'
           INTO TABLE @DATA(lt_refr_w).

          IF lt_refr_w IS NOT INITIAL.
            REFRESH lr_aufnr1.
            lr_aufnr1 = VALUE #( FOR ls_refr1 IN lt_refr_w
                              ( sign   = 'I'
                                option = 'EQ'
                                low    = ls_refr1-aufnr ) ).

            DELETE gt_wrkctr_final WHERE in_use IN lr_aufnr1.
            COMMIT WORK.

          ENDIF.
        ENDIF.
*****************EOC by Akash Sharma on 07.09.2025*********************

        "Show workcenter report
        IF gt_wrkctr_final IS NOT INITIAL.
          REFRESH gt_wrkctr_temp[].
          gt_wrkctr_temp[] = CORRESPONDING #( gt_wrkctr_final ).

          "Display molten metal report.
          DATA: lo_gr_alv_wk       TYPE REF TO cl_salv_table,
                lo_columns_wk      TYPE REF TO cl_salv_columns,
                lo_column_wk       TYPE REF TO cl_salv_column_table,
                lo_gr_functions_wk TYPE REF TO cl_salv_functions_list,
                lo_events_wk       TYPE REF TO cl_salv_events_table,
                lo_aggr_wk         TYPE REF TO cl_salv_aggregations.

          "     Create the ALV object
          TRY.
              CALL METHOD cl_salv_table=>factory
                IMPORTING
                  r_salv_table = lo_gr_alv_wk
                CHANGING
                  t_table      = gt_wrkctr_temp.     "gt_wrkctr_final.
            CATCH cx_salv_msg.
          ENDTRY.

          CALL METHOD lo_gr_alv_wk->get_event
            RECEIVING
              value = DATA(lo_event_wk).

*               Show all default buttons of ALV
          lo_gr_functions_wk = lo_gr_alv_wk->get_functions( ).
          lo_gr_functions_wk->set_all( abap_true ).
*               Apply zebra style to lv_rows
          lo_display_wk = lo_gr_alv_wk->get_display_settings( ).
          lo_display_wk->set_striped_pattern( cl_salv_display_settings=>true ).
          lo_display_wk->set_list_header('Work-Center Dashboard').
*               Fit the columns
          lo_columns_wk = lo_gr_alv_wk->get_columns( ).
          lo_columns_wk->set_optimize( 'X' ).
          lo_events_wk = lo_gr_alv_wk->get_event( ).

          TRY.
              lo_gr_alv_wk->get_columns( )->set_color_column( value = 'CELLCOLOR' ).
              "WRKCTR
              lo_column_wk ?= lo_columns_wk->get_column( 'WRKCTR' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wk->set_long_text( 'Work Center' ).
              lo_column_wk->set_medium_text( 'Work Center' ).
              lo_column_wk->set_short_text( 'WrkCent' ).


              "WRK_CNT_GRP
              lo_column_wk ?= lo_columns_wk->get_column( 'WRK_CNT_GRP' ).
              lo_column_wk->set_long_text( 'Work Center Group' ).
              lo_column_wk->set_medium_text( 'Work Center Grp' ).
              lo_column_wk->set_short_text( 'WrkCentGrp' ).



*AVAL_FR_7DY
              lo_column_wk ?= lo_columns_wk->get_column( 'AVAL_FR_7DY' ).
              lo_column_wk->set_long_text( 'Define Capacity in Time (7days)' ).
              lo_column_wk->set_medium_text( 'Cap7Days' ).
              lo_column_wk->set_short_text( 'Cap7Days' ).

              "UOM_AVAL_7_DY
              lo_column_wk ?= lo_columns_wk->get_column( 'UOM_AVAL_7_DY' ).
              lo_column_wk->set_long_text( 'UoM' ).
              lo_column_wk->set_medium_text( 'UoM' ).
              lo_column_wk->set_short_text( 'UoM' ).

*CAP_IN_7_DAYS
              lo_column_wk ?= lo_columns_wk->get_column( 'CAP_IN_7_DAYS' ).
              lo_column_wk->set_long_text( 'Capacity in Qty for 7 Days' ).
              lo_column_wk->set_medium_text( 'Cap. in Qty 7 Days' ).
              lo_column_wk->set_short_text( 'Cap7Days' ).


              "UOM_OF_CAP_7_DY
              lo_column_wk ?= lo_columns_wk->get_column( 'UOM_OF_CAP_7_DY' ).
              lo_column_wk->set_long_text( 'UoM' ).
              lo_column_wk->set_medium_text( 'UoM' ).
              lo_column_wk->set_short_text( 'UoM' ).



              "IN_USE
              lo_column_wk ?= lo_columns_wk->get_column( 'IN_USE' ).
              lo_column_wk->set_long_text( 'Assigned Order' ).
              lo_column_wk->set_medium_text( 'Assigned Order' ).
              lo_column_wk->set_short_text( 'AsgnOrd' ).

              "REL_DT
              lo_column_wk ?= lo_columns_wk->get_column( 'REL_DT' ).
              lo_column_wk->set_long_text( 'Actual Release date' ).
              lo_column_wk->set_medium_text( 'Actual Rel. Date' ).
              lo_column_wk->set_short_text( 'ActRelDt' ).

              "REM_CAP
              lo_column_wk ?= lo_columns_wk->get_column( 'REM_CAP' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              "REM_CAP_WRK
              lo_column_wk ?= lo_columns_wk->get_column( 'REM_CAP_WRK' ).
              lo_column_wk->set_long_text( 'Estimated remaining cap.' ).
              lo_column_wk->set_medium_text( 'Estimated remn. cap.' ).
              lo_column_wk->set_short_text( 'EstRemCap' ).


              "UOM_OF_CAP_7_DY
              lo_column_wk ?= lo_columns_wk->get_column( 'UOM_OF_CAP_7_DYS' ).
              lo_column_wk->set_long_text( 'UoM' ).
              lo_column_wk->set_medium_text( 'UoM' ).
              lo_column_wk->set_short_text( 'UoM' ).

              "REM_CAP_DAY
              lo_column_wk ?= lo_columns_wk->get_column( 'REM_CAP_DAY' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              "REM_CAP_DAY_WRK
              lo_column_wk ?= lo_columns_wk->get_column( 'REM_CAP_DAY_WRK' ).
              lo_column_wk->set_sign( 'X' ).
              lo_column_wk->set_long_text( 'Remaining capcity of the day' ).
              lo_column_wk->set_medium_text( 'Remainin. Cap of Day' ).
              lo_column_wk->set_short_text( 'RemCapOfDy' ).

***BOC by mounikaV 10.07.2025
              "Schedule Start Date
              lo_column_wk ?= lo_columns_wk->get_column( 'GSTRP' ).
              lo_column_wk->set_long_text( 'Schedule Start Date' ).
              lo_column_wk->set_medium_text( 'Schedule Start Date' ).
              lo_column_wk->set_short_text( 'SchStDt' ).

              "Schedule End Date
              lo_column_wk ?= lo_columns_wk->get_column( 'GLTRP' ).
              lo_column_wk->set_long_text( 'Schedule End Date' ).
              lo_column_wk->set_medium_text( 'Schedule End Date' ).
              lo_column_wk->set_short_text( 'SchEdDt' ).
***EOC by mounikaV 10.07.2025

              "UOM
              lo_column_wk ?= lo_columns_wk->get_column( 'UOM' ).
              lo_column_wk->set_long_text( 'UoM' ).
              lo_column_wk->set_medium_text( 'UoM' ).
              lo_column_wk->set_short_text( 'UoM' ).

              "EST_REM_CAP_QTY
              lo_column_wk ?= lo_columns_wk->get_column( 'EST_REM_CAP_QTY' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).
*              lo_column_wk->set_long_text( 'Estimated remaining capacity in qty' ).
*              lo_column_wk->set_medium_text( 'Est.Remin.Cap in Qty' ).
*              lo_column_wk->set_short_text( 'EstRmCpqty' ).

              "CAP_HR
              lo_column_wk ?= lo_columns_wk->get_column( 'CAP_HR' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).
*              lo_column_wk->set_long_text( 'Capacity of Workcenter' ).
*              lo_column_wk->set_medium_text( 'Cap. of WrkCenter' ).
*              lo_column_wk->set_short_text( 'CapWrkCent' ).


              "ORD_COMPE_DT
              lo_column_wk ?= lo_columns_wk->get_column( 'ORD_COMPE_DT' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).
*              lo_column_wk->set_long_text( 'Estimated order completion date' ).
*              lo_column_wk->set_medium_text( 'EstimatedOrd.comp dt' ).
*              lo_column_wk->set_short_text( 'EtOrdComdt' ).

              lo_column_wk ?= lo_columns_wk->get_column( 'CELLCOLOR' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'AUFNR' ).
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'AVAL_FR_30DY' ).     "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'AVAL_FR_30DY' ).     "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>true ).

              lo_column_wk ?= lo_columns_wk->get_column( 'UOM_AVAL_30_DY' ).   "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'CAP_IN_30_DAYS' ).   "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'UOM_OF_CAP_30_DY' ). "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'IGMNG' ).            "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wk ?= lo_columns_wk->get_column( 'GAMNG' ).           "added by mounikaV 18.06.2025
              lo_column_wk->set_visible( value = if_salv_c_bool_sap=>false ).


            CATCH cx_salv_not_found.
            CATCH cx_salv_existing.
            CATCH cx_salv_data_error.
          ENDTRY.
          lo_gr_alv_wk->set_screen_popup(
            EXPORTING
              start_column = 1
              end_column   = 110
              start_line   = 1
              end_line     = 50
          ).
          "Display report
          lo_gr_alv_wk->display( ).
        ELSE.
          MESSAGE 'Workcenter data not found' TYPE 'I'.
        ENDIF.
      ELSE.
        MESSAGE 'Please select at least one production order' TYPE 'I'.
      ENDIF.


*    ELSEIF sy-ucomm = 'RELEASE'.

    ELSEIF sy-ucomm = 'PATTERNSTS'.
      IF gt_final IS NOT INITIAL.
        DATA: r_equnr  TYPE ztty_equnr,
              ls_equnr TYPE zstr_equnr.

        SELECT FROM afko AS a
                INNER JOIN plfh AS p
                ON a~plnnr = p~plnnr
                AND a~zaehl = p~zaehl
                INNER JOIN crve_a AS c
                ON p~objid = c~objid
                FIELDS
                a~aufnr,
                a~plnnr,
                a~zaehl,
                p~objid,
                c~equnr
                FOR ALL ENTRIES IN @gt_final
                WHERE aufnr = @gt_final-aufnr
                INTO TABLE @DATA(gt_equi).
        IF gt_equi IS NOT INITIAL.
          DELETE ADJACENT DUPLICATES FROM gt_equi COMPARING equnr.
          LOOP AT gt_equi ASSIGNING FIELD-SYMBOL(<fs_equi>).

            ls_equnr = VALUE #( sign = 'I'
                                option = 'EQ'
                                low = <fs_equi>-equnr  ).
            APPEND ls_equnr TO r_equnr.
            CLEAR ls_equnr.

          ENDLOOP.

          IF r_equnr IS NOT INITIAL.

            SUBMIT zpp_foun_ptrn_status_rpt WITH so_eqpno IN r_equnr AND RETURN.

          ENDIF.
        ELSE.
          MESSAGE 'Equipment data not available' TYPE 'I'.
        ENDIF.
      ENDIF.

    ELSEIF sy-ucomm = 'REFRESH'.
      SELECT FROM afpo AS a
        INNER JOIN caufv AS c
        ON a~aufnr = c~aufnr
        INNER JOIN jest AS j
        ON c~objnr = j~objnr
        INNER JOIN tj02t AS t
        ON j~stat = t~istat
        FIELDS
        a~aufnr,
        c~objnr,
        j~stat,
        t~txt30
        FOR ALL ENTRIES IN @gt_final[]
       WHERE a~aufnr = @gt_final-aufnr
         AND a~dwerk = '1830'
*         AND a~dwerk = '1041'
         AND j~stat IN ('I0001','I0002')
         AND j~inact = ''"Active status
*              AND u~auart IN @lt_range
         AND t~spras = 'E'
         AND a~ltrmp >= @from_dt
       INTO TABLE @DATA(gt_final_refresh)

        .
      IF gt_final_refresh IS NOT INITIAL.

        DATA dref1 TYPE REF TO zstr_prod_ord.
        CREATE DATA dref1 TYPE zstr_prod_ord.
        ASSIGN dref1->* TO FIELD-SYMBOL(<fs_final5>).
        LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_final6>).
          TRY.
              DATA(ls_refresh) = gt_final_refresh[ aufnr = <fs_final6>-aufnr ].
              IF <fs_final6>-ord_sts <> ls_refresh-txt30.
                <fs_final6>-ord_sts = ls_refresh-txt30.
                CLEAR gs_db_final.
                gs_db_final = VALUE #( aufnr = <fs_final6>-aufnr
                                matnr = <fs_final6>-matnr
                                maktx = <fs_final6>-maktx
                                vbeln = <fs_final6>-vbeln
                                kdpos = <fs_final6>-kdpos
                                oamisi = <fs_final6>-oamisi
                                ltrmp = <fs_final6>-ltrmp
                                due_days = <fs_final6>-due_days_sld         "++ by Akash Sharma on 19.08.2025
                                gstrp = <fs_final6>-gstrp
                                gltrp = <fs_final6>-gltrp
                                auart = <fs_final6>-auart
                                prior_dm = <fs_final6>-prior
                                moc = <fs_final6>-moc
                                core_stock = <fs_final6>-core_stock
                                core_resv = <fs_final6>-core_resv
                                cap_chk = <fs_final6>-cap_chk
                                ord_sts = <fs_final6>-ord_sts
                                ftrmi = <fs_final6>-ftrmi
                                psmng = <fs_final6>-psmng
                                meins = <fs_final6>-meins
                                wemng = <fs_final6>-wemng
                                rem_qty = <fs_final6>-rem_qty
                                fevor = <fs_final6>-fevor
                                time_stamp = <fs_final6>-time_stamp
                                fur_cap = <fs_final6>-fur_cap
                                cap_requ = <fs_final6>-cap_requ
                                no_heat = <fs_final6>-no_heat
                                colr_nm = <fs_final6>-colr_nm
                                username = sy-uname
                                date_dm = sy-datum
                                time = sy-uzeit
***BOC by mounikaV 03.07.2025
                                plnum = <fs_final6>-plnum
                                zset = <fs_final6>-zset
                                psttr = <fs_final6>-psttr
                                pedtr = <fs_final6>-pedtr
***EOC by mounikaV 03.07.2025
                            ).
*                MODIFY zpp_prod_ord FROM gs_db_final.
                CLEAR gs_db_final_log.
                gs_db_final_log = CORRESPONDING #( gs_db_final ).
                MODIFY zpp_prod_ord_log FROM gs_db_final_log.
              ENDIF.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.
        ENDLOOP.
        lo_gr_alv->refresh( ).
      ENDIF.
    ELSEIF sy-ucomm = 'PLVL' OR sy-ucomm = 'RLVL' OR sy-ucomm = 'FLVL'  OR sy-ucomm = 'DLVL'
        OR sy-ucomm = 'CORELVL' OR sy-ucomm = 'MOULDLVL'  .
      IF gt_final IS NOT INITIAL.

        DATA : lt_range_moc TYPE RANGE OF zmat_moc,
               ls_range_moc LIKE LINE OF lt_range_moc,
               lv_title     TYPE lvc_title.
        DATA gt_mat_lvl_data    TYPE ztty_prod_ord.
        DATA:
          lv_setid   TYPE setid,
          lv_setname TYPE char15,
          lt_set_val TYPE TABLE OF rgsb4.
        CASE sy-ucomm.
          WHEN 'PLVL'.
            lv_setname = 'ZSET_P_LEVEL'.
            lv_title = 'P Level Material'.
          WHEN 'RLVL'.
            lv_setname = 'ZSET_R_LEVEL'.
            lv_title = 'R Level Material'.
          WHEN 'FLVL'.
            lv_setname = 'ZSET_F_LEVEL'.
            lv_title = 'F Level Material'.
          WHEN 'DLVL'.
            lv_setname = 'ZSET_D_LEVEL'.
            lv_title = 'D Level Material'.
          WHEN 'CORELVL'.
            lv_setname = 'ZSET_CORE_LEVEL'.
            lv_title = 'Core Level Material'.
          WHEN 'MOULDLVL'.
            lv_setname = 'ZSET_MOLD_LEVEL'.
            lv_title = 'Mold Level Material'.
        ENDCASE.

        "Get MOC values
        CALL FUNCTION 'G_SET_GET_ID_FROM_NAME'
          EXPORTING
            shortname                = lv_setname
          IMPORTING
            new_setid                = lv_setid
          EXCEPTIONS
            no_set_found             = 1
            no_set_picked_from_popup = 2
            wrong_class              = 3
            wrong_subclass           = 4
            table_field_not_found    = 5
            fields_dont_match        = 6
            set_is_empty             = 7
            formula_in_set           = 8
            set_is_dynamic           = 9
            OTHERS                   = 10.
        IF sy-subrc <> 0.
*           Implement suitable error handling here
        ENDIF.
        IF lv_setid IS NOT INITIAL.

          CALL FUNCTION 'G_SET_GET_ALL_VALUES'
            EXPORTING
              setnr         = lv_setid
            TABLES
              set_values    = lt_set_val
            EXCEPTIONS
              set_not_found = 1
              OTHERS        = 2.
          IF sy-subrc <> 0.
*           Implement suitable error handling here
          ELSEIF sy-subrc = 0.
            CLEAR lt_range_moc.
            LOOP AT lt_set_val ASSIGNING FIELD-SYMBOL(<fs_set_val>).
              ls_range_moc-sign = 'I'.
              ls_range_moc-option = 'EQ'.
              ls_range_moc-low = <fs_set_val>-from.
              APPEND ls_range_moc TO lt_range_moc.
              CLEAR ls_range_moc.
            ENDLOOP.
          ENDIF.
        ENDIF.

        gt_mat_lvl_data = gt_final.
        DELETE gt_mat_lvl_data WHERE dispo NOT IN lt_range_moc.
        IF gt_mat_lvl_data IS NOT INITIAL.
          "Display molten metal report.
          DATA: lo_gr_alv_mat_lvl       TYPE REF TO cl_salv_table,
                lo_columns_mat_lvl      TYPE REF TO cl_salv_columns,
                lo_column_mat_lvl       TYPE REF TO cl_salv_column_table,
                lo_gr_functions_mat_lvl TYPE REF TO cl_salv_functions_list,
                lo_events_mat_lvl       TYPE REF TO cl_salv_events_table,
                lo_aggr_mat_lvl         TYPE REF TO cl_salv_aggregations.

          "     Create the ALV object
          TRY.
              CALL METHOD cl_salv_table=>factory
                IMPORTING
                  r_salv_table = lo_gr_alv_mat_lvl
                CHANGING
                  t_table      = gt_mat_lvl_data.
            CATCH cx_salv_msg.
          ENDTRY.

          CALL METHOD lo_gr_alv_mat_lvl->get_event
            RECEIVING
              value = DATA(lo_event_mat_lvl).

*                            Show all default buttons of ALV
          lo_gr_functions_mat_lvl = lo_gr_alv_mat_lvl->get_functions( ).
          lo_gr_functions_mat_lvl->set_all( abap_true ).
*                            Apply zebra style to lv_rows
          lo_display_mat_lvl = lo_gr_alv_mat_lvl->get_display_settings( ).
          lo_display_mat_lvl->set_striped_pattern( cl_salv_display_settings=>true ).
          lo_display_mat_lvl->set_list_header( lv_title ).
*                            Fit the columns
          lo_columns_mat_lvl = lo_gr_alv_mat_lvl->get_columns( ).
          lo_columns_mat_lvl->set_optimize( 'X' ).
          lo_events_mat_lvl = lo_gr_alv_mat_lvl->get_event( ).

          TRY.

              lo_gr_alv_mat_lvl->get_columns( )->set_color_column( value = 'CELLCOLOR' ).

*                            Change the properties of the Columns CHECK
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CHECK' ).
              lo_column_mat_lvl->set_cell_type( if_salv_c_cell_type=>checkbox_hotspot ).
              lo_column_mat_lvl->set_output_length( 10 ).

              "MOC
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'MOC' ).
              lo_column_mat_lvl->set_long_text( 'MOC' ).
              lo_column_mat_lvl->set_medium_text( 'MOC' ).
              lo_column_mat_lvl->set_short_text( 'MOC' ).

              "CAP_IN_7_DAYS
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CAP_IN_7_DAYS' ).
              lo_column_mat_lvl->set_long_text( 'Capacity in Qty for 7 Days' ).
              lo_column_mat_lvl->set_medium_text( 'Cap. in Qty 7 Days' ).
              lo_column_mat_lvl->set_short_text( 'Cap7Days' ).

              "UOM_OF_CAP_7_DY
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'UOM_OF_CAP_7_DY' ).
              lo_column_mat_lvl->set_long_text( 'UoM' ).
              lo_column_mat_lvl->set_medium_text( 'UoM' ).
              lo_column_mat_lvl->set_short_text( 'UoM' ).

              "LTRMP
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'LTRMP' ).
              lo_column_mat_lvl->set_long_text( 'Schedule line date' ).
              lo_column_mat_lvl->set_medium_text( 'Sche.LnDt' ).
              lo_column_mat_lvl->set_short_text( 'Sch.Ln.Dt' ).

              "DUE_DAYS
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'DUE_DAYS_SED' ).
              lo_column_mat_lvl->set_long_text( 'Due Days SED' ).
              lo_column_mat_lvl->set_medium_text( 'Due Days SED' ).
              lo_column_mat_lvl->set_short_text( 'DueDaysSED' ).

              "DUE_DAYS
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'DUE_DAYS_SLD' ).
              lo_column_mat_lvl->set_long_text( 'Due Days SLD' ).
              lo_column_mat_lvl->set_medium_text( 'Due Days SLD' ).
              lo_column_mat_lvl->set_short_text( 'DueDaysSLD' ).

              "KDAUF
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'VBELN' ).
              lo_column_mat_lvl->set_long_text( 'Sales order no.' ).
              lo_column_mat_lvl->set_medium_text( 'Sales ord. no' ).
              lo_column_mat_lvl->set_short_text( 'SalesOrdNo' ).

              "OAMISI
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'OAMISI' ).
              lo_column_mat_lvl->set_long_text( 'OAMISI' ).
              lo_column_mat_lvl->set_medium_text( 'OAMISI' ).
              lo_column_mat_lvl->set_short_text( 'OAMISI' ).

              "AUART
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'AUART' ).
              lo_column_mat_lvl->set_long_text( 'Order identification' ).
              lo_column_mat_lvl->set_medium_text( 'Ord.Ident.' ).
              lo_column_mat_lvl->set_short_text( 'Ord.Idnet.' ).

              "Order status
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'ORD_STS' ).
              lo_column_mat_lvl->set_long_text( 'Production order status' ).
              lo_column_mat_lvl->set_medium_text( 'Prod. Ord. Sts' ).
              lo_column_mat_lvl->set_short_text( 'PrdOrdSts' ).

              "PRIOR
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'PRIOR' ).
              lo_column_mat_lvl->set_long_text( 'Priority' ).
              lo_column_mat_lvl->set_medium_text( 'Priority' ).
              lo_column_mat_lvl->set_short_text( 'Priority' ).

              "PSMNG
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'PSMNG' ).
              lo_column_mat_lvl->set_long_text( 'Prd.Ord.Tot.Qty' ).
              lo_column_mat_lvl->set_medium_text( 'Prd.Ord.Tot.Qty' ).
              lo_column_mat_lvl->set_short_text( 'PrdTotQty' ).

              "CHECK
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CHECK' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
*              lo_column_mat_lvl->set_long_text( 'Release' ).
*              lo_column_mat_lvl->set_medium_text( 'Release' ).
*              lo_column_mat_lvl->set_short_text( 'Release' ).

              "CAP_CHK
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CAP_CHK' ).
              lo_column_mat_lvl->set_long_text( 'Capacity Check' ).
              lo_column_mat_lvl->set_medium_text( 'Capcity Check' ).
              lo_column_mat_lvl->set_short_text( 'Cap.Chk' ).


              "WEMNG
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'WEMNG' ).
              lo_column_mat_lvl->set_long_text( 'Prd.Ord.DelvQty' ).
              lo_column_mat_lvl->set_medium_text( 'Prd.Ord.DelvQty' ).
              lo_column_mat_lvl->set_short_text( 'PrdDelvQty' ).

              "Prod ord Remaining qty
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'REM_QTY' ).
              lo_column_mat_lvl->set_long_text( 'Prd.Ord.RemQty' ).
              lo_column_mat_lvl->set_medium_text( 'Prd.Ord.RemQty' ).
              lo_column_mat_lvl->set_short_text( 'PrdRemQty' ).

              "Production supervisior
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'FEVOR' ).
              lo_column_mat_lvl->set_long_text( 'Prod.Supervisior' ).
              lo_column_mat_lvl->set_medium_text( 'PrdSuprVisor' ).
              lo_column_mat_lvl->set_short_text( 'PrdSupVis' ).

              "Pour time
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'POUR_TIME' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              "Time_stamp
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'TIME_STAMP' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'Time stamp' ).
              lo_column_mat_lvl->set_medium_text( 'TimeStamp' ).
              lo_column_mat_lvl->set_short_text( 'TimeStmp' ).

              "Furnace Capacity
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'FUR_CAP' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'Furnace Capacity' ).
              lo_column_mat_lvl->set_medium_text( 'Furnace Capacity' ).
              lo_column_mat_lvl->set_short_text( 'Fur.Cap' ).

              "ACTUAL_CAPACITY
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'ACTUAL_CAPACITY' ).
              lo_column_mat_lvl->set_sign( 'X' ).
              lo_column_mat_lvl->set_long_text( '7 Days Remaining Capacity' ).
              lo_column_mat_lvl->set_medium_text( '7 Days Remain.Cap' ).
              lo_column_mat_lvl->set_short_text( '7DysRmnCap' ).

              "UOM
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'UOM' ).
              lo_column_mat_lvl->set_long_text( 'UoM' ).
              lo_column_mat_lvl->set_medium_text( 'UoM' ).
              lo_column_mat_lvl->set_short_text( 'UoM' ).

              "UOM1
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'UOM1' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'UoM' ).
              lo_column_mat_lvl->set_medium_text( 'UoM' ).
              lo_column_mat_lvl->set_short_text( 'UoM' ).

              "UTILIZATION
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'UTILIZATION' ).
              lo_column_mat_lvl->set_long_text( 'Work center Utilization in %' ).
              lo_column_mat_lvl->set_medium_text( 'WrkCntr Utiliz in %' ).
              lo_column_mat_lvl->set_short_text( 'WrkCtrUtz%' ).

              "Capacity requirement
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CAP_REQU' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'Capacity Requ./HR' ).
              lo_column_mat_lvl->set_medium_text( 'CapReq/HR' ).
              lo_column_mat_lvl->set_short_text( 'CapReq' ).

              "Number of heat required
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'NO_HEAT' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'No.Of.Heat' ).
              lo_column_mat_lvl->set_medium_text( 'No.Of.Heat' ).
              lo_column_mat_lvl->set_short_text( 'No.Of.Heat' ).

              "Core stock
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CORE_STOCK' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              "Core reservation
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CORE_RESV' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'Core reserv.' ).
              lo_column_mat_lvl->set_medium_text( 'Core reserv.' ).
              lo_column_mat_lvl->set_short_text( 'CoReserv' ).

              "Core reservation
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'COLR_NM' ).
              lo_column_mat_lvl->set_long_text( 'Color name' ).
              lo_column_mat_lvl->set_medium_text( 'Color name' ).
              lo_column_mat_lvl->set_short_text( 'Color name' ).


              "comp_cap_day
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'COMP_CAP_DAY' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_mat_lvl->set_long_text( 'Component capacity/day' ).
              lo_column_mat_lvl->set_medium_text( 'Component cap/day' ).
              lo_column_mat_lvl->set_short_text( 'Cmp.cap/dy' ).

              "qap_no
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'QAP_NO' ).
              lo_column_mat_lvl->set_long_text( 'QAP No.' ).
              lo_column_mat_lvl->set_medium_text( 'QAP No.' ).
              lo_column_mat_lvl->set_short_text( 'QAP No.' ).

***BOC by mounikaV 03.07.2025
              "Planned Order
              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'PLNUM' ).
              lo_column_mat_lvl->set_long_text( 'Planned Order' ).
              lo_column_mat_lvl->set_medium_text( 'Planned Order' ).
              lo_column_mat_lvl->set_short_text( 'Plan Ord' ).

              "Set Number
              lo_column ?= lo_columns_mat_lvl->get_column( 'ZSET' ).
              lo_column->set_long_text( 'Set No.' ).
              lo_column->set_medium_text( 'Set No.' ).
              lo_column->set_short_text( 'Set No.' ).

              "Basic Start Date
              lo_column ?= lo_columns_mat_lvl->get_column( 'P_GSTRP' ).
              lo_column->set_long_text( 'Basic Start Date' ).
              lo_column->set_medium_text( 'Basic Start Date' ).
              lo_column->set_short_text( 'BasicStDt' ).

              "Basic End Date
              lo_column ?= lo_columns_mat_lvl->get_column( 'P_GLTRP' ).
              lo_column->set_long_text( 'Basic End Date' ).
              lo_column->set_medium_text( 'Basic End Date' ).
              lo_column->set_short_text( 'BasicEdDt' ).

              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CAP_IN_30_DAYS' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'UOM_OF_CAP_30_DY' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
***EOC by mounikaV 03.07.2025
***BOC by mounikaV 10.07.2025
              "Schedule Start Date
              lo_column ?= lo_columns_mat_lvl->get_column( 'GSTRP' ).
              lo_column->set_long_text( 'Schedule Start Date' ).
              lo_column->set_medium_text( 'Schedule Start Date' ).
              lo_column->set_short_text( 'SchStDt' ).

              "Schedule End Date
              lo_column ?= lo_columns_mat_lvl->get_column( 'GLTRP' ).
              lo_column->set_long_text( 'Schedule End Date' ).
              lo_column->set_medium_text( 'Schedule End Date' ).
              lo_column->set_short_text( 'SchEdDt' ).
***EOC by mounikaV 10.07.2025


              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'ORD_TYP' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CELLCOLOR' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'PEDTR' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'PSTTR' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'CELLCOLOR' ).
              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

*              lo_column_mat_lvl ?= lo_columns_mat_lvl->get_column( 'DISPO' ).
*              lo_column_mat_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

            CATCH cx_salv_not_found.
            CATCH cx_salv_existing.
            CATCH cx_salv_data_error.
          ENDTRY.
          lo_gr_alv_mat_lvl->set_screen_popup(
            EXPORTING
              start_column = 1
              end_column   = 150
              start_line   = 1
              end_line     = 150
          ).
          "Display report
          lo_gr_alv_mat_lvl->display( ).
        ELSE.
          MESSAGE 'Data is not available' TYPE 'I'.
        ENDIF.
      ENDIF.
    ELSEIF sy-ucomm = 'INDFUR' OR sy-ucomm = 'LAEMCORE' OR sy-ucomm = 'KLINE' OR  sy-ucomm = 'KBMMOLD'
       OR  sy-ucomm = 'HANDMOLD' OR  sy-ucomm = 'DLVLKLINE'  OR  sy-ucomm = 'DLVLKBBM'
       OR  sy-ucomm = 'DLVLHAND'  OR  sy-ucomm = 'DLVLSHM' OR  sy-ucomm = 'RLEVEL'
       OR  sy-ucomm = 'FLEVEL'  OR  sy-ucomm = 'PLEVEL' .
      DATA lv_wrk_cntr_grp_nm TYPE zde_wrk_cnt_grp.
      DATA lv_wrk_title     TYPE lvc_title.
      CASE sy-ucomm.
        WHEN 'INDFUR'.
          lv_wrk_cntr_grp_nm = 'INDUCTION FURNACE'.
        WHEN 'LAEMCORE'.
          lv_wrk_cntr_grp_nm = 'LAEMPE CORE'.
        WHEN 'KLINE'.
          lv_wrk_cntr_grp_nm = 'K-LINE MOLDING'.
        WHEN 'KBMMOLD'.
          lv_wrk_cntr_grp_nm = 'KBM MOLDING'.
        WHEN 'HANDMOLD'.
          lv_wrk_cntr_grp_nm = 'HAND MOLDING'.
        WHEN 'DLVLKLINE'.
          lv_wrk_cntr_grp_nm = 'D-LEVEL CASTING K-LINE'.
        WHEN 'DLVLKBBM'.
          lv_wrk_cntr_grp_nm = 'D-LEVEL CASTING KBM-LINE'.
        WHEN 'DLVLHAND'.
          lv_wrk_cntr_grp_nm = 'D-LEVEL CASTING HAND MOLDING'.
        WHEN 'DLVLSHM'.
          lv_wrk_cntr_grp_nm = 'D-Level Casting SHM'.
        WHEN 'RLEVEL'.
          lv_wrk_cntr_grp_nm = 'R-LEVEL'.
        WHEN 'FLEVEL'.
          lv_wrk_cntr_grp_nm = 'F-LEVEL'.
        WHEN 'PLEVEL'.
          lv_wrk_cntr_grp_nm = 'P-LEVEL'.
      ENDCASE.
      IF lv_wrk_cntr_grp_nm IS NOT INITIAL.
        lv_wrk_title = lv_wrk_cntr_grp_nm.
        "Check if the ZFOUN_WRK_CNT_DT table have entries for Work center group categarization.
        SELECT FROM zfoun_wrk_cnt_dt AS zfoun
               FIELDS
                 zfoun~*
               FOR ALL ENTRIES IN @gt_wrkctr
               WHERE zfoun~wrk_cnt = @gt_wrkctr-wrkctr
               AND wrk_cnt_grp = @lv_wrk_cntr_grp_nm
               INTO TABLE @DATA(gt_zfound_data).

        DATA(gt_final_wrk_grp) = gt_final.
        CLEAR gt_final_wrk_grp.

        LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_final_wrkctr_grp>).
          TRY.
              "Check if the Order no. exist in workcenter table
              DATA(ls_wrk_ctr_dt) = gt_wrkctr[ aufnr  = <fs_final_wrkctr_grp>-aufnr ] .
              TRY.
                  "Check if the Valid work center is there as per selection.
                  DATA(ls_zfound_data) = gt_zfound_data[ wrk_cnt = ls_wrk_ctr_dt-wrkctr ].
                  APPEND <fs_final_wrkctr_grp> TO gt_final_wrk_grp.
                CATCH cx_sy_itab_line_not_found.
              ENDTRY.
            CATCH cx_sy_itab_line_not_found.
          ENDTRY.
        ENDLOOP.


        IF gt_final_wrk_grp IS NOT INITIAL.
          "Display report
          "Display molten metal report.
          DATA: lo_gr_alv_wrk_grp_lvl       TYPE REF TO cl_salv_table,
                lo_columns_wrk_grp_lvl      TYPE REF TO cl_salv_columns,
                lo_column_wrk_grp_lvl       TYPE REF TO cl_salv_column_table,
                lo_gr_functions_wrk_grp_lvl TYPE REF TO cl_salv_functions_list,
                lo_events_wrk_grp_lvl       TYPE REF TO cl_salv_events_table,
                lo_aggr_wrk_grp_lvl         TYPE REF TO cl_salv_aggregations,
                lo_display_wrk_grp_lvl      TYPE REF TO cl_salv_display_settings.

          "     Create the ALV object
          TRY.
              CALL METHOD cl_salv_table=>factory
                IMPORTING
                  r_salv_table = lo_gr_alv_wrk_grp_lvl
                CHANGING
                  t_table      = gt_final_wrk_grp.
            CATCH cx_salv_msg.
          ENDTRY.

          CALL METHOD lo_gr_alv_wrk_grp_lvl->get_event
            RECEIVING
              value = DATA(lo_event_wrk_grp_lvl).

*                                Show all default buttons of ALV
          lo_gr_functions_wrk_grp_lvl = lo_gr_alv_wrk_grp_lvl->get_functions( ).
          lo_gr_functions_wrk_grp_lvl->set_all( abap_true ).
*                                Apply zebra style to lv_rows
          lo_display_wrk_grp_lvl = lo_gr_alv_wrk_grp_lvl->get_display_settings( ).
          lo_display_wrk_grp_lvl->set_striped_pattern( cl_salv_display_settings=>true ).
          lo_display_wrk_grp_lvl->set_list_header( lv_wrk_title ).
          CLEAR lv_wrk_title.
*                                Fit the columns
          lo_columns_wrk_grp_lvl = lo_gr_alv_wrk_grp_lvl->get_columns( ).
          lo_columns_wrk_grp_lvl->set_optimize( 'X' ).
          lo_events_wrk_grp_lvl = lo_gr_alv_wrk_grp_lvl->get_event( ).

          TRY.

              lo_gr_alv_wrk_grp_lvl->get_columns( )->set_color_column( value = 'CELLCOLOR' ).

*                                Change the properties of the Columns CHECK
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CHECK' ).
              lo_column_wrk_grp_lvl->set_cell_type( if_salv_c_cell_type=>checkbox_hotspot ).
              lo_column_wrk_grp_lvl->set_output_length( 10 ).

              "MOC
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'MOC' ).
              lo_column_wrk_grp_lvl->set_long_text( 'MOC' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'MOC' ).
              lo_column_wrk_grp_lvl->set_short_text( 'MOC' ).

              "CAP_IN_7_DAYS
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CAP_IN_7_DAYS' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Capacity in Qty for 7 Days' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Cap. in Qty 7 Days' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Cap7Days' ).

              "UOM_OF_CAP_7_DY
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'UOM_OF_CAP_7_DY' ).
              lo_column_wrk_grp_lvl->set_long_text( 'UoM' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'UoM' ).
              lo_column_wrk_grp_lvl->set_short_text( 'UoM' ).

              "LTRMP
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'LTRMP' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Schedule line date' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Sche.LnDt' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Sch.Ln.Dt' ).

              "DUE_DAYS
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'DUE_DAYS_SED' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Due Days SED' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Due Days SED' ).
              lo_column_wrk_grp_lvl->set_short_text( 'DueDaysSED' ).

              "DUE_DAYS
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'DUE_DAYS_SLD' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Due Days SLD' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Due Days SLD' ).
              lo_column_wrk_grp_lvl->set_short_text( 'DueDaysSLD' ).

              "KDAUF
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'VBELN' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Sales order no.' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Sales ord. no' ).
              lo_column_wrk_grp_lvl->set_short_text( 'SalesOrdNo' ).

              "OAMISI
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'OAMISI' ).
              lo_column_wrk_grp_lvl->set_long_text( 'OAMISI' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'OAMISI' ).
              lo_column_wrk_grp_lvl->set_short_text( 'OAMISI' ).

              "AUART
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'AUART' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Order identification' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Ord.Ident.' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Ord.Idnet.' ).

              "Order status
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'ORD_STS' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Production order status' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Prod. Ord. Sts' ).
              lo_column_wrk_grp_lvl->set_short_text( 'PrdOrdSts' ).

              "PRIOR
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'PRIOR' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Priority' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Priority' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Priority' ).

              "PSMNG
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'PSMNG' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Prd.Ord.Tot.Qty' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Prd.Ord.Tot.Qty' ).
              lo_column_wrk_grp_lvl->set_short_text( 'PrdTotQty' ).

              "CHECK
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CHECK' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
*                  lo_column_wrk_grp_lvl->set_long_text( 'Release' ).
*                  lo_column_wrk_grp_lvl->set_medium_text( 'Release' ).
*                  lo_column_wrk_grp_lvl->set_short_text( 'Release' ).

              "CAP_CHK
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CAP_CHK' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Capacity Check' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Capcity Check' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Cap.Chk' ).


              "WEMNG
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'WEMNG' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Prd.Ord.DelvQty' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Prd.Ord.DelvQty' ).
              lo_column_wrk_grp_lvl->set_short_text( 'PrdDelvQty' ).

              "Prod ord Remaining qty
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'REM_QTY' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Prd.Ord.RemQty' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Prd.Ord.RemQty' ).
              lo_column_wrk_grp_lvl->set_short_text( 'PrdRemQty' ).

              "Production supervisior
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'FEVOR' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Prod.Supervisior' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'PrdSuprVisor' ).
              lo_column_wrk_grp_lvl->set_short_text( 'PrdSupVis' ).

              "Pour time
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'POUR_TIME' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              "Time_stamp
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'TIME_STAMP' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'Time stamp' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'TimeStamp' ).
              lo_column_wrk_grp_lvl->set_short_text( 'TimeStmp' ).

              "Furnace Capacity
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'FUR_CAP' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'Furnace Capacity' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Furnace Capacity' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Fur.Cap' ).

              "ACTUAL_CAPACITY
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'ACTUAL_CAPACITY' ).
              lo_column_wrk_grp_lvl->set_sign( 'X' ).
              lo_column_wrk_grp_lvl->set_long_text( '7 Days Remaining Capacity' ).
              lo_column_wrk_grp_lvl->set_medium_text( '7 Days Remain.Cap' ).
              lo_column_wrk_grp_lvl->set_short_text( '7DysRmnCap' ).

              "UOM
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'UOM' ).
              lo_column_wrk_grp_lvl->set_long_text( 'UoM' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'UoM' ).
              lo_column_wrk_grp_lvl->set_short_text( 'UoM' ).

              "UOM1
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'UOM1' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'UoM' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'UoM' ).
              lo_column_wrk_grp_lvl->set_short_text( 'UoM' ).

              "UTILIZATION
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'UTILIZATION' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Work center Utilization in %' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'WrkCntr Utiliz in %' ).
              lo_column_wrk_grp_lvl->set_short_text( 'WrkCtrUtz%' ).

              "Capacity requirement
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CAP_REQU' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'Capacity Requ./HR' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'CapReq/HR' ).
              lo_column_wrk_grp_lvl->set_short_text( 'CapReq' ).

              "Number of heat required
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'NO_HEAT' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'No.Of.Heat' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'No.Of.Heat' ).
              lo_column_wrk_grp_lvl->set_short_text( 'No.Of.Heat' ).

              "Core stock
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CORE_STOCK' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              "Core reservation
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CORE_RESV' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'Core reserv.' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Core reserv.' ).
              lo_column_wrk_grp_lvl->set_short_text( 'CoReserv' ).

              "Core reservation
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'COLR_NM' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Color name' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Color name' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Color name' ).


              "comp_cap_day
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'COMP_CAP_DAY' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).
              lo_column_wrk_grp_lvl->set_long_text( 'Component capacity/day' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Component cap/day' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Cmp.cap/dy' ).

              "qap_no
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'QAP_NO' ).
              lo_column_wrk_grp_lvl->set_long_text( 'QAP No.' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'QAP No.' ).
              lo_column_wrk_grp_lvl->set_short_text( 'QAP No.' ).

***BOC by mounikaV 03.07.2025
              "Planned Order
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'PLNUM' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Planned Order' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Planned Order' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Plan Ord' ).

              "Set Number
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'ZSET' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Set No.' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Set No.' ).
              lo_column_wrk_grp_lvl->set_short_text( 'Set No.' ).

              "Basic Start Date
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'P_GSTRP' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Basic Start Date' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Basic Start Date' ).
              lo_column_wrk_grp_lvl->set_short_text( 'BasicStDt' ).

              "Basic End Date
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'P_GLTRP' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Planned End Date' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Planned End Date' ).
              lo_column_wrk_grp_lvl->set_short_text( 'BasicEdDt' ).
***EOC by mounikaV 03.07.2025
***BOC by mounikaV 10.07.2025
              "Schedule Start Date
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'GSTRP' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Schedule Start Date' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Schedule Start Date' ).
              lo_column_wrk_grp_lvl->set_short_text( 'SchStDt' ).

              "Schedule End Date
              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'GLTRP' ).
              lo_column_wrk_grp_lvl->set_long_text( 'Schedule End Date' ).
              lo_column_wrk_grp_lvl->set_medium_text( 'Schedule End Date' ).
              lo_column_wrk_grp_lvl->set_short_text( 'SchEdDt' ).
***EOC by mounikaV 10.07.2025

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'ORD_TYP' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CELLCOLOR' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'PEDTR' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'PSTTR' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CELLCOLOR' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'DISPO' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'CAP_IN_30_DAYS' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

              lo_column_wrk_grp_lvl ?= lo_columns_wrk_grp_lvl->get_column( 'UOM_OF_CAP_30_DY' ).
              lo_column_wrk_grp_lvl->set_visible( value = if_salv_c_bool_sap=>false ).

            CATCH cx_salv_not_found.
            CATCH cx_salv_existing.
            CATCH cx_salv_data_error.
          ENDTRY.
          lo_gr_alv_wrk_grp_lvl->set_screen_popup(
            EXPORTING
              start_column = 1
              end_column   = 150
              start_line   = 1
              end_line     = 150
          ).
          "Display report
          lo_gr_alv_wrk_grp_lvl->display( ).

        ELSE.
          MESSAGE 'No data found' TYPE 'I'.
        ENDIF.
      ENDIF.

    ENDIF.
  ENDMETHOD.



ENDCLASS.

START-OF-SELECTION.
  CLEAR lv_pdate.

  "Get the next 30 days
  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
    EXPORTING
      date      = sy-datum
      days      = '30'
      months    = '0'
      signum    = '+'
      years     = '0'
    IMPORTING
      calc_date = from_dt.
  .

  CALL METHOD lo_pro_ord->get_data
    EXPORTING
      im_ltrmp   = from_dt
    IMPORTING
      ex_final   = gt_final
      ex_wrkcntr = gt_wrkctr
      ex_ord_wrk = gt_ord_wrk.

  "Code change start for work center capacity.
*  TRY.
*      SORT gt_wrkctr BY aufnr wrkctr.
*      DATA(gt_wrkctr_cpy) = gt_wrkctr.
*      DATA(ls_wrkctr) = gt_wrkctr[ 1 ].
*      LOOP AT gt_wrkctr ASSIGNING FIELD-SYMBOL(<fs_wrkct>).
*        AT NEW wrkctr .
*          CLEAR ls_wrkctr.
*          ls_wrkctr = <fs_wrkct>.
*          ls_wrkctr-cap_hr = ls_wrkctr-cap_hr * 7.
*          <fs_wrkct>-cap_hr = <fs_wrkct>-cap_hr * 7.
*        ENDAT.
*        <fs_wrkct>-cap_hr = ls_wrkctr-cap_hr.
*        <fs_wrkct>-rem_cap_day = ls_wrkctr-cap_hr - <fs_wrkct>-rem_cap.
*        ls_wrkctr-cap_hr = <fs_wrkct>-rem_cap_day.
*      ENDLOOP.
*    CATCH cx_sy_itab_line_not_found.
*  ENDTRY.

  SORT gt_wrkctr BY aufnr.

  DATA lt_wrk TYPE SORTED TABLE OF zstr_wrkctr WITH UNIQUE KEY wrkctr.

  LOOP AT gt_wrkctr ASSIGNING FIELD-SYMBOL(<fs_wrk1>).
    INSERT <fs_wrk1> INTO TABLE lt_wrk.
  ENDLOOP.

  IF lt_wrk[] IS NOT INITIAL.
    SELECT FROM zfoun_wrk_cnt_dt AS zfoun
           FIELDS
             zfoun~*
*       FOR ALL ENTRIES IN @gt_wrkctr
             FOR ALL ENTRIES IN @lt_wrk
*       WHERE zfoun~wrk_cnt = @gt_wrkctr-wrkctr
             WHERE zfoun~wrk_cnt = @lt_wrk-wrkctr
           INTO TABLE @DATA(gt_zfound).
    IF gt_zfound IS NOT INITIAL.
      LOOP AT gt_wrkctr ASSIGNING FIELD-SYMBOL(<fs_wrk>).
        TRY.
            DATA(ls_zfound) = gt_zfound[ wrk_cnt = <fs_wrk>-wrkctr ].
            <fs_wrk>-wrk_cnt_grp = ls_zfound-wrk_cnt_grp.
            <fs_wrk>-aval_fr_7dy = ls_zfound-aval_fr_7_dy.
            <fs_wrk>-uom_aval_7_dy = ls_zfound-uom_aval_7_dy.
            <fs_wrk>-cap_in_7_days = ls_zfound-cap_in_7_days .
            <fs_wrk>-uom_of_cap_7_dy = ls_zfound-uom_of_cap_7_dy .
            <fs_wrk>-rem_cap_wrk = <fs_wrk>-est_rem_cap_qty.
            <fs_wrk>-uom_of_cap_7_dys = ls_zfound-uom_of_cap_7_dy .
            <fs_wrk>-rem_cap_day_wrk = ls_zfound-cap_in_7_days - <fs_wrk>-rem_cap_wrk.
            <fs_wrk>-uom = ls_zfound-uom_of_cap_7_dy .
          CATCH cx_sy_itab_line_not_found.
        ENDTRY.
      ENDLOOP.
    ENDIF.
  ENDIF.
  TRY.
      DATA(ls_wrkctr1) = gt_wrkctr[ 1 ].
      LOOP AT gt_wrkctr ASSIGNING FIELD-SYMBOL(<fs_wrkc>).
        AT NEW aufnr.
          CLEAR ls_wrkctr1.
          ls_wrkctr1-rem_cap_wrk = <fs_wrkc>-rem_cap_wrk.
          ls_wrkctr1-rem_cap_day_wrk = <fs_wrkc>-rem_cap_day_wrk.
          CONTINUE.
        ENDAT.
        <fs_wrkc>-rem_cap_day_wrk = ls_wrkctr1-rem_cap_day_wrk - <fs_wrkc>-rem_cap_wrk.
        ls_wrkctr1-rem_cap_day_wrk = <fs_wrkc>-rem_cap_day_wrk.
      ENDLOOP.
    CATCH cx_sy_itab_line_not_found.
  ENDTRY.

  TRY.
      DATA: gt_wrk_cpy TYPE SORTED TABLE OF zstr_wrkctr WITH UNIQUE KEY aufnr.

*      DATA(gt_wrk_cpy) = gt_wrkctr.
*      SORT gt_wrk_cpy BY aufnr rem_cap_day_wrk.
      SORT gt_wrkctr BY aufnr rem_cap_day_wrk.

      LOOP AT gt_wrkctr ASSIGNING FIELD-SYMBOL(<fs_wrk2>).
        INSERT <fs_wrk2> INTO TABLE gt_wrk_cpy.
      ENDLOOP.

      LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_fin1>).
        TRY.
            DATA(ls_wrk_cpy) = gt_wrk_cpy[ aufnr = <fs_fin1>-aufnr ].
            <fs_fin1>-actual_capacity = ls_wrk_cpy-rem_cap_day_wrk.
            <fs_fin1>-uom = ls_wrk_cpy-uom.
*            IF <fs_fin1>-fur_cap IS NOT INITIAL.
*              <fs_fin1>-uom1 = ls_wrk_cpy-uom.
*            ENDIF.
            IF <fs_fin1>-actual_capacity < 0.
              <fs_fin1>-cap_chk = 'Overloaded'.
*              EXIT.
            ELSEIF <fs_fin1>-actual_capacity = 0.
              <fs_fin1>-cap_chk = '100% Utilized'.
            ELSEIF <fs_fin1>-actual_capacity > 0.
              <fs_fin1>-cap_chk = 'Available'.
            ENDIF.
            <fs_fin1>-utilization = ( ( ls_wrk_cpy-cap_in_7_days - <fs_fin1>-actual_capacity ) / ls_wrk_cpy-cap_in_7_days ) * 100.
            <fs_fin1>-cap_in_7_days = ls_wrk_cpy-cap_in_7_days.
            <fs_fin1>-uom_of_cap_7_dy = ls_wrk_cpy-uom_of_cap_7_dy.
          CATCH cx_sy_itab_line_not_found.
        ENDTRY.
*        "Uses for Workcenter group policy
*        ls_aufnr-sign = 'I'.
*        ls_aufnr-option = 'EQ'.
*        ls_aufnr-low = <fs_fin1>-aufnr.
*        APPEND ls_aufnr TO lr_aufnr.
*        CLEAR ls_aufnr.
      ENDLOOP.
    CATCH cx_sy_itab_line_not_found.
  ENDTRY.

********************SOC by Akash Sharma on 25.07.2025*************************************
  IF gt_final[] IS NOT INITIAL.
    SELECT FROM caufv AS c
      INNER JOIN jest AS j
      ON c~objnr = j~objnr
      FIELDS
      c~aufnr,
      c~objnr,
      j~stat
      FOR ALL ENTRIES IN @gt_final
      WHERE c~aufnr = @gt_final-aufnr
*         AND a~dwerk = '1041'
       AND j~stat IN ('I0076')
       AND j~inact = ''"Active status
*              AND u~auart IN @lt_range
*         AND t~spras = 'E'
     INTO TABLE @DATA(lt_refr).

    IF lt_refr IS NOT INITIAL.
      lr_aufnr1 = VALUE #( FOR ls_refr IN lt_refr
                        ( sign   = 'I'
                          option = 'EQ'
                          low    = ls_refr-aufnr ) ).

      DELETE gt_final WHERE aufnr IN lr_aufnr1.
      COMMIT WORK.

    ENDIF.
  ENDIF.
********************EOC by Akash Sharma on 25.07.2025*************************************

  "Code changes end for work center capacity.

*  DELETE gt_final WHERE rem_qty IS INITIAL.
  DELETE gt_final WHERE rem_qty LE '0.000'.
  IF gt_final IS NOT INITIAL.
    SORT gt_final BY aufnr.
    DELETE ADJACENT DUPLICATES FROM gt_final COMPARING aufnr.

    CLEAR gt_final_back.
    LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_final1>) WHERE auart+0(4) = 'Back'.
      APPEND <fs_final1> TO gt_final_back.
      SORT gt_final_back BY prior.
    ENDLOOP.
    CLEAR gt_final_non_back.
    LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_final3>) WHERE auart+0(4) <> 'Back'.
      APPEND <fs_final3> TO gt_final_non_back.
    ENDLOOP.
    IF gt_final_non_back IS NOT INITIAL.
      SORT gt_final_non_back BY matnr.
      APPEND LINES OF gt_final_non_back TO gt_final_back.
    ENDIF.
    gt_final = gt_final_back.

*    SORT gt_final BY prior ltrmp .
    CLEAR gt_final_mmetal.
    LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_final>) WHERE matnr+0(5) = 'METAL'.
      APPEND <fs_final> TO gt_final_mmetal.
    ENDLOOP.


    TYPES: ty_auf TYPE aufnr.
    DATA: lr_auf TYPE RANGE OF ty_auf.

    REFRESH gt_final_sr.
    gt_final_sr[] = CORRESPONDING #( gt_final ).

    SELECT *
      FROM zpp_ppds_sr
      INTO TABLE @DATA(lt_pplog)
      FOR ALL ENTRIES IN @gt_final_sr
      WHERE aufnr = @gt_final_sr-aufnr
        AND matnr = @gt_final_sr-matnr.

    IF sy-subrc EQ 0.
      lr_auf = VALUE #( FOR ls_data IN lt_pplog
                       ( sign   = 'I'
                         option = 'EQ'
                         low    = ls_data-aufnr ) ).

      DELETE gt_final_sr WHERE aufnr IN lr_auf.
      COMMIT WORK.
    ENDIF.

    SELECT MAX( sr_num )
      FROM zpp_ppds_sr
      INTO @DATA(lv_count).

*    DELETE FROM zpp_ppds_sr.
*    COMMIT WORK.

    SORT gt_final BY gltrp prior.
    SORT gt_final_sr BY gltrp priority.

    LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_finsr>).  " WHERE matnr+0(5) = 'METAL'.

      READ TABLE gt_final_sr ASSIGNING FIELD-SYMBOL(<fs_sr>) WITH KEY aufnr = <fs_finsr>-aufnr
                                                                      matnr = <fs_finsr>-matnr.
      IF sy-subrc EQ 0.
        lv_count = lv_count + 1.
        <fs_sr>-sr_num    = lv_count.
        <fs_finsr>-sr_num = lv_count.
        <fs_sr>-rel_date  = sy-datum.
        <fs_sr>-priority  = <fs_finsr>-prior.
        <fs_sr>-check1    = <fs_finsr>-check.

      ELSE.
        READ TABLE lt_pplog INTO DATA(ls_pplog) WITH KEY aufnr = <fs_finsr>-aufnr
                                                         matnr = <fs_finsr>-matnr.
        IF sy-subrc EQ 0.
          <fs_finsr>-sr_num    = ls_pplog-sr_num.
        ENDIF.
      ENDIF.
    ENDLOOP.

    REFRESH gt_final_sr[].
    gt_final_sr[] = CORRESPONDING #( gt_final ).
    MODIFY zpp_ppds_sr FROM TABLE gt_final_sr[].
    COMMIT WORK AND WAIT.

*delete gt_final where sr
********************************************
********************************************
*Modify z table based on collected data.
*    SELECT * FROM zpp_ppds_log INTO TABLE @DATA(gt_prod_ord).
*    DATA ls_prod_log TYPE zpp_prod_ord_log.
*    LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_final9>).
*      CLEAR gs_db_final.
*      TRY.
*          DATA(gs_db_final1) = gt_prod_ord[ aufnr = <fs_final9>-aufnr ].
*          gs_db_final1 = VALUE #(
*                                  aufnr   = <fs_final9>-aufnr
*                                  matnr   = <fs_final9>-matnr
*                                  maktx   = <fs_final9>-maktx
*                                  vbeln   = <fs_final9>-vbeln
*                                  kdpos   = <fs_final9>-kdpos
*                                  oamisi  = <fs_final9>-oamisi
*                                  ltrmp     = <fs_final9>-ltrmp
*                                  due_days  = <fs_final9>-due_days
*                                  gstrp     = <fs_final9>-gstrp
*                                  gltrp     = <fs_final9>-gltrp
*                                  auart     = <fs_final9>-auart
*                                  prior_dm  = <fs_final9>-prior
*                                  moc         = <fs_final9>-moc
*                                  core_stock = <fs_final9>-core_stock
*                                  core_resv   = <fs_final9>-core_resv
*                                  ord_sts   = <fs_final9>-ord_sts
*                                  ftrmi     = <fs_final9>-ftrmi
*                                  psmng     = <fs_final9>-psmng
*                                  meins     = <fs_final9>-meins
*                                  wemng     = <fs_final9>-wemng
*                                  rem_qty     = <fs_final9>-rem_qty
*                                  fevor       = <fs_final9>-fevor
*                                  time_stamp  = <fs_final9>-time_stamp
*                                  fur_cap    = <fs_final9>-fur_cap
*                                  cap_requ    = <fs_final9>-cap_requ
*                                  no_heat     = <fs_final9>-no_heat
*                                  colr_nm     = <fs_final9>-colr_nm
*                                  uom1 = <fs_final9>-uom1
*                                  actual_capacity = <fs_final9>-actual_capacity
*                                  uom = <fs_final9>-uom
*                                  utilization = <fs_final9>-utilization
*                                  ord_typ = <fs_final9>-ord_typ
*                                ).
*          TRY.
*              DATA(ls_wrkctr11) = gt_wrkctr[ aufnr = <fs_final9>-aufnr ].
*              gs_db_final1-wrk_cnt_grp = ls_wrkctr11-wrk_cnt_grp.
*              gs_db_final1-aval_fr_7_dy = ls_wrkctr11-aval_fr_7dy.
*              gs_db_final1-uom_aval_7_dy = ls_wrkctr11-uom_aval_7_dy.
*              gs_db_final1-cap_in_7_days = ls_wrkctr11-cap_in_7_days.
*              gs_db_final1-uom_of_cap_7_dy = ls_wrkctr11-uom_aval_7_dy.
*            CATCH cx_sy_itab_line_not_found.
*          ENDTRY.
*          MODIFY gt_prod_ord FROM gs_db_final1 TRANSPORTING aufnr maktx vbeln kdpos oamisi ltrmp due_days gstrp
*                                             gltrp auart prior_dm moc core_stock core_resv ord_sts ftrmi
*                                             psmng meins wemng rem_qty fevor time_stamp fur_cap cap_requ no_heat
*                                             colr_nm uom1 actual_capacity uom utilization ord_typ wrk_cnt_grp
*                                             aval_fr_7_dy uom_aval_7_dy cap_in_7_days uom_of_cap_7_dy
*                                             WHERE aufnr = <fs_final9>-aufnr .
*          MODIFY zpp_ppds_log FROM gs_db_final1.
*          ls_prod_log = CORRESPONDING #( gs_db_final ).
*          MODIFY zpp_prod_ord_log FROM ls_prod_log.
*          CLEAR ls_prod_log.
*          "TRANSPORTING aufnr maktx vbeln kdpos oamisi ltrmp due_days gstrp
**                                             gltrp auart prior_dm moc core_stock core_resv ord_sts ftrmi
**                                             psmng meins wemng rem_qty fevor time_stamp fur_cap cap_requ no_heat
**                                             colr_nm UOM1 ACTUAL_CAPACITY UOM UTILIZATION ORD_TYP WRK_CNT_GRP
**                                             AVAL_FR_7_DY UOM_AVAL_7_DY CAP_IN_7_DAYS UOM_OF_CAP_7_DY
**                                             WHERE aufnr = <fs_final9>-aufnr .
*        CATCH cx_sy_itab_line_not_found.
*          gs_db_final1 = VALUE #(
*                                aufnr   = <fs_final9>-aufnr
*                                matnr   = <fs_final9>-matnr
*                                maktx   = <fs_final9>-maktx
*                                vbeln   = <fs_final9>-vbeln
*                                kdpos   = <fs_final9>-kdpos
*                                oamisi  = <fs_final9>-oamisi
*                                ltrmp     = <fs_final9>-ltrmp
*                                due_days  = <fs_final9>-due_days
*                                gstrp     = <fs_final9>-gstrp
*                                gltrp     = <fs_final9>-gltrp
*                                auart     = <fs_final9>-auart
*                                prior_dm  = <fs_final9>-prior
*                                moc         = <fs_final9>-moc
*                                core_stock = <fs_final9>-core_stock
*                                core_resv   = <fs_final9>-core_resv
*                                ord_sts   = <fs_final9>-ord_sts
*                                ftrmi     = <fs_final9>-ftrmi
*                                psmng     = <fs_final9>-psmng
*                                meins     = <fs_final9>-meins
*                                wemng     = <fs_final9>-wemng
*                                rem_qty     = <fs_final9>-rem_qty
*                                fevor       = <fs_final9>-fevor
*                                time_stamp  = <fs_final9>-time_stamp
*                                fur_cap    = <fs_final9>-fur_cap
*                                cap_requ    = <fs_final9>-cap_requ
*                                no_heat     = <fs_final9>-no_heat
*                                colr_nm     = <fs_final9>-colr_nm
*                                 uom1 = <fs_final9>-uom1
*                                  actual_capacity = <fs_final9>-actual_capacity
*                                 uom = <fs_final9>-uom
*                                 utilization = <fs_final9>-utilization
*                                 ord_typ = <fs_final9>-ord_typ
*                              ).
*          TRY.
*              DATA(ls_wrkctr) = gt_wrkctr[ aufnr = <fs_final9>-aufnr ].
**                gs_db_final1-WRK_CTR = ls_wrkctr-wrkctr.
*              gs_db_final1-wrk_cnt_grp = ls_wrkctr-wrk_cnt_grp.
*              gs_db_final1-aval_fr_7_dy = ls_wrkctr-aval_fr_7dy.
*              gs_db_final1-uom_aval_7_dy = ls_wrkctr-uom_aval_7_dy.
*              gs_db_final1-cap_in_7_days = ls_wrkctr-cap_in_7_days.
*              gs_db_final1-uom_of_cap_7_dy = ls_wrkctr-uom_aval_7_dy.
*            CATCH cx_sy_itab_line_not_found.
*          ENDTRY.
*          MODIFY zpp_ppds_log FROM gs_db_final1.
*          ls_prod_log = CORRESPONDING #( gs_db_final1 ).
*          MODIFY zpp_prod_ord_log FROM ls_prod_log.
*      ENDTRY.
*    ENDLOOP.
*    COMMIT WORK AND WAIT.



*Insert start by Akash N on 25.03.2025

    DATA: lt_final_log  TYPE TABLE OF  zpp_final_log,
          lt_wrkstr_log TYPE TABLE OF  zpp_wrkstr_log,
          lv_jobname    TYPE btcjob VALUE 'PPDS_LOG_UPD_',
          lv_jobcount   TYPE btcjobcnt,
          lv_bgdate(10) TYPE c,
          lv_hours      TYPE i,
          lv_minutes    TYPE i,
          lv_seconds    TYPE i,
          lv_bgtime     TYPE string.

    lt_final_log = VALUE #( FOR ls_final IN gt_final ( CORRESPONDING #( ls_final ) ) ).
    IF lt_final_log[] IS NOT INITIAL.
      DELETE FROM zpp_final_log.
      MODIFY zpp_final_log FROM TABLE lt_final_log.
    ENDIF.

    lt_wrkstr_log = VALUE #( FOR ls_wrkstr IN gt_wrkctr ( CORRESPONDING #( ls_wrkstr ) ) ).
    IF lt_wrkstr_log[] IS NOT INITIAL.
      DELETE FROM zpp_wrkstr_log.
      MODIFY zpp_wrkstr_log FROM TABLE lt_wrkstr_log.
    ENDIF.
    COMMIT WORK.

* Open the job
    CALL FUNCTION 'CONVERSION_EXIT_PDATE_OUTPUT'
      EXPORTING
        input  = sy-datum
      IMPORTING
        output = lv_bgdate.

    lv_hours = sy-uzeit+0(2).
    lv_minutes = sy-uzeit+2(2).
    lv_seconds = sy-uzeit+4(2).

    lv_bgtime = |{ lv_hours }:{ lv_minutes }:{ lv_seconds }|.

    lv_jobname = |{ lv_jobname }{ lv_bgdate }_{ lv_bgtime }|.

    CALL FUNCTION 'JOB_OPEN'
      EXPORTING
        jobname  = lv_jobname
      IMPORTING
        jobcount = lv_jobcount
      EXCEPTIONS
        OTHERS   = 1.

* Submit the report in the background job
    SUBMIT zpp_update_log
      VIA JOB lv_jobname
      NUMBER lv_jobcount
      AND RETURN.

* Close and release the job for execution
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING
        jobname   = lv_jobname
        jobcount  = lv_jobcount
        strtimmed = 'X'  " Start immediately
      EXCEPTIONS
        OTHERS    = 1.

*Insert end by Akash N on 25.03.2025


*    IF sy-batch = 'X'. "OR p_bscsdt IS NOT INITIAL.

*      "Group orders based on order type and sales order no and release if capacity check is available
*      PERFORM auto_release.
*
*    ELSE.

*     Create the ALV object

    SELECT a~aufnr,
           a~objnr,
           b~stat,
           b~inact,
           c~istat,
           c~nodis,
           d~txt04
      FROM aufk AS a
      INNER JOIN jest AS b
      ON a~objnr = b~objnr
      INNER JOIN tj02 AS c
      ON b~stat = c~istat
      INNER JOIN tj02t AS d
      ON c~istat = d~istat
      INTO TABLE @DATA(lt_status)
      FOR ALL ENTRIES IN @gt_final
      WHERE a~aufnr = @gt_final-aufnr AND
            b~inact <> 'X' AND
            c~nodis <> 'X' AND
            d~spras = 'E'.
    IF sy-subrc EQ 0.

    ENDIF.

    SELECT FROM afpo AS a
      INNER JOIN t001k AS t
      ON a~dwerk = t~bwkey
      FIELDS  a~aufnr,
              a~dwerk,
              a~projn,
              t~bukrs
      FOR ALL ENTRIES IN @gt_final
      WHERE a~aufnr = @gt_final-aufnr
*            AND a~projn IS NOT INITIAL
  INTO TABLE @DATA(gt_werks).
    "Delete entries where WBS is present
    LOOP AT gt_final ASSIGNING FIELD-SYMBOL(<fs_fin6>).
      TRY.
          DATA(gs_werks1) = gt_werks[ aufnr = <fs_fin6>-aufnr ].
          <fs_fin6>-projn = gs_werks1-projn.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.

      LOOP AT lt_status INTO DATA(ls_status) WHERE aufnr = <fs_fin6>-aufnr.
        IF <fs_fin6>-txt04 IS NOT INITIAL.
          <fs_fin6>-txt04 = |{ <fs_fin6>-txt04 } { ls_status-txt04 }|.
        ELSE.
          <fs_fin6>-txt04 = |{ <fs_fin6>-txt04 }{ ls_status-txt04 }|.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    TRY.
        CALL METHOD cl_salv_table=>factory
          IMPORTING
            r_salv_table = lo_gr_alv
          CHANGING
            t_table      = gt_final.
      CATCH cx_salv_msg.
    ENDTRY.
    CALL METHOD lo_gr_alv->get_event
      RECEIVING
        value = DATA(lo_event).

    DATA: lo_event_handler TYPE REF TO lcl_event_handler.
    CREATE OBJECT lo_event_handler.
*    Event Handler
    SET HANDLER lo_event_handler->on_link_click FOR lo_event.
*     Show all default buttons of ALV
    lo_gr_functions = lo_gr_alv->get_functions( ).
    lo_gr_functions->set_all( abap_true ).

    lo_gr_alv->set_screen_status(
      EXPORTING
        report        = sy-repid                 "ABAP Program: Current Master Program
        pfstatus      = 'ZPORD_RPT_STS1'          " Screens, Current GUI Status
        set_functions = cl_salv_table=>c_functions_all " ALV: Data Element for Constants
    ).

    lo_selections = lo_gr_alv->get_selections( ).
    lt_rows = lo_selections->get_selected_rows( ).
    lt_cols = lo_selections->get_selected_columns( ).
    ls_cell = lo_selections->get_current_cell( ).

*     Apply zebra style to lv_rows
    lo_display = lo_gr_alv->get_display_settings( ).
    lo_display->set_striped_pattern( cl_salv_display_settings=>true ).
    lo_display->set_list_header('Production Order Dashboard').
*     Fit the columns
    lo_columns = lo_gr_alv->get_columns( ).
    lo_columns->set_optimize( 'X' ).

    lo_selections = lo_gr_alv->get_selections( ).
    lo_selections->set_selection_mode( if_salv_c_selection_mode=>cell ).

    TRY.
        lo_gr_alv->get_columns( )->set_color_column( value = 'CELLCOLOR' ).

*        Change the properties of the Columns CHECK
        lo_column ?= lo_columns->get_column( 'CHECK' ).
        lo_column->set_cell_type( if_salv_c_cell_type=>checkbox_hotspot ).
        lo_column->set_output_length( 10 ).

        "MOC
        lo_column ?= lo_columns->get_column( 'MOC' ).
        lo_column->set_long_text( 'MOC' ).
        lo_column->set_medium_text( 'MOC' ).
        lo_column->set_short_text( 'MOC' ).


        "CAP_IN_7_DAYS
        lo_column ?= lo_columns->get_column( 'CAP_IN_7_DAYS' ).
        lo_column->set_long_text( 'Capacity in Qty for 7 Days' ).
        lo_column->set_medium_text( 'Cap. in Qty 7 Days' ).
        lo_column->set_short_text( 'Cap7Days' ).

        "UOM_OF_CAP_7_DY
        lo_column ?= lo_columns->get_column( 'UOM_OF_CAP_7_DY' ).
        lo_column->set_long_text( 'UoM' ).
        lo_column->set_medium_text( 'UoM' ).
        lo_column->set_short_text( 'UoM' ).

        "LTRMP
        lo_column ?= lo_columns->get_column( 'LTRMP' ).
        lo_column->set_long_text( 'Schedule line date' ).
        lo_column->set_medium_text( 'Sche.LnDt' ).
        lo_column->set_short_text( 'Sch.Ln.Dt' ).

**************************************SOC by Akash Sharma on 19.08.2025***************************************
        "DUE_DAYS_SLD
        lo_column ?= lo_columns->get_column( 'DUE_DAYS_SLD' ).
        lo_column->set_long_text( 'Due Days SLD' ).
        lo_column->set_medium_text( 'Due Days SLD' ).
        lo_column->set_short_text( 'DueDaysSLD' ).

        "DUE_DAYS_SED
        lo_column ?= lo_columns->get_column( 'DUE_DAYS_SED' ).
        lo_column->set_long_text( 'Due Days SED' ).
        lo_column->set_medium_text( 'Due Days SED' ).
        lo_column->set_short_text( 'DueDaysSED' ).
**************************************EOC by Akash Sharma on 19.08.2025***************************************

        "KDAUF
        lo_column ?= lo_columns->get_column( 'VBELN' ).
        lo_column->set_long_text( 'Sales order no./PIR ref.' ).
        lo_column->set_medium_text( 'Sales ord/PIR Ref' ).
        lo_column->set_short_text( 'SlsOrd/PIR' ).

        "OAMISI
        lo_column ?= lo_columns->get_column( 'OAMISI' ).
        lo_column->set_long_text( 'OAMISI' ).
        lo_column->set_medium_text( 'OAMISI' ).
        lo_column->set_short_text( 'OAMISI' ).

        "AUART
        lo_column ?= lo_columns->get_column( 'AUART' ).
        lo_column->set_long_text( 'Order identification' ).
        lo_column->set_medium_text( 'Ord.Ident.' ).
        lo_column->set_short_text( 'Ord.Idnet.' ).

        "Order status
        lo_column ?= lo_columns->get_column( 'ORD_STS' ).
        lo_column->set_long_text( 'Production order status' ).
        lo_column->set_medium_text( 'Prod. Ord. Sts' ).
        lo_column->set_short_text( 'PrdOrdSts' ).

        "PRIOR
        lo_column ?= lo_columns->get_column( 'PRIOR' ).
        lo_column->set_long_text( 'Priority' ).
        lo_column->set_medium_text( 'Priority' ).
        lo_column->set_short_text( 'Priority' ).

        "PSMNG
        lo_column ?= lo_columns->get_column( 'PSMNG' ).
        lo_column->set_long_text( 'Prd.Ord.Tot.Qty' ).
        lo_column->set_medium_text( 'Prd.Ord.Tot.Qty' ).
        lo_column->set_short_text( 'PrdTotQty' ).

        "CHECK
        lo_column ?= lo_columns->get_column( 'CHECK' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
*        lo_column->set_long_text( 'Release' ).
*        lo_column->set_medium_text( 'Release' ).
*        lo_column->set_short_text( 'Release' ).

        "CAP_CHK
        lo_column ?= lo_columns->get_column( 'CAP_CHK' ).
        lo_column->set_long_text( 'Capacity Check' ).
        lo_column->set_medium_text( 'Capcity Check' ).
        lo_column->set_short_text( 'Cap.Chk' ).

        "ACTUAL_CAPACITY
        lo_column ?= lo_columns->get_column( 'ACTUAL_CAPACITY' ).
        lo_column->set_sign( 'X' ).
        lo_column->set_long_text( '7 Days Remaining Capacity' ).
        lo_column->set_medium_text( '7 Days Remain.Cap' ).
        lo_column->set_short_text( '7DysRmnCap' ).

        "UOM
        lo_column ?= lo_columns->get_column( 'UOM' ).
        lo_column->set_long_text( 'UoM' ).
        lo_column->set_medium_text( 'UoM' ).
        lo_column->set_short_text( 'UoM' ).

        "UOM1
        lo_column ?= lo_columns->get_column( 'UOM1' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
*          lo_column->set_long_text( 'UoM' ).
*          lo_column->set_medium_text( 'UoM' ).
*          lo_column->set_short_text( 'UoM' ).

        "UTILIZATION
        lo_column ?= lo_columns->get_column( 'UTILIZATION' ).
        lo_column->set_long_text( 'Work center Utilization in %' ).
        lo_column->set_medium_text( 'WrkCntr Utiliz in %' ).
        lo_column->set_short_text( 'WrkCtrUtz%' ).

        "WEMNG
        lo_column ?= lo_columns->get_column( 'WEMNG' ).
        lo_column->set_long_text( 'Prd.Ord.DelvQty' ).
        lo_column->set_medium_text( 'Prd.Ord.DelvQty' ).
        lo_column->set_short_text( 'PrdDelvQty' ).

        "Prod ord Remaining qty
        lo_column ?= lo_columns->get_column( 'REM_QTY' ).
        lo_column->set_long_text( 'Prd.Ord.RemQty' ).
        lo_column->set_medium_text( 'Prd.Ord.RemQty' ).
        lo_column->set_short_text( 'PrdRemQty' ).

        "Production supervisior
        lo_column ?= lo_columns->get_column( 'FEVOR' ).
        lo_column->set_long_text( 'Prod.Supervisior' ).
        lo_column->set_medium_text( 'PrdSuprVisor' ).
        lo_column->set_short_text( 'PrdSupVis' ).

        "Pour time
        lo_column ?= lo_columns->get_column( 'POUR_TIME' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        "Time_stamp
        lo_column ?= lo_columns->get_column( 'TIME_STAMP' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
        lo_column->set_long_text( 'Time stamp' ).
        lo_column->set_medium_text( 'TimeStamp' ).
        lo_column->set_short_text( 'TimeStmp' ).

        "Furnace Capacity
        lo_column ?= lo_columns->get_column( 'FUR_CAP' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
        lo_column->set_long_text( 'Furnace Capacity' ).
        lo_column->set_medium_text( 'Furnace Capacity' ).
        lo_column->set_short_text( 'Fur.Cap' ).

        "Capacity requirement
        lo_column ?= lo_columns->get_column( 'CAP_REQU' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
        lo_column->set_long_text( 'Capacity Requ./HR' ).
        lo_column->set_medium_text( 'CapReq/HR' ).
        lo_column->set_short_text( 'CapReq' ).

        "Number of heat required
        lo_column ?= lo_columns->get_column( 'NO_HEAT' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
        lo_column->set_long_text( 'No.Of.Heat' ).
        lo_column->set_medium_text( 'No.Of.Heat' ).
        lo_column->set_short_text( 'No.Of.Heat' ).

        "Core reservation
        lo_column ?= lo_columns->get_column( 'CORE_RESV' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
*          lo_column->set_long_text( 'Core reserv.' ).
*          lo_column->set_medium_text( 'Core reserv.' ).
*          lo_column->set_short_text( 'CoReserv' ).

        "Core reservation
        lo_column ?= lo_columns->get_column( 'CORE_STOCK' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        "Core name
        lo_column ?= lo_columns->get_column( 'COLR_NM' ).
        lo_column->set_long_text( 'Color name' ).
        lo_column->set_medium_text( 'Color name' ).
        lo_column->set_short_text( 'Color name' ).

        "comp_cap_day
        lo_column ?= lo_columns->get_column( 'COMP_CAP_DAY' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
        lo_column->set_long_text( 'Component capacity/day' ).
        lo_column->set_medium_text( 'Component cap/day' ).
        lo_column->set_short_text( 'Cmp.cap/dy' ).

        "qap_no
        lo_column ?= lo_columns->get_column( 'QAP_NO' ).
        lo_column->set_long_text( 'QAP No.' ).
        lo_column->set_medium_text( 'QAP No.' ).
        lo_column->set_short_text( 'QAP No.' ).

***BOC by mounikaV 03.07.2025
        "Planned Order
        lo_column ?= lo_columns->get_column( 'PLNUM' ).
        lo_column->set_long_text( 'Planned Order' ).
        lo_column->set_medium_text( 'Planned Order' ).
        lo_column->set_short_text( 'Plan Ord' ).

        "Set Number
        lo_column ?= lo_columns->get_column( 'ZSET' ).
        lo_column->set_long_text( 'Set No.' ).
        lo_column->set_medium_text( 'Set No.' ).
        lo_column->set_short_text( 'Set No.' ).

        "Index Number
        lo_column ?= lo_columns->get_column( 'ZINDEX' ).
        lo_column->set_long_text( 'Index' ).
        lo_column->set_medium_text( 'Index' ).
        lo_column->set_short_text( 'Index' ).

        "Basic Start Date
        lo_column ?= lo_columns->get_column( 'PSTTR' ).
        lo_column->set_long_text( 'Basic Start Date' ).
        lo_column->set_medium_text( 'Basic Start Date' ).
        lo_column->set_short_text( 'BasicStDt' ).

        "Basic End Date
        lo_column ?= lo_columns->get_column( 'PEDTR' ).
        lo_column->set_long_text( 'Basic End Date' ).
        lo_column->set_medium_text( 'Basic End Date' ).
        lo_column->set_short_text( 'BasicEdDt' ).
***EOC by mounikaV 03.07.2025
***BOC by mounikaV 10.07.2025
        "Schedule Start Date
        lo_column ?= lo_columns->get_column( 'GSTRP' ).
        lo_column->set_long_text( 'Schedule Start Date' ).
        lo_column->set_medium_text( 'Schedule Start Date' ).
        lo_column->set_short_text( 'SchStDt' ).

        "Schedule End Date
        lo_column ?= lo_columns->get_column( 'GLTRP' ).
        lo_column->set_long_text( 'Schedule End Date' ).
        lo_column->set_medium_text( 'Schedule End Date' ).
        lo_column->set_short_text( 'SchEdDt' ).

        "PROJN
        lo_column ?= lo_columns->get_column( 'PROJN' ).
        lo_column->set_long_text( 'WBS Element' ).
        lo_column->set_medium_text( 'WBS Element' ).
        lo_column->set_short_text( 'WBS' ).

        "TXT04
        lo_column ?= lo_columns->get_column( 'TXT04' ).
        lo_column->set_long_text( 'Order Status' ).
        lo_column->set_medium_text( 'Order Status' ).
        lo_column->set_short_text( 'Ord Sts' ).

        "Serial Number
        lo_column ?= lo_columns->get_column( 'SR_NUM' ).
        lo_columns->set_column_position( columnname = 'SR_NUM'
                                         position = 1 ).
        lo_column->set_long_text( 'Serial Number' ).
        lo_column->set_medium_text( 'Serial Number' ).
        lo_column->set_short_text( 'SrNum' ).

***EOC by mounikaV 10.07.2025
        lo_column ?= lo_columns->get_column( 'CAP_IN_30_DAYS' ).    "added by mounikaV 18.06.2025
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        lo_column ?= lo_columns->get_column( 'UOM_OF_CAP_30_DY' ).  "added by mounikaV 18.06.2025
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        lo_column ?= lo_columns->get_column( 'CELLCOLOR' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).
*
*        lo_column ?= lo_columns->get_column( 'DISPO' ).
*        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

*          Planned start date
        lo_column ?= lo_columns->get_column( 'P_GSTRP' ).
        lo_column->set_long_text( 'Planned Start Date' ).
        lo_column->set_medium_text( 'Plnd Start Date' ).
        lo_column->set_short_text( 'PlnStrtDt' ).

*          Planned finish date
        lo_column ?= lo_columns->get_column( 'P_GLTRP' ).
        lo_column->set_long_text( 'Planned Finish Date' ).
        lo_column->set_medium_text( 'Plnd Finish Date' ).
        lo_column->set_short_text( 'PlnFinshDt' ).

        lo_column ?= lo_columns->get_column( 'P_GSTRP' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        lo_column ?= lo_columns->get_column( 'P_GLTRP' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        lo_column ?= lo_columns->get_column( 'ORD_TYP' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

        lo_column ?= lo_columns->get_column( 'DUE_DAYS' ).
        lo_column->set_visible( value = if_salv_c_bool_sap=>false ).

      CATCH cx_salv_not_found.
      CATCH cx_salv_existing.
      CATCH cx_salv_data_error.
    ENDTRY.

    DATA(lo_local) = NEW local( ).
    lo_events = lo_gr_alv->get_event( ).
*      create object gr_events.
    SET HANDLER lo_local->handle FOR lo_event.
    SET HANDLER local=>added_function FOR lo_events.

    "Display report
    lo_gr_alv->display( ).
*    ENDIF.

  ELSE.
    MESSAGE TEXT-004 TYPE 'I'."No Data Available
  ENDIF.
*&---------------------------------------------------------------------*
*& Form LOG_REPORT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM auto_release .
*  DATA: ls_bapi_ret         TYPE bapiret2,
*        lt_bapi_ret         TYPE TABLE OF bapiret2,
*        lt_aufnr            TYPE TABLE OF bapi_order_key,
*        ls_aufnr            TYPE bapi_order_key,
*        lt_detl_return      TYPE TABLE OF bapi_order_return,
*        ls_detl_return      TYPE bapi_order_return,
*        gt_rel_sts          TYPE TABLE OF zstr_prod_ord,
*        ls_rel_sts          TYPE zstr_prod_ord,
*        ls_ord_typ          TYPE zstr_prod_ord,
*        gt_fin_rel          TYPE TABLE OF zstr_prod_rel,
*        gs_fin_rel          TYPE zstr_prod_rel,
*        lv_flg              TYPE char1,
*        lv_msg              TYPE char256,
*        lo_gr_alv_rel       TYPE REF TO cl_salv_table,
*        lo_columns_rel      TYPE REF TO cl_salv_columns,
*        lo_column_rel       TYPE REF TO cl_salv_column_table,
*        lo_gr_functions_rel TYPE REF TO cl_salv_functions_list,
*        lo_display_rel      TYPE REF TO cl_salv_display_settings,
*        lo_selections_rel   TYPE REF TO cl_salv_selections,
*        lv_prv_date         TYPE sydatum,
*        lv_period           TYPE keko-poper, "Posting period
*        lv_year             TYPE keko-bdatj. "Posting Date YYYY
*  DATA :
*    lv_setid   TYPE setid,
*    lt_set_val TYPE TABLE OF rgsb4,
*    lt_range   TYPE RANGE OF dispo,
*    ls_range   LIKE LINE OF lt_range.
*
*  CONSTANTS : lc_kalka_01   TYPE keko-kalka   VALUE '01', "Costing Type
*              lc_feh_sta_fr TYPE keko-feh_sta VALUE 'FR', "Costing Status "Released Without Errors
*              lc_feh_sta_vo TYPE keko-feh_sta VALUE 'VO'. "Costing Status "Marked Without Errors      "INS: KBLABAP2  #S4DK903771
*
*
*  "Get MOC values
*  CALL FUNCTION 'G_SET_GET_ID_FROM_NAME'
*    EXPORTING
*      shortname                = 'ZSET_CORE_LEVEL'
*    IMPORTING
*      new_setid                = lv_setid
*    EXCEPTIONS
*      no_set_found             = 1
*      no_set_picked_from_popup = 2
*      wrong_class              = 3
*      wrong_subclass           = 4
*      table_field_not_found    = 5
*      fields_dont_match        = 6
*      set_is_empty             = 7
*      formula_in_set           = 8
*      set_is_dynamic           = 9
*      OTHERS                   = 10.
*  IF sy-subrc <> 0.
** Implement suitable error handling here
*  ENDIF.
*  IF lv_setid IS NOT INITIAL.
*
*    CALL FUNCTION 'G_SET_GET_ALL_VALUES'
*      EXPORTING
*        setnr         = lv_setid
*      TABLES
*        set_values    = lt_set_val
*      EXCEPTIONS
*        set_not_found = 1
*        OTHERS        = 2.
*    IF sy-subrc <> 0.
** Implement suitable error handling here
*    ELSEIF sy-subrc = 0.
*      LOOP AT lt_set_val ASSIGNING FIELD-SYMBOL(<fs_set_val>).
*        ls_range-sign = 'I'.
*        ls_range-option = 'EQ'.
*        ls_range-low = <fs_set_val>-from.
*        APPEND ls_range TO lt_range.
*        CLEAR ls_range.
*      ENDLOOP.
*    ENDIF.
*  ENDIF.
*
*  IF gt_final IS NOT INITIAL.
*    TRY.
*        DATA(gt_final_rel) = gt_final.
**        DELETE gt_final_rel WHERE vbeln IS INITIAL.
*        IF p_bscsdt IS NOT INITIAL.
*
*          DATA(lv_bscdt1) = p_bscsdt.
*          CALL FUNCTION 'CALCULATE_DATE'
*            EXPORTING
*              days        = '7'
**             MONTHS      = '0'
*              start_date  = p_bscsdt
*            IMPORTING
*              result_date = lv_bscdt1.
*
*          DELETE gt_final_rel WHERE gstrp > lv_bscdt1.
*        ELSEIF p_bscsdt IS INITIAL.
*          DATA(lv_bscdt) = sy-datum.
*          CALL FUNCTION 'CALCULATE_DATE'
*            EXPORTING
*              days        = '7'
**             MONTHS      = '0'
*              start_date  = sy-datum
*            IMPORTING
*              result_date = lv_bscdt.
*
*          DELETE gt_final_rel WHERE gstrp > lv_bscdt.
*        ENDIF.
*
*        SORT gt_final_rel BY vbeln.
*
*
*      CATCH cx_sy_itab_line_not_found.
*
*    ENDTRY.
*******************************************************************
*******************************************************************
*******************************************************************
*
*
*
*
**Get Core material unrestricted quantity
*
*    SELECT FROM resb AS r
*            INNER JOIN marc AS a
*            ON r~werks = a~werks
*            AND r~matnr = a~matnr
*            FIELDS
*            r~kdauf,
*            r~kdpos,
*            r~matnr,
*            r~werks,
*            r~bdmng,
*            r~aufnr
*            FOR ALL ENTRIES IN @gt_final_rel
*            WHERE r~kdauf = @gt_final_rel-vbeln
*              AND r~kdpos = @gt_final_rel-kdpos
*              AND r~werks = '1041'
*              AND r~xloek = ''
*              AND r~kdauf IS NOT INITIAL
*              AND a~dispo IN @lt_range
*            INTO TABLE @DATA(gt_resb).
*
*    IF gt_resb IS NOT INITIAL.
*
*      SELECT FROM mska AS m
*            FIELDS
*            m~vbeln,
*            m~posnr,
*            m~matnr,
*            m~werks,
*            m~kalab
*            FOR ALL ENTRIES IN @gt_resb
*            WHERE m~vbeln = @gt_resb-kdauf
*              AND m~posnr = @gt_resb-kdpos
*              AND m~matnr = @gt_resb-matnr
*            INTO TABLE @DATA(gt_mska).
*    ENDIF.
*******************************************************************
*******************************************************************
**1  YMM1  Molten Metal
**1  YM01  Mold
**1  YC01  Core
**2  YD01  D-level
**2  YP01  P-Level
**2  YR01  R-level
**2  YF01  F-level
*    DATA(gt_ymm1) = gt_final_rel."Motel metal
*    DELETE gt_ymm1 WHERE ord_typ <> 'YMM1'.
*    DATA(gt_ym01) = gt_final_rel."Mold
*    DELETE gt_ym01 WHERE ord_typ <> 'YM01'.
*    DATA(gt_yc01) = gt_final_rel."Core
*    DELETE gt_yc01 WHERE ord_typ <> 'YC01'.
*    DATA(gt_yd01) = gt_final_rel."D-Lvl
*    DELETE gt_yd01 WHERE ord_typ <> 'YD01'.
*    DATA(gt_yp01) = gt_final_rel."P-Lvl
*    DELETE gt_yp01 WHERE ord_typ <> 'YP01'.
*    DATA(gt_yr01) = gt_final_rel."R-Lvl
*    DELETE gt_yr01 WHERE ord_typ <> 'YR01'.
*    DATA(gt_yf01) = gt_final_rel."F-Lvl
*    DELETE gt_yf01 WHERE ord_typ <> 'YF01'.
*    DELETE ADJACENT DUPLICATES FROM gt_final_rel COMPARING vbeln.
*    CLEAR gt_rel_sts.
*    "Get the order in order type sequeance.
*    LOOP AT gt_final_rel ASSIGNING FIELD-SYMBOL(<fs_final_rel>).
*      CLEAR ls_rel_sts.
*      "YMM1 Molten metal
*      LOOP AT gt_ymm1 ASSIGNING FIELD-SYMBOL(<fs_ymm1>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_ymm1> TO gt_rel_sts.
*      ENDLOOP.
*
*      "YM01 Mold
*      LOOP AT gt_ym01 ASSIGNING FIELD-SYMBOL(<fs_ym01>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_ym01> TO gt_rel_sts.
*      ENDLOOP.
*
*      "YC01 Core
*      LOOP AT gt_yc01 ASSIGNING FIELD-SYMBOL(<fs_yc01>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_yc01> TO gt_rel_sts.
*      ENDLOOP.
*
*      "YD01 D-Lvl
*      LOOP AT gt_yd01 ASSIGNING FIELD-SYMBOL(<fs_yd01>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_yd01> TO gt_rel_sts.
*      ENDLOOP.
*
*      "YP01 P-Lvl
*      LOOP AT gt_yp01 ASSIGNING FIELD-SYMBOL(<fs_yp01>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_yp01> TO gt_rel_sts.
*      ENDLOOP.
*
*      "YR01 R-Lvl
*      LOOP AT gt_yr01 ASSIGNING FIELD-SYMBOL(<fs_yr01>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_yr01> TO gt_rel_sts.
*      ENDLOOP.
*
*      "YF01 F-Lvl
*      LOOP AT gt_yf01 ASSIGNING FIELD-SYMBOL(<fs_yf01>) WHERE vbeln = <fs_final_rel>-vbeln.
*        APPEND <fs_yf01> TO gt_rel_sts.
*      ENDLOOP.
*    ENDLOOP.
*
*    "Get this in table with comment field
*    gt_fin_rel = CORRESPONDING #( gt_rel_sts ).
*    SORT gt_fin_rel BY vbeln.
*    DATA(gt_fin_rel_cpy) = gt_fin_rel.
*    SORT gt_fin_rel_cpy BY vbeln kdpos.
*    DELETE gt_fin_rel_cpy WHERE ord_typ <> 'YC01'.
*
*
*    SELECT FROM afpo AS a
*          INNER JOIN t001k AS t
*          ON a~dwerk = t~bwkey
*          FIELDS  a~aufnr,
*                  a~dwerk,
*                  a~projn,
*                  t~bukrs
*          FOR ALL ENTRIES IN @gt_fin_rel
*          WHERE a~aufnr = @gt_fin_rel-aufnr
*      INTO TABLE @DATA(gt_werks).
*
*
*
*    LOOP AT gt_fin_rel ASSIGNING FIELD-SYMBOL(<fs_final5>).
*      ON CHANGE OF <fs_final5>-vbeln.
*        lv_flg = ''.
*      ENDON.
*      IF lv_flg = '' OR <fs_final5>-vbeln = ''.
*        IF <fs_final5>-cap_chk = 'Available'.
*          IF <fs_final5>-ord_sts <> 'Released'.
*            CLEAR lt_aufnr.
*            "Start Unrestricted stock check
*            TRY.
*                "Check if the given sales order and item have YC01 order type production order no.
*                DATA(ls_fin_rel_cpy) = gt_fin_rel_cpy[ vbeln = <fs_final5>-vbeln kdpos = <fs_final5>-kdpos ].
*              CATCH cx_sy_itab_line_not_found.
*                TRY.
*                    "If we didnt found YC01 order type against so and so item then go for unrestricted stock check
*                    DATA(ls_resb) = gt_resb[ kdauf = <fs_final5>-vbeln kdpos = <fs_final5>-kdpos ].
*                    TRY.
*                        DATA(ls_mska) = gt_mska[ vbeln = ls_resb-kdauf posnr = ls_resb-kdpos ].
*                        IF   ls_resb-bdmng > ls_mska-kalab.
*                          <fs_final5>-rel_comment = 'Unrestricted stock check fail'.
*                          CONTINUE.
*                        ENDIF.
*                      CATCH cx_sy_itab_line_not_found.
*                        IF ls_resb-bdmng > ls_mska-kalab.
*                          <fs_final5>-rel_comment = 'Unrestricted stock check fail'.
*                          CONTINUE.
*                        ENDIF.
*                    ENDTRY.
*                  CATCH cx_sy_itab_line_not_found.
*                ENDTRY.
*            ENDTRY.
*            "End Unrestricted stock check
*
*            "Cost estimate check
*            TRY.
*                DATA(gs_werks) = gt_werks[ aufnr = <fs_final5>-aufnr ].
*              CATCH cx_sy_itab_line_not_found.
*            ENDTRY.
*            SELECT SINGLE * FROM zpp_parameters
*              INTO @DATA(ls_param)
*               WHERE bukrs EQ @gs_werks-bukrs      "Company Code
*                    AND werks EQ @gs_werks-dwerk         "Plant
*                    AND enh_imp_name EQ 'ZPPE_WORDER_UPDATE'
*                    AND enh_mtd_name EQ 'AT_RELEASE'
*                    AND aufart EQ @<fs_final5>-ord_typ         "Order Type
*                    AND active EQ @abap_true.
*            IF sy-subrc EQ 0.
**              IF gs_werks-projn IS INITIAL.    "Check WBS Element Exist or Not
*
*              IF <fs_final5>-vbeln IS NOT INITIAL  "Sales Order Number
*                AND <fs_final5>-kdpos IS NOT INITIAL. "Item Number in Sales Order
*
*                DATA(lv_months) = ls_param-poper * -1.
*
*                "Get previoues month date
*                CALL FUNCTION 'MONTH_PLUS_DETERMINE'
*                  EXPORTING
*                    months  = lv_months
*                    olddate = sy-datum
*                  IMPORTING
*                    newdate = lv_prv_date.
*
*                "Get fiscal year and period
*                CALL FUNCTION 'DETERMINE_PERIOD'
*                  EXPORTING
*                    date                = lv_prv_date
*                    version             = 'V3'
*                  IMPORTING
*                    period              = lv_period
*                    year                = lv_year
*                  EXCEPTIONS
*                    period_in_not_valid = 1
*                    period_not_assigned = 2
*                    version_undefined   = 3
*                    OTHERS              = 4.
*                IF sy-subrc NE 0.
**                    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
**                    WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*                  <fs_final5>-rel_comment = | { sy-msgv1 } | && | { sy-msgv2 } | && | { sy-msgv3 } |.
*                ELSE.
*                  "Sales Order Cost Estimate Check
*                  "Get Data for Sales Order to BOM Link
*                  SELECT SINGLE *
*                    FROM kdst
*                    INTO @DATA(ls_kdst)
*                    WHERE vbeln = @<fs_final5>-vbeln
*                    AND   vbpos = @<fs_final5>-kdpos
*                    AND   matnr = @<fs_final5>-matnr
*                    AND   werks = @gs_werks-dwerk.
*                  IF sy-subrc EQ 0.
*                    "Get Order Costing Data
*                    SELECT *
*                    FROM keko
*                    INTO TABLE @DATA(lt_keko)
*                    WHERE  matnr EQ @<fs_final5>-matnr
*                    AND    werks EQ @gs_werks-dwerk
*                    AND    vbeln EQ @<fs_final5>-vbeln
*                    AND    posnr EQ @<fs_final5>-kdpos
*                    AND    feh_sta EQ @lc_feh_sta_vo.
*                    IF sy-subrc NE 0.
*                      "Sales Order & Item & Cost Estimate Does Not Exists.
**                        MESSAGE w042(zpp) WITH is_header_dialog-kdauf_aufk
**                                              is_header_dialog-kdpos_aufk.
*                      <fs_final5>-rel_comment = |Sales Order | && | { <fs_final5>-vbeln } | && | Item | && | { <fs_final5>-kdpos } |
*                                                && | Cost Estimate Does Not Exists.|.
*                      CONTINUE.
**                      ELSE.
**                        EXIT.
*                    ENDIF.
*                  ENDIF.
*                  "End of INS: KBLABAP2 #S4DK903771
*
*                  "Get product Costing Data
*                  REFRESH : lt_keko.
*                  SELECT *
*                    FROM keko
*                    INTO TABLE @lt_keko
*                    WHERE  matnr EQ @<fs_final5>-matnr
*                    AND    werks EQ @gs_werks-dwerk
*                    AND    kalka EQ @lc_kalka_01
*                    AND    feh_sta EQ @lc_feh_sta_fr.
*                  IF sy-subrc NE 0.
**                      MESSAGE w017(zpp) WITH is_header_dialog-matnr
**                                       is_header_dialog-werks.
*                    "Released Cost Estimate does not exist for & & .
*                    <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | { gs_werks-dwerk } |.
*                    CONTINUE.
*                  ELSE.
*                    SORT : lt_keko DESCENDING BY kadky.
*                    READ TABLE lt_keko INTO DATA(ls_keko) INDEX 1.
*                    IF ls_keko-bdatj = lv_year.
*
*                      IF ls_keko-poper < lv_period.
*
**                          MESSAGE w018(zpp) WITH is_header_dialog-matnr
**                                            is_header_dialog-werks
**                                            lv_period
**                                            lv_year.
*
*                        "Released Cost Estimate does not exist for & & after period & and year & .
*                        <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | | && | { gs_werks-dwerk } |
*                                                  && |after period | && |{ lv_period }| && | and year | && |{ lv_year }|.
*                        CONTINUE.
*                      ENDIF.
*
*                    ELSEIF ls_keko-bdatj < lv_year.
*
**                        MESSAGE w018(zpp) WITH is_header_dialog-matnr
**                                          is_header_dialog-werks
**                                          lv_period
**                                          lv_year.
*                      "Released Cost Estimate does not exist for & & after period & and year & .
*                      <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | | && | { gs_werks-dwerk } |
*                                                && |after period | && |{ lv_period }| && | and year | && |{ lv_year }|.
*                      CONTINUE.
*                    ENDIF.
*                  ENDIF.
*                ENDIF.  "Determine Period
*
*                "Begin of INS: KBLABAP2 #S4DK918233
*              ELSE.
*                "If Sales Order Not assigned to Production Order
*                "Get product Costing Data
*                REFRESH : lt_keko.
*                SELECT *
*                  FROM keko
*                  INTO TABLE @lt_keko
*                  WHERE  matnr EQ @<fs_final5>-matnr
*                  AND    werks EQ @gs_werks-dwerk
*                  AND    kalka EQ @lc_kalka_01
*                  AND    feh_sta EQ @lc_feh_sta_fr.
*                IF sy-subrc NE 0.
*
**                    MESSAGE w017(zpp) WITH is_header_dialog-matnr
**                                     is_header_dialog-werks DISPLAY LIKE 'E'.
*                  "Released Cost Estimate does not exist for & & .
*                  <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | { gs_werks-dwerk } |.
*                  CONTINUE.
*                ENDIF.
*
*                """"""""""""""""""""""""""""Added By MW 25.07.2023
*                IF  gs_werks-bukrs EQ '1000' AND  gs_werks-dwerk EQ '1001' AND ( <fs_final5>-ord_typ EQ 'ZP01' OR <fs_final5>-ord_typ EQ 'ZP02' OR <fs_final5>-ord_typ EQ 'ZP03' OR <fs_final5>-ord_typ EQ 'ZP04' OR
*                    <fs_final5>-ord_typ EQ 'ZP05' OR <fs_final5>-ord_typ EQ 'ZP06' OR <fs_final5>-ord_typ EQ 'ZP07'  OR <fs_final5>-ord_typ EQ 'ZP08'  OR <fs_final5>-ord_typ EQ 'ZP09' OR <fs_final5>-ord_typ EQ 'PP01' OR
*                    <fs_final5>-ord_typ EQ 'PP02' OR <fs_final5>-ord_typ EQ 'PP04' OR <fs_final5>-ord_typ EQ 'PPC1' OR <fs_final5>-ord_typ EQ 'PPK1' OR <fs_final5>-ord_typ EQ 'ZP11' OR <fs_final5>-ord_typ EQ 'ZP12' OR
*                    <fs_final5>-ord_typ EQ 'ZP13' OR <fs_final5>-ord_typ EQ 'ZP43' OR <fs_final5>-ord_typ EQ 'ZP45' ).
*
*                  CLEAR:lv_months,lv_prv_date,lv_period,lv_year.
*                  lv_months = ls_param-poper * -1.
*
*                  "Get previoues month date
*                  CALL FUNCTION 'MONTH_PLUS_DETERMINE'
*                    EXPORTING
*                      months  = lv_months
*                      olddate = sy-datum
*                    IMPORTING
*                      newdate = lv_prv_date.
*
*                  "Get fiscal year and period
*                  CALL FUNCTION 'DETERMINE_PERIOD'
*                    EXPORTING
*                      date                = lv_prv_date
**                     PERIOD_IN           = '000'
*                      version             = 'V3'
*                    IMPORTING
*                      period              = lv_period
*                      year                = lv_year
*                    EXCEPTIONS
*                      period_in_not_valid = 1
*                      period_not_assigned = 2
*                      version_undefined   = 3
*                      OTHERS              = 4.
*                  IF sy-subrc NE 0.
**                      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
**                      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*
*                    <fs_final5>-rel_comment = | { sy-msgv1 } | && | { sy-msgv2 } | && | { sy-msgv3 } |.
*                    CONTINUE.
*                  ENDIF.
*
*                  SORT : lt_keko DESCENDING BY kadky.
*                  CLEAR:ls_keko.
*                  READ TABLE lt_keko INTO ls_keko INDEX 1.
*                  IF ls_keko-bdatj = lv_year.
*
*                    IF ls_keko-poper < lv_period.
*
**                        MESSAGE w018(zpp) WITH is_header_dialog-matnr
**                                          is_header_dialog-werks
**                                          lv_period
**                                          lv_year.
*
*                      "Released Cost Estimate does not exist for & & after period & and year & .
*                      <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | | && | { gs_werks-dwerk } |
*                                                && |after period | && |{ lv_period }| && | and year | && |{ lv_year }|.
*                      CONTINUE.
*
*                    ENDIF.
*
*                  ELSEIF ls_keko-bdatj < lv_year.
*
**                      MESSAGE w018(zpp) WITH is_header_dialog-matnr
**                                        is_header_dialog-werks
**                                        lv_period
**                                        lv_year.
*
*                    "Released Cost Estimate does not exist for & & after period & and year & .
*                    <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | | && | { gs_werks-dwerk } |
*                                              && |after period | && |{ lv_period }| && | and year | && |{ lv_year }|.
*                    CONTINUE.
*                  ENDIF.
*                ENDIF.
*
*
*                """"""""""""""" 28.08.2024"""""""""""""
*                """""""""""""""""""""""""Added BY MW 28.08.2024
*                IF gs_werks-bukrs EQ '1300' AND ( gs_werks-dwerk EQ '1301' OR gs_werks-dwerk EQ '1302' OR gs_werks-dwerk EQ '1303'
*                  OR gs_werks-dwerk EQ '1304' OR gs_werks-dwerk EQ '1305').
*
*                  CLEAR:lv_months,lv_prv_date,lv_period,lv_year.
*                  lv_months = ls_param-poper * -1.
*
*                  "Get previoues month date
*                  CALL FUNCTION 'MONTH_PLUS_DETERMINE'
*                    EXPORTING
*                      months  = lv_months
*                      olddate = sy-datum
*                    IMPORTING
*                      newdate = lv_prv_date.
*
*                  "Get fiscal year and period
*                  CALL FUNCTION 'DETERMINE_PERIOD'
*                    EXPORTING
*                      date                = lv_prv_date
**                     PERIOD_IN           = '000'
*                      version             = 'V3'
*                    IMPORTING
*                      period              = lv_period
*                      year                = lv_year
*                    EXCEPTIONS
*                      period_in_not_valid = 1
*                      period_not_assigned = 2
*                      version_undefined   = 3
*                      OTHERS              = 4.
*                  IF sy-subrc NE 0.
**                      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
**                      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*
*                    <fs_final5>-rel_comment = | { sy-msgv1 } | && | { sy-msgv2 } | && | { sy-msgv3 } |.
*                    CONTINUE.
*                  ENDIF.
*
*                  SORT : lt_keko DESCENDING BY kadky.
*                  CLEAR:ls_keko.
*                  READ TABLE lt_keko INTO ls_keko INDEX 1.
*                  IF ls_keko-bdatj = lv_year.
*
*                    IF ls_keko-poper < lv_period.
**                        MESSAGE w018(zpp) WITH is_header_dialog-matnr
**                                          is_header_dialog-werks
**                                          lv_period
**                                          lv_year.
*                      "Released Cost Estimate does not exist for & & after period & and year & .
*                      <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | | && | { gs_werks-dwerk } |
*                                                && |after period | && |{ lv_period }| && | and year | && |{ lv_year }|.
*                      CONTINUE.
*                    ENDIF.
*
*                  ELSEIF ls_keko-bdatj < lv_year.
*
**                      MESSAGE w018(zpp) WITH is_header_dialog-matnr
**                                        is_header_dialog-werks
**                                        lv_period
**                                        lv_year.
*                    "Released Cost Estimate does not exist for & & after period & and year & .
*                    <fs_final5>-rel_comment = |Released Cost Estimate does not exist for | && | { <fs_final5>-matnr } | && | | && | { gs_werks-dwerk } |
*                                              && |after period | && |{ lv_period }| && | and year | && |{ lv_year }|.
*                    CONTINUE.
*                  ENDIF.
*                ENDIF.
*              ENDIF.  "Sales Order Check
**              ENDIF.  "End of WBS Check   "INS: KBLABAP2 #S4DK903771
*            ENDIF. "End of ZPP_PARAMETERS Table
*
*
*            "End of Cost estimate check
*
*            APPEND INITIAL LINE TO lt_aufnr ASSIGNING FIELD-SYMBOL(<fs_aufnr>).
*            <fs_aufnr>-order_number = <fs_final5>-aufnr.
*            CLEAR :lt_detl_return.
*            CALL FUNCTION 'BAPI_PRODORD_RELEASE'
*              EXPORTING
*                release_control    = '1'
*                work_process_group = 'COWORK_BAPI'
*                work_process_max   = 99
*              IMPORTING
*                return             = ls_bapi_ret
*              TABLES
*                orders             = lt_aufnr
*                detail_return      = lt_detl_return.
*
*            "Maintain log
*            IF lt_detl_return IS NOT INITIAL.
*
*              CLEAR lt_bapi_ret.
*              LOOP AT lt_detl_return ASSIGNING FIELD-SYMBOL(<fs_detl_return>) WHERE type = 'E'.
*                MESSAGE ID <fs_detl_return>-id TYPE <fs_detl_return>-type NUMBER <fs_detl_return>-number
*                WITH <fs_detl_return>-message_v1 <fs_detl_return>-message_v2 <fs_detl_return>-message_v3 <fs_detl_return>-message_v4
*                INTO <fs_final5>-rel_comment.
*              ENDLOOP.
*              IF <fs_final5>-rel_comment IS INITIAL.
*                TRY.
*                    DATA(ls_return) = lt_detl_return[ type = 'I' id = 'CO' number = '093' ].
*                    <fs_final5>-ord_sts = 'Released'.
*                    MESSAGE ID ls_return-id TYPE ls_return-type NUMBER ls_return-number
*                    WITH ls_return-message_v1 ls_return-message_v2 ls_return-message_v3 ls_return-message_v4
*                    INTO <fs_final5>-rel_comment.
*                  CATCH cx_sy_itab_line_not_found.
*                ENDTRY.
*              ENDIF.
*              CLEAR : lt_bapi_ret,lt_detl_return.
*            ENDIF.
*          ELSE.
*            <fs_final5>-rel_comment = 'Already Released'.
*          ENDIF.
*        ELSE.
*          <fs_final5>-rel_comment = 'Already Overloaded'.
*          lv_flg = 'X'.
*        ENDIF.
*      ELSE.
*        <fs_final5>-rel_comment = 'Dependency'.
*        lv_flg = 'X'.
*      ENDIF.
*      CLEAR lt_aufnr.
*    ENDLOOP.
*
*    IF gt_fin_rel IS NOT INITIAL.
*
**     Create the ALV object
*      TRY.
*          CALL METHOD cl_salv_table=>factory
*            IMPORTING
*              r_salv_table = lo_gr_alv_rel
*            CHANGING
*              t_table      = gt_fin_rel.
*        CATCH cx_salv_msg.
*      ENDTRY.
*
*      CALL METHOD lo_gr_alv_rel->get_event
*        RECEIVING
*          value = DATA(lo_event).
*
**     Show all default buttons of ALV
*      lo_gr_functions_rel = lo_gr_alv_rel->get_functions( ).
*      lo_gr_functions_rel->set_all( abap_true ).
*
*      lo_selections_rel = lo_gr_alv_rel->get_selections( ).
*      lt_rows = lo_selections_rel->get_selected_rows( ).
*      lt_cols = lo_selections_rel->get_selected_columns( ).
*      ls_cell = lo_selections_rel->get_current_cell( ).
*
**     Apply zebra style to lv_rows
*      lo_display_rel = lo_gr_alv_rel->get_display_settings( ).
*      lo_display_rel->set_striped_pattern( cl_salv_display_settings=>true ).
*      lo_display_rel->set_list_header('Production Order Auto Release Status').
*
**     Fit the columns
*      lo_columns_rel = lo_gr_alv_rel->get_columns( ).
*      lo_columns_rel->set_optimize( 'X' ).
*
*
*      lo_selections_rel = lo_gr_alv_rel->get_selections( ).
*      lo_selections_rel->set_selection_mode( if_salv_c_selection_mode=>cell ).
*
*      TRY.
*          lo_gr_alv_rel->get_columns( )->set_color_column( value = 'CELLCOLOR' ).
*          "MOC
*          lo_column_rel ?= lo_columns_rel->get_column( 'MOC' ).
*          lo_column_rel->set_long_text( 'MOC' ).
*          lo_column_rel->set_medium_text( 'MOC' ).
*          lo_column_rel->set_short_text( 'MOC' ).
*
*          "LTRMP
*          lo_column_rel ?= lo_columns_rel->get_column( 'LTRMP' ).
*          lo_column_rel->set_long_text( 'Schedule line date' ).
*          lo_column_rel->set_medium_text( 'Sche.LnDt' ).
*          lo_column_rel->set_short_text( 'Sch.Ln.Dt' ).
*
*          "DUE_DAYS
*          lo_column_rel ?= lo_columns_rel->get_column( 'DUE_DAYS' ).
*          lo_column_rel->set_long_text( 'Due Days' ).
*          lo_column_rel->set_medium_text( 'Due Days' ).
*          lo_column_rel->set_short_text( 'Due Days' ).
*
*          "KDAUF
*          lo_column_rel ?= lo_columns_rel->get_column( 'VBELN' ).
*          lo_column_rel->set_long_text( 'Sales order no.' ).
*          lo_column_rel->set_medium_text( 'Sales ord. no' ).
*          lo_column_rel->set_short_text( 'SalesOrdNo' ).
*
*          "OAMISI
*          lo_column_rel ?= lo_columns_rel->get_column( 'OAMISI' ).
*          lo_column_rel->set_long_text( 'OAMISI' ).
*          lo_column_rel->set_medium_text( 'OAMISI' ).
*          lo_column_rel->set_short_text( 'OAMISI' ).
*
*          "AUART
*          lo_column_rel ?= lo_columns_rel->get_column( 'AUART' ).
*          lo_column_rel->set_long_text( 'Order identification' ).
*          lo_column_rel->set_medium_text( 'Ord.Ident.' ).
*          lo_column_rel->set_short_text( 'Ord.Idnet.' ).
*
*          "Order status
*          lo_column_rel ?= lo_columns_rel->get_column( 'ORD_STS' ).
*          lo_column_rel->set_long_text( 'Production order status' ).
*          lo_column_rel->set_medium_text( 'Prod. Ord. Sts' ).
*          lo_column_rel->set_short_text( 'PrdOrdSts' ).
*
*          "PRIOR
*          lo_column_rel ?= lo_columns_rel->get_column( 'PRIOR' ).
*          lo_column_rel->set_long_text( 'Priority' ).
*          lo_column_rel->set_medium_text( 'Priority' ).
*          lo_column_rel->set_short_text( 'Priority' ).
*
*          "PSMNG
*          lo_column_rel ?= lo_columns_rel->get_column( 'PSMNG' ).
*          lo_column_rel->set_long_text( 'Prd.Ord.Tot.Qty' ).
*          lo_column_rel->set_medium_text( 'Prd.Ord.Tot.Qty' ).
*          lo_column_rel->set_short_text( 'PrdTotQty' ).
*
*          "CHECK
*          lo_column_rel ?= lo_columns_rel->get_column( 'CHECK' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
**        lo_column_rel->set_long_text( 'Release' ).
**        lo_column_rel->set_medium_text( 'Release' ).
**        lo_column_rel->set_short_text( 'Release' ).
*
*          "CAP_CHK
*          lo_column_rel ?= lo_columns_rel->get_column( 'CAP_CHK' ).
*          lo_column_rel->set_long_text( 'Capacity Check' ).
*          lo_column_rel->set_medium_text( 'Capcity Check' ).
*          lo_column_rel->set_short_text( 'Cap.Chk' ).
*
*
*          "WEMNG
*          lo_column_rel ?= lo_columns_rel->get_column( 'WEMNG' ).
*          lo_column_rel->set_long_text( 'Prd.Ord.DelvQty' ).
*          lo_column_rel->set_medium_text( 'Prd.Ord.DelvQty' ).
*          lo_column_rel->set_short_text( 'PrdDelvQty' ).
*
*          "Prod ord Remaining qty
*          lo_column_rel ?= lo_columns_rel->get_column( 'REM_QTY' ).
*          lo_column_rel->set_long_text( 'Prd.Ord.RemQty' ).
*          lo_column_rel->set_medium_text( 'Prd.Ord.RemQty' ).
*          lo_column_rel->set_short_text( 'PrdRemQty' ).
*
*          "Production supervisior
*          lo_column_rel ?= lo_columns_rel->get_column( 'FEVOR' ).
*          lo_column_rel->set_long_text( 'Prod.Supervisior' ).
*          lo_column_rel->set_medium_text( 'PrdSuprVisor' ).
*          lo_column_rel->set_short_text( 'PrdSupVis' ).
*
*          "Pour time
*          lo_column_rel ?= lo_columns_rel->get_column( 'POUR_TIME' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*          "Time_stamp
*          lo_column_rel ?= lo_columns_rel->get_column( 'TIME_STAMP' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*          lo_column_rel->set_long_text( 'Time stamp' ).
*          lo_column_rel->set_medium_text( 'TimeStamp' ).
*          lo_column_rel->set_short_text( 'TimeStmp' ).
*
*          "Furnace Capacity
*          lo_column_rel ?= lo_columns_rel->get_column( 'FUR_CAP' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*          lo_column_rel->set_long_text( 'Furnace Capacity' ).
*          lo_column_rel->set_medium_text( 'Furnace Capacity' ).
*          lo_column_rel->set_short_text( 'Fur.Cap' ).
*
*          "Capacity requirement
*          lo_column_rel ?= lo_columns_rel->get_column( 'CAP_REQU' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*          lo_column_rel->set_long_text( 'Capacity Requ./HR' ).
*          lo_column_rel->set_medium_text( 'CapReq/HR' ).
*          lo_column_rel->set_short_text( 'CapReq' ).
*
*          "Number of heat required
*          lo_column_rel ?= lo_columns_rel->get_column( 'NO_HEAT' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*          lo_column_rel->set_long_text( 'No.Of.Heat' ).
*          lo_column_rel->set_medium_text( 'No.Of.Heat' ).
*          lo_column_rel->set_short_text( 'No.Of.Heat' ).
*
*          "Core reservation
*          lo_column_rel ?= lo_columns_rel->get_column( 'CORE_RESV' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
**          lo_column_rel->set_long_text( 'Core reserv.' ).
**          lo_column_rel->set_medium_text( 'Core reserv.' ).
**          lo_column_rel->set_short_text( 'CoReserv' ).
*
*          "Core reservation
*          lo_column_rel ?= lo_columns_rel->get_column( 'COLR_NM' ).
*          lo_column_rel->set_long_text( 'Color name' ).
*          lo_column_rel->set_medium_text( 'Color name' ).
*          lo_column_rel->set_short_text( 'Color name' ).
*
**        lo_column_rel ?= lo_columns_rel->get_column( 'COLR_NM' ).
**        lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*          lo_column_rel ?= lo_columns_rel->get_column( 'CELLCOLOR' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*          lo_column_rel ?= lo_columns_rel->get_column( 'DISPO' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*
*          lo_column_rel ?= lo_columns_rel->get_column( 'P_GSTRP' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*          lo_column_rel ?= lo_columns_rel->get_column( 'P_GLTRP' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*          lo_column_rel ?= lo_columns_rel->get_column( 'ORD_TYP' ).
*          lo_column_rel->set_visible( value = if_salv_c_bool_sap=>false ).
*
*          "REL_COMMENT
*          lo_column_rel ?= lo_columns_rel->get_column( 'REL_COMMENT' ).
*          lo_column_rel->set_long_text( 'Release comment' ).
*          lo_column_rel->set_medium_text( 'Release comment' ).
*          lo_column_rel->set_short_text( 'Rele.Cmnt' ).
*
*        CATCH cx_salv_not_found.
*        CATCH cx_salv_existing.
*        CATCH cx_salv_data_error.
*      ENDTRY.
*
*
*      "Display report
*      lo_gr_alv_rel->display( ).
*    ELSE.
*
*      MESSAGE 'No data available for order release' TYPE 'I'.
*    ENDIF.
*  ELSE.
*
*    MESSAGE 'Data is not available' TYPE 'E'.
*  ENDIF.
*
*
*
ENDFORM.
