*&---------------------------------------------------------------------*
*& Include          ZEINVOICE_CR_DR_JSON_GEN_FORMS
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B 04.05.2021
*& Company  : Aliter Business Solutions, Mumbai.
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  load_data
*&---------------------------------------------------------------------*
FORM load_data.

  DATA:
    it_t001w      TYPE STANDARD TABLE OF t001w,
    it_adrc       TYPE STANDARD TABLE OF adrc,
    it_vbpa       TYPE STANDARD TABLE OF vbpa,
    it_konv       TYPE STANDARD TABLE OF konv,
    it_lfa1       TYPE STANDARD TABLE OF lfa1,
    it_zeinv_proc TYPE STANDARD TABLE OF zeinv_proc.

  DATA: lt_vbfa TYPE STANDARD TABLE OF vbfa,
        ls_vbfa TYPE vbfa.

  DATA: wa_vbrk       TYPE vbrk,
        wa_vbrp       TYPE vbrp,
        wa_output     TYPE ty_output, "zvs_ewayform.
        wa_output2    TYPE ty_output,
        ls_zeinv_proc TYPE zeinv_proc.

*Suming all the qty and removing the free qty lines of the output genereated
  DATA: lv_tabix     TYPE sy-tabix.

  REFRESH: gt_vbrk,      gt_tvfkt,  gt_vbrp,   it_zeinv_proc.
  REFRESH: gt_output2[], gt_output[].
  REFRESH: grt_fkart,    grt_vkorg, grt_fdate, grt_bukrs, grt_fdate.

***********************************
* Reading Standard Code.
  PERFORM read_std_codes.
***********************************
*
*       grt_blart TYPE RANGE OF blart,
*       grs_blart LIKE LINE OF grt_blart,
*
*       grt_bldat TYPE RANGE OF bldat,
*       grs_bldat LIKE LINE OF grt_bldat.

  SELECT * FROM bkpf INTO CORRESPONDING FIELDS OF TABLE gt_bkpf
    WHERE bukrs IN grt_bukrs AND
          blart IN grt_blart AND
          bldat IN grt_bldat.

  IF gt_blart[] IS NOT INITIAL.
    SELECT * FROM t003t INTO CORRESPONDING FIELDS OF TABLE gt_t003t
      FOR ALL ENTRIES IN gt_blart
      WHERE spras = sy-langu AND
            blart = gt_blart-blart.
  ENDIF.

  SELECT * FROM zeinv_proc INTO CORRESPONDING FIELDS OF TABLE it_zeinv_proc
    FOR ALL ENTRIES IN gt_bkpf WHERE vbeln = gt_bkpf-belnr AND
                                     bukrs = gt_bkpf-bukrs.

  IF gt_bkpf[] IS NOT INITIAL.
    SELECT * FROM bseg INTO CORRESPONDING FIELDS OF TABLE gt_bseg
      FOR ALL ENTRIES IN gt_bkpf WHERE belnr = gt_bkpf-belnr.
  ENDIF.

  SORT: it_zeinv_proc BY vbeln, "(+) Prashanth.A.B 31.05.2021
        gt_bseg       BY bukrs belnr gjahr DESCENDING.

  LOOP AT gt_bkpf INTO gs_bkpf.
    CLEAR: wa_output.
    wa_output-belnr = gs_bkpf-belnr.
    READ TABLE gt_t003t INTO gs_t003t WITH KEY blart = gs_bkpf-blart.
    IF sy-subrc = 0.
      wa_output-ltext = gs_t003t-ltext.
    ENDIF.

    wa_output-xblnr     = gs_bkpf-xblnr.
    wa_output-xblnr_alt = gs_bkpf-xblnr_alt.

    IF gs_bkpf-blart EQ 'KR' OR gs_bkpf-blart EQ 'KG'.
      wa_output-xblnr = gs_bkpf-xblnr_alt.
    ENDIF.

    wa_output-gjahr = gs_bkpf-gjahr.
    wa_output-budat = gs_bkpf-budat.
    wa_output-bukrs = gs_bkpf-bukrs.

*    READ TABLE gt_kna1 INTO gs_kna1 WITH KEY kunnr = wa_vbrk-kunag BINARY SEARCH.
*    IF sy-subrc = 0.
*      wa_output-name1 = gs_kna1-name1.
*    ENDIF.
*
*    READ TABLE gt_vbrp INTO gs_vbrp WITH KEY vbeln = wa_vbrk-vbeln BINARY SEARCH.
*    IF sy-subrc = 0.
*      wa_output-werks = gs_vbrp-werks.
*    ENDIF.
*
*    READ TABLE gt_tvfkt INTO gs_tvfkt WITH KEY fkart = wa_vbrk-fkart BINARY SEARCH.
*    IF sy-subrc = 0.
*      wa_output-vtext = gs_tvfkt-vtext.
*    ENDIF.

    READ TABLE it_zeinv_proc INTO ls_zeinv_proc WITH KEY vbeln = gs_bkpf-belnr BINARY SEARCH.
    "bukrs = gs_bkpf-bukrs BINARY SEARCH. "(+) Prashanth.A.B 31.05.2021
    IF sy-subrc = 0.
      wa_output-irp_date      = ls_zeinv_proc-irpdate.
*      wa_output-eway_no       = ls_zeinv_proc-eway_no.
      wa_output-irn_no        = ls_zeinv_proc-irn_no.
      wa_output-ack_no        = ls_zeinv_proc-ack_no.
      wa_output-filename_xml  = ls_zeinv_proc-filename_xml.
      wa_output-filename_pdf  = ls_zeinv_proc-filename_pdf.
      wa_output-msg2 = 'Processed'.
      IF ls_zeinv_proc-status = 'ERROR' OR ls_zeinv_proc-status = 'IRN Processing'.
        wa_output-msg2 = ls_zeinv_proc-status .
      ENDIF.
    ELSE.
      wa_output-msg2 = 'Un-Processed'.
    ENDIF.

*    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
*      EXPORTING
*        input  = wa_vbrk-vbeln
*      IMPORTING
*        output = wa_output-vbeln.

    APPEND wa_output TO gt_output.
**      CLEAR: wa_items.
  ENDLOOP.

******* Creating Output Table
***  LOOP AT gt_vbrk INTO wa_vbrk.
***    CLEAR: wa_output.
***    wa_output-xblnr = wa_vbrk-xblnr.
***    wa_output-vbeln = wa_vbrk-vbeln.
***
***    wa_output-gjahr = wa_vbrk-gjahr.
***    wa_output-fkdat = wa_vbrk-fkdat.
***    wa_output-bukrs = wa_vbrk-bukrs.
***    wa_output-kunag = wa_vbrk-kunag.
***    wa_output-fkart = wa_vbrk-fkart.
***    wa_output-fktyp = wa_vbrk-fktyp.
***    wa_output-netwr = wa_vbrk-netwr.
***
***    READ TABLE gt_kna1 INTO gs_kna1 WITH KEY kunnr = wa_vbrk-kunag BINARY SEARCH.
***    IF sy-subrc = 0.
***      wa_output-name1 = gs_kna1-name1.
***    ENDIF.
***
***    READ TABLE gt_vbrp INTO gs_vbrp WITH KEY vbeln = wa_vbrk-vbeln BINARY SEARCH.
***    IF sy-subrc = 0.
***      wa_output-werks = gs_vbrp-werks.
***    ENDIF.
***
***    READ TABLE gt_tvfkt INTO gs_tvfkt WITH KEY fkart = wa_vbrk-fkart BINARY SEARCH.
***    IF sy-subrc = 0.
***      wa_output-vtext = gs_tvfkt-vtext.
***    ENDIF.
***
***    READ TABLE it_zeinv_proc INTO ls_zeinv_proc WITH KEY vbeln = wa_vbrk-vbeln BINARY SEARCH.
***    IF sy-subrc = 0.
***      wa_output-irp_date      = ls_zeinv_proc-irpdate.
***      wa_output-eway_no       = ls_zeinv_proc-eway_no.
***      wa_output-irn_no        = ls_zeinv_proc-irn_no.
***      wa_output-ack_no        = ls_zeinv_proc-ack_no.
***      wa_output-filename_xml  = ls_zeinv_proc-filename_xml.
***      wa_output-filename_pdf  = ls_zeinv_proc-filename_pdf.
***      wa_output-msg2 = 'Processed'.
***      IF ls_zeinv_proc-status = 'ERROR' OR ls_zeinv_proc-status = 'IRN Processing'.
***        wa_output-msg2 = ls_zeinv_proc-status .
***      ENDIF.
***    ELSE.
***      wa_output-msg2 = 'Un-Processed'.
***    ENDIF.
***
***    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
***      EXPORTING
***        input  = wa_vbrk-vbeln
***      IMPORTING
***        output = wa_output-vbeln.
***
***    APPEND wa_output TO gt_output.
*****      CLEAR: wa_items.
***  ENDLOOP.


*BOC Prashanth.A.B 28.01.2021
*Commmented Ship-to name in ALV output screen due to performance issue 28.01.2021
*  SORT: gt_vbrk BY vbeln,
*        gt_vbfa BY vbelv,
*        gt_kna1 BY kunnr,
*        gt_likp BY vbeln.
*
*  lt_vbfa[] = gt_vbfa[].
*  DATA: lv_shipto_name TYPE kna1-name1.
*  LOOP AT gt_output INTO gs_output.
*    lv_tabix = sy-tabix.
*    CLEAR: lv_shipto_name.
*    PERFORM update_ship_to_name USING gs_output lv_shipto_name.
*    gs_output-shipto_name = lv_shipto_name.
*    MODIFY gt_output FROM gs_output INDEX lv_tabix.
*  ENDLOOP.
*Commmented Ship-to name in ALV output screen due to performance issue 28.01.2021
*EOC Prashanth.A.B 28.01.2021

  SORT: gt_output BY budat DESCENDING. "For displaying the latest document first
  gt_output2[] = gt_output[].

ENDFORM. "load_data


*&---------------------------------------------------------------------*
*&      Form  create_fcat
*&---------------------------------------------------------------------*
FORM create_fcat.

*    chkbox       TYPE checkbox,
*    gjahr        TYPE gjahr,
*    bukrs        TYPE bukrs,
*    kunag        TYPE kunag,
*    fkart        TYPE fkart,
*    vtext        TYPE char40,
*    fktyp        TYPE fktyp,
*    vbeln        TYPE vbeln_vf,
*    netwr         TYPE netwr,
*    ack_no       TYPE char100,
*    irn_no       TYPE char100,
*    filename_xml TYPE char100,
*    filename_pdf TYPE char100,
*    status       TYPE char25,
*    msg2         TYPE char25,

  PERFORM create_fcat_rec USING:
          'CHKBOX'        'Select'                  5      ''       '',
          'GJAHR'         'Year'                    5      'VBRK'   'GJAHR',
          'BUKRS'         'Company Code'            12     ''       '',
          'BELNR'         'Acc.Doc.No'              10     ''       '',
          'BUDAT'         'Posting Date '           10     'BKPF'   'BUDAT',
          'LTEXT'         'Document type'           25     'T003T'  'LTEXT',
*          tcode        TYPE bkpf-tcode,           "TCode
          'XBLNR'         'CN/DN No'               10     'BKPF'   'XBLNR',
*          'XBLNR_ALT'     'CN/DN No'                15     ''       '',

*          'WERKS'         'Plant'           4     'VBRP'  'WERKS',
*          'FKDAT'         'Billing date'    12    'VBRK'  'FKDAT',
*          'KUNAG'         'Sold-To'         10    'VBRK'  'KUNAG',
*          'NAME1'         'Sold-To'         35    ''      '',
*          'SHIPTO_NAME'   'Ship-To'         35    ''      '',
*          'XBLNR'         'Cust.Inv.no'     16    'VBRK'  'XBLNR',
*          'FKART'         'Bill Doc'        10    'VBRK'  'FKART',
*          'VTEXT'         'Billing Type'    20    'TVFKT' 'VTEXT',
*          'FKTYP'         'Bill.cat'        10    'VBRK'  'FKTYP',
*
*          'VBELN'         'Billing No'      10    'VBRK'  'VBELN',
*          'NETWR'         'Tot.Inv.Amount'  15    'VBRK'  'NETWR',
          'MSG2'          'IRP Status'      15    '' '',
          'IRP_DATE'      'IRP Date'        10    '' '',
*          'EWAY_NO'       'E-Way No'        20    '' '',
          'ACK_NO'        'Acknowledge No'  20   '' '',
          'IRN_NO'        'IRN No'          75   '' '',
          'FILENAME_PDF'  'Filename'        15   '' '',
          'STATUS'        'Status'          8    'VBRK'  'STATUS'.

*  PERFORM create_fcat_rec USING:
*          'CHKBOX'        'Select'          5     ''      '',
*          'GJAHR'         'Year'            5     'VBRK'  'GJAHR',
*          'BUKRS'         'Company Code'    12     ''      '',
*          'WERKS'         'Plant'           4     'VBRP'  'WERKS',
*          'FKDAT'         'Billing date'    12    'VBRK'  'FKDAT',
**          'KUNAG'         'Sold-To'         10    'VBRK'  'KUNAG',
*          'NAME1'         'Sold-To'         35    ''      '',
**          'SHIPTO_NAME'   'Ship-To'         35    ''      '',
*          'XBLNR'         'Cust.Inv.no'     16    'VBRK'  'XBLNR',
**          'FKART'        'Bill Doc'        10    'VBRK'  'FKART',
*          'VTEXT'         'Billing Type'    20    'TVFKT' 'VTEXT',
**          'FKTYP'        'Bill.cat'        10    'VBRK'  'FKTYP',
*
*          'VBELN'         'Billing No'      10    'VBRK'  'VBELN',
*          'NETWR'         'Tot.Inv.Amount'  15    'VBRK'  'NETWR',
*          'MSG2'          'IRP Status'      15    '' '',
*          'IRP_DATE'      'IRP Date'        10    '' '',
*          'EWAY_NO'       'E-Way No'        20    '' '',
*          'ACK_NO'        'Acknowledge No'  20   '' '',
*          'IRN_NO'        'IRN No'          75   '' '',
*          'FILENAME_PDF'  'Filename'        15   '' '',
*          'STATUS'        'Status'          8    'VBRK'  'STATUS'.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form create_fcat_rec
*&---------------------------------------------------------------------*
FORM create_fcat_rec USING im_fname im_fcolname im_size im_ref_table im_ref_field.
  CLEAR gs_fcat.

  gs_fcat-fieldname   =  im_fname.
*  gs_fcat-coltext    =  im_fcolname.
  gs_fcat-scrtext_l   = im_fcolname.
  gs_fcat-outputlen   =  im_size.
  gs_fcat-fix_column  = 'X'.
  gs_fcat-ref_table   = im_ref_table.
  gs_fcat-ref_field   = im_ref_field.

*  gs_fcat-col_opt    = 'X'.

  IF gs_fcat-fieldname = 'CHKBOX'.
    gs_fcat-edit     = 'X'.
    gs_fcat-checkbox = 'X'.
  ENDIF.

  IF gs_fcat-fieldname = 'BELNR'     OR
     gs_fcat-fieldname = 'XBLNR_ALT' OR
     gs_fcat-fieldname = 'EWAY_NO'   OR
     gs_fcat-fieldname = 'FILENAME_PDF'.
    gs_fcat-hotspot = 'X'.
  ENDIF.

  IF gs_fcat-fieldname = 'BELNR'.
    gs_fcat-no_convext = 'X'.
  ENDIF.

  APPEND gs_fcat TO gt_fcat.

ENDFORM.

*&---------------------------------------------------------------------*
*&      show_output_sumry
*&---------------------------------------------------------------------*
FORM show_output_sumry.
  DATA:
    lit_f4 TYPE lvc_t_f4,                                   "#EC NEEDED
    lw_f4  TYPE lvc_s_f4.                                   "#EC NEEDED

  DATA: gs_variant TYPE  disvariant.

  gs_variant-report = sy-repid.
  gs_variant-username = sy-uname.

  "Assign colors to row of ALV output
*  PERFORM assign_row_colors.

*  * Define layout attributes
*  gw_layout-cwidth_opt = 'X'.
  gw_layout-col_opt    = 'X'.
  gw_layout-sel_mode   = 'D'.
  gw_layout-zebra      = 'X'.
  gw_layout-grid_title = 'E-Invoice for Debit Note and Credit Note'.
  gw_layout-ctab_fname = 'COLORTAB'.

  IF g_cont IS INITIAL.

    CREATE OBJECT g_cont
      EXPORTING
        container_name              = 'CONT_EINV_RTPL_FI'
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5
        OTHERS                      = 6.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                 WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

    CREATE OBJECT g_alv
      EXPORTING
        i_parent          = g_cont
      EXCEPTIONS
        error_cntl_create = 1
        error_cntl_init   = 2
        error_cntl_link   = 3
        error_dp_create   = 4
        OTHERS            = 5.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                 WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

*    "" Register to the event USER_COMMAND
    CREATE OBJECT g_hand.
    SET HANDLER:
**    lref_handle_events->handle_hotspot_click    FOR gref_grid,
      g_hand->handle_toolbar          FOR g_alv.
*      g_hand->handle_user_command     FOR g_alv,
*      g_hand->handle_hotspot_click    FOR g_alv.

*method to display the dropdown in ALV
*    CALL METHOD g_alv->set_drop_down_table
*      EXPORTING
*        it_drop_down = lt_dropdown.

    CALL METHOD g_alv->set_table_for_first_display
      EXPORTING
        is_layout                     = gw_layout
        is_variant                    = gs_variant
        i_save                        = 'A'
      CHANGING
        it_outtab                     = gt_output[] "gt_sumry        "gt_output
        it_fieldcatalog               = gt_fcat[] "gt_sumryfcat    "gt_fcat
      EXCEPTIONS
        invalid_parameter_combination = 1
        program_error                 = 2
        too_many_lines                = 3
        OTHERS                        = 4.

    "" Register to the event USER_COMMAND
    SET HANDLER:
*    lref_handle_events->handle_hotspot_click    FOR gref_grid,
*      g_hand->handle_toolbar          FOR g_alv,
      g_hand->handle_user_command     FOR g_alv,
      g_hand->handle_hotspot_click    FOR g_alv,
      g_hand->handle_double_click     FOR g_alv.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                 WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM. "show_output_sumry

*&---------------------------------------------------------------------*
*&      Module  STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
  SET PF-STATUS 'STATUS_RTPL_CRDR'.
*  SET TITLEBAR 'xxx'.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
MODULE user_command_0100 INPUT.

  CASE sy-ucomm.
    WHEN 'BACK'.
      LEAVE TO SCREEN 0.
    WHEN '&REFRESH'.
      PERFORM update_gst_return.
  ENDCASE.

  CASE sy-ucomm.
    WHEN '&JSPD'.
      lcl_json=>check_no_lines_selected( ).

    WHEN '&UNPRO'.
      PERFORM load_data.
*      PERFORM get_unpro_rec.

    WHEN '&PRO'.
      PERFORM load_data.
*      PERFORM get_pro_rec.

    WHEN '&AINV'.
      gt_output[] = gt_output2[].

      PERFORM set_row_position.
*      g_alv->refresh_table_display( ).

  ENDCASE.

  CLEAR: gv_error.
  CASE sy-ucomm.
    WHEN '&JSPD'.
*      IF lcl_json=>eway_bill_validation( ) = 0 AND gv_error EQ 0.
      lcl_json=>create_pdf_format( ).
      PERFORM read_recs_for_json.
      lcl_json=>create_json_format( ).
*      ENDIF.

    WHEN 'EXIT'.
      LEAVE PROGRAM.
  ENDCASE.
ENDMODULE.

*&---------------------------------------------------------------------*
*&      bdc_dynpro
*&---------------------------------------------------------------------*
FORM bdc_dynpro USING program dynpro.
  CLEAR gs_bdcdata.
  gs_bdcdata-program  = program. "program
  gs_bdcdata-dynpro   = dynpro. "screen
  gs_bdcdata-dynbegin = 'X'. "begin
  APPEND gs_bdcdata TO gt_bdcdata..
ENDFORM.

*&---------------------------------------------------------------------*
*&      bdc_field
*&---------------------------------------------------------------------*
FORM bdc_field USING fnam fval.
*  IF FVAL <> NODATA.
  CLEAR gs_bdcdata.
  gs_bdcdata-fnam = fnam. "field name ex: matnr
  gs_bdcdata-fval = fval. "field value ex: testmat001
  APPEND gs_bdcdata TO gt_bdcdata.
*  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_JSON_ELEMENT
*&---------------------------------------------------------------------*
FORM create_json_element  USING pi_element        TYPE string
                                pi_element_value  TYPE string
                                pi_element_type   TYPE c
                                pi_element_last   TYPE c.
*  IF pi_element_value IS INITIAL.
*    gs_json-tline = gv_element.
*    APPEND gs_json TO gt_json.
*    RETURN.
*  ENDIF.

  DATA: lv_string TYPE string.

  CONCATENATE gv_dbl_quote pi_element gv_dbl_quote gv_colon INTO gv_key.   "Element name

  IF pi_element_type EQ 'n'.
    IF pi_element_last EQ 'Y'.
*      CONCATENATE pi_element_value INTO gv_value. "Element value
      gv_value = pi_element_value.
      CLEAR: pi_element_type,pi_element_last.
    ELSE.
      CONCATENATE pi_element_value gv_comma INTO gv_value. "Element value
    ENDIF.
    CLEAR: pi_element_type,pi_element_last.
  ELSE.
    IF pi_element_last EQ 'Y'.
      CONCATENATE gv_dbl_quote pi_element_value gv_dbl_quote INTO gv_value. "Element value
      CLEAR: pi_element_last.
    ELSE.
      CONCATENATE gv_dbl_quote pi_element_value gv_dbl_quote gv_comma INTO gv_value. "Element value
    ENDIF.
    CLEAR: pi_element_last.
  ENDIF.

  IF pi_element = 'Custinvno' OR
     pi_element = 'Gstin'     OR
     pi_element = 'LglNm'     OR
     pi_element = 'TrdNm'     OR
     pi_element = 'Nm'        OR
     pi_element = 'TransName' OR
     pi_element = 'POS'       OR
     pi_element = 'Addr1'     OR
     pi_element = 'Addr2'     OR
     pi_element = 'Loc'       OR
     pi_element = 'Pin'       OR
     pi_element = 'Stcd'      OR
     pi_element = 'Ph'        OR
     pi_element = 'em'        OR
     pi_element = 'Country'   OR
     pi_element = 'PrdDesc'.
    CONDENSE: gv_value.
  ELSE.
    CONDENSE: gv_value NO-GAPS.
  ENDIF.

  CONCATENATE gv_key gv_value INTO gv_element SEPARATED BY ' '.
  gs_json-tline = gv_element.
  APPEND gs_json TO gt_json.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  OPEN_JSON_DOCUMENT
*&---------------------------------------------------------------------*
FORM open_json_document.
  gs_json-tline = '{'.  "Opening JSON Document"
  APPEND gs_json TO gt_json.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CLOSE_JSON_DOCUMENT
*&---------------------------------------------------------------------*
FORM close_json_document .
  gv_element = '}'.
  gs_json-tline = gv_element.  "Closing JSON Document"
  APPEND gs_json TO gt_json.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  OPEN_ELMENT_HEADER
*&---------------------------------------------------------------------*
FORM open_elment_header  USING    pi_element.

  IF pi_element = 'ItemList'.
    "TranDtls": {
    CONCATENATE gv_dbl_quote pi_element gv_dbl_quote gv_colon '[' INTO gv_key.   "Element name
    gv_element = gv_key. "gv_open_bracket.
    gs_json-tline = gv_element.
    APPEND gs_json TO gt_json.
    RETURN.
  ENDIF.

  "TranDtls": {
  CONCATENATE gv_dbl_quote pi_element gv_dbl_quote gv_colon INTO gv_key.   "Element name
  gv_value = gv_open_bracket.

  CONCATENATE gv_key gv_value INTO gv_element SEPARATED BY ' '.
  gs_json-tline = gv_element.
  APPEND gs_json TO gt_json.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CLOSE_ELEMENT_HEADER
*&---------------------------------------------------------------------*
FORM close_element_header USING pi_element.

  IF pi_element = 'ItemList'.
    IF gv_lines <= 1.
      gv_element = '}]'.
      gs_json-tline = gv_element.
      APPEND gs_json TO gt_json.
      RETURN.
    ENDIF.
  ENDIF.

  gv_element = '},'.
  gs_json-tline = gv_element.
  APPEND gs_json TO gt_json.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  DOC_DTLS_ELEMENT
*&---------------------------------------------------------------------*
FORM write_doc_dtls_element .
  DATA: lv_docno TYPE string.
  CLEAR: gv_element_type.
  gv_element = 'Typ'. gv_element_value = gs_docdtls-typ.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

*  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
*    EXPORTING
*      input  = gs_docdtls-no
*    IMPORTING
*      output = lv_docno.

  "CONDENSE lv_docno.
  gv_element = 'No'. gv_element_value = gs_docdtls-no.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Dt'. gv_element_value = gs_docdtls-dt. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_TRANSDTLS_ELEMENT
*&---------------------------------------------------------------------*
FORM write_transdtls_element .
  gv_element = 'TaxSch'. gv_element_value = gs_transdtls-taxsch.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'SupTyp'. gv_element_value = gs_transdtls-suptyp.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'RegRev'. gv_element_value = gs_transdtls-regrev.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

*  gv_element_type = gc_number.
  gv_element = 'EcmGstin'. gv_element_value = gc_null. "gs_transdtls-ecmgstin.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
  CLEAR: gv_element_type, gv_element_last.

  gv_element = 'IgstOnIntra'. gv_element_value = gs_transdtls-igstonintra. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
  CLEAR: gv_element_last.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_SELLER_DTLS_ELEMENT
*&---------------------------------------------------------------------*
FORM write_seller_dtls_element .
  CLEAR: gv_element_value.
  gv_element = 'Gstin'. gv_element_value = gs_sellerdtls-gstin.
  IF gs_sellerdtls-gstin IS INITIAL.
    gv_element_value = gc_null.
  ENDIF.

  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'LglNm'. gv_element_value = gs_sellerdtls-lglnm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TrdNm'. gv_element_value = gs_sellerdtls-trdnm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr1'. gv_element_value = gs_sellerdtls-addr1.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr2'. gv_element_value = gs_sellerdtls-addr2.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Loc'. gv_element_value = gs_sellerdtls-loc.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Pin'. gv_element_value = gs_sellerdtls-pin.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Stcd'. gv_element_value = gs_sellerdtls-stcd.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Ph'. gv_element_value = gs_sellerdtls-ph.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Em'. gv_element_value = gs_sellerdtls-em. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_BUYER_DTLS_ELEMENT
*&---------------------------------------------------------------------*
FORM write_buyer_dtls_element .
  CLEAR: gv_element, gv_element_type, gv_element_value.
  gv_element = 'Gstin'. gv_element_value = gs_buyerdtls-gstin.
  IF gs_buyerdtls-gstin IS INITIAL.
    gv_element_value = gc_null.
*    gv_element_type = gc_number.
  ENDIF.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'LglNm'. gv_element_value = gs_buyerdtls-lglnm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TrdNm'. gv_element_value = gs_buyerdtls-trdnm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'POS'. gv_element_value = gs_buyerdtls-stcd. "gs_buyerdtls-pos.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr1'. gv_element_value = gs_buyerdtls-addr1.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr2'. gv_element_value = gs_buyerdtls-addr2.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Loc'. gv_element_value = gs_buyerdtls-loc.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Pin'. gv_element_value = gs_buyerdtls-pin.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Stcd'. gv_element_value = gs_buyerdtls-stcd.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Ph'. gv_element_value = gs_buyerdtls-ph.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'em'. gv_element_value = gs_buyerdtls-em.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Country'. gv_element_value = gs_buyerdtls-country.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  "BOC 04.06.2021 Prashanth.A.B
  gv_element = 'Code'. gv_element_value = gs_buyerdtls-adrnr .  gv_element_last = 'Y'."gv_element_type = gc_number. "gs_hdr-custinvno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
  "EOC 04.06.2021 Prashanth.A.B

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_DISPATCH_DTLS_ELEMENT
*&---------------------------------------------------------------------*
FORM write_dispatch_dtls_element .
  gv_element = 'Nm'. gv_element_value = gs_disptdtls-nm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr1'. gv_element_value = gs_disptdtls-addr1.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr2'. gv_element_value = gs_disptdtls-addr2.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Loc'. gv_element_value = gs_disptdtls-loc.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Pin'. gv_element_value = gs_disptdtls-pin.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Stcd'. gv_element_value = gs_disptdtls-stcd. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_SHIPPING_DETAILS
*&---------------------------------------------------------------------*
FORM write_shipping_details_element .
  gv_element = 'Gstin'. gv_element_value = gs_shipdtls-gstin. gv_element_value = gs_shipdtls-gstin.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'LglNm'.
  gv_element_value = gs_shipdtls-lglnm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TrdNm'. gv_element_value = gv_element_value = gs_shipdtls-trdnm.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr1'. gv_element_value = gv_element_value = gs_shipdtls-addr1.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Addr2'. gv_element_value = gv_element_value = gs_shipdtls-addr2.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Loc'. gv_element_value = gv_element_value = gs_shipdtls-loc.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Pin'. gv_element_value = gv_element_value = gs_shipdtls-pin.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Stcd'. gv_element_value = gv_element_value = gs_shipdtls-stcd.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  "BOC 04.06.2021 Prashanth.A.B
  gv_element = 'Code'. gv_element_value = gs_shipdtls-adrnr .  gv_element_last = 'Y'."gv_element_type = gc_number. "gs_hdr-custinvno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
  "EOC 04.06.2021 Prashanth.A.B
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_VALUE_DTLS_ELEMENT
*&---------------------------------------------------------------------*
FORM write_value_dtls_element .
  gv_element = 'AssVal'. gv_element_value = gs_valdtls-assval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CgstVal'. gv_element_value = gs_valdtls-cgstval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'SgstVal'. gv_element_value = gs_valdtls-sgstval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'IgstVal'. gv_element_value = gs_valdtls-igstval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CesVal'. gv_element_value = gs_valdtls-cesval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'StCesVal'. gv_element_value = gs_valdtls-stcesval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CesNonAdVal'. gv_element_value = gs_valdtls-cesnonadval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'RndOffAmt'. gv_element_value = gs_valdtls-rndoffamt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Discount'. gv_element_value = gs_valdtls-discount. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'OthChrg'. gv_element_value = gs_valdtls-othchrg. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TotInvVal'. gv_element_value = gs_valdtls-totinvval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TotInvValFc'. gv_element_value = gs_valdtls-totinvvalfc. gv_element_type = gc_number. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_EWAY_BILL_ELEMENTS
*&---------------------------------------------------------------------*
FORM write_eway_bill_elements .
  CLEAR: gv_element_type. "gv_element_type = gc_number.
  gv_element = 'TransId'. gv_element_value = gs_ewbdtls-transid.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'TransName'. gv_element_value = gs_ewbdtls-transname.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.


  gv_element = 'Distance'. gv_element_value = 'Null'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
  CLEAR: gv_element_type.

  gv_element = 'TransDocNo'. gv_element_value = gs_ewbdtls-transdocno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TransDocDt'. gv_element_value = gs_ewbdtls-transdocdt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'VehNo'. gv_element_value = gs_ewbdtls-vehno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'VehType'. gv_element_value = gs_ewbdtls-vehtype.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TransMode'. gv_element_value = gs_ewbdtls-transmode. gv_element_last = 'Y'."gs_ewbdtls-transmode.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  WRITE_ITEMLIST_ELEMENTS
*&---------------------------------------------------------------------*
FORM write_itemlist_elements .
  gv_element = 'ItemNo'. gv_element_value = gs_itemlist-itemno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'SlNo'. gv_element_value = gs_itemlist-slno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR gv_element_type.
  gv_element = 'PrdDesc'. gv_element_value = gs_itemlist-prddesc.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'IsServc'. gv_element_value = gs_itemlist-isservc.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'HsnCd'. gv_element_value = gs_itemlist-hsncd.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'UnitPrice'. gv_element_value = gs_itemlist-unitprice. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TotAmt'. gv_element_value = gs_itemlist-totamt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'AssAmt'. gv_element_value = gs_itemlist-assamt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'GstRt'. gv_element_value = gs_itemlist-gstrt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'TotItemVal'. gv_element_value = gs_itemlist-totitemval. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'Barcde'. gv_element_value = gc_null. "gs_itemlist-barcde.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Qty'. gv_element_value = gs_itemlist-qty. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'FreeQty'. gv_element_value = gc_null.  "gs_itemlist-qty.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Unit'. gv_element_value = gs_itemlist-unit.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Discount'. gv_element_value = gs_itemlist-discount. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'PreTaxVal'. gv_element_value = gc_null. "gs_itemlist-pretaxval.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'SgstAmt'. gv_element_value = gs_itemlist-sgstamt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CgstAmt'. gv_element_value = gs_itemlist-cgstamt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'IgstAmt'. gv_element_value = gs_itemlist-igstamt. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CesRt'. gv_element_value = '0.00'. gv_element_type = gc_number. "gs_itemlist-cesrt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'CesAmt'. gv_element_value = '0.00'. gv_element_type = gc_number. "gs_itemlist-cesamt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CesNonAdval'. gv_element_value = gc_null. "gs_itemlist-cesnonadval.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'IgstRt'. gv_element_value = gc_null. "gs_itemlist-igstrt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'StateCesRt'. gv_element_value = gc_null. "gs_itemlist-statecesrt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'StateCesAmt'. gv_element_value = gc_null. "gs_itemlist-statecesamt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'StateCesNonAdvlAmt'. gv_element_value = gc_null. "gs_itemlist-statecesnonadvlamt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'CesNonAdvlAmt'. gv_element_value = gc_null. "gs_itemlist-cesnonadvlamt.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'OthChrg'. gv_element_value = gc_null. "gs_itemlist-othchrg.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'OrdLineRef'. gv_element_value = gc_null. "gs_itemlist-ordlineref.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'OrgCntry'. gv_element_value = gc_null. "gs_itemlist-orgcntry.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'PrdSlNo'. gv_element_value = gc_null. "gs_itemlist-prdslno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'AttribDtls'. gv_element_value = gc_null. "gs_itemlist-attribdtls.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'BchDtls'. gv_element_value = gc_null. gv_element_last = 'Y'. "gs_itemlist-bchdtls.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
ENDFORM.

***&---------------------------------------------------------------------*
***&      Form  GET_UNPRO_REC
***&---------------------------------------------------------------------*
**FORM get_unpro_rec .
**  DELETE gt_output WHERE msg2 NE 'Un-Processed'.
***  g_alv->refresh_table_display( ).
**  PERFORM set_row_position.
**ENDFORM.
**
***&---------------------------------------------------------------------*
***&      Form  GET_ALL_PRO_REC
***&---------------------------------------------------------------------*
**FORM get_pro_rec .
**  DELETE gt_output WHERE msg2 NE 'Processed'.
***  g_alv->refresh_table_display( ).
**  PERFORM set_row_position.
**ENDFORM.
**
*&---------------------------------------------------------------------*
*&      Form  read_std_codes
*&---------------------------------------------------------------------*
FORM read_std_codes .
  DATA: lv_a1 TYPE string,
        lv_a2 TYPE string.

  TYPES: BEGIN OF ty_split,
           str(25) TYPE c,
         END OF ty_split.

  DATA: lt_split TYPE STANDARD TABLE OF ty_split,
        ls_split TYPE ty_split.

  SELECT * FROM zen_rtpl_crdr_cm INTO TABLE gt_cdmstr.

  IF gt_cdmstr[] IS INITIAL.
    MESSAGE 'Directories not defined in zen_rtpl_crdr_cm table' TYPE 'E' DISPLAY LIKE 'E'.
  ENDIF.

  LOOP AT gt_cdmstr INTO gs_cdmstr.
    CASE gs_cdmstr-code.

        "Reading Tax codes
      WHEN gc_cgst_tax_code.
        gv_cgst = gs_cdmstr-code_value.
      WHEN gc_sgst_tax_code.
        gv_sgst = gs_cdmstr-code_value.
      WHEN gc_igst_tax_code.
        gv_igst = gs_cdmstr-code_value.
      WHEN gc_asseble_tax_code.
        gv_ass1 = gs_cdmstr-code_value.
      WHEN gc_state_cess_tax_code.
        gv_cess = gs_cdmstr-code_value.

        "Reading directory paths
      WHEN gc_dir_gst_reverse_error.
        gv_gst_err = gs_cdmstr-code_value.

      WHEN gc_dir_gst_reverse_history.
        gv_gst_hist = gs_cdmstr-code_value.

      WHEN gc_dir_gst_reverse_rcvd.
        gv_gst_rcvd = gs_cdmstr-code_value.

      WHEN gc_dir_out_json_pdf.
        gv_out_json_pdf = gs_cdmstr-code_value.

        "Documnet types
      WHEN gc_inv_doc_type.
        gv_invoice_types = gs_cdmstr-code_value. "gs_cdmstr-code_value.

      WHEN gc_dbt_nt_doc_type.
        gv_debit_code = gs_cdmstr-code_value.

      WHEN gc_crn_nt_doc_type.
        gv_credit_code = gs_cdmstr-code_value.

    ENDCASE.
  ENDLOOP.

  "READING DOC TYPES
  READ TABLE gt_cdmstr INTO gs_cdmstr WITH KEY code = gc_dock_types.
  IF sy-subrc = 0.
    gv_doc_types = gs_cdmstr-code_value.

*    CONCATENATE gv_doc_types ',KG,DG' INTO gv_doc_types.

    CONCATENATE gv_debit_code gv_credit_code INTO gv_doc_types SEPARATED BY ','.
    SPLIT gv_doc_types AT ',' INTO TABLE gt_blart.

    CONDENSE gv_doc_types.
    REFRESH: lt_split.
    SPLIT gv_doc_types AT ',' INTO TABLE lt_split.
    LOOP AT lt_split INTO ls_split.
      grs_blart-sign   = 'I'.
      grs_blart-option = 'EQ'.
      grs_blart-low    = ls_split-str.
      APPEND grs_blart TO grt_blart.
    ENDLOOP.
  ENDIF.

  "READING SALES ORG
  READ TABLE gt_cdmstr INTO gs_cdmstr WITH KEY code = gc_sales_org.
  IF sy-subrc = 0.
    gv_sorg = gs_cdmstr-code_value.
    CONDENSE gv_sorg.
    REFRESH: lt_split.
    SPLIT gv_sorg AT ',' INTO TABLE lt_split.
    LOOP AT lt_split INTO ls_split.
      grs_vkorg-sign   = 'I'.
      grs_vkorg-option = 'EQ'.
      grs_vkorg-low    = ls_split-str.
      APPEND grs_vkorg TO grt_vkorg.
    ENDLOOP.
  ENDIF.

  "READING DATE RANGES
  CLEAR grs_fdate.
  READ TABLE gt_cdmstr INTO gs_cdmstr WITH KEY code = gc_inv_date_from.
  IF sy-subrc = 0.
    gv_inv_date = gs_cdmstr-code_value.
    CONDENSE gv_inv_date.
    grs_fdate-low    = gv_inv_date.
  ENDIF.

  READ TABLE gt_cdmstr INTO gs_cdmstr WITH KEY code = gc_inv_date_to.
  IF sy-subrc = 0.
    gv_inv_date = gs_cdmstr-code_value.
    CONDENSE gv_inv_date.
    grs_fdate-high    = gv_inv_date.
  ENDIF.

  IF grs_fdate-low  IS NOT INITIAL AND grs_fdate-high IS NOT INITIAL.

    grs_fdate-sign   = 'I'.
    grs_fdate-option = 'BT'.
    APPEND grs_fdate TO grt_fdate.

  ELSEIF grs_fdate-low IS INITIAL AND grs_fdate-high IS NOT INITIAL.

    grs_fdate-sign   = 'I'.
    grs_fdate-option = 'BT'.
    APPEND grs_fdate TO grt_fdate.

  ELSEIF grs_fdate-low IS NOT INITIAL AND grs_fdate-high IS INITIAL.

    grs_fdate-sign   = 'I'.
    grs_fdate-option = 'EQ'.
    APPEND grs_fdate TO grt_fdate.

  ENDIF.


  READ TABLE gt_cdmstr INTO gs_cdmstr WITH KEY code = gc_comp_code.
  IF sy-subrc = 0.
    gv_comp_codes = gs_cdmstr-code_value.
    CONDENSE gv_comp_codes.
    REFRESH: lt_split.
    SPLIT gv_comp_codes AT ',' INTO TABLE lt_split.
    LOOP AT lt_split INTO ls_split.
      grs_bukrs-sign   = 'I'.
      grs_bukrs-option = 'EQ'.
      grs_bukrs-low    = ls_split-str.
      APPEND grs_bukrs TO grt_bukrs.
    ENDLOOP.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CREATE_OUTPUT_DIR
*&---------------------------------------------------------------------*
FORM create_output_dir  USING  gv_out_json_pdf.
  CONSTANTS: gc_x TYPE char1 VALUE 'X'.
  DATA: lv_result TYPE char1,
        lv_rc     TYPE i.
  CALL METHOD cl_gui_frontend_services=>directory_exist
    EXPORTING
      directory            = gv_out_json_pdf
    RECEIVING
      result               = lv_result
    EXCEPTIONS
      cntl_error           = 1
      error_no_gui         = 2
      wrong_parameter      = 3
      not_supported_by_gui = 4
      OTHERS               = 5.
  IF lv_result IS INITIAL. "means dir not exists
    CALL METHOD cl_gui_frontend_services=>directory_create
      EXPORTING
        directory                = gv_out_json_pdf "p_cdir
      CHANGING
        rc                       = lv_rc
      EXCEPTIONS
        directory_create_failed  = 1
        cntl_error               = 2
        error_no_gui             = 3
        directory_access_denied  = 4
        directory_already_exists = 5
        path_not_found           = 6
        unknown_error            = 7
        not_supported_by_gui     = 8
        wrong_parameter          = 9
        OTHERS                   = 10.
    IF lv_rc NE 0.
      CASE: sy-subrc.
        WHEN 4.
          MESSAGE 'Directory creation access_denied' TYPE 'E'.
*        WHEN 5.
*          MESSAGE 'Directory already exists' TYPE I.
      ENDCASE.
    ENDIF.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CHECK_FILE_EXIST
*&---------------------------------------------------------------------*
FORM check_file_exist  USING    p_lv_source_fn
                                p_gv_ret.
  CALL METHOD cl_gui_frontend_services=>file_exist
    EXPORTING
      file   = p_lv_source_fn
    RECEIVING
      result = p_gv_ret
    EXCEPTIONS
      OTHERS = 1.

ENDFORM.
**
*&---------------------------------------------------------------------*
*&      Form  UPDATE_GST_RETURN
*&---------------------------------------------------------------------*
FORM update_gst_return .

  DATA: lt_zeinv_proc TYPE TABLE OF zeinv_proc,
        ls_zeinv_proc TYPE zeinv_proc,
        lv_lines      TYPE i,
        lv_tabix      TYPE sy-tabix.

  CALL FUNCTION 'SUBMIT_REPORT'
    EXPORTING
      report           = 'ZEINV_RTPL_IRN_UPDATE' "'ZPSUBMIT_UPDATE_GST'    "report name of ur tocde
      ret_via_leave    = ''     "IF 'X' returns to the called program after execution
      skip_selscreen   = 'X'    "If 'X' selection screen of called program is not displayed
* TABLES
*     SELECTION_TABLE  = lt_params    "Contains values to the selection screen
    EXCEPTIONS
      just_via_variant = 1
      no_submit_auth   = 2
      OTHERS           = 3.

  SELECT * FROM zeinv_proc INTO CORRESPONDING FIELDS OF TABLE lt_zeinv_proc
    FOR ALL ENTRIES IN gt_output
    WHERE vbeln = gt_output-belnr AND
          bukrs = gt_output-bukrs.

  SORT: lt_zeinv_proc BY vbeln.

  LOOP AT gt_output INTO gs_output.
    lv_tabix = sy-tabix.
    READ TABLE lt_zeinv_proc INTO ls_zeinv_proc WITH KEY vbeln = gs_output-belnr BINARY SEARCH.
    IF sy-subrc = 0.
*      gs_output-eway_no      = ls_zeinv_proc-eway_no.
      gs_output-irp_date     = ls_zeinv_proc-irpdate.
      gs_output-ack_no       = ls_zeinv_proc-ack_no.
      gs_output-irn_no       = ls_zeinv_proc-irn_no.
      gs_output-filename_xml = ls_zeinv_proc-filename_xml.
      gs_output-filename_pdf = ls_zeinv_proc-filename_pdf.
      gs_output-msg2         = ls_zeinv_proc-status.
      MODIFY gt_output FROM gs_output INDEX lv_tabix.
    ENDIF.
  ENDLOOP.

  IF NOT g_alv IS  INITIAL.
    "Assign colors to row of ALV output
*    PERFORM assign_row_colors.
*    CALL METHOD g_alv->refresh_table_display( ).
    PERFORM set_row_position.
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*&      Form  ASSIGN_ROW_COLORS
*&---------------------------------------------------------------------*
FORM assign_row_colors .
  DATA: lv_tabix TYPE sy-tabix.
*  DATA: gs_color  TYPE lvc_s_scol.
*  DATA: color_tab TYPE STANDARD TABLE OF lvc_s_scol.
  FIELD-SYMBOLS: <field_value> TYPE any.
  LOOP AT gt_output ASSIGNING <gfs_output>.
    lv_tabix = sy-tabix.
    REFRESH : colortab[].

    ASSIGN COMPONENT 'MSG2' OF STRUCTURE <gfs_output> TO <field_value>.
    IF <field_value> = 'ERROR'.
      CASE sy-tabix.
        WHEN sy-tabix.
          gs_color-fname = 'MSG2'.
          gs_color-color-col = 6.  " red color
          APPEND gs_color TO colortab.
      ENDCASE.
      INSERT LINES OF colortab INTO TABLE <gfs_output>-colortab.
    ELSEIF <field_value> = 'Processed'.
      CASE sy-tabix.
        WHEN sy-tabix.
          gs_color-fname = 'MSG2'.
          gs_color-color-col = 5.  " green color
          APPEND gs_color TO colortab.
      ENDCASE.
      INSERT LINES OF colortab INTO TABLE <gfs_output>-colortab.
    ELSEIF <field_value> = 'Un-Processed'.
      CASE sy-tabix.
        WHEN sy-tabix.
          gs_color-fname = 'MSG2'.
          gs_color-color-col = 3.  " Yellow color
          APPEND gs_color TO colortab.
      ENDCASE.
      INSERT LINES OF colortab INTO TABLE <gfs_output>-colortab.
    ELSEIF <field_value> = 'IRN Processing'.
      CASE sy-tabix.
        WHEN sy-tabix.
          gs_color-fname = 'MSG2'.
          gs_color-color-col = 1.  " Blue green
          APPEND gs_color TO colortab.
      ENDCASE.
      INSERT LINES OF colortab INTO TABLE <gfs_output>-colortab.
    ENDIF.

  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form READ_RECS_FOR_JSON
*&---------------------------------------------------------------------*
FORM read_recs_for_json .

  DATA: lt_output   TYPE TABLE OF ty_output,
        ls_output   TYPE ty_output,

        lt_bkpf     TYPE STANDARD TABLE OF bkpf,
        ls_bkpf     TYPE bkpf,
        lt_bseg     TYPE STANDARD TABLE OF bseg,
        ls_bseg     TYPE bseg,
        lt_vbrp_dis TYPE STANDARD TABLE OF vbrp,
        lt_vbfa     TYPE STANDARD TABLE OF vbfa,
        ls_vbfa     TYPE vbfa,
        lt_likp     TYPE STANDARD TABLE OF likp,
        ls_likp     TYPE likp.

  DATA: lv_index             TYPE sy-tabix,
        lv_tabix             TYPE sy-tabix,
        lv_string            TYPE string,
        lv_addr1             TYPE string,
        lv_addr2             TYPE string,
        lv_slno              TYPE i,
        lv_totamt_item_level TYPE netwr.

*  IF NOT g_alv IS  INITIAL.
*    CALL METHOD g_alv->check_changed_data.
*  ENDIF.
*
*  gt_output_chkd[] = gt_output[].
*  DELETE gt_output_chkd WHERE chkbox NE 'X'.

  CHECK gt_output_chkd IS NOT INITIAL.

  CLEAR: lt_bkpf[].

  SORT: gt_bkpf BY belnr,
        gt_bseg BY belnr.

  READ TABLE gt_output_chkd INTO gs_output INDEX 1.
  IF sy-subrc = 0.
*    APPEND ls_vbrk TO lt_vbrk.
*    APPEND LINES OF gt_vbrk TO lt_vbrk.
    lt_bkpf[] = gt_bkpf[].
    DELETE lt_bkpf WHERE belnr NE gs_output-belnr.
    DELETE lt_bkpf WHERE budat NE gs_output-budat.
  ENDIF.


  CLEAR: gs_hdr,        gt_hdr[].
  CLEAR: gs_docdtls,    gt_docdtls[].
  CLEAR: gs_sellerdtls, gt_sellerdtls[].
  CLEAR: gs_buyerdtls,  gt_buyerdtls[].
  CLEAR: gs_disptdtls,  gt_disptdtls[].
  CLEAR: gs_shipdtls,   gt_shipdtls[].
  CLEAR: gs_itemlist,   gt_itemlist[].
  CLEAR: gs_valdtls,    gt_valdtls[].
  CLEAR: gv_cur_val.

  READ TABLE lt_bkpf INTO ls_bkpf WITH KEY belnr = gs_output-belnr.
  IF sy-subrc = 0.

    gv_cur_val = ls_bkpf-kursf.

*    gs_hdr-freight
*    gs_hdr-specialcharge
*    gs_hdr-packingcharge
*    gs_hdr-refundclaim
    PERFORM get_hdrdtls USING ls_bkpf.

*   Document Details.
    PERFORM get_docdtls USING ls_bkpf.

*   Buyer Details
    PERFORM get_buyerdtls USING ls_bkpf.

*   Shipping Details
    PERFORM get_shipdtls USING ls_bkpf.

*   Seller Details
    PERFORM get_sellerdtls USING ls_bkpf.

*   Dispatch Details
    PERFORM get_dispatch_dtls USING ls_bkpf.

*   Item Details
    PERFORM get_itemlist_dtls.

  ENDIF.

  READ TABLE lt_bkpf INTO ls_bkpf WITH KEY belnr = gs_output-belnr.
  IF sy-subrc = 0.

*   TranDtls Details
    PERFORM get_transport_dtls USING ls_bkpf.

*   Finding ValueDetails.
    PERFORM get_valdtls USING ls_bkpf.

  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form FILE_TRANSFER_UNIX_TO_WIN
*&---------------------------------------------------------------------*
FORM file_transfer_unix_to_win  USING    p_lv_filename
                                         p_lv_temp_filename.
  DATA: lv_mode  TYPE c,
        lv_upd   TYPE c,
        lv_tcode TYPE sy-tcode.

  CLEAR: gt_bdcdata[], gs_bdcmsg.
  PERFORM bdc_dynpro      USING 'SAPLC13Z' '1010'.
  PERFORM bdc_field       USING 'BDC_CURSOR'
                                'RCGFILETR-IEFOW'.
  PERFORM bdc_field       USING 'BDC_OKCODE'
                                '=EEXO'.
  PERFORM bdc_field       USING 'RCGFILETR-FTAPPL'
                                p_lv_filename. "/einvoice/invoices/out/0091000000.pdf.
  PERFORM bdc_field       USING 'RCGFILETR-FTFRONT'
                                p_lv_temp_filename. "c:\einvoice\temp\0091000000.pdf.
  PERFORM bdc_field       USING 'RCGFILETR-FTFTYPE'
                                'BIN'.
  PERFORM bdc_field       USING 'RCGFILETR-IEFOW'
                                'X'.

  PERFORM bdc_dynpro      USING 'SAPLC13Z' '1010'.
  PERFORM bdc_field       USING 'BDC_OKCODE'
                                '/EECAN'.
  PERFORM bdc_field       USING 'BDC_CURSOR'
                                'RCGFILETR-FTAPPL'.
  PERFORM bdc_field       USING 'RCGFILETR-FTAPPL'
                                p_lv_filename. "/einvoice/invoices/out/0091000000.pdf.

  PERFORM bdc_field       USING 'RCGFILETR-FTFRONT'
                                p_lv_temp_filename. "/einvoice/invoices/out/0091000000.pdf.
  PERFORM bdc_field       USING 'RCGFILETR-FTFTYPE'
                                'BIN'.
  PERFORM bdc_field       USING 'RCGFILETR-IEFOW'
                                'X'.
  lv_mode  = 'N'.
  lv_upd   = 'A'.
  lv_tcode = 'CG3Y'.
  CALL TRANSACTION lv_tcode USING gt_bdcdata          "call transaction
                            MODE lv_mode "'N'                  "N-no screen mode, A-all screen mode, E-error screen mode
                            UPDATE lv_upd "'A'                "A-assynchronous, S-synchronous
                            MESSAGES INTO gt_bdcmsg. "messages

ENDFORM.

*&---------------------------------------------------------------------*
*& Form SET_ROW_POSITION
*&---------------------------------------------------------------------*

FORM set_row_position.
  DATA: is_stable TYPE lvc_s_stbl.
  is_stable-row = 'X'.
  is_stable-col = 'X'.

  DATA: lv_belnr TYPE belnr_d.

  lv_belnr = gs_output-belnr.

  READ TABLE gt_output INTO gs_output WITH KEY belnr = lv_belnr.
  IF sy-subrc = 0.
    CLEAR: gs_output-chkbox. "Unchecking the check box.
    MODIFY gt_output FROM gs_output INDEX sy-tabix.
  ENDIF.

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
ENDFORM.

*&---------------------------------------------------------------------*
*& Form POPUP_IRN_STATUS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> E_ROW
*&---------------------------------------------------------------------*
FORM popup_irn_status  USING    p_e_row TYPE  lvc_s_row.

  TYPES: BEGIN OF ty_irn,
           fname(15)   TYPE c,
           fvalue(100) TYPE c,
         END OF ty_irn.

  DATA: lt_irn       TYPE TABLE OF ty_irn,
        ls_irn       TYPE ty_irn,
        ls_inv_proc  TYPE zeinv_proc,
        lv_choose    TYPE i,
        lv_lines     TYPE i,
        lv_dt(2)     TYPE c,
        lv_mt(2)     TYPE c,
        lv_yr(4)     TYPE c,
        lv_irpdt(10) TYPE c,
        lv_rowid(10) TYPE n.

  lv_rowid = p_e_row-index.
  SHIFT lv_rowid LEFT DELETING LEADING '0'.

  READ TABLE gt_output INTO gs_output INDEX lv_rowid.
  IF sy-subrc = 0.
    SELECT SINGLE * FROM zeinv_proc INTO ls_inv_proc
      WHERE vbeln = gs_output-belnr.

    CLEAR ls_irn.
    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  Billing No:'.
    ls_irn-fvalue = ls_inv_proc-vbeln.
    IF ls_inv_proc-vbeln IS INITIAL.
      ls_irn-fvalue = gs_output-belnr.
    ENDIF.
    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  Status    :'.
    ls_irn-fvalue = ls_inv_proc-status.
    IF ls_inv_proc-status IS INITIAL.
      ls_irn-fvalue = gs_output-msg2.
    ENDIF.
    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    lv_yr = ls_inv_proc-irpdate+0(4).
    lv_mt = ls_inv_proc-irpdate+4(2).
    lv_dt = ls_inv_proc-irpdate+6(2).
    CONCATENATE lv_dt lv_mt lv_yr INTO lv_irpdt SEPARATED BY '.'.
    ls_irn-fname  = '  IRP Date  :'.
    IF lv_irpdt = '00.00.0000'.
      ls_irn-fvalue = 'NA'.
    ELSE.
      ls_irn-fvalue = lv_irpdt.
    ENDIF.
    APPEND ls_irn TO lt_irn.

*    CLEAR ls_irn.
*    ls_irn-fname  = '  E-WayNo   :'.
*    ls_irn-fvalue = ls_inv_proc-eway_no.
*    IF ls_inv_proc-eway_no IS INITIAL.
*      ls_irn-fvalue = 'NA'.
*    ENDIF.
*    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  ACK No    :'.
    ls_irn-fvalue = ls_inv_proc-ack_no.
    IF ls_inv_proc-ack_no IS INITIAL.
      ls_irn-fvalue = 'NA'.
    ENDIF.
    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  IRN No    :'.
    ls_irn-fvalue = ls_inv_proc-irn_no.
    IF ls_inv_proc-irn_no IS INITIAL.
      ls_irn-fvalue = 'NA'.
    ENDIF.
    APPEND ls_irn TO lt_irn.

*    CLEAR ls_irn.
*    ls_irn-fname  = '  XML File  :'.
*    ls_irn-fvalue = ls_inv_proc-filename_xml.
*    IF ls_inv_proc-filename_xml IS INITIAL.
*      ls_irn-fvalue = 'NA'.
*    ENDIF.
*    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  PDF File  :'.
    ls_irn-fvalue = ls_inv_proc-filename_pdf.
    IF ls_inv_proc-filename_pdf IS INITIAL.
      ls_irn-fvalue = 'NA'.
    ENDIF.
    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  MSG       :'.
    ls_irn-fvalue = ls_inv_proc-msg.
    IF ls_inv_proc-msg IS INITIAL.
      ls_irn-fvalue = 'NA'.
    ENDIF.
    APPEND ls_irn TO lt_irn.

    lv_lines = lines( lt_irn ).

    DATA: ecol TYPE i VALUE 160,
          erow TYPE i VALUE 15,
          scol TYPE i VALUE 60,
          srow TYPE i VALUE 5.

    erow = lv_lines + 1.

    CALL FUNCTION 'POPUP_WITH_TABLE_DISPLAY'
      EXPORTING
        endpos_col   = ecol
        endpos_row   = erow "lv_lines
        startpos_col = scol
        startpos_row = srow
        titletext    = 'IRN Status'
*        IMPORTING
*       choise       = lv_choose
      TABLES
        valuetab     = lt_irn
      EXCEPTIONS
        break_off    = 1
        OTHERS       = 2.
    IF sy-subrc <> 0.
* Implement suitable error handling here
    ENDIF.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_SHIPDTLS
*&---------------------------------------------------------------------*
FORM get_shipdtls  USING    ls_bkpf TYPE bkpf.

  DATA: gs_acdoca TYPE acdoca,
        gs_lfa1   TYPE lfa1,
        gs_adrc   TYPE adrc,
        stname    TYPE char20,
        gs_t005u  TYPE t005u, "State code
        gs_t005t  TYPE t005t, "Country Name
        lv_lifnr  TYPE lifnr,
        gs_kna1   TYPE kna1.

  SELECT SINGLE lifnr INTO lv_lifnr FROM acdoca
    WHERE belnr  = gs_header-belnr AND "ls_bkpf-belnr AND "lwa_acdoca-belnr
          rbukrs = gs_header-bukrs AND "lwa_acdoca-rbukrs
          gjahr  = gs_header-gjahr AND "lwa_acdoca-gjahr
          lifnr  NE space.
  IF sy-subrc = 0.
    SELECT SINGLE * FROM lfa1 INTO CORRESPONDING FIELDS OF gs_lfa1 WHERE lifnr = lv_lifnr.
    IF sy-subrc = 0.
      SELECT SINGLE * FROM adrc INTO CORRESPONDING FIELDS OF gs_adrc WHERE addrnumber = gs_lfa1-adrnr.
    ENDIF.
  ENDIF.

  SELECT SINGLE * FROM t005u INTO CORRESPONDING FIELDS OF gs_t005u
    WHERE spras = sy-langu      AND
          land1 = gs_lfa1-land1.

  SELECT SINGLE * FROM t005t INTO CORRESPONDING FIELDS OF gs_t005t
    WHERE spras = sy-langu      AND
          land1 = gs_lfa1-land1.

  CLEAR: gs_shipdtls.
  SELECT SINGLE * FROM adrc INTO CORRESPONDING FIELDS OF gs_adrc WHERE addrnumber = gs_header-adrnr.
  IF sy-subrc = 0.
    gs_shipdtls-belnr = ls_bkpf-belnr.
    gs_shipdtls-adrnr = gs_adrc-addrnumber. "(+) Prashanth.A.B 04.06.2021
*    gs_shipdtls-gstin   = gs_lfa1-stcd3. "27CVHPK3951Q1ZU
*    CONCATENATE gs_adrc-addrnumber gs_adrc-name1 INTO gs_shipdtls-lglnm SEPARATED BY ' '.
*    CONCATENATE gs_adrc-addrnumber gs_adrc-name1 INTO gs_shipdtls-trdnm SEPARATED BY ' '.
    SELECT SINGLE * FROM kna1 INTO gs_kna1 WHERE adrnr = gs_header-adrnr.
    IF sy-subrc = 0.
      gs_shipdtls-gstin = gs_kna1-stcd3. "27CVHPK3951Q1ZU
      CONCATENATE gs_kna1-kunnr gs_adrc-name1 INTO gs_shipdtls-lglnm SEPARATED BY ' '.
      CONCATENATE gs_kna1-kunnr gs_adrc-name1 INTO gs_shipdtls-trdnm SEPARATED BY ' '.
    ELSE.
      gs_shipdtls-gstin = gs_lfa1-stcd3. "27CVHPK3951Q1ZU
      CONCATENATE gs_lfa1-lifnr gs_adrc-name1 INTO gs_shipdtls-lglnm SEPARATED BY ' '.
      CONCATENATE gs_lfa1-lifnr gs_adrc-name1 INTO gs_shipdtls-trdnm SEPARATED BY ' '.
    ENDIF.
    gs_shipdtls-addr1   = gs_adrc-street.
    gs_shipdtls-addr2   = gs_adrc-street.
    gs_shipdtls-loc     = gs_adrc-city1.
    gs_shipdtls-pin     = gs_adrc-post_code1.
    gs_shipdtls-stcd    = gs_adrc-region.
    gs_shipdtls-country = gs_adrc-country.

    IF gs_shipdtls-country NE 'IN'.
      gs_shipdtls-gstin = 'URP'.
    ENDIF.

    APPEND gs_shipdtls TO gt_shipdtls.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_BUYERDTLS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_VBRK
*&---------------------------------------------------------------------*
FORM get_buyerdtls  USING  ls_bkpf TYPE bkpf.

  DATA: gs_acdoca TYPE acdoca,
        gs_lfa1   TYPE lfa1,
        gs_adrc   TYPE adrc,
        stname    TYPE char20,
        gs_t005u  TYPE t005u, "State code
        gs_t005t  TYPE t005t, "Country Name
        lv_lifnr  TYPE lifnr.
  DATA:
    gs_kna1          TYPE kna1,
    gs_ibupacustomer TYPE ibupacustomer,
    gs_but020        TYPE but020,
    gs_adr6          TYPE adr6.
  SELECT SINGLE lifnr INTO lv_lifnr FROM acdoca
    WHERE belnr  = gs_header-belnr AND "ls_bkpf-belnr AND "lwa_acdoca-belnr
          rbukrs = gs_header-bukrs AND "lwa_acdoca-rbukrs
          gjahr  = gs_header-gjahr AND "lwa_acdoca-gjahr
          lifnr  NE space.
  IF sy-subrc = 0.
    SELECT SINGLE * FROM lfa1 INTO CORRESPONDING FIELDS OF gs_lfa1 WHERE lifnr = lv_lifnr.
    IF sy-subrc = 0.
      SELECT SINGLE * FROM adrc INTO CORRESPONDING FIELDS OF gs_adrc WHERE addrnumber = gs_lfa1-adrnr.
    ENDIF.
  ENDIF.

  SELECT SINGLE * FROM t005u INTO CORRESPONDING FIELDS OF gs_t005u
    WHERE spras = sy-langu      AND
          land1 = gs_lfa1-land1.

  SELECT SINGLE * FROM t005t INTO CORRESPONDING FIELDS OF gs_t005t
    WHERE spras = sy-langu      AND
          land1 = gs_lfa1-land1.

  CLEAR: gs_buyerdtls.
  SELECT SINGLE * FROM adrc INTO CORRESPONDING FIELDS OF gs_adrc WHERE addrnumber = gs_header-adrnr.
  IF sy-subrc = 0.
    gs_buyerdtls-belnr = ls_bkpf-belnr. "Ac.Doc.No.610000528
    gs_buyerdtls-adrnr = gs_adrc-addrnumber. "(+) Prashanth.A.B 04.06.2021

    SELECT SINGLE * FROM kna1 INTO gs_kna1 WHERE adrnr = gs_header-adrnr.
    IF sy-subrc = 0.
      gs_buyerdtls-gstin = gs_kna1-stcd3. "27CVHPK3951Q1ZU
      CONCATENATE gs_kna1-kunnr gs_adrc-name1 INTO gs_buyerdtls-lglnm SEPARATED BY ' '.
      CONCATENATE gs_kna1-kunnr gs_adrc-name1 INTO gs_buyerdtls-trdnm SEPARATED BY ' '.
    ELSE.
      gs_buyerdtls-gstin = gs_lfa1-stcd3. "27CVHPK3951Q1ZU
      CONCATENATE gs_lfa1-lifnr gs_adrc-name1 INTO gs_buyerdtls-lglnm SEPARATED BY ' '.
      CONCATENATE gs_lfa1-lifnr gs_adrc-name1 INTO gs_buyerdtls-trdnm SEPARATED BY ' '.
    ENDIF.

    gs_buyerdtls-addr1    = gs_adrc-street.
    gs_buyerdtls-addr2    = gs_adrc-street.
    gs_buyerdtls-loc      = gs_adrc-city1.
    gs_buyerdtls-pin      = gs_adrc-post_code1.
    gs_buyerdtls-stcd     = gs_adrc-region.
    gs_buyerdtls-ph       = ''."gs_lfa1-telf1.
    gs_buyerdtls-em       = 'X'. "default 'X'.
    gs_buyerdtls-country  = gs_adrc-country. "gs_t005t-landx.

*  gs_buyerdtls-pos
    IF gs_buyerdtls-country NE 'IN'.
      gs_buyerdtls-gstin = 'URP'.
      gs_buyerdtls-pos   = '96'.
      gs_buyerdtls-pin   = '999999'.
      gs_buyerdtls-stcd  = '96'.
    ENDIF.
    APPEND gs_buyerdtls TO gt_buyerdtls.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_DOCDTLS
*&---------------------------------------------------------------------*

FORM get_docdtls  USING  ls_bkpf TYPE bkpf.
  "Doc Details
  CLEAR: gs_docdtls.
  gs_docdtls-belnr = ls_bkpf-belnr.
  gs_docdtls-typ   = ls_bkpf-blart.

  READ TABLE gt_t003t INTO gs_t003t WITH KEY blart = ls_bkpf-blart BINARY SEARCH.
  IF sy-subrc = 0.
    gs_docdtls-typ = gs_t003t-blart.
  ENDIF.

  CASE ls_bkpf-blart.
    WHEN 'DG'.
      gs_docdtls-typ = 'CRN'. "gv_invoice_code. "'CRN'.
    WHEN 'DR' OR 'KG'.
      gs_docdtls-typ = 'DBN'.
  ENDCASE.

  gs_docdtls-no = ls_bkpf-belnr.
*  gs_docdtls-dt    = ls_bkpf-bldat.
*  CONCATENATE ls_bkpf-bldat+6(2)  ls_bkpf-bldat+4(2) ls_bkpf-bldat+0(4) INTO gs_docdtls-dt SEPARATED BY '/'.
  gs_docdtls-dt = ls_bkpf-budat.
  CONCATENATE ls_bkpf-budat+6(2)  ls_bkpf-budat+4(2) ls_bkpf-budat+0(4) INTO gs_docdtls-dt SEPARATED BY '/'.
  APPEND gs_docdtls TO gt_docdtls.
  CLEAR: gs_docdtls.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_TRANSPORT_DTLS
*&---------------------------------------------------------------------*

FORM get_transport_dtls  USING ls_bkpf TYPE bkpf.
  SORT: gt_transdtls BY belnr.

  READ TABLE gt_transdtls TRANSPORTING NO FIELDS WITH KEY belnr = ls_bkpf-belnr.
  IF sy-subrc NE 0.
    CLEAR: gs_transdtls.
    gs_transdtls-belnr = ls_bkpf-belnr. "ls_vbrk-vbeln.
    gs_transdtls-taxsch = 'GST'.
    gs_transdtls-regrev = 'N'.
    gs_transdtls-suptyp = 'B2B'.

    READ TABLE gt_buyerdtls INTO gs_buyerdtls WITH KEY belnr = ls_bkpf-belnr.
    IF sy-subrc = 0.
      IF gs_buyerdtls-country NE 'IN'.
        gs_transdtls-suptyp = 'EXPWOP'.
      ENDIF.
    ENDIF.

    CONDENSE: gs_transdtls-suptyp.
    gs_transdtls-ecmgstin = gc_null.
    gs_transdtls-igstonintra = 'N'.
    APPEND gs_transdtls TO gt_transdtls.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_DISPATCH_DTLS
*&---------------------------------------------------------------------*

FORM get_dispatch_dtls  USING  ls_bkpf TYPE bkpf.
  CLEAR: gs_disptdtls.
  gs_disptdtls-belnr = ls_bkpf-belnr. "ls_vbrk-vbeln.
  gs_disptdtls-nm    = 'RATHI TRANSPOWER PVT.LTD'. "gs_adrc-name1.                             "Legal Name
  gs_disptdtls-addr1 = 'Gaia Apex, S No. 33/2D,'. "gs_t001w-stras.                             "address
  gs_disptdtls-addr2 = 'Viman Nagar, Pune - 411 014'. "gs_t001w-ort01.
  gs_disptdtls-loc   = 'PUNE'.
  gs_disptdtls-pin   = '411014'.
  gs_disptdtls-stcd  = '27'.
  APPEND gs_disptdtls TO gt_disptdtls.

*  DATA: lv_addr1 TYPE string,
*        lv_addr2 TYPE string.
*  SORT: gt_disptdtls BY vbeln.
*  READ TABLE gt_disptdtls TRANSPORTING NO FIELDS WITH KEY vbeln = ls_vbrp-vbeln
*                                                          werks = ls_vbrp-werks BINARY SEARCH.
*  IF sy-subrc NE 0.
*    READ TABLE gt_t001w INTO gs_t001w WITH KEY werks = ls_vbrp-werks.
*    IF sy-subrc = 0.
*      READ TABLE gt_adrc INTO gs_adrc WITH KEY addrnumber = gs_t001w-adrnr.
*      IF sy-subrc = 0.
*        gs_disptdtls-vbeln = ls_vbrp-vbeln.
*        gs_disptdtls-werks = ls_vbrp-werks.
**              gs_disptdtls-addr1 = gs_t001w-stras.
**              gs_disptdtls-addr2 = gs_t001w-ort01.
*        CONDENSE: gs_sellerdtls-addr1, gs_sellerdtls-addr2, gs_adrc-str_suppl3.
*        CLEAR lv_addr1.
*        CONCATENATE gs_adrc-house_num1 gs_adrc-roomnumber gs_adrc-floor gs_adrc-street gs_adrc-building INTO lv_addr1 SEPARATED BY ' '.
*        gs_disptdtls-addr1 = lv_addr1. "gs_t001w-stras.
*        gs_disptdtls-addr2 = lv_addr1. "gs_t001w-ort01.
*
*        IF gs_adrc-str_suppl3 IS INITIAL.
*          gs_disptdtls-addr2 = gs_disptdtls-addr1.
*        ENDIF.
*        CONDENSE: gs_disptdtls-addr1, gs_disptdtls-addr2.
*
*        gs_disptdtls-loc   = gs_adrc-city1. "gs_adrc-location.
*        gs_disptdtls-pin   = gs_adrc-post_code1.
*        gs_disptdtls-stcd  = gs_adrc-region.
*        gs_disptdtls-nm    = gs_adrc-name1.
*        APPEND gs_disptdtls TO gt_disptdtls.
*      ENDIF.
*    ENDIF.
*  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_SELLERDTLS
*&---------------------------------------------------------------------*
FORM get_sellerdtls  USING  ls_bkpf TYPE bkpf.
  CLEAR: gs_sellerdtls.
  gs_sellerdtls-belnr = ls_bkpf-belnr.                  "ls_vbrk-vbeln.
  gs_sellerdtls-gstin = '27AAACR8221P1ZZ'.              "gs_j1branch-gstin.
  gs_sellerdtls-lglnm = 'RATHI TRANSPOWER PVT.LTD.'.      "gs_adrc-name1.                             "Legal Name
  gs_sellerdtls-trdnm = 'RATHI TRANSPOWER PVT.LTD.'.      "gs_adrc-name1.                             "Trade Name
  gs_sellerdtls-addr1 = 'Gaia Apex, S No. 33/2D,'.      "gs_t001w-stras.                             "address
  gs_sellerdtls-addr2 = 'Viman Nagar, Pune - 411 014'.  "gs_t001w-ort01.
  gs_sellerdtls-loc   = 'PUNE'.
  gs_sellerdtls-pin   = '411014'.
  gs_sellerdtls-stcd  = '27'.
  gs_sellerdtls-ph    = '020-67661200'.
  gs_sellerdtls-em    = ''.
  gs_sellerdtls-pos   = ''.
  APPEND gs_sellerdtls TO gt_sellerdtls.

*  DATA: lv_addr1 TYPE string,
*        lv_addr2 TYPE string.
*
*  READ TABLE gt_sellerdtls TRANSPORTING NO FIELDS WITH KEY vbeln = ls_vbrp-vbeln.
*  IF sy-subrc NE 0.
*    CLEAR: gs_sellerdtls.
*
*    READ TABLE gt_t001w INTO gs_t001w WITH KEY werks = ls_vbrp-werks BINARY SEARCH.
*    IF sy-subrc = 0.
*      READ TABLE gt_adrc INTO gs_adrc WITH KEY addrnumber = gs_t001w-adrnr BINARY SEARCH.
*      IF sy-subrc = 0.
*
*        gs_sellerdtls-vbeln = ls_vbrp-vbeln. "ls_vbrk-vbeln.
*        READ TABLE gt_j1branch INTO gs_j1branch WITH KEY branch = ls_vbrp-werks.
*        IF sy-subrc = 0.
*          gs_sellerdtls-gstin = gs_j1branch-gstin.
*        ENDIF.
*        gs_sellerdtls-lglnm = gs_adrc-name1.                             "Legal Name
*        gs_sellerdtls-trdnm = gs_adrc-name1.                             "Trade Name
*
*        CLEAR lv_addr1.
*        CONCATENATE gs_adrc-house_num1 gs_adrc-roomnumber gs_adrc-floor gs_adrc-street gs_adrc-building INTO lv_addr1 SEPARATED BY ' '.
**            gs_sellerdtls-addr1 = gs_t001w-stras.                             "address
**            gs_sellerdtls-addr2 = gs_t001w-ort01.
*
*        gs_sellerdtls-addr1 = lv_addr1. "gs_adrc-name1.
*        gs_sellerdtls-addr2 = lv_addr1. "gs_adrc-str_suppl3.
*        CONDENSE: gs_sellerdtls-addr1, gs_sellerdtls-addr2, gs_adrc-str_suppl3.
*
*        IF gs_adrc-str_suppl3 IS NOT INITIAL.
*          gs_sellerdtls-addr2 = gs_adrc-str_suppl3.
*        ENDIF.
*        CONDENSE: gs_sellerdtls-addr1, gs_sellerdtls-addr2.
*
*        gs_sellerdtls-loc  = gs_adrc-city1.                             "Location
*        gs_sellerdtls-pin  = gs_t001w-pstlz. "gs_adrc-post_code1.        "Pin Code
*        gs_sellerdtls-stcd = gs_adrc-region.                            "State Code
*        gs_sellerdtls-ph   = gs_adrc-tel_number.                        "Phone Number
*        gs_sellerdtls-em   = gs_adrc-flagcomm6.                         "Email Address
**         gs_sellerdtls-pos        "Pos
*        APPEND gs_sellerdtls TO gt_sellerdtls.
*      ENDIF.
*    ENDIF.
*  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_VALDTLS
*&---------------------------------------------------------------------*

FORM get_valdtls  USING  ls_bkpf TYPE bkpf.
  "Finding summing all Itemvalues to show summary of items in Value deatils section of JSON
  DATA: gs_item TYPE zst_sf_credit_note.
  CLEAR:  gs_valdtls, gs_item.
  gs_valdtls-belnr       = gs_header-belnr.
  gs_valdtls-assval      = gs_header-taxable_amt.
  LOOP AT gt_item INTO gs_item.
*  gs_valdtls-discount    = gs_valdtls-discount       + gs_itemlist-discount.
    gs_valdtls-sgstval     = gs_valdtls-sgstval + gs_item-amt_sgst.
    gs_valdtls-cgstval     = gs_valdtls-cgstval + gs_item-amt_cgst.
    gs_valdtls-igstval     = gs_valdtls-igstval + gs_item-amt_igst.
  ENDLOOP.
  gs_valdtls-totinvval   = gs_header-taxable_amt + ( gs_valdtls-sgstval + gs_valdtls-cgstval + gs_valdtls-igstval ).
  gs_valdtls-totinvvalfc = gs_valdtls-totinvval.
  APPEND gs_valdtls TO gt_valdtls.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_HDRDTLS
*&---------------------------------------------------------------------*
FORM get_hdrdtls  USING ls_bkpf TYPE bkpf.

  DATA: lt_bseg TYPE STANDARD TABLE OF bseg,
        ls_bseg TYPE bseg.

  CLEAR: gs_hdr.

  lt_bseg[] = gt_bseg[].
  DELETE lt_bseg WHERE belnr NE ls_bkpf-belnr.
  DELETE lt_bseg WHERE gjahr NE ls_bkpf-gjahr.
  DELETE lt_bseg WHERE bukrs NE ls_bkpf-bukrs.

  gs_hdr-belnr = ls_bkpf-belnr.
  gs_hdr-bukrs = ls_bkpf-bukrs. "(+) 04.06.2021 Prashanth.A.B
  READ TABLE lt_bseg INTO ls_bseg WITH KEY bukrs = ls_bkpf-bukrs
                                           belnr = ls_bkpf-belnr
                                           gjahr = ls_bkpf-gjahr.

  IF sy-subrc = 0.
    gs_hdr-unitcode = ls_bseg-bupla.
  ENDIF.

*  gs_hdr-email
*  gs_hdr-freight
*  gs_hdr-specialcharge
*  gs_hdr-packingcharge
*  gs_hdr-refundclaim
*  gs_hdr-custinvno = ls_bkpf-xblnr_alt.
*  gs_hdr-custinvno = ls_bkpf-xblnr.
  gs_hdr-custinvno = gs_header-xblnr.
  APPEND gs_hdr TO gt_hdr.

*  DATA: lt_vbrp TYPE STANDARD TABLE OF vbrp,
*        ls_vbrp TYPE vbrp.
*
**    APPEND LINES OF gt_vbrp TO  lt_vbrp.
*  lt_vbrp[] = gt_vbrp[].
*  DELETE lt_vbrp WHERE vbeln NE ls_vbrk-vbeln.
*
*  gs_hdr-vbeln = ls_vbrk-vbeln.
*
*  DELETE lt_vbrp WHERE fkimg = 0. "Deleting all records having qty zero. because it has no value.
*
*  READ TABLE lt_vbrp INTO ls_vbrp WITH KEY vbeln = ls_vbrk-vbeln.
*  IF sy-subrc = 0.
*    gs_hdr-unitcode = ls_vbrp-werks.     "UnitCode "Plant Name
*  ENDIF.
*
*  SORT: gt_tvko BY vkorg,
*        gt_adr6 BY addrnumber.
*
*  "Hdr Details
*  READ TABLE gt_tvko INTO gs_tvko WITH KEY vkorg = ls_vbrk-vkorg BINARY SEARCH.
*  IF sy-subrc = 0.
*    READ TABLE gt_adr6 INTO gs_adr6 WITH KEY addrnumber = gs_tvko-adrnr BINARY SEARCH.
*    IF sy-subrc = 0.
*      gs_hdr-email    = gs_adr6-smtp_addr. "Email
*    ENDIF.
*  ENDIF.
*  gs_hdr-custinvno = ls_vbrk-xblnr. "gc_null.
*
*  APPEND gs_hdr TO gt_hdr.

ENDFORM.

***&---------------------------------------------------------------------*
***& Form UPDATE_SHIP_TO_NAME
***&---------------------------------------------------------------------*
**FORM update_ship_to_name  USING  ls_output       TYPE ty_output
**                                 lv_shipto_name  TYPE kna1-name1.
**  DATA: lv_addr1 TYPE string,
**        lv_addr2 TYPE string,
**        lv_tabix TYPE sy-tabix.
**
**  DATA: lt_vbfa  TYPE STANDARD TABLE OF vbfa,
**        lt_vbfa2 TYPE STANDARD TABLE OF vbfa,
**        lt_likp  TYPE STANDARD TABLE OF likp,
**        lt_kna1  TYPE STANDARD TABLE OF ty_kna1,
**        lt_adrc  TYPE STANDARD TABLE OF ty_adrc.
**
**  " Local Buffers
**  DATA: ls_vbfa  TYPE vbfa,
**        ls_vbfa2 TYPE vbfa,
**        ls_likp  TYPE likp,
**        ls_kna1  TYPE ty_kna1,
**        ls_adrc  TYPE ty_adrc.
**
**  lt_vbfa[] = gt_vbfa[].
**  lt_likp[] = gt_likp[].
**  lt_kna1[] = gt_kna1[].
**
**
**  CLEAR: lv_addr1, lv_addr2, gs_shipdtls.
**  READ TABLE gt_vbrk INTO gs_vbrk WITH KEY vbeln = ls_output-vbeln BINARY SEARCH.
**  IF sy-subrc  = 0.
**    CLEAR: ls_vbfa, ls_likp.
**    "Steps to delete records from vbfa whoose records not present in likp.
**    DELETE lt_vbfa WHERE vbeln NE gs_vbrk-vbeln.
**    lt_vbfa2[] = lt_vbfa[].
**
**    SORT: lt_vbfa BY vbeln.
**    DELETE ADJACENT DUPLICATES FROM lt_vbfa COMPARING vbelv.
**
**    LOOP AT lt_vbfa INTO ls_vbfa.
**      lv_tabix = sy-tabix.
**
**      READ TABLE gt_likp INTO gs_likp WITH KEY vbeln = ls_vbfa-vbelv BINARY SEARCH.
**      IF sy-subrc EQ 0.
**        "not deleting lt_vbfa2
**      ELSE.
**        DELETE lt_vbfa2 WHERE vbelv = ls_vbfa-vbelv.
**      ENDIF.
**    ENDLOOP.
**
**    lt_vbfa[] = lt_vbfa2[].
**    lt_likp[] = gt_likp[].
**    lt_kna1[] = gt_kna1[].
**
**
**    READ TABLE lt_vbfa INTO ls_vbfa WITH KEY vbeln = ls_output-vbeln. "ls_vbrk-vbeln BINARY SEARCH.
**    DELETE lt_likp WHERE vbeln NE ls_vbfa-vbelv.
**
**    READ TABLE lt_likp INTO ls_likp WITH KEY vbeln = ls_vbfa-vbelv.
**    DELETE lt_kna1 WHERE kunnr NE ls_likp-kunnr.
**
**    READ TABLE lt_kna1 INTO ls_kna1 WITH KEY kunnr = ls_likp-kunnr. "ls_vbrk-kunag BINARY SEARCH.
**    IF sy-subrc = 0.
**      lt_adrc[] = gt_adrc[].
**      DELETE lt_adrc WHERE addrnumber NE ls_kna1-adrnr.
**      READ TABLE lt_adrc INTO ls_adrc WITH KEY addrnumber = ls_kna1-adrnr.
**      IF sy-subrc = 0.
**        CLEAR lv_addr1.
**        "CONCATENATE ls_adrc-house_num1 ls_adrc-roomnumber ls_adrc-floor ls_adrc-street ls_adrc-building INTO lv_addr1 SEPARATED BY ' '.
**        "gs_shipdtls-addr1 = lv_addr1. "ls_adrc-name1.
**        lv_shipto_name = ls_adrc-name1. "lv_addr1.
**        CONDENSE: lv_shipto_name.
**      ENDIF.
**    ENDIF.
**  ENDIF.
**ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_ITEMLIST_DTLS
*&---------------------------------------------------------------------*

FORM get_itemlist_dtls.

  DATA: ls_item TYPE zst_sf_credit_note,
        lv_cgst TYPE p DECIMALS 2,
        lv_sgst TYPE p DECIMALS 2,
        lv_igst TYPE p DECIMALS 2,

        lv_str1 TYPE string,
        lv_str2 TYPE string.

  CLEAR: gs_itemlist.
  LOOP AT gt_item INTO ls_item.
    gs_itemlist-belnr       = gs_header-belnr.
    gs_itemlist-itemno      = ls_item-posnr.
    gs_itemlist-slno        = ls_item-posnr.
    gs_itemlist-prddesc     = ls_item-maktx.
    gs_itemlist-isservc     = 'N'.
    gs_itemlist-hsncd       = ls_item-hsn.
    gs_itemlist-unitprice   = 0. "ls_item-kbetr.        "Only for CR DR Note
    gs_itemlist-totamt      = ls_item-taxable_amt. "gs_item-total_amt.
    gs_itemlist-assamt      = 0. "ls_item-taxable_amt.  "Only for CR DR Note
    gs_itemlist-unit        = 'EA'.                     "Only for CR DR Note

    SPLIT gs_header-rate_cgst AT '%' INTO lv_str1 lv_str2.
    lv_cgst = lv_str1.
    SPLIT gs_header-rate_sgst AT '%' INTO lv_str1 lv_str2.
    lv_sgst = lv_str1.
    SPLIT gs_header-rate_igst AT '%' INTO lv_str1 lv_str2.
    lv_igst = lv_str1.

    gs_itemlist-gstrt       = lv_cgst + lv_sgst + lv_igst.

    gs_itemlist-totitemval  = ls_item-taxable_amt +
                              ls_item-amt_sgst    +
                              ls_item-amt_cgst    +
                              ls_item-amt_igst.
    gs_itemlist-barcde      = ''.
    gs_itemlist-qty         = 0. "ls_item-menge.
    gs_itemlist-freeqty     = ls_item-fkimg.
*  gs_itemlist-unit        = ''.
*  gs_itemlist-discount    = ''.
*  gs_itemlist-pretaxval   = ''.
    gs_itemlist-sgstamt     = ls_item-amt_sgst.
    gs_itemlist-cgstamt     = ls_item-amt_cgst.
    gs_itemlist-igstamt     = ls_item-amt_igst.
*    itemlist-cesrt
*    gt_itemlist-cesamt
*    gt_itemlist-cesnonadval
*    gt_itemlist-igstrt
*    gt_itemlist-statecesrt
*    gt_itemlist-statecesamt
*    gt_itemlist-statecesnonadvlamt
*    gt_itemlist-cesnonadvlamt
*    gt_itemlist-othchrg
*    gt_itemlist-ordlineref
*    gt_itemlist-orgcntry
*    gt_itemlist-prdslno
*    gt_itemlist-attribdtls
*    gt_itemlist-bchdtls
    APPEND gs_itemlist TO gt_itemlist.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form WRITE_HEADER_ELEMENT
*&---------------------------------------------------------------------*

FORM write_header_element .
  CLEAR: gs_json.
  " Example: "Unitcode": "ssg",
  gv_element = 'Unitcode'. gv_element_value = gs_hdr-unitcode.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Email'. gv_element_value = gs_hdr-email.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'Freight'. gv_element_value = gs_hdr-freight. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'SpecialCharge'. gv_element_value = gs_hdr-specialcharge. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'PackingCharge'. gv_element_value = gs_hdr-packingcharge. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  gv_element = 'RefundClaim'. gv_element_value = gs_hdr-refundclaim. gv_element_type = gc_number.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  CLEAR: gv_element_type.
  gv_element = 'Custinvno'. gv_element_value = gs_hdr-custinvno . "gv_element_type = gc_number. "gs_hdr-custinvno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.

  "BOC 04.06.2021 Prashanth.A.B
  gv_element = 'CompanyCode'. gv_element_value = gs_hdr-bukrs . "gv_element_type = gc_number. "gs_hdr-custinvno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
  "EOC 04.06.2021 Prashanth.A.B
ENDFORM.
