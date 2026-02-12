REPORT zertpl_sd_f001_tax_invoice.

INCLUDE zertpl_sd_f001_tax_invoice_top.
*INCLUDE zsd_f001_tax_invoice_top.

INCLUDE zertpl_sd_f001_tax_invoice_lcl.
*INCLUDE zsd_f001_tax_invoice_lcl.

INCLUDE zertpl_sd_f001_tax_invoice_f01.
*INCLUDE zsd_f001_tax_invoice_outputf01.


START-OF-SELECTION.

  PERFORM adobe_entry_neu USING 0 ''.

FORM adobe_entry_neu USING ent_retco  LIKE sy-subrc
                           ent_screen TYPE c.

  PERFORM adobe_print_output1 USING  ent_screen
                             CHANGING ent_retco.
ENDFORM.
