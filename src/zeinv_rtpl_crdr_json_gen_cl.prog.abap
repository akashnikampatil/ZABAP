*&---------------------------------------------------------------------*
*& Include          ZEINVOICE_CR_DR_JSON_GEN_CLASS
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B 04.05.2021
*& Company  : Aliter Business Solutions, Mumbai.
*&---------------------------------------------------------------------*

CLASS lcl_json DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-DATA: r_eway TYPE i.
    CLASS-METHODS:
      check_no_lines_selected RETURNING VALUE(ret_lines) TYPE i,
      create_json_format,
      create_pdf_format,
      eway_bill_validation RETURNING VALUE(r_eway) TYPE i.

ENDCLASS.

CLASS lcl_handle_events DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS:
      handle_toolbar
          FOR EVENT toolbar OF cl_gui_alv_grid
        IMPORTING
          e_object,

      handle_user_command
          FOR EVENT user_command OF cl_gui_alv_grid
        IMPORTING
          e_ucomm,

      handle_hotspot_click
          FOR EVENT hotspot_click OF cl_gui_alv_grid
        IMPORTING
          e_row_id e_column_id,

      handle_double_click
          FOR EVENT double_click OF cl_gui_alv_grid
        IMPORTING
          e_row e_column.

  PRIVATE SECTION.
    METHODS:
      select_all,
      deselect_all,
      billno_alv_popup,
      sel_billno_by_lines.

ENDCLASS.

CLASS lcl_handle_events IMPLEMENTATION.

**********************
*& handle_toolbar
**********************
  METHOD handle_toolbar.
    DATA: lw_toolbar  TYPE stb_button.

    "Append a seperator to normal toolbar
    CLEAR lw_toolbar.
    MOVE '3' TO lw_toolbar-butn_type.
    APPEND lw_toolbar TO e_object->mt_toolbar.
    ""Append icon Select All
    CLEAR lw_toolbar.
    MOVE: 'SAL'           TO lw_toolbar-function,
          icon_select_all TO lw_toolbar-icon,
          TEXT-i03        TO lw_toolbar-quickinfo,
          'Select All'    TO lw_toolbar-text.
    APPEND lw_toolbar     TO e_object->mt_toolbar.

    ""Append icon Deselect All
    CLEAR lw_toolbar.
    MOVE: 'DAL'             TO lw_toolbar-function,
          icon_deselect_all TO lw_toolbar-icon,
          TEXT-i04          TO lw_toolbar-quickinfo,
          'DeSelect All'    TO lw_toolbar-text.
    APPEND lw_toolbar       TO e_object->mt_toolbar.

    "Append a seperator to normal toolbar
    CLEAR lw_toolbar.
    MOVE '3' TO lw_toolbar-butn_type.
    APPEND lw_toolbar TO e_object->mt_toolbar.

*    ""Append icon Deselect All
*    CLEAR lw_toolbar.
*    MOVE: 'EWAY'           TO lw_toolbar-function,
*          icon_cancel       TO lw_toolbar-icon,
*          text-i04          TO lw_toolbar-quickinfo,
*          'EWay Entry'      TO lw_toolbar-text.
*    APPEND lw_toolbar       TO e_object->mt_toolbar.

  ENDMETHOD.

**********************
*& handle_user_command
**********************
  METHOD handle_user_command.
**    CASE e_ucomm.
**      WHEN 'SAL'.  "Select All
**        me->select_all( ).
**      WHEN 'DAL'.  "Deselect All
**        me->deselect_all( ).
**      WHEN 'JSON'.
***        me->prepare_json( ).
**        lcl_json=>create_json_format( ).
**      WHEN 'BLNO'.
**        me->billno_alv_popup( ).
**      WHEN 'DYSL'.
**        me->sel_billno_by_lines( ).
*      WHEN 'EWAY'.
*        me->eway_bill_entry( ).
*      WHEN 'DTEL'.
*        PERFORM show_output_detail.
**    ENDCASE.
  ENDMETHOD.    "handle_user_command

  METHOD handle_hotspot_click.

    DATA: lv_filename      TYPE string,
          lv_temp_filename TYPE string,
          lv_parameter     TYPE string,
          lv_ret           TYPE char1,
          lv_msg           TYPE string,
          lv_temp_dir      TYPE string.

    IF e_column_id = 'BELNR' OR e_column_id = 'XBLNR_ALT'.
      READ TABLE gt_output INTO gs_output INDEX e_row_id.
      IF sy-subrc = 0.
*        SET PARAMETER ID 'VF' FIELD gs_output-belnr.
*        CALL TRANSACTION 'VF03' AND SKIP FIRST SCREEN.
      ENDIF.
      RETURN.
    ELSEIF e_column_id = 'FILENAME_PDF'.
      READ TABLE gt_output INDEX e_row_id INTO gs_output. "e_row-index INTO gs_output.
      IF sy-subrc = 0.
        "gv_gst_rcvd = '/einvoice_rtpl/invoices/in'
        TRANSLATE gv_gst_rcvd TO LOWER CASE.
        CONCATENATE gv_gst_rcvd gs_output-filename_pdf INTO lv_filename SEPARATED BY '/'.
        lv_temp_dir = 'c:\einvoice\temp'. "On temp dir on windows folder
        PERFORM create_output_dir  USING  lv_temp_dir. "gv_json_pdf_out.
        CONCATENATE lv_temp_dir gs_output-filename_pdf INTO lv_temp_filename SEPARATED BY '\'.

        PERFORM file_transfer_unix_to_win USING lv_filename lv_temp_filename.
        PERFORM check_file_exist USING lv_temp_filename lv_ret.

        IF lv_ret IS NOT INITIAL.
          CALL METHOD cl_gui_frontend_services=>execute
            EXPORTING
              document               = lv_temp_filename "lv_filename "'D:abc.pdf'
              operation              = 'OPEN'
            EXCEPTIONS
              cntl_error             = 1
              error_no_gui           = 2
              bad_parameter          = 3
              file_not_found         = 4
              path_not_found         = 5
              file_extension_unknown = 6
              error_execute_failed   = 7
              synchronous_failed     = 8
              not_supported_by_gui   = 9
              OTHERS                 = 10.
          IF sy-subrc <> 0.

          ENDIF.
*      SET PARAMETER ID 'VF' FIELD gs_sumry-docno.
*      CALL TRANSACTION 'VF03' AND SKIP FIRST SCREEN.
        ENDIF.
      ENDIF.
*    ELSEIF e_column_id = 'EWAY_NO'.
*      READ TABLE gt_output INDEX e_row_id INTO gs_output. "e_row-index INTO gs_output.
*      IF sy-subrc = 0.
*        CONCATENATE '/einvoice/eway/' gs_output-eway_no '.pdf' INTO lv_filename.
*        lv_temp_dir = 'c:\einvoice\temp'. "On temp dir on windows folder
*
*        PERFORM create_output_dir  USING lv_temp_dir. "gv_json_pdf_out.
*        CONCATENATE lv_temp_dir gs_output-eway_no INTO lv_temp_filename SEPARATED BY '\'.
*        CONCATENATE lv_temp_filename '.pdf' INTO lv_temp_filename.
*
*        PERFORM file_transfer_unix_to_win USING lv_filename lv_temp_filename.
*        PERFORM check_file_exist USING lv_temp_filename lv_ret.
*
*        IF lv_ret IS NOT INITIAL.
*          CALL METHOD cl_gui_frontend_services=>execute
*            EXPORTING
*              document               = lv_temp_filename "lv_filename "'D:abc.pdf'
*              operation              = 'OPEN'
*            EXCEPTIONS
*              cntl_error             = 1
*              error_no_gui           = 2
*              bad_parameter          = 3
*              file_not_found         = 4
*              path_not_found         = 5
*              file_extension_unknown = 6
*              error_execute_failed   = 7
*              synchronous_failed     = 8
*              not_supported_by_gui   = 9
*              OTHERS                 = 10.
*          IF sy-subrc <> 0.
*
*          ENDIF.
**      SET PARAMETER ID 'VF' FIELD gs_sumry-docno.
**      CALL TRANSACTION 'VF03' AND SKIP FIRST SCREEN.
*        ENDIF.
*      ENDIF.
    ENDIF.
  ENDMETHOD.    "handle_hotspot_click

  METHOD handle_double_click.
    IF e_column = 'STATUS' OR e_column = 'MSG2' OR e_column = 'IRN_NO' OR e_column = 'ACK_NO' OR e_column = 'IRP_DATE'.
      PERFORM popup_irn_status USING e_row.
    ENDIF.
  ENDMETHOD.    "handle_double_click

**********************
*& select_all
**********************
  METHOD select_all.

**    DATA: lv_tabix TYPE sy-tabix.
**    READ TABLE gt_output TRANSPORTING NO FIELDS WITH KEY chkbox = 'X'.
**    IF sy-subrc = 0.
**      lv_tabix = sy-tabix.
**    ENDIF.
**
**    LOOP AT gt_output INTO gs_output.
**      MOVE abap_true TO gs_output-chkbox.
**      MODIFY gt_output FROM gs_output INDEX sy-tabix TRANSPORTING chkbox.
**    ENDLOOP.
**
***    g_alv->refresh_table_display( ).
**    PERFORM set_row_position.
**    RETURN.
  ENDMETHOD."select_all

**********************
*& deselect_all
**********************
  METHOD deselect_all.

    DATA: lv_tabix TYPE sy-tabix.
    READ TABLE gt_output TRANSPORTING NO FIELDS WITH KEY chkbox = 'X'.
    IF sy-subrc = 0.
      lv_tabix = sy-tabix.
    ENDIF.

    LOOP AT gt_output INTO gs_output.
      MOVE abap_false TO gs_output-chkbox.
      MODIFY gt_output FROM gs_output INDEX sy-tabix TRANSPORTING chkbox.
    ENDLOOP.
*    g_alv->refresh_table_display( ).
*********************************
    DATA: is_stable TYPE lvc_s_stbl.
    is_stable-row = lv_tabix. "'X'.
    is_stable-col = 9.         "X.

    g_alv->refresh_table_display(
      EXPORTING
        is_stable      =   is_stable   " With Stable Rows/Columns
*           i_soft_refresh =   i_soft_refresh  " Without Sort, Filter, etc.
      EXCEPTIONS
        finished       = 1
        OTHERS         = 2
    ).
    IF sy-subrc <> 0.
*         message id sy-msgid type sy-msgty number sy-msgno
*                    with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
*********************************
    RETURN.
  ENDMETHOD."deselect_all
**********************
*& sel_billno_by_lines
**********************
  METHOD sel_billno_by_lines.
    CHECK g_alv IS BOUND.

* Data for storing information about selected rows in the grid
    DATA:
      lit_index_rows TYPE lvc_t_row,
      lit_row_no     TYPE lvc_t_roid,
      lit_row        LIKE LINE OF lit_row_no,
      lv_index       TYPE sy-tabix.

    CALL METHOD g_alv->check_changed_data.

    g_alv->get_selected_rows(
      IMPORTING
        et_index_rows = lit_index_rows
        et_row_no     = lit_row_no ).
*    lv_index = lit_row_no-row_id.
*    lv_index = lit_index_rows-LVC_S_ROW-INDEX.
    READ TABLE lit_row_no INTO lit_row INDEX 1.
    IF sy-subrc = 0.
      lv_index = lit_row-row_id.
    ENDIF.
**
**    READ TABLE gt_sumry INTO gs_sumry INDEX lv_index.
**    IF sy-subrc = 0.
**      LOOP AT gt_sumry INTO gs_sumry WHERE DOCNO = gs_sumry-docno.
**        gs_sumry-chkbox = abap_true. "'X'.
**        MODIFY gt_sumry FROM gs_sumry INDEX sy-tabix TRANSPORTING CHKBOX.
**      ENDLOOP.
**    ENDIF.
**
*    g_alv->refresh_table_display( ).
    RETURN.
*    CLEAR GI_INDEX_ROWS.
*    CALL METHOD g_alv->GET_SELECTED_ROWS IMPORTING ET_INDEX_ROWS = GI_INDEX_ROWS.
*    BREAK-POINT.
  ENDMETHOD.

**********************
*& billno_alv_popup
**********************
  METHOD billno_alv_popup.

  ENDMETHOD."particular_billno

ENDCLASS.

CLASS lcl_json IMPLEMENTATION.
  METHOD check_no_lines_selected.

    DATA: lv_select_lines TYPE i,
          lt_output       TYPE TABLE OF ty_output.

    IF NOT g_alv IS  INITIAL.
      CALL METHOD g_alv->check_changed_data.
    ENDIF.

    lt_output[] = gt_output[].
    DELETE lt_output WHERE chkbox NE 'X'.
    DESCRIBE TABLE lt_output LINES lv_select_lines.
    ret_lines = lv_select_lines.

*    IF lv_select_lines <= 0.
*      MESSAGE 'Atleast one line must be selected' TYPE 'E'.
*    ENDIF.

  ENDMETHOD.

  METHOD create_json_format.
**************************** BOC Invoice in JSON Format ****************************
    TYPES : BEGIN OF ty_json_new,
              a_new(150) TYPE n,
            END OF ty_json_new.
    CONSTANTS: gc_number TYPE c VALUE 'n'.

    "Creating XML
    DATA: lv_xml_result TYPE xstring,
          lv_string     TYPE string,
          lv_out_file   TYPE string.

    DATA: lv_json_out  TYPE string,
          lv_json_out1 TYPE string,
          lv_json_out2 TYPE string,
          lv_json_out3 TYPE string,
          lit_json     TYPE STANDARD TABLE OF ty_json,
          ls_json      TYPE ty_json,
          lv_str_len   TYPE int2,
          lv_full_path TYPE string,
          lv_werks     TYPE werks_d,
          lv_fkart     TYPE fkart.

    DATA: lt_output TYPE TABLE OF ty_output,
          ls_output TYPE ty_output.

    DATA: lv_str1  TYPE string,
          lv_str2  TYPE string,
          lv_posnr TYPE posnr,
          lv_tabix TYPE sy-tabix.

*    IF NOT g_alv IS  INITIAL.
*      CALL METHOD g_alv->check_changed_data.
*    ENDIF.

*    IF NOT g_alv IS  INITIAL.
*      CALL METHOD g_alv->check_changed_data.
*    ENDIF.
*
*    lt_output[] = gt_output[].
*    DELETE lt_output WHERE chkbox NE 'X'.
************************************************
    lt_output[] = gt_output_chkd[].
**    "Creating JSON file
    LOOP AT lt_output INTO ls_output.
      CLEAR: gs_hdr,      gs_docdtls, gs_transdtls, gs_sellerdtls, gs_buyerdtls, gs_disptdtls,
             gs_shipdtls, gs_valdtls.
      READ TABLE gt_hdr         INTO gs_hdr         WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_docdtls     INTO gs_docdtls     WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_transdtls   INTO gs_transdtls   WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_sellerdtls  INTO gs_sellerdtls  WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_buyerdtls   INTO gs_buyerdtls   WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_ewbdtls     INTO gs_ewbdtls     WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_disptdtls   INTO gs_disptdtls   WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_shipdtls    INTO gs_shipdtls    WITH KEY belnr = ls_output-belnr.
      READ TABLE gt_valdtls     INTO gs_valdtls     WITH KEY belnr = ls_output-belnr.

      CLEAR: gs_json, gt_json[].

      PERFORM open_json_document.
******************************************************
*      Header details
****************** Header details ********************
      PERFORM write_header_element.
******************************************************

******************************************************
      "TRANDTLS"
****************** TRANDTLS details ******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'TranDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_transdtls_element.
      PERFORM close_element_header USING gv_element.
******************************************************

******************************************************
      "DocDtls"
****************** DocDtls details *******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'DocDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_doc_dtls_element.
      PERFORM close_element_header USING gv_element.
******************************************************

******************************************************
      "SellerDtls"
****************** Seller details *******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'SellerDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_seller_dtls_element.
      PERFORM close_element_header USING gv_element.
******************************************************

*******************************************************
      "BuyerDtls"
****************** BuyerDtls details ******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'BuyerDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_buyer_dtls_element.
      PERFORM close_element_header USING gv_element.
******************************************************

******************************************************
      "DispDtls"
****************** DISPATCH details ******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'DispDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_dispatch_dtls_element.
      PERFORM close_element_header USING gv_element.
******************************************************

******************************************************
      "ShipDtls"
****************** Shipping details ******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'ShipDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_shipping_details_element.
      PERFORM close_element_header USING gv_element.
*******************************************************

*******************************************************
      "ValDtls"
****************** Valuation details ******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'ValDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_value_dtls_element.
      PERFORM close_element_header USING gv_element.
*******************************************************

*******************************************************
      "EwbDtls"
****************** EwbDtls details *******************
      CLEAR: gv_element, gv_element_value, gv_element_type.
      gv_element = 'EwbDtls'.
      PERFORM open_elment_header USING gv_element.
      PERFORM write_eway_bill_elements.
      PERFORM close_element_header USING gv_element.
*******************************************************

*******************************************************
      "ItemList"
****************** ItemList details *******************
      DATA: lv_index TYPE i.
      gt_itemlist2[] = gt_itemlist[].
      DELETE gt_itemlist2 WHERE belnr NE ls_output-belnr.
      CLEAR: gv_lines.
      DESCRIBE TABLE gt_itemlist2 LINES gv_lines.
      CLEAR: gv_element, gv_element_value, gv_element_type.

      IF gv_lines <= 1.
        gv_element = 'ItemList'.
        gv_rep_flag = 0.

        PERFORM open_elment_header USING gv_element.
        gs_json-tline = '{'.
        APPEND gs_json TO gt_json.

        IF gt_itemlist2[] IS INITIAL.
          PERFORM write_itemlist_elements.
        ENDIF.

        CLEAR: gs_itemlist.
        READ TABLE gt_itemlist2 INTO gs_itemlist INDEX 1.
        IF sy-subrc = 0.
          PERFORM write_itemlist_elements.
        ENDIF.
        gv_element = 'ItemList'.
        PERFORM close_element_header USING gv_element.
      ELSE.
        gv_element = 'ItemList'.
        gv_rep_flag = 0.
        PERFORM open_elment_header USING gv_element.

        DO gv_lines TIMES.
          gs_json-tline = gv_open_bracket.
          APPEND gs_json TO gt_json.

          CLEAR: gs_itemlist.
          READ TABLE gt_itemlist2 INDEX sy-index INTO gs_itemlist.
          IF sy-subrc = 0.
            PERFORM write_itemlist_elements.
          ENDIF.

          IF sy-index = gv_lines.
            gv_element = 'ItemList'.
            gs_json-tline = '}]'.
            APPEND gs_json TO gt_json.
            "PERFORM close_element_header USING gv_element.
          ELSE.
            PERFORM close_element_header USING gv_element.
          ENDIF.
        ENDDO.
      ENDIF.
******************************************************
      PERFORM close_json_document.


*******************************************************
*      Download file to desktop
*******************************************************
      DATA: lv_result  TYPE char1,
            lv_rc      TYPE i,
            lv_msg     TYPE char100,
            lv_record  TYPE char100,
            lv_ret_chk TYPE char1.

*      CONCATENATE  p_dir '\' ls_output-belnr '.json' INTO lv_out_file.
***********For writing files to Window Server
*      CONCATENATE gv_json_pdf_out '\' ls_output-belnr '.json' INTO lv_out_file.
*      lv_full_path = lv_out_file. "'C:\Prash\E-Invoice\test16102020.json'.
*

*      PERFORM create_output_dir USING gv_json_pdf_out.
*      CALL FUNCTION 'GUI_DOWNLOAD'
*        EXPORTING
*          filetype = 'ASC'
*          filename = lv_out_file "lv_full_path
*        TABLES
*          data_tab = gt_json. "lv_json_out.
***********
*****************Writing JSON file to Unix Directory server*****************
      CONCATENATE gv_out_json_pdf '/' ls_output-belnr '.json' INTO lv_out_file.
      lv_full_path = lv_out_file. "'C:\Prash\E-Invoice\test16102020.json'.
* Open the file in output mode
      TRANSLATE lv_out_file TO LOWER CASE.
      OPEN DATASET lv_out_file FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.
      IF sy-subrc NE 0.
        CONCATENATE 'Unable to create JSON file at ' lv_out_file INTO lv_msg SEPARATED BY ' '.
        MESSAGE lv_msg TYPE 'I'.
      ENDIF.

      LOOP AT gt_json INTO gs_json.
        lv_record = gs_json-tline.
        TRANSFER lv_record TO lv_out_file.
        CLEAR: lv_record.
      ENDLOOP.

* close the file
      CLOSE DATASET lv_out_file.

      READ TABLE gt_output INTO gs_output WITH KEY belnr = gs_output-belnr.
      IF sy-subrc = 0.
        lv_tabix = sy-tabix.
        SEARCH gs_output-status FOR 'JSON'.
        IF sy-subrc NE 0.
          CONCATENATE gs_output-status 'JSON' INTO gs_output-status SEPARATED BY ','.
          ls_output-status = gs_output-status.
        ENDIF.
        MODIFY gt_output INDEX sy-tabix FROM gs_output TRANSPORTING status.
      ENDIF.

      "Assign colors to row of ALV output
*      PERFORM assign_row_colors.
*      CALL METHOD g_alv->refresh_table_display( ).
*********************************
      DATA: is_stable TYPE lvc_s_stbl.
      is_stable-row = 'X'.  "lv_tabix. "'X'.
      is_stable-col = 'X'. "9.         "X.

      g_alv->refresh_table_display(
        EXPORTING
          is_stable      =   is_stable   " With Stable Rows/Columns
*           i_soft_refresh =   i_soft_refresh  " Without Sort, Filter, etc.
        EXCEPTIONS
          finished       = 1
          OTHERS         = 2
      ).
      IF sy-subrc <> 0.
*         message id sy-msgid type sy-msgty number sy-msgno
*                    with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
*****************Writing JSON file to Unix Directory server*****************
    ENDLOOP.

  ENDMETHOD.

  METHOD create_pdf_format.
    DATA: lt_output TYPE TABLE OF ty_output,
          ls_output TYPE ty_output.

    DATA: ls_formout  TYPE fpformoutput.

    DATA: lv_tabix        TYPE sy-tabix,
          lv_filename     TYPE string,
          lv_json_pdf     TYPE string,
          ls_zeinvoice_cm TYPE zeinvoice_cm,
          ls_zeinv_proc   TYPE zeinv_proc,
          lv_ext          TYPE string. "(+) 05.06.2021 Prashanth.A.B

    IF NOT g_alv IS  INITIAL.
      CALL METHOD g_alv->check_changed_data.
    ENDIF.

    lt_output[] = gt_output[].
    DELETE lt_output WHERE chkbox NE 'X'.
    gt_output_chkd[] = lt_output[].


    READ TABLE lt_output INTO ls_output INDEX 1.
    IF sy-subrc = 0.
      gv_tcode = sy-tcode. "Expecting tcode = ZEINVOICE should be passed.
      EXPORT gv_tcode FROM gv_tcode TO MEMORY ID 'ZEINV_TCODE_RTPL'.
      SUBMIT zrp_credit_note WITH p_bukrs = ls_output-bukrs "'2000'
                             WITH p_gjahr = ls_output-gjahr "'2020'
                             WITH p_belnr = ls_output-belnr "'610000522' "ls_output-belnr
                             AND RETURN.

      IMPORT gs_header        TO gs_header        FROM MEMORY ID 'ZEINV_CRDR_HD_RTPL'.
      IMPORT gt_item          TO gt_item          FROM MEMORY ID 'ZEINV_CRDR_IT_RTPL'.
      IMPORT ls_formout       TO ls_formout       FROM MEMORY ID 'ZEINV_CRDR_PDF_RTPL'.
      IMPORT gv_return        TO gv_return        FROM MEMORY ID 'ZEINV_CRDR_FILE_RET_RTPL'.
    ENDIF.


    CLEAR: ls_zeinv_proc, gs_output.
    READ TABLE gt_output INTO gs_output WITH KEY belnr = ls_output-belnr.
    IF sy-subrc = 0.
      "WRITING PDF output to FILE.
*      SELECT SINGLE * FROM zeinvoice_cm INTO CORRESPONDING FIELDS OF ls_zeinvoice_cm WHERE code = 'DIR_OUT_JSON_PDF'.
*      IF sy-subrc = 0.
*        lv_json_pdf = ls_zeinvoice_cm-code_value.
*        TRANSLATE lv_json_pdf TO LOWER CASE.
*      ENDIF.
      lv_json_pdf = gv_out_json_pdf. "(+) 31.05.2021 Prashanth.A.B
      CONCATENATE lv_json_pdf '/' gs_header-belnr '.pdf' INTO lv_filename.
      TRANSLATE lv_filename TO LOWER CASE.

      OPEN DATASET lv_filename FOR OUTPUT IN BINARY MODE.
      IF sy-subrc EQ 0.
        TRANSFER ls_formout-pdf TO lv_filename.
      ENDIF.
      CLOSE DATASET lv_filename.

      "Updating output status column in report output
      lv_tabix = sy-tabix.
      gs_output-status = 'PDF'.

      CONCATENATE ls_output-belnr '.pdf' INTO lv_filename.
      TRANSLATE lv_filename TO LOWER CASE.
      gs_output-filename_pdf = lv_filename.
      ls_zeinv_proc-filename_pdf = lv_filename.
*
*        CONCATENATE ls_output-belnr '.json' INTO lv_filename.
*        TRANSLATE lv_filename TO LOWER CASE.
*        gs_output-filename_xml = lv_filename.

      gs_output-msg2 = 'IRN Processing'.

      CONCATENATE gv_out_json_pdf lv_filename INTO lv_filename SEPARATED BY '/'.
      TRANSLATE lv_filename TO LOWER CASE.

      MODIFY gt_output FROM gs_output INDEX lv_tabix
      TRANSPORTING ack_no irn_no filename_xml filename_pdf status msg2.

      READ TABLE gt_output INTO gs_output WITH KEY belnr = ls_output-belnr.
      IF sy-subrc = 0.
        MODIFY gt_output FROM gs_output INDEX lv_tabix
        TRANSPORTING ack_no irn_no filename_xml filename_pdf status msg2.
      ENDIF.
*
*        "Assign colors to row of ALV output
      PERFORM assign_row_colors.
      CALL METHOD g_alv->refresh_table_display( ).
      PERFORM set_row_position.
*
        ls_zeinv_proc-vbeln  = gs_output-belnr.
        ls_zeinv_proc-crdat  = sy-datum.
        ls_zeinv_proc-bukrs  = gs_output-bukrs.                         "(+) Prashanth.A.B. 05.06.2021
        SPLIT lv_filename AT '.' INTO lv_filename lv_ext.               "(+) Prashanth.A.B. 05.06.2021
        lv_ext = 'XML'.                                                 "(+) Prashanth.A.B. 05.06.2021
        CONCATENATE lv_filename lv_ext INTO lv_filename.                "(+) Prashanth.A.B. 05.06.2021
        ls_zeinv_proc-filename_xml = lv_filename.                       "(+) Prashanth.A.B. 05.06.2021
        ls_zeinv_proc-status = gs_output-msg2.
        CONCATENATE 'Files moved to' gv_out_json_pdf INTO ls_zeinv_proc-msg SEPARATED BY ' '.
        DELETE FROM zeinv_proc WHERE vbeln = gs_output-belnr AND bukrs = gs_output-bukrs.  "(+) Prashanth.A.B. 05.06.2021
        INSERT INTO zeinv_proc VALUES ls_zeinv_proc.
    ENDIF.


    FREE MEMORY ID: 'ZEINV_TCODE_RTPL',
                    'ZEINV_CRDR_HD_RTPL',
                    'ZEINV_CRDR_IT_RTPL',
                    'ZEINV_CRDR_PDF_RTPL',
                    'ZEINV_CRDR_FILE_RET_RTPL'.

  ENDMETHOD.

  METHOD eway_bill_validation.
**    DATA: lv_ret      TYPE i,
**          lv_shptabix TYPE sy-tabix.
**    lv_ret = lcl_json=>check_no_lines_selected( ).
**    CLEAR: gs_vbrk, gs_kna1, gs_adrc, gs_buyerdtls, gs_shipdtls, gs_ewbdtls.
**    CLEAR: gv_error.
**    gv_error = 0.
**
**    IF lv_ret = 1.
**      "Validation before accepting Inputs for E-Way bills
**      "Following logic checking weather the Selected invoice eligable for generating E-way bill or Not.
**      CLEAR: gs_output.
**      READ TABLE gt_output_chkd INTO gs_output INDEX 1.
**      IF sy-subrc = 0.
**        READ TABLE gt_vbrk INTO gs_vbrk WITH KEY belnr = gs_output-belnr.
**        IF sy-subrc = 0.
**          "E-way Bill cannot generated for Debit Note, Credit Note and Services.
**          IF gs_vbrk-fkart EQ 'G2'   OR gs_vbrk-fkart EQ 'L2'   OR  "Standard Debit and Credit Note
**             gs_vbrk-fkart EQ 'Y2ES' OR gs_vbrk-fkart EQ 'Y2DS' OR  "Service types
**             gs_vbrk-fkart EQ 'Y2G2' OR gs_vbrk-fkart EQ 'Y2L2'.    "Credit/Debit note type
***            MESSAGE 'E-way Bill cannot generated for Debit Note, Credit Note and Services' TYPE 'I' DISPLAY LIKE 'E'.
**            MESSAGE 'E-way Bill cannot generated for Debit Note, Credit Note and Services' TYPE 'I'.
**            gv_error = 0. r_eway = 0.
**            RETURN.
**          ELSE.
**            "E Way Bill can be generated provided at least HSN of one item belongs to goods
**            CLEAR: gv_goods_exist.
**            LOOP AT gt_vbrp INTO gs_vbrp WHERE belnr = gs_output-belnr.
**              READ TABLE gt_mara INTO gs_mara WITH KEY matnr = gs_vbrp-matnr.
**              IF sy-subrc = 0.
**                IF gs_mara-mtart NE 'DEIN'.
**                  gv_goods_exist = 'Exist'.
**                ENDIF.
**              ENDIF.
**            ENDLOOP.
**            IF gv_goods_exist IS INITIAL.
**              MESSAGE 'For E-Way Bill atleast one item must exist of goods type' TYPE 'I' DISPLAY LIKE 'E'.
**              "Error E Way Bill can be generated provided at least HSN of one item belongs to goods
**              gv_error = 0. r_eway = 0.
**              RETURN.
**            ENDIF.
**          ENDIF.
**        ENDIF.
**
**        CLEAR: lv_shptabix.
**
**        READ TABLE gt_shipdtls INTO gs_shipdtls WITH KEY belnr = gs_output-belnr.
**        IF sy-subrc  = 0.
**          lv_shptabix = sy-tabix.
**          IF gs_shipdtls-pin EQ '999999' AND gs_output-fkart NE 'Y2G2' AND gs_output-fkart NE 'Y2L2'. "Credit/Debit note type
**            MESSAGE 'For E-Way Bill Ship-To PIN code cannot be 999999' TYPE 'I' DISPLAY LIKE 'E'.
**            gv_error = 1. r_eway = 0.
**            RETURN.
**          ENDIF.
**        ENDIF.
**
**        READ TABLE gt_sellerdtls INTO gs_sellerdtls WITH KEY belnr = gs_output-belnr.
**        IF sy-subrc  = 0.
**        ENDIF.
**
**      ENDIF.
**
**      READ TABLE gt_vbrk INTO gs_vbrk WITH KEY belnr = gs_output-belnr BINARY SEARCH.
**      IF sy-subrc  = 0.
**        READ TABLE gt_kna1 INTO gs_kna1 WITH KEY kunnr = gs_vbrk-kunag BINARY SEARCH.
**        IF sy-subrc = 0.
**          READ TABLE gt_adrc INTO gs_adrc WITH KEY addrnumber = gs_kna1-adrnr BINARY SEARCH.
**          IF sy-subrc = 0.
**            gs_ewbdtls-transid = gs_kna1-stcd3. "GSTIN
***            p_trid = gs_kna1-stcd3.
**          ENDIF.
**        ENDIF.
**      ENDIF.
**
**      "'For Different Seller and Shipper Pincode, Distance can be Zero or other than Zero'
**      IF gs_shipdtls-pin NE gs_sellerdtls-pin.
**        p_dist = 0.
**      ENDIF.
**
***  p_trcd    TYPE char20 OBLIGATORY, "Transport Code
***  P_DOCDT.	                         "Document Date
***  P_DOCID.	                         "Document ID
***  p_trid    TYPE char20 OBLIGATORY, "Transport ID
***  p_vehno   TYPE char20 OBLIGATORY, "Vehical no
***  p_vehtyp  TYPE char1  OBLIGATORY, "Vehical type
***  p_docid   TYPE char20 OBLIGATORY,   "Document ID *
***  p_docdt   TYPE sy-datum OBLIGATORY, "Document Date
***  p_dist(5) TYPE i,                   "Distance
***  p_trmod   TYPE c  OBLIGATORY,       "Trasnsport mode
***  p_pordis  TYPE char20 OBLIGATORY. "Port of Dispatch
**
**      CALL SELECTION-SCREEN 0101 STARTING AT 105 5.
**
**      IF p_trcd   IS INITIAL AND
***         p_trid   IS INITIAL AND
**         p_vehno  IS INITIAL AND
**         p_vehtyp IS INITIAL AND
**
**         p_docid  IS INITIAL AND
**         p_docdt  IS INITIAL AND
**         p_dist   IS INITIAL AND
**         p_trmod  IS INITIAL.
**        MESSAGE 'All fields cannot be blank' TYPE 'I' DISPLAY LIKE 'E'.
**        gv_error = 1. r_eway = 0.
**        RETURN.
**      ENDIF.
**
**
**      "Validation Aftet accepting Inputs for E-Way bills
**      "Transport Mode:   Mandatory - Valid Values ((Road-1, Rail-2, Air-3, Ship-4))
**      IF p_trmod NE '1' AND p_trmod NE '2' AND p_trmod NE '3' AND p_trmod NE '4'.
**        MESSAGE 'Trasport can be only any of 1-Road, 2-Rail, 3-Air, 4-Ship' TYPE 'I' DISPLAY LIKE 'E'.
**        gv_error = 1. r_eway = 0.
**        RETURN.
**      ENDIF.
**      "Transport Mode = 2 or 3 or 4 then Vehicle Type cannot be "O"
**
**      IF ( p_trmod EQ '2' OR p_trmod EQ '3' OR p_trmod EQ '4' ).
**        IF ( p_vehtyp EQ 'O' OR p_vehtyp EQ 'o' ).
**          MESSAGE 'Vehical type cannot be O, if Transport mode is 2-Rail, 3-Air, 4-Ship'
**          TYPE 'I' DISPLAY LIKE 'E'.
**          gv_error = 1. r_eway = 0.
**          RETURN.
**        ENDIF.
**      ELSE.
***        gv_error = 1. r_eway = 0.
**      ENDIF.
**
**      IF p_vehno IS INITIAL.
**        MESSAGE 'Vehical No cannot be blank' TYPE 'I' DISPLAY LIKE 'E'.
**        gv_error = 1. r_eway = 0.
**        RETURN.
**      ENDIF.
**
**      "In case Seller Pin and Shipto Pin are same then Distance is Mandatory
**      READ TABLE gt_sellerdtls INTO gs_sellerdtls WITH KEY belnr = gs_output-belnr.
**      IF sy-subrc  = 0.
**        IF gs_shipdtls-pin EQ gs_sellerdtls-pin AND p_dist IS INITIAL.
**          MESSAGE 'IF Seller Pincode and Ship-To Pincode are same, Distance cannot be Zero' TYPE 'I' DISPLAY LIKE 'E'.
**          gv_error = 1. r_eway = 0.
**          RETURN.
**        ENDIF.
**        IF gs_shipdtls-pin NE gs_sellerdtls-pin AND p_dist < 0.
**          MESSAGE 'IF Seller Pincode and Ship-To Pincode are not same, Enter distance 0 or greater than 0' TYPE 'I' DISPLAY LIKE 'E'.
**          gv_error = 1. r_eway = 0.
**          RETURN.
**        ENDIF.
**      ENDIF.
**
**      IF p_docdt > sy-datum.
**        MESSAGE 'Document Date cannot have future date' TYPE 'I' DISPLAY LIKE 'E'.
**        gv_error = 1. r_eway = 0.
**        RETURN.
**      ENDIF.
**    ELSEIF lv_ret >= 1.
**      MESSAGE 'Multiple lines Not allowed in E-Way bill entry' TYPE 'I' DISPLAY LIKE 'E'.
**      gv_error = 1. r_eway = lv_ret.
**      RETURN.
**    ELSE.
**      MESSAGE 'Atleast one lines must be selected' TYPE 'I' DISPLAY LIKE 'E'.
**      gv_error = 1. r_eway = lv_ret.
**      RETURN.
**    ENDIF.
**
**    IF gs_shipdtls-country NE 'IN'.
**      READ TABLE gt_shipdtls INTO gs_shipdtls WITH KEY belnr = gs_output-belnr.
**      IF sy-subrc  = 0.
**        gs_shipdtls-loc  = p_pstate.
**        gs_shipdtls-pin  = p_port.
**        gs_shipdtls-loc  = p_port.
**        gs_shipdtls-pin  = p_pin.
***          gs_shipdtls-stcd  = p_trid+0(2).
**        gs_shipdtls-stcd = p_pstate.
**        MODIFY gt_shipdtls FROM gs_shipdtls INDEX sy-tabix. "TRANSPORTING loc pin stcd.
**      ENDIF.
**    ENDIF.
**
**    TRANSLATE: p_trid   TO UPPER CASE,
**               p_trcd   TO UPPER CASE,
**               p_docid  TO UPPER CASE,
**               p_vehno  TO UPPER CASE,
**               p_vehtyp TO UPPER CASE,
**               p_trmod  TO UPPER CASE.
**
**    CLEAR: gs_ewbdtls, gt_ewbdtls[].
**    IF gv_error NE 1 AND r_eway EQ 0.
**      gs_ewbdtls-belnr      = gs_output-belnr.
**      gs_ewbdtls-transid    = p_trid.
**      gs_ewbdtls-transname  = p_trcd.
**      gs_ewbdtls-distance   = p_dist.
**      CONDENSE: gs_ewbdtls-distance.
**      gs_ewbdtls-transdocno = p_docid.
***      gs_ewbdtls-transdocdt = p_docdt.
**      CONCATENATE p_docdt+6(2)  p_docdt+4(2) p_docdt+0(4) INTO gs_ewbdtls-transdocdt SEPARATED BY '/'.
**      gs_ewbdtls-vehno      = p_vehno.
**      gs_ewbdtls-vehtype    = p_vehtyp.
**      gs_ewbdtls-transmode  = p_trmod.
**      APPEND gs_ewbdtls TO gt_ewbdtls.
**    ELSE.
**      MESSAGE 'JSON and PDF files not generated' TYPE 'I' DISPLAY LIKE 'E'.
**    ENDIF.

  ENDMETHOD.

ENDCLASS.
