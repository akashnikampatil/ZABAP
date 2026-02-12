*&---------------------------------------------------------------------*
*& Report ZHR_MINIMASTER
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zhr_minimaster.

PARAMETERS: p_file TYPE ibipparms-path OBLIGATORY.

TYPES: BEGIN OF ty_data,
         first_name     TYPE string,
         last_name      TYPE string,
         pernr          TYPE pernr_d,
         start_date     TYPE string,
         end_date       TYPE string,
         action_type    TYPE massn,
         personnel_area TYPE werks_d,
       END OF ty_data.

TYPES: BEGIN OF ty_log,
         pernr TYPE pernr_d,
         infty TYPE infty,
         msgty TYPE bapi_mtype,
         msg   TYPE bapi_msg,
       END OF ty_log.


DATA: gt_log TYPE TABLE OF ty_log,
      gs_log TYPE ty_log.
DATA: gt_data  TYPE TABLE OF ty_data,
      gw_data  TYPE ty_data,
      gt_excel TYPE STANDARD TABLE OF alsmex_tabline,
      gw_excel TYPE alsmex_tabline.
DATA: gv_begda TYPE begda,
      gv_endda TYPE endda.
DATA: gt_raw TYPE truxs_t_text_data.
DATA: gv_len TYPE i.
DATA: gt_file TYPE STANDARD TABLE OF string,
      gv_line TYPE string.
DATA lv_file TYPE rlgrap-filename.
DATA lv_new_pernr TYPE pernr_d.
DATA lv_pernr TYPE pernr_d.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file.
  CALL FUNCTION 'F4_FILENAME'
    IMPORTING
      file_name = p_file.

*  p_file = lv_file.

START-OF-SELECTION.
  PERFORM upload_excel.
  PERFORM process_records.
  PERFORM display_log.

FORM upload_excel .
  CALL FUNCTION 'ALSM_EXCEL_TO_INTERNAL_TABLE'
    EXPORTING
      filename                = p_file
      i_begin_col             = 1
      i_begin_row             = 2
      i_end_col               = 12
      i_end_row               = 99999
    TABLES
      intern                  = gt_excel
    EXCEPTIONS
      inconsistent_parameters = 1
      upload_ole              = 2
      OTHERS                  = 3.


  IF  gt_excel[] IS NOT INITIAL.
    LOOP AT gt_excel INTO gw_excel.
      CASE gw_excel-col.
        WHEN '0001'.
          gw_data-first_name       = gw_excel-value.
        WHEN '0002'.
          gw_data-last_name      = gw_excel-value.
        WHEN '0003'.
          gw_data-pernr = gw_excel-value.
        WHEN '0004'.
          gw_data-start_date      = gw_excel-value.
        WHEN '0005'.
          gw_data-end_date      = gw_excel-value.
        WHEN '0006'.
          gw_data-action_type      = gw_excel-value.
        WHEN '0007'.
          gw_data-personnel_area  = gw_excel-value.
      ENDCASE.
      AT END OF row.
        APPEND gw_data TO gt_data.
        CLEAR : gw_data.
      ENDAT.
    ENDLOOP.
  ENDIF.

ENDFORM.

FORM process_records .
  DATA: ls_p0000  TYPE p0000,
        ls_p0001  TYPE p0001,
        ls_p0002  TYPE p0002,
        ls_return TYPE bapireturn1.

  LOOP AT gt_data INTO gw_data.
    CLEAR: lv_pernr, ls_return.
    PERFORM convert_date USING gw_data-start_date CHANGING gv_begda.
    PERFORM convert_date USING gw_data-end_date   CHANGING gv_endda.
**     IT0000 – Actions (MANDATORY)
*    CLEAR ls_p0000.
*    ls_p0000-massn = gw_data-action_type.
*    ls_p0000-massg = '01'.
*    ls_p0000-begda = gv_begda.
*    ls_p0000-endda = gv_endda.
*    CALL FUNCTION 'HR_INFOTYPE_OPERATION'
*      EXPORTING
*        infty         = '0000'
**       number        = gw_data-pernr
*        number        = lv_pernr
**       SUBTYPE       =
**       OBJECTID      =
**       LOCKINDICATOR =
*        validityend   = gv_begda
*        validitybegin = gv_endda
**       RECORDNUMBER  =
*        record        = ls_p0000
*        operation     = 'INS'
*        tclas         = 'A'
**       DIALOG_MODE   = '0'
**       NOCOMMIT      =
**       VIEW_IDENTIFIER        =
**       SECONDARY_RECORD       =
*      IMPORTING
*        return        = ls_return
**       KEY           =
*      .
*    PERFORM log_message USING gw_data-pernr '0000' ls_return.
*    IF ls_return-type = 'S'.
*      lv_pernr = ls_p0000-pernr.   " <<< GENERATED PERNR
*    ELSE.
*      " log error and stop processing
*      IF ls_return-type = 'E'.
*        CONTINUE. "Do not proceed if action fails
*      ENDIF.
*    ENDIF.

*    IT0001 – Org Assignment
*    CLEAR ls_p0001.
*    ls_p0001-werks = gw_data-personnel_area.
*    ls_p0001-begda = gv_begda.
*    ls_p0001-endda = gv_endda.
*
*    CALL FUNCTION 'HR_INFOTYPE_OPERATION'
*      EXPORTING
*        infty         = '0001'
*        number        = gw_data-pernr
**        number        = lv_pernr
*        validitybegin = gv_begda
*        validityend   = gv_endda
*        record        = ls_p0001
*        operation     = 'INS'
*        tclas         = 'A'
*      IMPORTING
*        return        = ls_return.
*    PERFORM log_message USING gw_data-pernr '0001' ls_return.

*    * IT0002 – Personal Data
    CLEAR ls_p0002.
    ls_p0002-vorna = gw_data-first_name.
    ls_p0002-nachn = gw_data-last_name.
    ls_p0002-begda = gv_begda.
    ls_p0002-endda = gv_endda.

    CALL FUNCTION 'HR_INFOTYPE_OPERATION'
      EXPORTING
        infty         = '0002'
        number        = gw_data-pernr
        validitybegin = gv_begda
        validityend   = gv_endda
        record        = ls_p0002
        operation     = 'INS'
        tclas         = 'A'
      IMPORTING
        return        = ls_return.

    PERFORM log_message USING gw_data-pernr '0002' ls_return.

*--- Commit per employee
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = 'X'.

  ENDLOOP.
ENDFORM.

FORM display_log .
  DATA: lo_alv TYPE REF TO cl_salv_table.

*  IF gt_log IS INITIAL.
*    MESSAGE 'No log entries to display' TYPE 'I'.
*    RETURN.
*  ENDIF.

  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = lo_alv
        CHANGING
          t_table      = gt_log ).

*--- Enable standard toolbar functions
      lo_alv->get_functions( )->set_all( abap_true ).

*--- Optimize column width
      lo_alv->get_columns( )->set_optimize( abap_true ).

*--- Optional: Set meaningful column texts
      lo_alv->get_columns( )->get_column( 'PERNR' )->set_long_text( 'Personnel Number' ).
      lo_alv->get_columns( )->get_column( 'INFTY' )->set_long_text( 'Infotype' ).
      lo_alv->get_columns( )->get_column( 'MSGTY' )->set_long_text( 'Message Type' ).
      lo_alv->get_columns( )->get_column( 'MSG'   )->set_long_text( 'Message Text' ).

*--- Display ALV
      lo_alv->display( ).

    CATCH cx_salv_msg INTO DATA(lx_msg).
      MESSAGE lx_msg->get_text( ) TYPE 'E'.
  ENDTRY.


ENDFORM.
FORM convert_date USING    iv_date TYPE string
                  CHANGING cv_date TYPE dats.

  DATA: lv_mm TYPE string,
        lv_dd TYPE string,
        lv_yy TYPE string.

  SPLIT iv_date AT '/' INTO lv_mm lv_dd lv_yy.
  CONCATENATE lv_yy lv_mm lv_dd INTO cv_date.

ENDFORM.
FORM log_message USING iv_pernr TYPE pernr_d
                       iv_infty TYPE infty
                       is_return TYPE bapireturn1.

  CLEAR gs_log.
  gs_log-pernr = iv_pernr.
  gs_log-infty = iv_infty.
  gs_log-msgty = is_return-type.
  gs_log-msg   = is_return-message.

  APPEND gs_log TO gt_log.

ENDFORM.
