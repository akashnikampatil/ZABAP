*----------------------------------------------------------------------*
***INCLUDE ZSD_F001_TAX_INVOICE_OUTPUTF01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form ADOBE_PRINT_OUTPUT1
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> XDRUVO
*&      --> ENT_SCREEN
*&      --> L_XFZ
*&      <-- ENT_RETCO
*&---------------------------------------------------------------------*
FORM adobe_print_output1 USING  VALUE(if_preview) TYPE c
                         CHANGING  ch_retco TYPE sy-subrc.

  DATA: ls_docparams    TYPE sfpdocparams,
        ls_outputparams TYPE sfpoutputparams,
        ls_formout      TYPE fpformoutput,
        lv_comm_type    TYPE ad_comm,
        lv_formname     TYPE fpname,
        lo_cx_root      TYPE REF TO cx_root,
        lo_invoice      TYPE REF TO lcl_tax_invoice,
        lv_mesg         TYPE string,
        lv_text         TYPE text80,
        lv_function     TYPE rs38l_fnam.
*Begin Insert ZK
  DATA: lv_packform  TYPE fpname,
        lv_function1 TYPE rs38l_fnam,
        ls_formout1  TYPE fpformoutput,
        lv_expform   TYPE fpname,
        lv_function2 TYPE rs38l_fnam,
        ls_formout2  TYPE fpformoutput.
*End Insert ZK


*Begin Insert Sumedh
  DATA : lit_pdfcontent TYPE STANDARD TABLE OF solix,
         lwa_pdfcontent TYPE solix,
         lengthn        TYPE i,
         lv_filename    TYPE string,
         lv_path        TYPE char100 VALUE 'D:\DIGITAL SIGNATURE\',
         lv_path1       TYPE char100 VALUE 'D:\Digital Signature Kolhapur\'.
*End Insert Sumedh

*****ZK 180102019
  DATA : lo_pdf TYPE REF TO cl_rspo_pdf_merge.

  CREATE OBJECT lo_pdf.
*****ZK 18102019

  CREATE OBJECT lo_invoice.

  lo_invoice->select_invoice_data(
  EXPORTING
     im_vbeln = p_vbeln "nast-objky+0(10) "(+) Prashanth 24.03.2020
    IMPORTING
      ex_output = DATA(ls_invoice)
      ex_pack   = DATA(ls_pack) ).   "Insert ZK

"BOC ADDED BY RISHU ON 11.01.2023
*DATA : lt_lines like TABLE OF TLINE,
*      wa_lines like TLINE.
*CALL FUNCTION 'READ_TEXT'
*          EXPORTING
*            client                  = sy-mandt
*            id                      = 'Z029'
*            language                = sy-langu
*            name                    = CONV tdobname( LS_INVOICE-HEADER-INVOICE_NO )
*            object                  = 'VBBK'
*          TABLES
*            lines                   = lt_lines
*          EXCEPTIONS
*            id                      = 1
*            language                = 2
*            name                    = 3
*            not_found               = 4
*            object                  = 5
*            reference_check         = 6
*            wrong_access_to_archive = 7
*            OTHERS                  = 8.
*
*            READ TABLE lt_lines INTO wa_lines INDEX 1.
*            LS_INVOICE-HEADER-ENDORSEMENT_HEAD = wa_lines-TDLINE.
"EOC ADDED BY RISHU ON 11.01.2023


  tnapr-sform = 'ZSD_F001_F_TAX_INVOICE'. "(+) Prashanth 24.03.2020
  IF NOT tnapr-sform IS INITIAL.
    lv_formname = tnapr-sform.

* assign delivey challan form for intra STO
    IF lo_invoice->lv_sto_flag EQ abap_true.
      lv_formname = 'ZSD_F002_F_DELV_CHLN'.
    ENDIF.
    IF gv_fkart EQ 'ZSN'.
      lv_formname = 'ZSD_F003_F_JOB_WORK'.
    ENDIF.
*Begin Insert ZK
    IF gv_fkart EQ 'ZFX'.
      lv_expform = 'ZSD_F001_F_EXP_INVOICE'.
      TRY.
          CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
            EXPORTING
              i_name     = lv_expform
            IMPORTING
              e_funcname = lv_function2.

        CATCH cx_root INTO lo_cx_root.
          lv_mesg = lo_cx_root->get_text( ).
          CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
            EXPORTING
              msg_arbgb = 'VF'
              msg_nr    = syst-msgno
              msg_ty    = syst-msgty
              msg_v1    = syst-msgv1
              msg_v2    = syst-msgv2
              msg_v3    = syst-msgv3
              msg_v4    = syst-msgv4
            EXCEPTIONS
              OTHERS    = 1.
          ch_retco = 1.
          RETURN.
      ENDTRY.
    ENDIF.
*End Insert ZK
    TRY.
        CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
          EXPORTING
            i_name     = lv_formname
          IMPORTING
            e_funcname = lv_function.

      CATCH cx_root INTO lo_cx_root.
        lv_mesg = lo_cx_root->get_text( ).
        CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
          EXPORTING
            msg_arbgb = 'VF'
            msg_nr    = syst-msgno
            msg_ty    = syst-msgty
            msg_v1    = syst-msgv1
            msg_v2    = syst-msgv2
            msg_v3    = syst-msgv3
            msg_v4    = syst-msgv4
          EXCEPTIONS
            OTHERS    = 1.
        ch_retco = 1.
        RETURN.
    ENDTRY.

*Begin Insert ZK
    IF gv_fkart EQ 'ZFX'.
      lv_packform = 'ZSD_PACKING_LIST'.
    ELSE.
      lv_packform = 'ZSD_PACKING_LIST_LJ'.
    ENDIF.

    TRY.
        CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
          EXPORTING
            i_name     = lv_packform
          IMPORTING
            e_funcname = lv_function1.

      CATCH cx_root INTO lo_cx_root.
        lv_mesg = lo_cx_root->get_text( ).
        CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
          EXPORTING
            msg_arbgb = 'VF'
            msg_nr    = syst-msgno
            msg_ty    = syst-msgty
            msg_v1    = syst-msgv1
            msg_v2    = syst-msgv2
            msg_v3    = syst-msgv3
            msg_v4    = syst-msgv4
          EXCEPTIONS
            OTHERS    = 1.
        ch_retco = 1.
        RETURN.
    ENDTRY.
*End Insert ZK
  ELSE.
    CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
      EXPORTING
        msg_arbgb = 'VN'
        msg_nr    = '027'
        msg_ty    = 'E'
        msg_v1    = syst-msgv1
        msg_v2    = syst-msgv2
        msg_v3    = syst-msgv3
        msg_v4    = syst-msgv4
      EXCEPTIONS
        OTHERS    = 1.
    ch_retco = 1.
    RETURN.
  ENDIF.


  CLEAR: ls_outputparams.
  IF if_preview IS INITIAL.
    CLEAR:  ls_outputparams-preview.
  ELSE.
    ls_outputparams-preview = abap_true.
  ENDIF.
  ls_outputparams-preview = abap_true.
  ls_outputparams-nodialog = abap_true.
  ls_outputparams-dest = nast-ldest.
  ls_outputparams-reqimm = nast-dimme.
  ls_outputparams-reqdel = nast-delet.
  ls_outputparams-copies = nast-anzal.
  ls_outputparams-dataset = nast-dsnam.
  ls_outputparams-suffix1 = nast-dsuf1.
  ls_outputparams-suffix2 = nast-dsuf2.
  ls_outputparams-covtitle = nast-tdcovtitle.
  ls_outputparams-cover = nast-tdocover.
  ls_outputparams-receiver = nast-tdreceiver.
  ls_outputparams-division = nast-tddivision.
  ls_outputparams-reqfinal = abap_true.
  ls_outputparams-arcmode = nast-tdarmod.
  ls_outputparams-schedule = nast-tdschedule.
  ls_outputparams-senddate = nast-vsdat.
  ls_outputparams-sendtime = nast-vsura.

*BOC Prashanth 06.01.2021
  ls_outputparams-nodialog = abap_true.
  ls_outputparams-getpdf   = abap_true.
*EOC Prashanth 06.01.2021

* Do FP_JOB_OPEN only if RET_CODE is 0.
  IF ch_retco IS NOT INITIAL.
    syst-msgv1 = nast-objky+0(10).
    syst-msgno = '140'.
    CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
      EXPORTING
        msg_arbgb = 'ME'
        msg_nr    = syst-msgno
        msg_ty    = 'W'
        msg_v1    = syst-msgv1
        msg_v2    = syst-msgv2
        msg_v3    = syst-msgv3
        msg_v4    = syst-msgv4
      EXCEPTIONS
        OTHERS    = 1.
  ENDIF.

  CHECK ch_retco EQ 0.

* sending Po via Mail or archiving the PDF output
  IF if_preview IS INITIAL "In case of preview message should be displayed only
    AND nast-nacha EQ 5 .
* Setting output parameters only if communication type is fax or email.
    IF ( lv_comm_type EQ 'INT' ).
      ls_outputparams-getpdf = abap_true.
      IF itcpo-tdtelenum EQ space.
        ls_outputparams-nodialog = abap_false.
      ENDIF.
    ENDIF.
  ENDIF.

  IF sy-sysid EQ 'NSP'.
    ls_outputparams-connection = 'ADS_PRD'.
  ENDIF.
  CALL FUNCTION 'FP_JOB_OPEN'
    CHANGING
      ie_outputparams = ls_outputparams
    EXCEPTIONS
      cancel          = 1
      usage_error     = 2
      system_error    = 3
      internal_error  = 4
      OTHERS          = 5.
  IF sy-subrc <> 0.
    CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
      EXPORTING
        msg_arbgb = syst-msgid
        msg_nr    = syst-msgno
        msg_ty    = syst-msgty
        msg_v1    = syst-msgv1
        msg_v2    = syst-msgv2
        msg_v3    = syst-msgv3
        msg_v4    = syst-msgv4
      EXCEPTIONS
        OTHERS    = 1.
    ch_retco = 1.
    RETURN.
  ENDIF.

  CLEAR: ls_docparams.
  ls_docparams-langu = nast-spras.
  ls_docparams-country = nast-tland.

*Begin Insert ZK
  IF gv_fkart EQ 'ZFX'.
    IF lv_function2 IS NOT INITIAL.
      DO 4 TIMES.
        CASE sy-index.
          WHEN 1.
            lv_text  = TEXT-006 .  "Original For Buyer
          WHEN 2.
            lv_text  = TEXT-007.   "Duplicate for Transporter
          WHEN 3.
            lv_text  = TEXT-008 .  "Triplicate for Supplier
          WHEN 4.
            lv_text  = TEXT-009 .  "Extra Copy
        ENDCASE.
*1st copy
        CALL FUNCTION lv_function2
          EXPORTING
            /1bcdwb/docparams  = ls_docparams
            wa_invoice         = ls_invoice
            copy_text          = lv_text
          IMPORTING
            /1bcdwb/formoutput = ls_formout2
          EXCEPTIONS
            usage_error        = 1
            system_error       = 2
            internal_error     = 3
            OTHERS             = 4.
        IF sy-subrc <> 0.
          CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
            EXPORTING
              msg_arbgb = syst-msgid
              msg_nr    = syst-msgno
              msg_ty    = syst-msgty
              msg_v1    = syst-msgv1
              msg_v2    = syst-msgv2
              msg_v3    = syst-msgv3
              msg_v4    = syst-msgv4
            EXCEPTIONS
              OTHERS    = 1.
        ENDIF.
*Begin Insert Sumedh
        IF ls_formout2-pdf IS NOT INITIAL.

*Begin Insert ZK 18102019
          lo_pdf->add_document( document = ls_formout2-pdf ).
*End Insert ZK 18102019

**Begin Comment ZK 18102019
*          lit_pdfcontent = cl_document_bcs=>xstring_to_solix( ip_xstring = ls_formout2-pdf ).
*          IF sy-uname = 'FI_PD4'.
*            CONCATENATE lv_path ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.
*
*            CALL FUNCTION 'GUI_DOWNLOAD'
*              EXPORTING
*                filename   = lv_filename
*                filetype   = 'BIN'
**               bin_filesize = length
*              IMPORTING
*                filelength = lengthn
*              TABLES
*                data_tab   = lit_pdfcontent.
*          ELSEIF sy-uname = 'STORE_PD12'.
*            CONCATENATE lv_path1 ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.
*
*            CALL FUNCTION 'GUI_DOWNLOAD'
*              EXPORTING
*                filename   = lv_filename
*                filetype   = 'BIN'
**               bin_filesize = length
*              IMPORTING
*                filelength = lengthn
*              TABLES
*                data_tab   = lit_pdfcontent.
*          ENDIF.
*          CLEAR : lv_text , lv_filename.
        ENDIF.
**End Comment ZK 18102019
**End Insert Sumedh
*

      ENDDO.
    ENDIF.
  ENDIF.
*End Insert ZK

  IF lv_function IS NOT INITIAL.
    DO 4 TIMES.
      CASE sy-index.
        WHEN 1.
          lv_text  = TEXT-006 .  "Original For Buyer
        WHEN 2.
          lv_text  = TEXT-007.   "Duplicate for Transporter
        WHEN 3.
          lv_text  = TEXT-008 .  "Triplicate for Supplier
        WHEN 4.
          lv_text  = TEXT-009 .  "Extra Copy
      ENDCASE.
*1st copy
      CALL FUNCTION lv_function
        EXPORTING
          /1bcdwb/docparams  = ls_docparams
          wa_invoice         = ls_invoice
          copy_text          = lv_text
        IMPORTING
          /1bcdwb/formoutput = ls_formout
        EXCEPTIONS
          usage_error        = 1
          system_error       = 2
          internal_error     = 3
          OTHERS             = 4.
      IF sy-subrc <> 0.
        CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
          EXPORTING
            msg_arbgb = syst-msgid
            msg_nr    = syst-msgno
            msg_ty    = syst-msgty
            msg_v1    = syst-msgv1
            msg_v2    = syst-msgv2
            msg_v3    = syst-msgv3
            msg_v4    = syst-msgv4
          EXCEPTIONS
            OTHERS    = 1.
      ENDIF.
*Begin Insert Sumedh
      IF ls_formout-pdf IS NOT INITIAL.
*Begin Insert ZK 18102019
        lo_pdf->add_document( document = ls_formout-pdf ).
*End Insert ZK 18102019

**Begin Comment ZK 18102019
*        lit_pdfcontent = cl_document_bcs=>xstring_to_solix( ip_xstring = ls_formout-pdf ).
*
*        IF sy-uname = 'FI_PD4' OR sy-uname = 'WITSD'.
*          CONCATENATE lv_path ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.
*
*          CALL FUNCTION 'GUI_DOWNLOAD'
*            EXPORTING
*              filename   = lv_filename
*              filetype   = 'BIN'
**             bin_filesize = length
*            IMPORTING
*              filelength = lengthn
*            TABLES
*              data_tab   = lit_pdfcontent.
*        ELSEIF sy-uname = 'STORE_PD12'.
*          CONCATENATE lv_path1 ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.
*
*          CALL FUNCTION 'GUI_DOWNLOAD'
*            EXPORTING
*              filename   = lv_filename
*              filetype   = 'BIN'
**             bin_filesize = length
*            IMPORTING
*              filelength = lengthn
*            TABLES
*              data_tab   = lit_pdfcontent.
*        ENDIF.
*        CLEAR : lv_text , lv_filename.
**End Comment ZK 18102019
      ENDIF.
**End Insert Sumedh

    ENDDO.

  ENDIF.
*Begin Insert ZK
  IF lv_function1 IS NOT INITIAL.
*1st copy
    CALL FUNCTION lv_function1
      EXPORTING
        /1bcdwb/docparams  = ls_docparams
        wa_pack            = ls_pack
*       copy_text          = lv_text
      IMPORTING
        /1bcdwb/formoutput = ls_formout1
      EXCEPTIONS
        usage_error        = 1
        system_error       = 2
        internal_error     = 3
        OTHERS             = 4.
    IF sy-subrc <> 0.
      CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
        EXPORTING
          msg_arbgb = syst-msgid
          msg_nr    = syst-msgno
          msg_ty    = syst-msgty
          msg_v1    = syst-msgv1
          msg_v2    = syst-msgv2
          msg_v3    = syst-msgv3
          msg_v4    = syst-msgv4
        EXCEPTIONS
          OTHERS    = 1.
    ENDIF.
*Begin Insert Sumedh
    IF ls_formout1-pdf IS NOT INITIAL.

*Begin Insert ZK 18102019
      lo_pdf->add_document( document = ls_formout1-pdf ).
*End Insert ZK 18102019

**Begin Comment ZK 18102019
*      lit_pdfcontent = cl_document_bcs=>xstring_to_solix( ip_xstring = ls_formout1-pdf ).
*
*      IF sy-uname = 'FI_PD4'.
*        CONCATENATE lv_path ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.
*
*        CALL FUNCTION 'GUI_DOWNLOAD'
*          EXPORTING
*            filename   = lv_filename
*            filetype   = 'BIN'
**           bin_filesize = length
*          IMPORTING
*            filelength = lengthn
*          TABLES
*            data_tab   = lit_pdfcontent.
*      ELSEIF sy-uname = 'STORE_PD12'.
*        CONCATENATE lv_path1 ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.
*
*        CALL FUNCTION 'GUI_DOWNLOAD'
*          EXPORTING
*            filename   = lv_filename
*            filetype   = 'BIN'
**           bin_filesize = length
*          IMPORTING
*            filelength = lengthn
*          TABLES
*            data_tab   = lit_pdfcontent.
*      ENDIF.
*      CLEAR : lv_text , lv_filename.
***End Comment ZK 18102019
    ENDIF.
**End Insert Sumedh

  ENDIF.
*End Insert ZK

  CALL FUNCTION 'FP_JOB_CLOSE'
    EXCEPTIONS
      usage_error    = 1
      system_error   = 2
      internal_error = 3
      OTHERS         = 4.
  IF sy-subrc <> 0.
    CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
      EXPORTING
        msg_arbgb = syst-msgid
        msg_nr    = syst-msgno
        msg_ty    = syst-msgty
        msg_v1    = syst-msgv1
        msg_v2    = syst-msgv2
        msg_v3    = syst-msgv3
        msg_v4    = syst-msgv4
      EXCEPTIONS
        OTHERS    = 1.
    RETURN.
  ENDIF.
  """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""'

****Begin Insert ZK 18102019
  lo_pdf->merge_documents(
    IMPORTING
      merged_document = DATA(lv_doc)                 " Composite document
      rc              = DATA(lv_rc)                 " Return code
  ).

  CLEAR lit_pdfcontent.
  lit_pdfcontent = cl_document_bcs=>xstring_to_solix( ip_xstring = lv_doc ).

*BOC Prashanth 24.03.2020
  IMPORT gv_tcode TO gv_tcode FROM MEMORY ID 'ZEINV_RTPL_TCODE'.
  TRANSLATE gv_tcode TO UPPER CASE.

  IF sy-tcode = gv_tcode.
    gv_vbeln        = p_vbeln.
    gv_json_pdf_out = p_opdir.  "'/einvoice/invoices/out'.
    CLEAR: gv_pdf_file.
    CONCATENATE gv_json_pdf_out '/' gv_vbeln '.pdf' INTO gv_pdf_file. "'/einvoice/invoices/out'.
    TRANSLATE gv_pdf_file TO LOWER CASE.

* Open the file in output mode
    OPEN DATASET gv_pdf_file FOR OUTPUT IN BINARY MODE.
    IF sy-subrc EQ 0.
      CLEAR: gv_return.
      "For sending response to the calling program.
      IF gv_return IS INITIAL.
        gv_return = 'X'.
        EXPORT gv_return FROM gv_return TO MEMORY ID 'ZEINV_RTPL_FILE_CREATED'.
      ENDIF.
      "Writing PDF content in PDF file
      LOOP AT lit_pdfcontent INTO lwa_pdfcontent.
        TRANSFER lwa_pdfcontent TO gv_pdf_file.
      ENDLOOP.
      CLEAR: gv_pdf_file.
    ENDIF.
* close the file
    CLOSE DATASET gv_pdf_file.

  ENDIF.
  FREE MEMORY ID: 'ZEINV_RTPL_TCODE'.
*EOC Prashanth 24.03.2020


  FREE lo_pdf.

  IF sy-uname = 'FI_PD4' OR sy-uname = 'INV_PD54'.
    CONCATENATE lv_path ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.

    CALL FUNCTION 'GUI_DOWNLOAD'
      EXPORTING
        filename   = lv_filename
        filetype   = 'BIN'
*       bin_filesize = length
      IMPORTING
        filelength = lengthn
      TABLES
        data_tab   = lit_pdfcontent.
  ELSEIF sy-uname = 'STORE_PD12'.
    CONCATENATE lv_path1 ls_invoice-header-invoice_no lv_text sy-datum sy-uzeit '.pdf' INTO lv_filename.

    CALL FUNCTION 'GUI_DOWNLOAD'
      EXPORTING
        filename   = lv_filename
        filetype   = 'BIN'
*       bin_filesize = length
      IMPORTING
        filelength = lengthn
      TABLES
        data_tab   = lit_pdfcontent.
  ENDIF.
  CLEAR : lv_text , lv_filename.
****ENd Insert ZK 18102019



ENDFORM.                    " adobe_print_output
