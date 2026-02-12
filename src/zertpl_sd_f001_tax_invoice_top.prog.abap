
*&---------------------------------------------------------------------*
*& Include          ZSD_F001_TAX_INVOICE_TOP
*&---------------------------------------------------------------------*

TABLES: nast,
        itcpo,
        tnapr,
        prcd_elements.

CLASS : lcl_tax_invoice DEFINITION DEFERRED.
  data gv_fkart(4) type c.

*BOC Prashanth.A.B 24.03.2020
DATA: gv_json_pdf_out TYPE string, "'/einvoice/invoices/out'.
      gv_tcode        TYPE sy-tcode,
      gv_pdf_file     TYPE string,
      gv_vbeln        TYPE vbeln_vf,
      gv_opsys        TYPE sy-opsys,
      gv_return(1)    TYPE c.

*PARAMETERS: p_vbeln TYPE vbrk-vbeln,
*            p_opdir TYPE string.
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_vbeln    TYPE vbeln_vf,
            p_opdir    TYPE string.
SELECTION-SCREEN END OF BLOCK b1.
*BOC Prashanth.A.B 24.03.2020
