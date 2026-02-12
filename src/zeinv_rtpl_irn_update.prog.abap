*&---------------------------------------------------------------------*
*& Report ZEINV_RTPL_IRN_UPDATE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zeinv_rtpl_irn_update.

TYPES: BEGIN OF ty_unixoutput,
         line(400),
       END OF ty_unixoutput.

DATA: gt_unixoutput TYPE TABLE OF ty_unixoutput,
      gs_unixoutput TYPE ty_unixoutput,
      gs_cmdresult  TYPE ty_unixoutput,
      gv_filename   TYPE rlgrap-filename.

DATA: gt_xmlfile          TYPE STANDARD TABLE OF rlgrap-filename,
      gs_xmlfile          TYPE string,
      gs_zeinv_proc       TYPE zeinv_proc,
      ls_zeinv_proc       TYPE zeinv_proc,                "(+) Prashanth.A.B 31.05.2021
      ls_zen_rtpl_crdr_cm TYPE zen_rtpl_crdr_cm,          "(+) Prashanth.A.B 31.05.2021
      gv_bukrs            TYPE bukrs, "RTPL Company Code  "(+) Prashanth.A.B 31.05.2021
      gv_name             TYPE string,
      gv_ext              TYPE string,
      gv_string           TYPE string,
      lv_str1             TYPE string,
      lv_str2             TYPE string.

DATA: gv_invoice TYPE string,
      gv_subdt   TYPE string,
      gv_irpdt   TYPE string,
      gv_error   TYPE string VALUE 'ERROR',
      gv_istat   TYPE string,
      gv_eway    TYPE string,
      gv_ack     TYPE string,
      gv_irn     TYPE string,
      gv_src     TYPE string,
      gv_dest    TYPE string.

DATA: gv_unixcomd(200) TYPE c.
CONSTANTS: gc_comp_codes TYPE string VALUE 'COMP_CODES'. "(+) Prashanth.A.B 31.05.2021
*gv_unixcomd = 'ls /einvoice/invoices/in'.
*unixcom = 'ls /einvoice/invoices/out'.
*----------------------------------------------------------------------

START-OF-SELECTION.
  REFRESH gt_unixoutput.

  gv_unixcomd = 'ls /einvoice_rtpl/invoices/res'.

  CALL 'SYSTEM' ID 'COMMAND' FIELD gv_unixcomd
                ID 'TAB'     FIELD gt_unixoutput[].

  "Processing XML file one by one
  LOOP AT gt_unixoutput INTO gs_unixoutput.

    CLEAR: gv_unixcomd.
    CLEAR: gv_filename, gv_ext.
    SPLIT gs_unixoutput-line AT '.' INTO gv_filename gv_ext.
    IF gv_ext = 'xml'.
      "Reading XML files to table.
      CLEAR: gt_xmlfile[], gv_unixcomd.
      CONCATENATE 'cat /einvoice_rtpl/invoices/res/' gs_unixoutput-line INTO gv_unixcomd.
      TRANSLATE gv_unixcomd TO LOWER CASE.
      CALL 'SYSTEM' ID 'COMMAND' FIELD gv_unixcomd
                    ID 'TAB'     FIELD gt_xmlfile[].

      "Reading InvoiceNo, Ack_no and Irn_no present in each XML files of each indivisual file and updating table.
      CLEAR: gv_invoice, gv_ack, gv_irn.
*      LOOP AT gt_xmlfile INTO gs_xmlfile.

*        SEARCH gs_unixoutput-line FOR '<vcinvoice>'.
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 72.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_invoice = lv_str1.
        CONDENSE: gv_invoice.
      ENDIF.

*      SEARCH gs_unixoutput-line FOR '<vcack>'.
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 73.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_ack = lv_str1.
      ENDIF.

*      SEARCH gs_unixoutput-line FOR '<veway>'.
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 74.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_eway = lv_str1.
      ENDIF.

*      SEARCH gs_unixoutput-line FOR '<vcirn>'.
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 75.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_irn = lv_str1.
      ENDIF.

*      SEARCH gs_unixoutput-line FOR <vcistat>. "IRN status
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 80.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_istat = lv_str1.
      ENDIF.

*      SEARCH gs_unixoutput-line FOR <vcsubdate>.
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 82.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_subdt = lv_str1.
        REPLACE ALL OCCURRENCES OF '-' IN gv_subdt WITH ''.
      ENDIF.

*      SEARCH gs_unixoutput-line FOR <vcirpdate>.
      READ TABLE gt_xmlfile INTO gs_xmlfile INDEX 84.
      IF sy-subrc = 0.
        SPLIT gs_xmlfile AT '>' INTO lv_str1 lv_str2.
        SPLIT lv_str2 AT '<' INTO lv_str1 lv_str2.
        gv_irpdt = lv_str1.
        REPLACE ALL OCCURRENCES OF '-' IN gv_irpdt WITH ''.
      ENDIF.

      CLEAR: gs_zeinv_proc.
      gs_zeinv_proc-vbeln   = gv_invoice.
      gs_zeinv_proc-eway_no = gv_eway.
      gs_zeinv_proc-irpdate = gv_irpdt.
      IF gv_irpdt = '20000101'.
        gs_zeinv_proc-status = 'ERROR'.
      ENDIF.
      gs_zeinv_proc-ack_no  = gv_ack.
      gs_zeinv_proc-irn_no  = gv_irn.
      gs_zeinv_proc-crdat   = sy-datum.

      IF gv_istat = 'ERROR' AND gs_zeinv_proc-status IS NOT INITIAL.
        gs_zeinv_proc-status  = gv_error.
      ELSEIF gs_zeinv_proc-status IS INITIAL.
        gs_zeinv_proc-status  = 'Processed'.
      ENDIF.

      CONCATENATE gv_invoice '.xml' INTO gs_zeinv_proc-filename_xml.
      CONCATENATE gv_invoice '.pdf' INTO gs_zeinv_proc-filename_pdf.

      "Moving files from response folder to archive folder
      gv_unixcomd = 'cp /einvoice_rtpl/invoices/res'.
      CLEAR: gv_src, gv_dest.
      gv_src = gs_zeinv_proc-filename_xml.
      CONCATENATE gv_unixcomd gv_src INTO gv_src  SEPARATED BY '/'.

      gv_unixcomd = '/einvoice_rtpl/invoices/arc'.
      gv_dest = gs_zeinv_proc-filename_xml.
      CONCATENATE gv_unixcomd gv_dest INTO gv_dest SEPARATED BY '/'.

      "Copy files to destination folder
      CONCATENATE gv_src gv_dest INTO gv_unixcomd SEPARATED BY ' '.
      TRANSLATE gv_unixcomd TO LOWER CASE.
      CALL 'SYSTEM' ID 'COMMAND' FIELD gv_unixcomd
                    ID 'TAB'     FIELD gs_cmdresult. "gt_xmlfile[].

      "Deleting files to source folder
      CONCATENATE 'rm /einvoice_rtpl/invoices/res' gs_zeinv_proc-filename_xml INTO gv_src SEPARATED BY '/'.
      gv_unixcomd = gv_src.
      TRANSLATE gv_unixcomd TO LOWER CASE.
      CALL 'SYSTEM' ID 'COMMAND' FIELD gv_unixcomd
                    ID 'TAB'     FIELD gs_cmdresult. "gt_xmlfile[].

      CONDENSE: gv_invoice.
      CONCATENATE 'Files moved to' '/einvoice_rtpl/invoices/arc/' INTO gs_zeinv_proc-msg SEPARATED BY ' '.
*Commented by Prashanth.A.B 31.05.2021
*      DELETE FROM zeinv_proc WHERE vbeln = gv_invoice.
*      INSERT INTO zeinv_proc VALUES gs_zeinv_proc.
*Commented by Prashanth.A.B 31.05.2021

*BOC Prashanth.A.B 31.05.2021
      SELECT SINGLE * FROM zen_rtpl_crdr_cm INTO ls_zen_rtpl_crdr_cm WHERE code = gc_comp_codes. "(+) Prashanth.A.B 31.05.2021
      IF sy-subrc = 0.
        gv_bukrs = ls_zen_rtpl_crdr_cm-code_value.
        SELECT SINGLE * FROM zeinv_proc INTO ls_zeinv_proc WHERE vbeln = gv_invoice AND bukrs = gv_bukrs. "1000
        IF sy-subrc = 0.
          DELETE FROM zeinv_proc WHERE vbeln = gv_invoice AND bukrs = gv_bukrs.
          IF sy-subrc = 0.
            gs_zeinv_proc-bukrs = gv_bukrs.
            INSERT INTO zeinv_proc VALUES gs_zeinv_proc.
          ENDIF.
        ELSE.
          gs_zeinv_proc-bukrs = gv_bukrs.
          INSERT INTO zeinv_proc VALUES gs_zeinv_proc.
        ENDIF.
      ENDIF.
*EOC Prashanth.A.B 31.05.2021

    ENDIF.  "IF gv_ext = 'xml'.

  ENDLOOP.
