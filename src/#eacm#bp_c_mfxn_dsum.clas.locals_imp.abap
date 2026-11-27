CLASS lhc_Summary DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Summary RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Summary.

    METHODS Refresh FOR MODIFY
      IMPORTING keys FOR ACTION Summary~Refresh RESULT result.

ENDCLASS.

CLASS lhc_Summary IMPLEMENTATION.

  METHOD get_instance_authorizations.
    result = VALUE #(
      FOR key IN keys
      ( %tky = key-%tky
        %action-Refresh = if_abap_behv=>auth-allowed ) ).
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD Refresh.
    LOOP AT keys INTO DATA(key).
      SELECT SINGLE *     "#EC CI_ALL_FIELDS_NEEDED
        FROM /EACM/C_MFXN_DSUM
        WHERE Bukrs = @key-Bukrs
          AND Zcdaz = @key-Zcdaz
          AND Zamco = @key-Zamco
          AND Waerk = @key-Waerk
          AND Vkorg = @key-Vkorg
          AND Vtweg = @key-Vtweg
          AND Zclpr = @key-Zclpr
        INTO @DATA(ls_summary).

      IF sy-subrc = 0.
        APPEND VALUE #(
          %tky = key-%tky
          %param = CORRESPONDING #( ls_summary ) ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

