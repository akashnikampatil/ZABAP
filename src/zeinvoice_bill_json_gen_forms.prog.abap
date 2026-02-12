*&---------------------------------------------------------------------*
*&  Include           ZEINVOICE_BILL_JSON_GEN_FORMS
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B, Aliter Solutions, Mumbai.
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


  SELECT * FROM vbrk
  INTO CORRESPONDING FIELDS OF TABLE gt_vbrk
  WHERE bukrs IN grt_bukrs AND    "so_comp   AND
        "vbeln IN so_vbeln  AND   "Doc No
        fkart IN grt_fkart AND   "so_fkart AND   "Doc Type
        vkorg IN grt_vkorg AND   "so_vkorg AND
        fkdat IN grt_fdate.      "so_fdate.      "Billing Date

  "Authorisation check for BUKRS.
  LOOP AT gt_vbrk INTO gs_vbrk.
    AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
    ID 'BUKRS' FIELD gs_vbrk-bukrs
    ID 'ACTVT' FIELD '03'. "01= Create 2=Change 3=display
    IF sy-subrc NE 0.
      DELETE gt_vbrk INDEX sy-tabix.
    ENDIF.
  ENDLOOP.

  IF gt_vbrk[] IS NOT INITIAL.
    SELECT * FROM zeinv_proc INTO CORRESPONDING FIELDS OF TABLE it_zeinv_proc FOR ALL ENTRIES IN gt_vbrk
      WHERE vbeln = gt_vbrk-vbeln AND
            bukrs = gt_vbrk-bukrs.    "(+) 07.06.2021 Prashanth.A.B
    SELECT * FROM tvfkt INTO CORRESPONDING FIELDS OF TABLE gt_tvfkt FOR ALL ENTRIES IN gt_vbrk
      WHERE spras = sy-langu AND
            fkart = gt_vbrk-fkart.
    SELECT * FROM j_1bbranch INTO CORRESPONDING FIELDS OF TABLE gt_j1branch FOR ALL ENTRIES IN gt_vbrk
      WHERE bukrs = gt_vbrk-bukrs.
  ENDIF.

*  SELECT * FROM konv
*    INTO CORRESPONDING FIELDS OF TABLE it_konv
*    FOR ALL ENTRIES IN it_vbrk
*    WHERE knumv = it_vbrk-knumv AND
**          kschl IN ('JOIG','JOCG','JOSG', 'DIFF' ).
*          kschl IN ( p_cgst, p_cgst, p_igst, p_cesval, p_sesval ).
  CHECK gt_vbrk[] IS NOT INITIAL.

  SELECT * FROM vbrp
    INTO CORRESPONDING FIELDS OF TABLE gt_vbrp
    FOR ALL ENTRIES IN gt_vbrk
    WHERE vbeln = gt_vbrk-vbeln.

  SELECT * FROM kna1 INTO CORRESPONDING FIELDS OF TABLE gt_kna1 FOR ALL ENTRIES IN gt_vbrk WHERE kunnr = gt_vbrk-kunag.
  SELECT * FROM j_1bbranch APPENDING TABLE gt_j1branch FOR ALL ENTRIES IN gt_vbrp WHERE bukrs = gt_vbrp-werks.

  SORT: gt_vbrk       BY vbeln,
        gt_vbrp       BY vbeln,
        gt_kna1       BY kunnr,
        gt_tvfkt      BY fkart,
        gt_j1branch   BY bukrs,
        it_zeinv_proc BY vbeln. "(+)Prashanth.A.B 31.05.2021

  DATA: lv_str1 TYPE string, "(+)Prashanth.A.B 14.07.2021
        lv_str2 TYPE string. "(+)Prashanth.A.B 14.07.2021

**** Creating Output Table
  LOOP AT gt_vbrk INTO wa_vbrk.
    CLEAR: wa_output.
    wa_output-xblnr = wa_vbrk-xblnr.
    wa_output-vbeln = wa_vbrk-vbeln.

    wa_output-gjahr = wa_vbrk-gjahr.
    wa_output-fkdat = wa_vbrk-fkdat.
    wa_output-bukrs = wa_vbrk-bukrs.
    wa_output-kunag = wa_vbrk-kunag.
    wa_output-fkart = wa_vbrk-fkart.
    wa_output-fktyp = wa_vbrk-fktyp.
    wa_output-netwr = wa_vbrk-netwr.

    READ TABLE gt_kna1 INTO gs_kna1 WITH KEY kunnr = wa_vbrk-kunag BINARY SEARCH.
    IF sy-subrc = 0.
      wa_output-name1 = gs_kna1-name1.
    ENDIF.

    READ TABLE gt_vbrp INTO gs_vbrp WITH KEY vbeln = wa_vbrk-vbeln BINARY SEARCH.
    IF sy-subrc = 0.
      wa_output-werks = gs_vbrp-werks.
    ENDIF.

    READ TABLE gt_tvfkt INTO gs_tvfkt WITH KEY fkart = wa_vbrk-fkart BINARY SEARCH.
    IF sy-subrc = 0.
      wa_output-vtext = gs_tvfkt-vtext.
    ENDIF.

    READ TABLE it_zeinv_proc INTO ls_zeinv_proc WITH KEY vbeln = wa_vbrk-vbeln BINARY SEARCH.
    "bukrs = wa_vbrk-bukrs BINARY SEARCH.
    IF sy-subrc = 0.
      wa_output-irp_date      = ls_zeinv_proc-irpdate.
      wa_output-eway_no       = ls_zeinv_proc-eway_no.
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

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = wa_vbrk-vbeln
      IMPORTING
        output = wa_output-vbeln.

    APPEND wa_output TO gt_output.
**      CLEAR: wa_items.
  ENDLOOP.


  "Adding Ship to Details for Billing Documents
  "Getting Ship-To Address
*  'SHIPTO_NAME'
  IF gt_vbrk[] IS NOT INITIAL.
    SELECT * FROM vbfa INTO CORRESPONDING FIELDS OF TABLE gt_vbfa
      FOR ALL ENTRIES IN gt_vbrk WHERE vbeln = gt_vbrk-vbeln.
    IF gt_vbfa[] IS NOT INITIAL.
      SELECT * FROM likp INTO CORRESPONDING FIELDS OF TABLE gt_likp
        FOR ALL ENTRIES IN gt_vbfa WHERE vbeln = gt_vbfa-vbelv. "gt_vbfa-vbeln.

      IF gt_likp[] IS NOT INITIAL.
        SELECT * FROM kna1 APPENDING CORRESPONDING FIELDS OF TABLE gt_kna1 FOR ALL ENTRIES IN gt_likp WHERE kunnr = gt_likp-kunnr.
        IF gt_kna1[] IS NOT INITIAL.
          SELECT addrnumber date_from nation date_to title name1 name2 name3 name4 city1 city2 post_code1 post_code2
                 street house_num1 str_suppl3 location building floor roomnumber country region tel_number flagcomm6
            FROM adrc APPENDING CORRESPONDING FIELDS OF TABLE gt_adrc
            FOR ALL ENTRIES IN gt_kna1 WHERE addrnumber = gt_kna1-adrnr.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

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

  SORT: gt_output BY fkdat DESCENDING. "For displaying the latest document first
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
          'CHKBOX'        'Select'            5     ''      '',
          'GJAHR'         'Year'              5     'VBRK'  'GJAHR',
          'BUKRS'         'Company Code'      12     ''      '',
          'WERKS'         'Plant'             4     'VBRP'  'WERKS',
          'FKDAT'         'Billing date'      12    'VBRK'  'FKDAT',
*          'KUNAG'         'Sold-To'           10    'VBRK'  'KUNAG',
          'NAME1'         'Sold-To'           35    ''      '',
*          'SHIPTO_NAME'   'Ship-To'           35    ''      '',
          'XBLNR'         'Cust.Inv.no'       16    'VBRK'  'XBLNR',
*          'FKART'        'Bill Doc'          10    'VBRK'  'FKART',
          'VTEXT'         'Billing Type'      20    'TVFKT' 'VTEXT',
*          'FKTYP'        'Bill.cat'          10    'VBRK'  'FKTYP',

          'VBELN'         'Billing No'        10    'VBRK'  'VBELN',
          'NETWR'         'Tot.Inv.Amount'    15    'VBRK'  'NETWR',
          'MSG2'          'IRP Status'        15    '' '',
          'IRP_DATE'      'IRP Date'          10    '' '',
          'EWAY_NO'       'E-Way No'          20    '' '',
          'ACK_NO'        'Acknowledge No'    20   '' '',
          'IRN_NO'        'IRN No'            75   '' '',
          'FILENAME_PDF'  'Filename'          15   '' '',
          'STATUS'        'Status'            8    'VBRK'  'STATUS'.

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

  IF gs_fcat-fieldname = 'VBELN'   OR
     gs_fcat-fieldname = 'EWAY_NO' OR
     gs_fcat-fieldname = 'FILENAME_PDF'.
    gs_fcat-hotspot = 'X'.
  ENDIF.

  IF gs_fcat-fieldname = 'VBELN'.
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
*  gw_layout-grid_title = 'Display Result'(001).
  gw_layout-ctab_fname = 'COLORTAB'.

  IF g_cont IS INITIAL.

    CREATE OBJECT g_cont
      EXPORTING
        container_name              = 'CONT_EINVOICE'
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
  SET PF-STATUS 'STATUS_ZEINVOICE'.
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
      PERFORM read_recs_for_json_pdf_poly.
      lcl_json=>check_no_lines_selected( ).

    WHEN '&UNPRO'.
      PERFORM load_data.
      PERFORM get_unpro_rec.

    WHEN '&PRO'.
      PERFORM load_data.
      PERFORM get_pro_rec.

    WHEN '&AINV'.
      gt_output[] = gt_output2[].

      PERFORM set_row_position.
*      g_alv->refresh_table_display( ).

  ENDCASE.

  CLEAR: gv_error.
  CASE sy-ucomm.
    WHEN '&JSPD'.
      IF lcl_json=>eway_bill_validation( ) = 0 AND gv_error EQ 0.
        lcl_json=>create_pdf_format( ).
        lcl_json=>create_json_format( ).
      ENDIF.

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

  IF pi_element = 'Gstin'     OR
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

*BOC Prashanth.A.B 04.06.2021
  gv_element = 'Code'. gv_element_value = gs_buyerdtls-adrnr. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
*EOC Prashanth.A.B 04.06.2021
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

*BOC Prashanth.A.B 04.06.2021
  gv_element = 'Code'. gv_element_value = gs_shipdtls-adrnr. gv_element_last = 'Y'.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
*EOC Prashanth.A.B 04.06.2021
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

  gv_element_type = gc_number.
  gv_element = 'Distance'. gv_element_value = gs_ewbdtls-distance.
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

*&---------------------------------------------------------------------*
*&      Form  GET_UNPRO_REC
*&---------------------------------------------------------------------*
FORM get_unpro_rec .
  DELETE gt_output WHERE msg2 NE 'Un-Processed'.
*  g_alv->refresh_table_display( ).
  PERFORM set_row_position.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_ALL_PRO_REC
*&---------------------------------------------------------------------*
FORM get_pro_rec .
  DELETE gt_output WHERE msg2 NE 'Processed'.
*  g_alv->refresh_table_display( ).
  PERFORM set_row_position.
ENDFORM.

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

  SELECT * FROM zeinvoice_cm INTO TABLE gt_cdmstr.

  IF gt_cdmstr[] IS INITIAL.
    MESSAGE 'Directories not defined in zeinvoice_cm table' TYPE 'E' DISPLAY LIKE 'E'.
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
      WHEN gc_igst_tax_special.              "(+) Prashanth.A.B 19.07.2022
        gv_zxigst = gs_cdmstr-code_value.    "(+) Prashanth.A.B 19.07.2022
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

      WHEN gc_overseas_export_units.
        gv_os_exp_units = gs_cdmstr-code_value.
    ENDCASE.
  ENDLOOP.

  "READING DOC TYPES
  READ TABLE gt_cdmstr INTO gs_cdmstr WITH KEY code = gc_dock_types.
  IF sy-subrc = 0.
    gv_doc_types = gs_cdmstr-code_value.

    SPLIT gv_doc_types AT ',' INTO TABLE gt_fkart.

    CONDENSE gv_doc_types.
    REFRESH: lt_split.
    SPLIT gv_doc_types AT ',' INTO TABLE lt_split.
    LOOP AT lt_split INTO ls_split.
      grs_fkart-sign   = 'I'.
      grs_fkart-option = 'EQ'.
      grs_fkart-low    = ls_split-str.
      APPEND grs_fkart TO grt_fkart.
    ENDLOOP.
  ENDIF.

***********************************
*Adding Biling Types for Company Code: 1000
***********************************
*F1	    Invoice
*F2	    Invoice
*F5	    Pro Forma for Order
*F8	    Pro Forma Inv f. Dlv
*G2	    Credit Note
*L2	    Debit Memo
*RE	    Credit for Returns
*ZFSP	  Delivery Challan
*ZGST	  STO Invoice
*ZIST	  Interbranch Del Challan
*ZSN    Sub Contracting Challa
*ZSP    Sub Contracting Invoic
*S1	    Cancel Invoice
  grs_fkart-sign   = 'I'.
  grs_fkart-option = 'EQ'.
  grs_fkart-low    = 'F1'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'F2'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'F8'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'G2'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'L2'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'RE'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'F1'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'S1'.    APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'ZFSP'.  APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'ZGST'.  APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'ZIST'.  APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'ZSN'.   APPEND grs_fkart TO grt_fkart.
  grs_fkart-low    = 'ZSP'.   APPEND grs_fkart TO grt_fkart.

***********************************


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

*  "Creating Overseas plants.
  SPLIT gv_os_exp_units AT ',' INTO TABLE gt_os_werks.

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
      report           = 'ZEINVOICE_IRN_UPDATE' "'ZPSUBMIT_UPDATE_GST'    "report name of ur tocde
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
    WHERE vbeln = gt_output-vbeln AND
          bukrs = gt_output-bukrs.

  SORT: lt_zeinv_proc BY vbeln.

  LOOP AT gt_output INTO gs_output .
    lv_tabix = sy-tabix.
    READ TABLE lt_zeinv_proc INTO ls_zeinv_proc WITH KEY vbeln = gs_output-vbeln BINARY SEARCH.
    IF sy-subrc = 0.
      gs_output-eway_no      = ls_zeinv_proc-eway_no.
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
*& Form READ_RECS_FOR_JSON_PDF_POLY
*&---------------------------------------------------------------------*
FORM read_recs_for_json_pdf_poly .

  DATA: lt_output   TYPE TABLE OF ty_output,
        ls_output   TYPE ty_output,

        lt_vbrk     TYPE STANDARD TABLE OF vbrk,
        ls_vbrk     TYPE vbrk,
        lt_vbrp     TYPE STANDARD TABLE OF vbrp,
        ls_vbrp     TYPE vbrp,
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
        lv_splcase           TYPE string,
        lv_slno              TYPE i,
        lv_totamt_item_level TYPE netwr,
        lt_prcd              TYPE STANDARD TABLE OF prcd_elements,  "Prashanth.A.B 29.12.2021
        ls_prcd              TYPE prcd_elements.                    "Prashanth.A.B 29.12.2021

  IF NOT g_alv IS  INITIAL.
    CALL METHOD g_alv->check_changed_data.
  ENDIF.

  gt_output_chkd[] = gt_output[].
  DELETE gt_output_chkd WHERE chkbox NE 'X'.

  CHECK gt_output_chkd IS NOT INITIAL.

  CLEAR: lt_vbrk[], lt_vbrp[].

  SORT: gt_vbrk BY vbeln, gt_vbrp BY vbeln.

  LOOP AT gt_output_chkd INTO gs_output.
*    APPEND ls_vbrk TO lt_vbrk.
*    APPEND LINES OF gt_vbrk TO lt_vbrk.
    lt_vbrk[] = gt_vbrk[].
    DELETE lt_vbrk WHERE vbeln NE gs_output-vbeln.

*    APPEND LINES OF gt_vbrp TO lt_vbrp.
    lt_vbrp[] = gt_vbrp[].
    DELETE lt_vbrp WHERE vbeln NE gs_output-vbeln.
  ENDLOOP.

  SORT: lt_vbrp BY vbeln posnr.

  IF lt_vbrp[] IS NOT INITIAL.
    SELECT * FROM mara INTO CORRESPONDING FIELDS OF TABLE gt_mara
      FOR ALL ENTRIES IN lt_vbrp
      WHERE matnr = lt_vbrp-matnr.
    SELECT * FROM marc INTO CORRESPONDING FIELDS OF TABLE gt_marc
      FOR ALL ENTRIES IN lt_vbrp
      WHERE matnr = lt_vbrp-matnr AND
            werks = lt_vbrp-werks.
    SELECT * FROM makt INTO CORRESPONDING FIELDS OF TABLE gt_makt
      FOR ALL ENTRIES IN lt_vbrp
      WHERE matnr = lt_vbrp-matnr AND
            spras = sy-langu.
    SELECT * FROM mbew INTO CORRESPONDING FIELDS OF TABLE gt_mbew
      FOR ALL ENTRIES IN lt_vbrp
      WHERE matnr = lt_vbrp-matnr AND
            bwkey = lt_vbrp-werks.
  ENDIF.

  SORT: gt_mara BY matnr,
        gt_marc BY matnr werks,
        gt_makt BY matnr,
        gt_mbew BY matnr bwkey.

  IF lt_vbrk[] IS NOT INITIAL.

    SELECT * FROM tvfkt INTO CORRESPONDING FIELDS OF TABLE gt_tvfkt
      FOR ALL ENTRIES IN lt_vbrk WHERE spras = sy-langu AND
                                       fkart = lt_vbrk-fkart.
    SELECT vkorg adrnr FROM tvko INTO CORRESPONDING FIELDS OF TABLE gt_tvko
      FOR ALL ENTRIES IN lt_vbrk WHERE vkorg = lt_vbrk-vkorg.
    IF gt_tvko[] IS NOT INITIAL.
      SELECT addrnumber persnumber date_from consnumber smtp_addr
        FROM adr6 INTO CORRESPONDING FIELDS OF TABLE gt_adr6
        FOR ALL ENTRIES IN gt_tvko WHERE addrnumber = gt_tvko-adrnr.
    ENDIF.

    SELECT * FROM kna1 INTO CORRESPONDING FIELDS OF TABLE gt_kna1
      FOR ALL ENTRIES IN lt_vbrk WHERE kunnr = lt_vbrk-kunag.
    IF gt_kna1[] IS NOT INITIAL.
      "Getting Buyer Address
      SELECT addrnumber date_from nation date_to title name1 name2 name3 name4 city1 city2 post_code1 post_code2
             street house_num1 str_suppl3 location building floor roomnumber country region tel_number flagcomm6
        FROM adrc INTO CORRESPONDING FIELDS OF TABLE gt_adrc
        FOR ALL ENTRIES IN gt_kna1 WHERE addrnumber = gt_kna1-adrnr.
    ENDIF.

    "Getting Ship-To Address
    SELECT * FROM vbfa INTO CORRESPONDING FIELDS OF TABLE gt_vbfa
      FOR ALL ENTRIES IN gt_vbrk WHERE vbeln = gt_vbrk-vbeln.
    IF gt_vbfa[] IS NOT INITIAL.
      SELECT * FROM likp INTO CORRESPONDING FIELDS OF TABLE gt_likp
        FOR ALL ENTRIES IN gt_vbfa WHERE vbeln = gt_vbfa-vbelv. "gt_vbfa-vbeln.

      IF gt_likp[] IS NOT INITIAL.
        SELECT * FROM kna1 APPENDING CORRESPONDING FIELDS OF TABLE gt_kna1 FOR ALL ENTRIES IN gt_likp WHERE kunnr = gt_likp-kunnr.
        IF gt_kna1[] IS NOT INITIAL.
          SELECT addrnumber date_from nation date_to title name1 name2 name3 name4 city1 city2 post_code1 post_code2
                 street house_num1 str_suppl3 location building floor roomnumber country region tel_number flagcomm6
            FROM adrc APPENDING CORRESPONDING FIELDS OF TABLE gt_adrc
            FOR ALL ENTRIES IN gt_kna1 WHERE addrnumber = gt_kna1-adrnr.
        ENDIF.
      ENDIF.
    ENDIF.

    SORT: gt_vbfa BY vbelv,
          gt_likp BY vbeln,
          gt_kna1 BY kunnr,
          gt_adrc BY addrnumber.

    "Getting Company Code/Seller Address
    SELECT * FROM t001 INTO CORRESPONDING FIELDS OF TABLE gt_t001
      FOR ALL ENTRIES IN lt_vbrk WHERE bukrs = lt_vbrk-bukrs.

    SELECT addrnumber date_from nation date_to title name1 name2 name3 name4 city1 city2 post_code1 post_code2
           street house_num1 str_suppl3 location building floor roomnumber country region tel_number flagcomm6
      FROM adrc APPENDING CORRESPONDING FIELDS OF TABLE gt_adrc
      FOR ALL ENTRIES IN gt_t001 WHERE addrnumber = gt_t001-adrnr.

    "Getting Dispatch/Seller Details.
    lt_vbrp_dis[] = lt_vbrp[].
    DELETE ADJACENT DUPLICATES FROM lt_vbrp_dis COMPARING vbeln werks.

    SELECT * FROM t001w INTO TABLE gt_t001w FOR ALL ENTRIES IN lt_vbrp_dis WHERE werks = lt_vbrp_dis-werks.
    SELECT addrnumber date_from  nation     date_to  title    name1 name2      name3   name4  city1      city2     post_code1 post_code2
           street     house_num1 str_suppl3 location building floor roomnumber country region tel_number flagcomm6
      FROM adrc APPENDING CORRESPONDING FIELDS OF TABLE gt_adrc
      FOR ALL ENTRIES IN gt_t001w WHERE addrnumber = gt_t001w-adrnr.
    IF gt_adrc[] IS NOT INITIAL.
      SELECT spras land1 landx FROM t005t INTO TABLE gt_t005t FOR ALL ENTRIES IN gt_adrc
        WHERE spras = sy-langu AND
              land1 = gt_adrc-country.
    ENDIF.

    SELECT * FROM konv INTO CORRESPONDING FIELDS OF TABLE gt_konv
      FOR ALL ENTRIES IN lt_vbrk WHERE knumv = lt_vbrk-knumv.
*                                       AND
*                                       kschl IN ( gv_cgst, gv_sgst, gv_igst, gv_cess, gv_ass ).
*                                       AND KVSL1 = 'ERL'.
    gv_ass = 'ZR00'. gv_ass1 = 'ZR01'.  gv_ass2 = 'ZR02'.  gv_ass3 = 'ZR03'. gv_ass4 = 'Z004'. gv_ass5 = 'P101'. "(STO)
    gv_ass7 = 'YP01'. " STO (+) Prashanth.A.B 21.07.2021
    gv_pak2 = 'ZPAP'. gv_pak = 'ZPF2'. gv_air  = 'ZAIR'.  gv_sea  = 'ZSEA'.  gv_rod  = 'ZROD'. gv_cor = 'ZCOR'.
    gv_subcontract = 'YR00'.
    SELECT knumv kposn kschl kbetr waers knumh kwert knumh kvsl1 sakn1 mwsk1 FROM prcd_elements
      INTO CORRESPONDING FIELDS OF TABLE gt_prcd
      FOR ALL ENTRIES IN lt_vbrk WHERE knumv = lt_vbrk-knumv AND
                                       kschl IN ( gv_cgst, gv_sgst, gv_igst, gv_zxigst,                  "Taxes JOCG','JOSG','JOIG'
                                                  gv_ass,  gv_ass1, gv_ass2, gv_ass3, gv_ass4, gv_ass5,  "Price and Percentage
                                                  gv_ass7, "STO
                                                  gv_dis,                                                "Discount
                                                  gv_subcontract ).                                      "Sub-Contract
    "gv_air,  gv_sea,  gv_rod,                              "Freight charges
    "gv_pak ).                                              "Packing charges
*    DELETE gt_prcd WHERE knumh IS INITIAL.

    IF gt_prcd IS NOT INITIAL.
      SELECT knumh kbetr FROM konp INTO CORRESPONDING FIELDS OF TABLE gt_konp
        FOR ALL ENTRIES IN gt_prcd
        WHERE knumh = gt_prcd-knumh.
    ENDIF.

    SELECT * FROM knvp INTO CORRESPONDING FIELDS OF TABLE gt_knvp
      FOR ALL ENTRIES IN lt_vbrk WHERE kunnr = lt_vbrk-kunag
                                   AND parvw IN ('SH','WE').
  ENDIF.

  SORT: gt_knvp       BY kunnr,
        gt_t005t      BY land1,
        gt_t001w      BY adrnr,
        gt_tvfkt      BY fkart,
        gt_t001       BY adrnr,
        gt_konv       BY knumv kposn kschl,
        gt_knvp       BY kunnr,
        gt_tvko       BY vkorg,
        gt_j1branch   BY bukrs,
        gt_prcd       BY knumv kposn kschl,
        gt_konp       BY knumh,
        gt_adr6       BY addrnumber.

  SORT: gt_adrc BY addrnumber.
  DELETE ADJACENT DUPLICATES FROM gt_adrc COMPARING addrnumber.
  SORT: gt_adrc BY addrnumber.

  CLEAR: gs_hdr,        gt_hdr[].
  CLEAR: gs_docdtls,    gt_docdtls[].
  CLEAR: gs_sellerdtls, gt_sellerdtls[].
  CLEAR: gs_buyerdtls,  gt_buyerdtls[].
  CLEAR: gs_disptdtls,  gt_disptdtls[].
  CLEAR: gs_shipdtls,   gt_shipdtls[].
  CLEAR: gs_itemlist,   gt_itemlist[].
  CLEAR: gs_valdtls,    gt_valdtls[].
  CLEAR: gv_cur_val.

  LOOP AT lt_vbrk INTO ls_vbrk.

    gv_cur_val = ls_vbrk-kurrf.
*   Document Details.
    PERFORM get_docdtls USING ls_vbrk.

*   Buyer Details
    PERFORM get_buyerdtls USING ls_vbrk.

*   Shipping Details
    CLEAR: gs_shipdtls.
    PERFORM get_shipdtls USING ls_vbrk.
    IF gs_shipdtls IS INITIAL.
      READ TABLE gt_shipdtls TRANSPORTING NO FIELDS WITH KEY vbeln = gs_shipdtls-vbeln.
      IF sy-subrc NE 0.
        MOVE-CORRESPONDING gs_buyerdtls TO gs_shipdtls.
        APPEND gs_shipdtls TO gt_shipdtls.
      ENDIF.
    ENDIF.

  ENDLOOP.

  SORT: gt_adrc BY addrnumber,
        gt_kna1 BY kunnr,
        gt_vbrk BY vbeln.

  DELETE ADJACENT DUPLICATES FROM gt_adrc COMPARING addrnumber.

  SORT: gt_prcd  BY knumv kposn kschl,
        gt_konp  BY knumh.

  SORT: gt_hdr        BY vbeln,
        gt_disptdtls  BY vbeln werks,
        gt_sellerdtls BY vbeln,
        gt_transdtls  BY vbeln,
        gt_buyerdtls  BY vbeln,
        gt_shipdtls   BY vbeln.

*  "Itemlist
  CLEAR: gs_itemlist, gt_itemlist[].
  CLEAR: gv_spl_y2fx. "Prashanth.A.B 19.07.2022
  gt_prcd_cp[] = gt_prcd[].
  SORT: gt_prcd BY knumv kposn, gt_prcd_cp BY knumv kposn.

  LOOP AT lt_vbrk INTO ls_vbrk.
    CLEAR: lv_slno, lv_index.
    READ TABLE lt_vbrp TRANSPORTING NO FIELDS WITH KEY vbeln = ls_vbrk-vbeln BINARY SEARCH.
    IF sy-subrc = 0.
      lv_index = sy-tabix.
    ENDIF.

    DELETE lt_vbrp WHERE fkimg = 0. "Deleting all records having qty zero. because it has no value.

    LOOP AT lt_vbrp INTO ls_vbrp FROM lv_index WHERE vbeln = ls_vbrk-vbeln.
      CLEAR: gs_mara, gs_konv, gs_marc, gs_makt, gs_konp, gs_t001w,gs_adrc.
      CLEAR: gs_itemlist, gs_valdtls, gs_valdtls_cp.
      lv_slno = lv_slno + 1.
**    gs_valdtls-vbeln   = ls_vbrp-vbeln.
      gs_itemlist-vbeln  = ls_vbrp-vbeln.
      gs_itemlist-itemno = ls_vbrp-posnr.
      gs_itemlist-slno   = lv_slno.
      gs_itemlist-qty    = ls_vbrp-fkimg.
      gs_itemlist-unit   = ls_vbrp-vrkme.

      READ TABLE gt_mara INTO gs_mara WITH KEY matnr = ls_vbrp-matnr BINARY SEARCH.
      IF sy-subrc = 0.
        gs_itemlist-hsncd = gs_mara-bismt.
      ENDIF.

      gs_itemlist-isservc = 'N'.
      IF ls_vbrk-fkart = 'Y2ES' OR ls_vbrk-fkart = 'Y2DS'.
        gs_itemlist-isservc = 'Y'.
      ENDIF.


      READ TABLE gt_marc INTO gs_marc WITH KEY matnr = ls_vbrp-matnr
                                               werks = ls_vbrp-werks BINARY SEARCH .
      IF sy-subrc = 0.
        gs_itemlist-hsncd = gs_marc-steuc.
      ENDIF.

      READ TABLE gt_makt INTO gs_makt WITH KEY matnr = ls_vbrp-matnr BINARY SEARCH.
      IF sy-subrc = 0.
        gs_itemlist-prddesc = gs_makt-maktx.
      ENDIF.

      gt_prcd[] = gt_prcd_cp[].
      DELETE gt_prcd WHERE knumv NE ls_vbrk-knumv.

      DELETE gt_prcd WHERE kbetr = 0 AND kwert = 0.
*BOC Prashanth.A.B 21.07.2021
      IF ls_vbrk-fkart EQ  'Y2OS'.
        DELETE gt_prcd WHERE kschl = gv_ass1. "ZR01
        DELETE gt_prcd WHERE kschl = gv_ass5. "P101
      ENDIF.
*EOC Prashanth.A.B 21.07.2021
      lt_prcd[] = gt_prcd[]. "Prashanth.A.B 29.12.2021
      LOOP AT gt_prcd INTO gs_prcd WHERE knumv = ls_vbrk-knumv AND
                                         kposn = ls_vbrp-posnr AND
                                         ( kschl = gv_ass OR
                                           kschl = gv_ass1 OR
                                           kschl = gv_ass2 OR
                                           kschl = gv_ass3 OR
                                           kschl = gv_ass4 OR
                                           kschl = gv_ass5 OR
                                           kschl = gv_ass7 OR "(+) Prashanth.A.B 21.07.2021
                                           kschl = gv_subcontract ).
        IF ls_vbrk-waerk EQ 'INR'.
          gs_itemlist-unitprice = gs_prcd-kbetr.                          "UnitPrice
          gs_itemlist-totamt    = gs_prcd-kwert. "ls_vbrp-fkimg * gs_prcd-kbetr.          "TotAmt Line wise
          gs_itemlist-assamt    = gs_prcd-kwert. "ls_vbrp-netwr.          "AssAmt Line wise
**          gs_valdtls-assval     = gs_valdtls-assval + gs_itemlist-assamt. "AssAmt Header Wise
        ELSEIF ls_vbrk-waerk NE 'INR' AND gv_cur_val >= 1. "For Export Invoice
          IF ls_vbrk-fkart EQ  'Y2OS'.
            gv_cur_val = 1.

            gs_itemlist-totamt    = ( gs_prcd-kbetr * ls_vbrp-fkimg ) * gv_cur_val. "ls_vbrp-fkimg * gs_itemlist-unitprice .
            gs_itemlist-assamt    = gs_itemlist-totamt. "gs_itemlist-assamt * gv_cur_val.
          ELSE.
*            gs_itemlist-totamt    = gs_prcd-kwert * gv_cur_val. "ls_vbrp-fkimg * gs_itemlist-unitprice . "(-) Prashanth.A.B 24.11.2021
            gs_itemlist-unitprice =  gs_prcd-kbetr.                                            "(+) Prashanth.A.B 24.11.2021
            IF ls_vbrk-fkart =  'Y2FX'.
*BOC Prashanth.A.B 29.12.2021
              READ TABLE lt_prcd INTO ls_prcd WITH KEY kposn = ls_vbrp-posnr
                                                       kschl = gs_prcd-kschl
                                                       kinak = ''.
              IF sy-subrc = 0.
                DATA(lv_rate)  = ls_prcd-kbetr.
                DATA(lv_unit)  = ls_prcd-kpein.
                DATA(lv_curr)  = ls_prcd-waers.
                DATA(lv_curr1) = ls_prcd-waerk.
                IF lv_unit = 0.
                  lv_unit = 1.
                ENDIF.
              ENDIF.
*              DATA(lv_rate) =  lt_prcd[ kposn = ls_vbrp-posnr kschl = gs_prcd-kschl kinak = '' ]-kbetr.
*              DATA(lv_unit) =  lt_prcd[ kposn = ls_vbrp-posnr kschl = gs_prcd-kschl kinak = '' ]-kpein.
*              DATA(lv_curr) =  lt_prcd[ kposn = ls_vbrp-posnr kschl = gs_prcd-kschl kinak = '' ]-waers.
*              DATA(lv_curr1) = lt_prcd[ kposn = ls_vbrp-posnr kschl = gs_prcd-kschl kinak = '' ]-waerk.
*              IF lv_unit = 0.
*                lv_unit = 1.
*              ENDIF.
              lv_rate = ( lv_rate / lv_unit ) * ls_vbrp-kursk.
              gs_itemlist-totamt = lv_rate * ls_vbrp-fkimg.
*EOC Prashanth.A.B 29.12.2021
*              gs_itemlist-totamt    = ( ls_vbrp-fkimg * gs_itemlist-unitprice ) * gv_cur_val . "(+) Prashanth.A.B 24.11.2021
            ELSE.
              gs_itemlist-totamt    = gs_prcd-kwert * gv_cur_val. "ls_vbrp-fkimg * gs_itemlist-unitprice.
            ENDIF.
            gs_itemlist-assamt    = gs_itemlist-totamt. "gs_itemlist-assamt * gv_cur_val.
          ENDIF.
        ENDIF.

        IF ls_vbrk-fkart =  'Y2FX'.
          gs_itemlist-unitprice = gs_prcd-kbetr * gv_cur_val.
        ELSE.
          gs_itemlist-unitprice = gs_itemlist-assamt / ls_vbrp-fkimg. "gs_prcd-kbetr.
        ENDIF.
      ENDLOOP.

      "Discount "Z004
      CLEAR: gs_prcd.
      READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
                                               kposn = ls_vbrp-posnr
                                               kschl = gv_dis.
      IF sy-subrc = 0.
        READ TABLE gt_konp INTO gs_konp WITH KEY knumh  = gs_prcd-knumh BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_vbrk-waerk EQ 'INR'.
            gs_itemlist-discount = gs_prcd-kwert. "gs_konp-kbetr.
            gs_itemlist-totamt   = gs_itemlist-totamt - gs_itemlist-discount.

          ELSEIF ls_vbrk-waerk NE 'INR' AND gv_cur_val >= 1. "For Export Invoice
            IF ls_vbrk-fkart EQ  'Y2OS'.
*              gs_itemlist-discount = gs_prcd-kbetr * gv_cur_val.
*              gs_itemlist-totamt   = gs_itemlist-totamt - ( gs_prcd-kbetr * gv_cur_val ).
            ELSE.
              gs_itemlist-discount = gs_prcd-kbetr * gv_cur_val.
              gs_itemlist-totamt   = gs_itemlist-totamt - ( gs_prcd-kbetr * gv_cur_val ).
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

      "IGST Amt
      CLEAR: gs_prcd.
      READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
                                               kposn = ls_vbrp-posnr
                                               kschl = gv_igst.
      IF sy-subrc  = 0.
        gs_itemlist-gstrt   = gs_prcd-kbetr.  "IGST Rate

        IF ls_vbrk-waerk EQ 'INR'.
          gs_itemlist-igstamt = gs_prcd-kwert.  "IGST Amt
        ELSEIF ls_vbrk-waerk NE 'INR' AND gv_cur_val >= 1. "For Export Invoice
*          IF ls_vbrk-fkart NE 'Y2OS'.  "Since now on Y2OS also has igst amount
*            gs_itemlist-igstamt = ( ( gs_itemlist-totamt / 100 ) * gs_itemlist-gstrt ). "IGST Amt
           gs_itemlist-igstamt =  ( ( gs_itemlist-totamt * gs_itemlist-gstrt / 100 ) ). "IGST Amt (+) Prashanth.A.B 24.06.2023
*          ENDIF.
        ENDIF.

      ENDIF.

*BOC Prashanth.A.B 19.07.2022
      "IGST Amt
      CLEAR: gs_prcd.
      READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
                                               kposn = ls_vbrp-posnr
                                               kschl = gv_zxigst.
      IF sy-subrc  = 0.
        gs_itemlist-gstrt   = gs_prcd-kbetr.  "IGST Rate
        gv_spl_y2fx = gv_zxigst. "'zxigst'.
        IF ls_vbrk-waerk EQ 'INR'.
          gs_itemlist-igstamt = gs_prcd-kwert.  "IGST Amt
        ELSEIF ls_vbrk-waerk NE 'INR' AND gv_cur_val >= 1. "For Export Invoice
*          gs_itemlist-igstamt =  ( ( gs_itemlist-totamt / 100 ) * gs_itemlist-gstrt ). "IGST Amt
           gs_itemlist-igstamt =  ( ( gs_itemlist-totamt * gs_itemlist-gstrt / 100 ) ). "IGST Amt (+) Prashanth.A.B 24.06.2023
        ENDIF.
      ENDIF.
*EOC Prashanth.A.B 19.07.2022

      "For Export Invoice there wont be any SGST and CGST amount.
      "SGST Amt
      CLEAR: gs_prcd.
      READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
                                               kposn = ls_vbrp-posnr
                                               kschl = gv_sgst.
      IF sy-subrc  = 0.
        gs_itemlist-gstrt   = gs_prcd-kbetr. "SGST Rate
        gs_itemlist-sgstamt = gs_prcd-kwert. "SGST Amt
**        gs_valdtls-sgstval  = gs_valdtls-sgstval + gs_itemlist-sgstamt.
      ENDIF.

      "CGST Amt
      CLEAR: gs_prcd.
      READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
                                               kposn = ls_vbrp-posnr
                                               kschl = gv_cgst.
      IF sy-subrc  = 0.
        gs_itemlist-gstrt   = gs_itemlist-gstrt + gs_prcd-kbetr. "Adding SGST Rate and CGST Rat, GSTRT = SGST Rate + CGST Rate.
        gs_itemlist-cgstamt = gs_prcd-kwert.     "CGST Amt
      ENDIF.

      gs_itemlist-totitemval = gs_itemlist-totamt + gs_itemlist-igstamt
                                                  + gs_itemlist-sgstamt
                                                  + gs_itemlist-cgstamt.

*      To assign weather billing type is Service item or not
      IF ls_vbrk-fkart = 'Y2ES' AND ls_vbrk-fkart = 'Y2DS'.
        gs_itemlist-isservc = 'Y'.
      ENDIF.

      APPEND gs_itemlist TO gt_itemlist.

*     Seller Details
      PERFORM get_sellerdtls USING ls_vbrp.

      "Dispatch Details
      PERFORM get_dispatch_dtls USING ls_vbrp.

*     TranDtls Details
      PERFORM get_transport_dtls USING ls_vbrp.

    ENDLOOP.  "LOOP AT lt_vbrp INTO ls_vbrp WHERE vbeln = ls_vbrk-vbeln.

*    gs_hdr-freight
*    gs_hdr-specialcharge
*    gs_hdr-packingcharge
*    gs_hdr-refundclaim
    PERFORM get_hdrdtls USING ls_vbrk.

    "Finding ValueDetails.
************************************************
    PERFORM get_valdtls USING ls_vbrk.

*BOC Prashanth.A.B 19.07.2022
    "Adding Freight and Packing at header level
    IF ls_vbrk-fkart = 'Y2FX'.
      SELECT * FROM prcd_elements INTO CORRESPONDING FIELDS OF TABLE gt_prcd
        WHERE knumv = ls_vbrk-knumv AND
              kposn EQ '000000' AND
              kschl IN ( gv_sea, gv_air, gv_rod, gv_cor ).
      IF sy-subrc = 0.
        IF gv_spl_y2fx = gv_zxigst. "'zxigst'. "gv_spl_y2fx = 'zxigst'.
          READ TABLE gt_prcd INTO gs_prcd WITH KEY kposn = '000000'.
          IF sy-subrc = 0.
            READ TABLE gt_hdr INTO gs_hdr WITH KEY vbeln = ls_vbrk-vbeln.
            IF sy-subrc = 0.
*** Begin of Modification by SAPDEV - 04122022
* keep the freight calculation in a separate calc
* at item level. here let us have only IGST calc
*              gs_hdr-freight = gs_hdr-freight + ( gs_prcd-kbetr * ls_vbrk-kurrf ).
*              gs_hdr-igst = ( gs_hdr-freight / 100 ) * 18. "Always 18 Tax calculation for freight
*              MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix TRANSPORTING freight igst.
              DATA(lv_freight) = gs_prcd-kbetr * ls_vbrk-kurrf.
              gs_hdr-igst = ( lv_freight / 100 ) * 18. "Always 18 Tax calculation for freight
              MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix TRANSPORTING igst.
*** End of Modification by SAPDEV - 04122022
              READ TABLE gt_valdtls INTO gs_valdtls WITH KEY vbeln = gs_hdr-vbeln.
              IF sy-subrc = 0.
                gs_valdtls-igstval = gs_valdtls-igstval + gs_hdr-igst.
                gs_valdtls-totinvval   = gs_valdtls-totinvval      + gs_hdr-igst.
                gs_valdtls-totinvvalfc = gs_valdtls-totinvvalfc    + gs_hdr-igst.
                MODIFY gt_valdtls FROM gs_valdtls INDEX sy-tabix TRANSPORTING igstval totinvval totinvvalfc.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
*EOC Prashanth.A.B 19.07.2022


    "Adding Packing at header level
    SELECT * FROM prcd_elements INTO CORRESPONDING FIELDS OF TABLE gt_prcd
      WHERE knumv = ls_vbrk-knumv AND
" Begin of modification by SAPDEV on 16.02.2022 - Tax invoice Freight issue
" fetching header conditions only does not work
" as these are not always updated in the table
*            kposn = '000000'      AND
" instead fetch item conditions
            kposn NE '000000' AND
" End of modification by SAPDEV on 16.02.2022 - Tax invoice Freight issue
            kschl IN ( gv_sea, gv_air, gv_rod, gv_cor, gv_pak, gv_pf2 , gv_pak2 ).
    IF sy-subrc = 0.
      READ TABLE gt_hdr INTO gs_hdr WITH KEY vbeln = ls_vbrk-vbeln.
      IF sy-subrc = 0.
        lv_tabix = sy-tabix.

        LOOP AT gt_prcd INTO gs_prcd. "Freight charges like Air,Sea,Road.
          IF gs_prcd-kschl = gv_pak OR gs_prcd-kschl = gv_pak2. "Packing charges
*            gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kwert * ls_vbrk-kurrf ).
*            gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kbetr * ls_vbrk-kurrf ).
*BOC Prashanth.A.B 16.08.2021 TKT# 2294
* Begin of insertion by SAPDEV - 30122022
            IF gs_prcd-kawrt IS NOT INITIAL.
* End of insertion by SAPDEV - 30122022
              CASE ls_vbrk-fkart.
                WHEN 'Y2FX'.
*               gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kwert * ls_vbrk-kurrf )."(-) Prashanth.A.B 24.11.2021
*BOC Prashanth.A.B 24.11.2021
                  IF gs_prcd-kwert > 0.
                    gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kwert  * ls_vbrk-kurrf ). "(+) Prashanth.A.B 24.11.2021
                  ELSEIF gs_prcd-kbetr > 0.
                    gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kbetr  * ls_vbrk-kurrf ). "(+) Prashanth.A.B 24.11.2021
                  ENDIF.
*EOC Prashanth.A.B 24.11.2021
                WHEN OTHERS.
* Begin of modification by SAPDEV - 30122022
* when determining pack charge at item level
* use kwert because the header value is
* split by item based on qty/value ratio
* Old code
*                  gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kbetr * ls_vbrk-kurrf ).
* New code
                  gs_hdr-packingcharge = gs_hdr-packingcharge + ( gs_prcd-kwert * ls_vbrk-kurrf ).
* End of modification by SAPDEV - 30122022
              ENDCASE.
* Begin of insertion by SAPDEV - 30122022
            ENDIF.
*EOC Prashanth.A.B 16.08.2021 TKT# 2294
          ELSE.
*** Begin of Modification by SAPDEV - 04122022
* put back the old logic of calculating freight
* at item level but with some additional check
* to allow only summing up freight from
* prcd_elements with non-zero condition base value
*Commented by Prashanth.A.B 19.07.2022
***            gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ).
***BOC Prashanth.A.B 16.08.2021 TKT# 2294
**            CASE ls_vbrk-fkart.
**              WHEN 'Y2FX'.
***BOC Prashanth.A.B 24.11.2021
**                IF gs_prcd-kwert > 0.
**                  gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ). "(+) Prashanth.A.B 24.11.2021
**                ELSEIF gs_prcd-kbetr > 0.
**                  gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kbetr  * ls_vbrk-kurrf ). "(+) Prashanth.A.B 24.11.2021
**                ENDIF.
***EOC Prashanth.A.B 24.11.2021
**              WHEN OTHERS.
**                gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kbetr * ls_vbrk-kurrf ).
**            ENDCASE.
***EOC Prashanth.A.B 16.08.2021 TKT# 2294
*Commented by Prashanth.A.B 19.07.2022
            IF gs_prcd-kawrt IS NOT INITIAL.
              CASE ls_vbrk-fkart.
                WHEN 'Y2FX'.
                  IF gs_prcd-kwert > 0.
                    gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ). "(+) Prashanth.A.B 24.11.2021
                  ELSEIF gs_prcd-kbetr > 0.
                    gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kbetr  * ls_vbrk-kurrf ). "(+) Prashanth.A.B 24.11.2021
                  ENDIF.
                WHEN OTHERS.
* Begin of Modification by SAPDEV - 04122022
* when determining freight at item level
* use kwert because the header value is
* split by item based on qty/value ratio
*                  gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kbetr * ls_vbrk-kurrf ).
                  gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ).
* End of Modification by SAPDEV - 04122022
              ENDCASE.
            ENDIF.
*** End of Modification by SAPDEV - 04122022
          ENDIF.
        ENDLOOP.
        MODIFY gt_hdr FROM gs_hdr INDEX lv_tabix.
      ENDIF.
    ENDIF.
*    ENDIF.

*** Begin of deletion by SAPDEV - 04122022
**BOC Prashanth.A.B 19.07.2022
*    "Fetching freights from the line level if it is not available at line no 00000 level
*    "Freights for Domestic invoice    "Freight charges like Air,Sea,Road.
*    DATA:  lv_kwert TYPE prcd_elements-kwert.
*    IF gs_hdr-freight = 0.
*      LOOP AT gt_prcd INTO gs_prcd WHERE kschl = gv_sea OR
*                                         kschl = gv_air OR
*                                         kschl = gv_rod OR
*                                         kschl = gv_cor.
*        gs_hdr-freight =  gs_hdr-freight + ( gs_prcd-kbetr  * ls_vbrk-kurrf ).
*        lv_kwert       = gs_hdr-freight.
*      ENDLOOP.
*      READ TABLE gt_hdr INTO gs_hdr WITH KEY vbeln = ls_vbrk-vbeln.
*      IF sy-subrc = 0.
*        gs_hdr-freight = lv_kwert.
*        MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix TRANSPORTING freight.
*      ENDIF.
*    ENDIF.
**EOC Prashanth.A.B 19.07.2022
*
**BOC Prashanth.A.B 19.07.2022
*    "Logic to find the frieght value at Invoice level
*    SELECT * FROM prcd_elements INTO CORRESPONDING FIELDS OF TABLE gt_prcd
*      WHERE knumv = ls_vbrk-knumv AND
*            kposn = '000000'.
*    IF sy-subrc = 0 AND gv_spl_y2fx NE gv_zxigst. "'zxigst'. gv_spl_y2fx NE 'zxigst'. "lv_splcase NE 'zxigst'.
*      READ TABLE gt_hdr INTO gs_hdr WITH KEY vbeln = ls_vbrk-vbeln.
*      IF sy-subrc = 0.
*        READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv.
*        IF sy-subrc = 0.
*          IF ls_vbrk-kurrf NE 0. "forien curency
*            gs_hdr-freight = gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ).
*          ELSE.
*            gs_hdr-freight = gs_prcd-kwert.
*          ENDIF.
*          MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix TRANSPORTING freight.
*        ENDIF.
*        READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
*                                                 kschl = gv_pak.
*        IF sy-subrc = 0.
*          IF ls_vbrk-kurrf NE 0. "forien curency
*            gs_hdr-freight = gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ).
*          ELSE.
*            gs_hdr-freight = gs_prcd-kwert.
*          ENDIF.
*          MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix TRANSPORTING freight.
*        ENDIF.
*        READ TABLE gt_prcd INTO gs_prcd WITH KEY knumv = ls_vbrk-knumv
*                                                 kschl = gv_pak2.
*        IF sy-subrc = 0.
*          IF ls_vbrk-kurrf NE 0. "forien curency
*            gs_hdr-freight = gs_hdr-freight + ( gs_prcd-kwert * ls_vbrk-kurrf ).
*          ELSE.
*            gs_hdr-freight = gs_prcd-kwert.
*          ENDIF.
*          MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix TRANSPORTING freight.
*        ENDIF.
*      ENDIF.
*    ENDIF.
**    CLEAR: gv_spl_y2fx.
**EOC Prashanth.A.B 19.07.2022
*** End of deletion by SAPDEV - 04122022

    READ TABLE gt_valdtls INTO gs_valdtls WITH KEY vbeln = ls_vbrk-vbeln.
    IF sy-subrc  = 0.
      lv_tabix = sy-tabix.
      READ TABLE gt_hdr INTO gs_hdr WITH KEY vbeln = ls_vbrk-vbeln.
      IF sy-subrc = 0.
        gs_valdtls-totinvval   = gs_valdtls-totinvval   + ( gs_hdr-freight + gs_hdr-packingcharge ).
        gs_valdtls-totinvvalfc = gs_valdtls-totinvvalfc + ( gs_hdr-freight + gs_hdr-packingcharge ).
*        MODIFY gt_valdtls FROM gs_valdtls INDEX lv_tabix TRANSPORTING totinvval totinvvalfc. "(-) Prashanth.A.B 06022023
        MODIFY gt_valdtls FROM gs_valdtls INDEX lv_tabix TRANSPORTING totinvval totinvvalfc igstval.
      ENDIF.
    ENDIF.
  ENDLOOP.  "LOOP AT lt_vbrk INTO ls_vbrk.
*BOC Prashanth.A.B 06022023
*  Calcualting IGST for Packing charges
  IF ls_vbrk-fkart =  'Y2FX'.
    READ TABLE gt_hdr INTO gs_hdr WITH KEY vbeln = ls_vbrk-vbeln.
    IF sy-subrc = 0.
      DATA(lv_packing_igst) = ( gs_hdr-packingcharge / 100 ) * 18.
      gs_hdr-igst = gs_hdr-igst + lv_packing_igst.
      MODIFY gt_hdr FROM gs_hdr INDEX sy-tabix.

      READ TABLE gt_valdtls INTO gs_valdtls WITH KEY vbeln = ls_vbrk-vbeln.
      IF sy-subrc  = 0.
        gs_valdtls-igstval = gs_valdtls-igstval + lv_packing_igst.
        MODIFY gt_valdtls FROM gs_valdtls INDEX sy-tabix.
      ENDIF.
    ENDIF.
  ENDIF.
*EOC Prashanth.A.B 06022023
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

  DATA: lv_vbeln TYPE vbeln_vf.

  lv_vbeln = gs_output-vbeln.

  READ TABLE gt_output INTO gs_output WITH KEY vbeln = lv_vbeln.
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
      WHERE vbeln = gs_output-vbeln.

    CLEAR ls_irn.
    APPEND ls_irn TO lt_irn.

    CLEAR ls_irn.
    ls_irn-fname  = '  Billing No:'.
    ls_irn-fvalue = ls_inv_proc-vbeln.
    IF ls_inv_proc-vbeln IS INITIAL.
      ls_irn-fvalue = gs_output-vbeln.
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

    CLEAR ls_irn.
    ls_irn-fname  = '  E-WayNo   :'.
    ls_irn-fvalue = ls_inv_proc-eway_no.
    IF ls_inv_proc-eway_no IS INITIAL.
      ls_irn-fvalue = 'NA'.
    ENDIF.
    APPEND ls_irn TO lt_irn.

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
FORM get_shipdtls  USING    ls_vbrk TYPE vbrk.
  DATA: lv_addr1 TYPE string,
        lv_addr2 TYPE string,
        lv_tabix TYPE sy-tabix.

  DATA: lt_vbfa  TYPE STANDARD TABLE OF vbfa,
        lt_vbfa2 TYPE STANDARD TABLE OF vbfa,
        lt_likp  TYPE STANDARD TABLE OF likp,
        lt_kna1  TYPE STANDARD TABLE OF kna1,
        lt_adrc  TYPE STANDARD TABLE OF ty_adrc.

  " Local Buffers
  DATA: ls_vbfa  TYPE vbfa,
        ls_vbfa2 TYPE vbfa,
        ls_likp  TYPE likp,
        ls_kna1  TYPE kna1,
        ls_adrc  TYPE ty_adrc.

  lt_vbfa[] = gt_vbfa[].
  lt_likp[] = gt_likp[].
  lt_kna1[] = gt_kna1[].

  SORT: gt_vbrk BY vbeln,
        gt_vbfa BY vbelv,
        gt_kna1 BY kunnr.

  CLEAR: lv_addr1, lv_addr2, gs_shipdtls.
  READ TABLE gt_vbrk INTO gs_vbrk WITH KEY vbeln = ls_vbrk-vbeln BINARY SEARCH.
  IF sy-subrc  = 0.
    CLEAR: ls_vbfa, ls_likp.
    "Steps to delete records from vbfa whoose records not present in likp.
    DELETE lt_vbfa WHERE vbeln NE gs_vbrk-vbeln.
    lt_vbfa2[] = lt_vbfa[].

    SORT: gt_likp BY vbeln.

    LOOP AT lt_vbfa INTO ls_vbfa.
      lv_tabix = sy-tabix.
      READ TABLE gt_likp INTO gs_likp WITH KEY vbeln = ls_vbfa-vbelv BINARY SEARCH.
      IF sy-subrc EQ 0.
        "not deleting lt_vbfa2
      ELSE.
        DELETE lt_vbfa2 WHERE vbelv = ls_vbfa-vbelv.
      ENDIF.
    ENDLOOP.

    lt_vbfa[] = lt_vbfa2[].

    SORT: lt_vbfa BY vbelv,
          gt_likp BY vbeln,
          gt_kna1 BY kunnr,
          gt_adrc BY addrnumber.

    READ TABLE lt_vbfa INTO ls_vbfa WITH KEY vbeln = ls_vbrk-vbeln BINARY SEARCH.
    READ TABLE gt_likp INTO gs_likp WITH KEY vbeln = ls_vbfa-vbelv BINARY SEARCH.

    READ TABLE gt_kna1 INTO gs_kna1 WITH KEY kunnr = gs_likp-kunnr BINARY SEARCH. "ls_vbrk-kunag BINARY SEARCH.
    IF sy-subrc = 0.
      lt_adrc[] = gt_adrc[].
      DELETE lt_adrc WHERE addrnumber NE gs_kna1-adrnr.
      READ TABLE lt_adrc INTO ls_adrc WITH KEY addrnumber = gs_kna1-adrnr.
      IF sy-subrc = 0.
        gs_shipdtls-adrnr = gs_vbrk-kunrg.                  "(+) Prashanth.A.B 04.06.2021
        SHIFT gs_shipdtls-adrnr LEFT DELETING LEADING '0'.  "(+) Prashanth.A.B 04.06.2021
        gs_shipdtls-gstin = gs_kna1-stcd3. "GSTIN
        gs_shipdtls-vbeln = ls_vbrk-vbeln.
        gs_shipdtls-lglnm = ls_adrc-name1.
        gs_shipdtls-trdnm = ls_adrc-name1.
*          gs_shipdtls-addr1 = ls_adrc-name1.
        CLEAR lv_addr1.
        CONCATENATE ls_adrc-house_num1 ls_adrc-roomnumber ls_adrc-floor ls_adrc-street ls_adrc-building INTO lv_addr1 SEPARATED BY ' '.
        gs_shipdtls-addr1 = lv_addr1. "ls_adrc-name1.
        gs_shipdtls-addr2 = lv_addr1. "ls_adrc-str_suppl3.
        CONDENSE: gs_shipdtls-addr1, gs_shipdtls-addr2, ls_adrc-str_suppl3.

        IF ls_adrc-str_suppl3 IS NOT INITIAL.
          gs_shipdtls-addr2 = ls_adrc-str_suppl3.
        ENDIF.
        CONDENSE: gs_shipdtls-addr1, gs_shipdtls-addr2.

        gs_shipdtls-loc   = ls_adrc-city1. "ls_adrc-location.
        gs_shipdtls-pin   = ls_adrc-post_code1.
        gs_shipdtls-stcd  = ls_adrc-region.
        gs_shipdtls-country = ls_adrc-country.

        CLEAR: gv_export_inv.
        IF gs_shipdtls-country NE 'IN'.
          gv_export_inv = 'TRUE'.
          gs_shipdtls-gstin = 'URP'.
          gs_shipdtls-pin = '99'.
        ENDIF.
        APPEND gs_shipdtls TO gt_shipdtls.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_BUYERDTLS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_VBRK
*&---------------------------------------------------------------------*
FORM get_buyerdtls  USING  ls_vbrk TYPE vbrk.
  DATA: lv_addr1 TYPE string,
        lv_addr2 TYPE string.
  CLEAR: gs_buyerdtls.
  CLEAR: lv_addr2, gs_buyerdtls.
  CLEAR: gs_vbrk, gs_kna1, gs_adrc.
  READ TABLE gt_vbrk INTO gs_vbrk WITH KEY vbeln = ls_vbrk-vbeln. " BINARY SEARCH.
  IF sy-subrc  = 0.
    READ TABLE gt_kna1 INTO gs_kna1 WITH KEY kunnr = gs_vbrk-kunag. " BINARY SEARCH.
    IF sy-subrc = 0.
      READ TABLE gt_adrc INTO gs_adrc WITH KEY addrnumber = gs_kna1-adrnr. " BINARY SEARCH.
      IF sy-subrc = 0.
        gs_buyerdtls-adrnr = gs_vbrk-kunrg.                   "(+) Prashanth.A.B 04.06.2021
        SHIFT gs_buyerdtls-adrnr LEFT DELETING LEADING '0'.   "(+) Prashanth.A.B 04.06.2021
        gs_buyerdtls-gstin = gs_kna1-stcd3. "GSTIN
        gs_buyerdtls-vbeln = ls_vbrk-vbeln.
        gs_buyerdtls-lglnm = gs_adrc-name1.
        gs_buyerdtls-trdnm = gs_adrc-name1.

        CLEAR: lv_addr1.
        CONCATENATE gs_adrc-house_num1 gs_adrc-roomnumber gs_adrc-floor gs_adrc-street gs_adrc-building INTO lv_addr1 SEPARATED BY ' '.
        gs_buyerdtls-addr1 = lv_addr1.
        gs_buyerdtls-addr2 = lv_addr1. "gs_adrc-name1.

        CONDENSE: gs_buyerdtls-addr1, gs_buyerdtls-addr2, gs_adrc-str_suppl3.
        IF gs_adrc-str_suppl3 IS NOT INITIAL.
          gs_buyerdtls-addr2 = gs_adrc-str_suppl3. "Assigning same addr1 to addr2 if addrs1 is blank
        ENDIF.

        gs_buyerdtls-loc    = gs_adrc-city1. "gs_adrc-location.
        gs_buyerdtls-pin    = gs_adrc-post_code1.
        gs_buyerdtls-stcd   = gs_adrc-region.
        gs_buyerdtls-ph     = gs_adrc-tel_number.
        gs_buyerdtls-em     = gs_adrc-flagcomm6.
*          gs_buyerdtls-pos    = gc_null.
        gs_buyerdtls-country = gs_adrc-country.
        IF gs_adrc-country NE 'IN'.
          gs_buyerdtls-gstin = 'URP'.
          gs_buyerdtls-pos   = '96'.
          gs_buyerdtls-pin   = '999999'.
          gs_buyerdtls-stcd  = '96'.
*BOC 24.06.2021 Prashanth.A.B
          READ TABLE gt_t005t INTO gs_t005t WITH KEY land1 = gs_adrc-country.
          IF sy-subrc = 0.
            gs_buyerdtls-loc = gs_t005t-landx.
          ENDIF.
*EOC 24.06.2021 Prashanth.A.B
        ENDIF.
        READ TABLE gt_t005t INTO gs_t005t WITH KEY land1 = gs_adrc-country.
        IF sy-subrc = 0.
          gs_buyerdtls-country = gs_t005t-landx.
        ENDIF.
        APPEND gs_buyerdtls TO gt_buyerdtls.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_DOCDTLS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_VBRK
*&---------------------------------------------------------------------*
FORM get_docdtls  USING  ls_vbrk TYPE vbrk.
  "Doc Details
  gs_docdtls-vbeln = ls_vbrk-vbeln.
  gs_docdtls-typ   = ls_vbrk-fkart.

  READ TABLE gt_tvfkt INTO gs_tvfkt WITH KEY fkart = ls_vbrk-fkart BINARY SEARCH.
  IF sy-subrc = 0.
    gs_docdtls-typ = gs_tvfkt-vtext.
  ENDIF.

  CASE ls_vbrk-fkart.
    WHEN 'G2' OR 'Y2G2' OR 'RE'.
      gs_docdtls-typ = 'CRN'. "gv_invoice_code. "'CRN'.
    WHEN 'L2' OR 'Y2L2'.
      gs_docdtls-typ = 'DBN'.
    WHEN OTHERS.
      READ TABLE gt_fkart INTO gs_fkart WITH KEY fkart = ls_vbrk-fkart.
      IF sy-subrc = 0.
        gs_docdtls-typ = gc_invoice_code. "'INV'.
      ENDIF.
  ENDCASE.

  gs_docdtls-no    = ls_vbrk-vbeln.
  gs_docdtls-dt    = ls_vbrk-fkdat.
  CONCATENATE ls_vbrk-fkdat+6(2)  ls_vbrk-fkdat+4(2) ls_vbrk-fkdat+0(4) INTO gs_docdtls-dt SEPARATED BY '/'.
  APPEND gs_docdtls TO gt_docdtls.
  CLEAR: gs_docdtls.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_TRANSPORT_DTLS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_VBRP_VBELN
*&---------------------------------------------------------------------*
FORM get_transport_dtls  USING ls_vbrp TYPE vbrp.
  DATA: ls_vbrk TYPE vbrk. "(+) Prashanth.A.B 16.06.2021
*  DATA: lv_sezunit_str TYPE string VALUE 'SEZ UNIT'. "(+) Prashanth.A.B 22.06.2021
  SORT: gt_transdtls BY vbeln.

  READ TABLE gt_transdtls TRANSPORTING NO FIELDS WITH KEY vbeln = ls_vbrp-vbeln BINARY SEARCH.
  IF sy-subrc NE 0.
    CLEAR: gs_transdtls.
    gs_transdtls-vbeln = ls_vbrp-vbeln. "ls_vbrk-vbeln.
    gs_transdtls-taxsch = 'GST'.
    gs_transdtls-suptyp = 'B2B'.    "(+) Prashanth.A.B 16.06.2021

*    IF gs_output-fkart = 'Y2SN'.                               "(-) Prashanth.A.B 07.01.2021
    IF gs_output-fkart = 'Y2SN' OR gs_output-fkart = 'Y2IT'.    "(+) Prashanth.A.B 07.01.2021
      gs_transdtls-suptyp = 'CHL'.
    ENDIF.

    gs_transdtls-regrev = 'N'.
    "Checkig invoice is Export invoice or not.
    READ TABLE gt_shipdtls INTO gs_shipdtls WITH KEY vbeln = ls_vbrp-vbeln.
    IF sy-subrc = 0.
      TRANSLATE gs_shipdtls-country TO UPPER CASE.
      IF gs_shipdtls-country NE 'IN' AND gs_shipdtls-country NE 'IND'.
        gs_transdtls-suptyp = 'EXPWOP'.
        IF gs_vbrk-fkart = 'Y2FX' OR gs_vbrk-fkart = 'Y3FX' OR gs_vbrk-fkart = 'Y2OS'.
          READ TABLE gt_itemlist INTO gs_itemlist WITH KEY vbeln = ls_vbrp-vbeln.
          IF sy-subrc = 0 AND gs_itemlist-igstamt NE 0.
            gs_transdtls-suptyp = 'EXPWP'.
          ENDIF.
        ENDIF.
      ENDIF.
*BOC 06.22.2021 Prashanth.A.B
*      FIND lv_sezunit_str IN gs_shipdtls-addr1.
*      IF sy-subrc = 0.
*        gs_transdtls-suptyp = 'SEZWOP'.
*      ENDIF.
*      FIND lv_sezunit_str IN gs_shipdtls-addr2.
*      IF sy-subrc = 0.
*        gs_transdtls-suptyp = 'SEZWOP'.
*      ENDIF.
*EOC 06.22.2021 Prashanth.A.B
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
*& text
*&---------------------------------------------------------------------*
*&      --> LS_VBRP
*&---------------------------------------------------------------------*
FORM get_dispatch_dtls  USING  ls_vbrp TYPE vbrp.
  DATA: lv_addr1 TYPE string,
        lv_addr2 TYPE string.
  SORT: gt_disptdtls BY vbeln.
  READ TABLE gt_disptdtls TRANSPORTING NO FIELDS WITH KEY vbeln = ls_vbrp-vbeln
                                                          werks = ls_vbrp-werks BINARY SEARCH.
  IF sy-subrc NE 0.
    READ TABLE gt_t001w INTO gs_t001w WITH KEY werks = ls_vbrp-werks.
    IF sy-subrc = 0.
      READ TABLE gt_adrc INTO gs_adrc WITH KEY addrnumber = gs_t001w-adrnr.
      IF sy-subrc = 0.
        gs_disptdtls-vbeln = ls_vbrp-vbeln.
        gs_disptdtls-werks = ls_vbrp-werks.
*              gs_disptdtls-addr1 = gs_t001w-stras.
*              gs_disptdtls-addr2 = gs_t001w-ort01.
        CONDENSE: gs_sellerdtls-addr1, gs_sellerdtls-addr2, gs_adrc-str_suppl3.
        CLEAR lv_addr1.
        CONCATENATE gs_adrc-house_num1 gs_adrc-roomnumber gs_adrc-floor gs_adrc-street gs_adrc-building INTO lv_addr1 SEPARATED BY ' '.
        gs_disptdtls-addr1 = lv_addr1. "gs_t001w-stras.
        gs_disptdtls-addr2 = lv_addr1. "gs_t001w-ort01.

        IF gs_adrc-str_suppl3 IS INITIAL.
          gs_disptdtls-addr2 = gs_disptdtls-addr1.
        ENDIF.
        CONDENSE: gs_disptdtls-addr1, gs_disptdtls-addr2.

        gs_disptdtls-loc   = gs_adrc-city1. "gs_adrc-location.
        gs_disptdtls-pin   = gs_adrc-post_code1.
        gs_disptdtls-stcd  = gs_adrc-region.
        gs_disptdtls-nm    = gs_adrc-name1.
        APPEND gs_disptdtls TO gt_disptdtls.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_SELLERDTLS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LS_VBRP
*&---------------------------------------------------------------------*
FORM get_sellerdtls  USING  ls_vbrp TYPE vbrp.

  DATA: lv_addr1 TYPE string,
        lv_addr2 TYPE string.

  READ TABLE gt_sellerdtls TRANSPORTING NO FIELDS WITH KEY vbeln = ls_vbrp-vbeln.
  IF sy-subrc NE 0.
    CLEAR: gs_sellerdtls.

    READ TABLE gt_t001w INTO gs_t001w WITH KEY werks = ls_vbrp-werks BINARY SEARCH.
    IF sy-subrc = 0.
      READ TABLE gt_adrc INTO gs_adrc WITH KEY addrnumber = gs_t001w-adrnr BINARY SEARCH.
      IF sy-subrc = 0.

        gs_sellerdtls-vbeln = ls_vbrp-vbeln. "ls_vbrk-vbeln.
        READ TABLE gt_j1branch INTO gs_j1branch WITH KEY branch = ls_vbrp-werks.
        IF sy-subrc = 0.
          gs_sellerdtls-gstin = gs_j1branch-gstin.
        ENDIF.
        gs_sellerdtls-lglnm = gs_adrc-name1.                             "Legal Name
        gs_sellerdtls-trdnm = gs_adrc-name1.                             "Trade Name

        CLEAR lv_addr1.
        CONCATENATE gs_adrc-house_num1 gs_adrc-roomnumber gs_adrc-floor gs_adrc-street gs_adrc-building INTO lv_addr1 SEPARATED BY ' '.
*            gs_sellerdtls-addr1 = gs_t001w-stras.                             "address
*            gs_sellerdtls-addr2 = gs_t001w-ort01.

        gs_sellerdtls-addr1 = lv_addr1. "gs_adrc-name1.
        gs_sellerdtls-addr2 = lv_addr1. "gs_adrc-str_suppl3.
        CONDENSE: gs_sellerdtls-addr1, gs_sellerdtls-addr2, gs_adrc-str_suppl3.

        IF gs_adrc-str_suppl3 IS NOT INITIAL.
          gs_sellerdtls-addr2 = gs_adrc-str_suppl3.
        ENDIF.
        CONDENSE: gs_sellerdtls-addr1, gs_sellerdtls-addr2.

        gs_sellerdtls-loc  = gs_adrc-city1.                             "Location
        gs_sellerdtls-pin  = gs_t001w-pstlz. "gs_adrc-post_code1.        "Pin Code
        gs_sellerdtls-stcd = gs_adrc-region.                            "State Code
        gs_sellerdtls-ph   = gs_adrc-tel_number.                        "Phone Number
        gs_sellerdtls-em   = gs_adrc-flagcomm6.                         "Email Address
*         gs_sellerdtls-pos        "Pos
        APPEND gs_sellerdtls TO gt_sellerdtls.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_VALDTLS
*&---------------------------------------------------------------------*

FORM get_valdtls  USING  ls_vbrk TYPE vbrk.
  "Finding summing all Itemvalues to show summary of items in Value deatils section of JSON
  CLEAR: gs_valdtls_cp.
  LOOP AT gt_itemlist INTO gs_itemlist WHERE vbeln = ls_vbrk-vbeln.
    gs_valdtls-vbeln       = gs_itemlist-vbeln.
    gs_valdtls-assval      = gs_valdtls-assval         + gs_itemlist-assamt. "totamt and assamt are same
    gs_valdtls-discount    = gs_valdtls-discount       + gs_itemlist-discount.
    gs_valdtls-sgstval     = gs_valdtls-sgstval        + gs_itemlist-sgstamt.
    gs_valdtls-cgstval     = gs_valdtls-cgstval        + gs_itemlist-cgstamt.
    gs_valdtls-igstval     = gs_valdtls-igstval        + gs_itemlist-igstamt.
    gs_valdtls-totinvval   = gs_valdtls-totinvval      + gs_itemlist-totitemval.
    gs_valdtls-totinvvalfc = gs_valdtls-totinvvalfc    + gs_itemlist-totitemval.
  ENDLOOP.
  APPEND gs_valdtls TO gt_valdtls.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_HDRDTLS
*&---------------------------------------------------------------------*
FORM get_hdrdtls  USING ls_vbrk TYPE vbrk.
  DATA: lt_vbrp TYPE STANDARD TABLE OF vbrp,
        ls_vbrp TYPE vbrp.

*    APPEND LINES OF gt_vbrp TO  lt_vbrp.
  lt_vbrp[] = gt_vbrp[].
  DELETE lt_vbrp WHERE vbeln NE ls_vbrk-vbeln.

  gs_hdr-vbeln = ls_vbrk-vbeln.


  DELETE lt_vbrp WHERE fkimg = 0. "Deleting all records having qty zero. because it has no value.

  READ TABLE lt_vbrp INTO ls_vbrp WITH KEY vbeln = ls_vbrk-vbeln.
  IF sy-subrc = 0.
    gs_hdr-unitcode = ls_vbrp-werks.     "UnitCode "Plant Name
  ENDIF.

  SORT: gt_tvko BY vkorg,
        gt_adr6 BY addrnumber.

  "Hdr Details
  READ TABLE gt_tvko INTO gs_tvko WITH KEY vkorg = ls_vbrk-vkorg BINARY SEARCH.
  IF sy-subrc = 0.
    READ TABLE gt_adr6 INTO gs_adr6 WITH KEY addrnumber = gs_tvko-adrnr BINARY SEARCH.
    IF sy-subrc = 0.
      gs_hdr-email    = gs_adr6-smtp_addr. "Email
    ENDIF.
  ENDIF.
  gs_hdr-custinvno = ls_vbrk-xblnr. "gc_null.
  gs_hdr-bukrs = ls_vbrk-bukrs. "(+) Prashanth.A.B 04.06.2021

  APPEND gs_hdr TO gt_hdr.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form UPDATE_SHIP_TO_NAME
*&---------------------------------------------------------------------*
FORM update_ship_to_name  USING  ls_output       TYPE ty_output
                                 lv_shipto_name  TYPE kna1-name1.
  DATA: lv_addr1 TYPE string,
        lv_addr2 TYPE string,
        lv_tabix TYPE sy-tabix.

  DATA: lt_vbfa  TYPE STANDARD TABLE OF vbfa,
        lt_vbfa2 TYPE STANDARD TABLE OF vbfa,
        lt_likp  TYPE STANDARD TABLE OF likp,
        lt_kna1  TYPE STANDARD TABLE OF ty_kna1,
        lt_adrc  TYPE STANDARD TABLE OF ty_adrc.

  " Local Buffers
  DATA: ls_vbfa  TYPE vbfa,
        ls_vbfa2 TYPE vbfa,
        ls_likp  TYPE likp,
        ls_kna1  TYPE ty_kna1,
        ls_adrc  TYPE ty_adrc.

  lt_vbfa[] = gt_vbfa[].
  lt_likp[] = gt_likp[].
  lt_kna1[] = gt_kna1[].


  CLEAR: lv_addr1, lv_addr2, gs_shipdtls.
  READ TABLE gt_vbrk INTO gs_vbrk WITH KEY vbeln = ls_output-vbeln BINARY SEARCH.
  IF sy-subrc  = 0.
    CLEAR: ls_vbfa, ls_likp.
    "Steps to delete records from vbfa whoose records not present in likp.
    DELETE lt_vbfa WHERE vbeln NE gs_vbrk-vbeln.
    lt_vbfa2[] = lt_vbfa[].

    SORT: lt_vbfa BY vbeln.
    DELETE ADJACENT DUPLICATES FROM lt_vbfa COMPARING vbelv.

    LOOP AT lt_vbfa INTO ls_vbfa.
      lv_tabix = sy-tabix.

      READ TABLE gt_likp INTO gs_likp WITH KEY vbeln = ls_vbfa-vbelv BINARY SEARCH.
      IF sy-subrc EQ 0.
        "not deleting lt_vbfa2
      ELSE.
        DELETE lt_vbfa2 WHERE vbelv = ls_vbfa-vbelv.
      ENDIF.
    ENDLOOP.

    lt_vbfa[] = lt_vbfa2[].
    lt_likp[] = gt_likp[].
    lt_kna1[] = gt_kna1[].


    READ TABLE lt_vbfa INTO ls_vbfa WITH KEY vbeln = ls_output-vbeln. "ls_vbrk-vbeln BINARY SEARCH.
    DELETE lt_likp WHERE vbeln NE ls_vbfa-vbelv.

    READ TABLE lt_likp INTO ls_likp WITH KEY vbeln = ls_vbfa-vbelv.
    DELETE lt_kna1 WHERE kunnr NE ls_likp-kunnr.

    READ TABLE lt_kna1 INTO ls_kna1 WITH KEY kunnr = ls_likp-kunnr. "ls_vbrk-kunag BINARY SEARCH.
    IF sy-subrc = 0.
      lt_adrc[] = gt_adrc[].
      DELETE lt_adrc WHERE addrnumber NE ls_kna1-adrnr.
      READ TABLE lt_adrc INTO ls_adrc WITH KEY addrnumber = ls_kna1-adrnr.
      IF sy-subrc = 0.
        CLEAR lv_addr1.
        "CONCATENATE ls_adrc-house_num1 ls_adrc-roomnumber ls_adrc-floor ls_adrc-street ls_adrc-building INTO lv_addr1 SEPARATED BY ' '.
        "gs_shipdtls-addr1 = lv_addr1. "ls_adrc-name1.
        lv_shipto_name = ls_adrc-name1. "lv_addr1.
        CONDENSE: lv_shipto_name.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_transport_det
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM get_transport_det USING p_vbeln TYPE vbrk-vbeln.

  SELECT SINGLE * FROM vbfa INTO gs_vbfa WHERE vbeln = p_vbeln AND vbtyp_v = 'J'.
  IF sy-subrc = 0.
    SELECT SINGLE * FROM vbpa INTO gs_vbpa WHERE vbeln = gs_vbfa-vbelv AND parvw = 'SP'.
    IF sy-subrc = 0.
      SELECT SINGLE * FROM abusinesspartner INTO gs_abuspartner WHERE supplier = gs_vbpa-lifnr.
      IF sy-subrc  = 0.
        "Getting GSTIN of vendor/Trnsporter.
        SELECT SINGLE * FROM dfkkbptaxnum INTO gs_dfkkbptaxnum WHERE partner = gs_abuspartner-businesspartner.
        "Getting name of the Business Partner
        SELECT SINGLE * FROM but020 INTO gs_but020 WHERE partner = gs_abuspartner-businesspartner.
        IF sy-subrc = 0.
          SELECT SINGLE * FROM adrc INTO gs_bpadrc WHERE addrnumber = gs_but020-addrnumber.
          IF sy-subrc = 0.

          ENDIF.
        ENDIF.


      ENDIF.
    ENDIF.
  ENDIF.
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

*BOC Prashanth.A.B 04.06.2021
  CLEAR: gv_element_type.
  gv_element = 'CompanyCode'. gv_element_value = gs_hdr-bukrs . "gv_element_type = gc_number. "gs_hdr-custinvno.
  PERFORM create_json_element USING gv_element gv_element_value  gv_element_type gv_element_last.
*EOC Prashanth.A.B 04.06.2021
ENDFORM.

*&---------------------------------------------------------------------*
*& Form DB_ENTRY_IN_TAB_ZEINV_PROC
*&---------------------------------------------------------------------*
FORM db_entry_in_tab_zeinv_proc  USING ls_output TYPE ty_output.
  DATA: gv_return(1)  TYPE c,
        lv_tabix      TYPE sy-tabix,
        ls_zeinv_proc TYPE zeinv_proc,
        lv_filename   TYPE string.

*  IMPORT gv_return TO gv_return FROM MEMORY ID 'ZEINVOICE_FILE_CREATED'.
*  IF gv_return  = 'X'.
  CLEAR: ls_zeinv_proc.
  READ TABLE gt_output INTO gs_output WITH KEY vbeln = ls_output-vbeln.
  IF sy-subrc = 0.
    lv_tabix = sy-tabix.
    gs_output-status = 'PDF'.

    CONCATENATE ls_output-vbeln '.pdf' INTO lv_filename.
    TRANSLATE lv_filename TO LOWER CASE.
    gs_output-filename_pdf = lv_filename.
    ls_zeinv_proc-filename_pdf = lv_filename.

    CONCATENATE ls_output-vbeln '.json' INTO lv_filename.
    TRANSLATE lv_filename TO LOWER CASE.
    gs_output-filename_xml = lv_filename.

    gs_output-msg2 = 'IRN Processing'.

*        CONCATENATE gv_out_json_pdf lv_filename INTO lv_filename SEPARATED BY '/'.
*        TRANSLATE lv_filename TO LOWER CASE.

    MODIFY gt_output FROM gs_output INDEX lv_tabix
    TRANSPORTING ack_no irn_no filename_xml filename_pdf status msg2.

*        READ TABLE gt_output INTO gs_output WITH KEY vbeln = ls_output-vbeln.
*        IF sy-subrc = 0.
*          MODIFY gt_output FROM gs_output INDEX lv_tabix
*          TRANSPORTING ack_no irn_no filename_xml filename_pdf status msg2.
*        ENDIF.

    "Assign colors to row of ALV output
*        PERFORM assign_row_colors.
*        CALL METHOD g_alv->refresh_table_display( ).
    PERFORM set_row_position.

    ls_zeinv_proc-vbeln = gs_output-vbeln.
    ls_zeinv_proc-bukrs = gs_output-bukrs.    "(+) Prashanth.A.B 05.6.2021
    ls_zeinv_proc-crdat = sy-datum.
    ls_zeinv_proc-filename_xml = lv_filename. "(+) Prashanth.A.B 05.6.2021
    ls_zeinv_proc-status = gs_output-msg2.    "'IRN Processing'.
    CONCATENATE 'Files moved to' gv_out_json_pdf INTO ls_zeinv_proc-msg SEPARATED BY ' '.
    DELETE FROM zeinv_proc WHERE vbeln = gs_output-vbeln AND bukrs = gs_output-bukrs. "(+) Prashanth.A.B 05.6.2021
    INSERT INTO zeinv_proc VALUES ls_zeinv_proc.
  ENDIF.
*  ENDIF. "IMPORT gv_return TO gv_return FROM MEMORY ID 'ZEINVOICE_FILE_CREATED'.


ENDFORM.
