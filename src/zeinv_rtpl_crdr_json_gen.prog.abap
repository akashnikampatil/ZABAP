*&---------------------------------------------------------------------*
*& Report ZEINV_RTPL_CRDR_JSON_GEN
*&---------------------------------------------------------------------*
*& Developer: Prashanth.A.B 04.05.2021
*& Company  : Aliter Business Solutions, Mumbai.
*&---------------------------------------------------------------------*
REPORT ZEINV_RTPL_CRDR_JSON_GEN.

INCLUDE ZEINV_RTPL_CRDR_JSON_GEN_TOP.

INCLUDE ZEINV_RTPL_CRDR_JSON_GEN_CL.

START-OF-SELECTION.
  PERFORM load_data.
  PERFORM create_fcat.
  PERFORM show_output_sumry.

  CALL SCREEN 100.

INCLUDE ZEINV_RTPL_CRDR_JSON_GEN_F.
