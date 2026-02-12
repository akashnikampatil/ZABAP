*&---------------------------------------------------------------------*
*&  REPORT ZEINVOICE_BILL_JSON_GEN.
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B, Aliter Solutions, Mumbai.
*&---------------------------------------------------------------------*

REPORT zeinvoice_bill_json_gen.

INCLUDE zeinvoice_bill_json_gen_top.
INCLUDE zeinvoice_bill_json_gen_class.                   "Class Defintion

START-OF-SELECTION.
  PERFORM load_data.
  PERFORM create_fcat.
  PERFORM show_output_sumry.

  CALL SCREEN 100.

  INCLUDE zeinvoice_bill_json_gen_forms.
