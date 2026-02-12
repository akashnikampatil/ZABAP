*&---------------------------------------------------------------------*
*&  REPORT zeinv_rtpl_bill_json_gen.
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B, Aliter Solutions, Mumbai.
*&---------------------------------------------------------------------*

REPORT zeinv_rtpl_bill_json_gen.

INCLUDE zeinv_rtpl_bill_json_gen_top.

INCLUDE zeinv_rtpl_bill_json_gen_class.

START-OF-SELECTION.
  PERFORM load_data.
  PERFORM create_fcat.
  PERFORM show_output_sumry.

  CALL SCREEN 100.

  INCLUDE zeinv_rtpl_bill_json_gen_forms.
