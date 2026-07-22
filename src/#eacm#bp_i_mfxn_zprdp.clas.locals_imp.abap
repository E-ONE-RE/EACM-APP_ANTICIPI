* CLASS lcl_zprdp_buffer DEFINITION FINAL CREATE PRIVATE.
*  PUBLIC SECTION.
*
*    TYPES: BEGIN OF ty_zprdp_upd,
*             vkorg TYPE /eacm/zprdp-vkorg,
*             vtweg TYPE /eacm/zprdp-vtweg,
*             zclpr TYPE /eacm/zprdp-zclpr,
*             vbeln TYPE /eacm/zprdp-vbeln,
*             posnr TYPE /eacm/zprdp-posnr,
*             zcdaz TYPE /eacm/zprdp-zcdaz,
*             zidag TYPE /eacm/zprdp-zidag,
*             zidrg TYPE /eacm/zprdp-zidrg,
*             zirec TYPE /eacm/zprdp-zirec,
*             zcamd TYPE /eacm/zprdp-zcamd,
*             zdtmd TYPE /eacm/zprdp-zdtmd,
*             zormd TYPE /eacm/zprdp-zormd,
*             tcode TYPE /eacm/zprdp-tcode,
*           END OF ty_zprdp_upd.
*
*    CLASS-DATA gt_zprdp_upd TYPE STANDARD TABLE OF ty_zprdp_upd WITH EMPTY KEY.
*    CLASS-DATA gt_zprar_ins TYPE STANDARD TABLE OF /eacm/zprar WITH EMPTY KEY.
*
*    CLASS-METHODS add_zprdp_update
*      IMPORTING is_update TYPE ty_zprdp_upd.
*
*    CLASS-METHODS add_zprar_insert
*      IMPORTING is_zprar TYPE /eacm/zprar.
*
*    CLASS-METHODS clear.
*ENDCLASS.
*
*CLASS lcl_zprdp_buffer IMPLEMENTATION.
*  METHOD add_zprdp_update.
*    APPEND is_update TO gt_zprdp_upd.
*  ENDMETHOD.
*
*  METHOD add_zprar_insert.
*    APPEND is_zprar TO gt_zprar_ins.
*  ENDMETHOD.
*
*  METHOD clear.
*    CLEAR gt_zprdp_upd.
*    CLEAR gt_zprar_ins.
*  ENDMETHOD.
*ENDCLASS.
*
*
*CLASS lcl_zprdp_action DEFINITION FINAL.
*  PUBLIC SECTION.
*    CLASS-METHODS process
*      IMPORTING is_key       TYPE /EACM/I_MFXN_ZPRDP
*                is_parameter TYPE /EACM/A_MFXN_ZPRDP
*                iv_mode      TYPE /eacm/mfxn_char1
*      EXPORTING ev_ok        TYPE abap_boolean
*                ev_text      TYPE string
*                ev_new_zirec TYPE /eacm/zprdp-zirec.
*ENDCLASS.
*
*CLASS lcl_zprdp_action IMPLEMENTATION.
*  METHOD process.
*
*    ev_ok = abap_false.
*    CLEAR: ev_text, ev_new_zirec.
*
*    SELECT SINGLE *
*      FROM /eacm/zprdp
*      WHERE vkorg = @is_key-Vkorg
*        AND vtweg = @is_key-Vtweg
*        AND zclpr = @is_key-Zclpr
*        AND vbeln = @is_key-Vbeln
*        AND posnr = @is_key-Posnr
*        AND bukrs = @is_key-Bukrs
*        AND zcdaz = @is_key-Zcdaz
*        AND zidag = @is_key-Zidag
*        AND zidrg = @is_key-Zidrg
*        AND waerk = @is_key-Waerk
*      INTO @DATA(ls_zprdp).
*
*    IF sy-subrc <> 0.
*      ev_text = 'Riga /EACM/ZPRDP non trovata.'.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_recovery_class) = COND /eacm/zclpr(
*      WHEN is_parameter-RecoveryClass IS NOT INITIAL THEN is_parameter-RecoveryClass
*      ELSE ls_zprdp-zclpr ).
*
*    DATA(lv_recovery_period) = COND /eacm/zamco(
*      WHEN is_parameter-RecoveryPeriod IS NOT INITIAL THEN is_parameter-RecoveryPeriod
*      ELSE is_key-RecoveryPeriod ).
*
*    IF lv_recovery_period IS INITIAL.
*      ev_text = 'Inserire la competenza fino a per creare il documento di recupero.'.
*      RETURN.
*    ENDIF.
*
*    IF lv_recovery_period+4(2) < '01' OR lv_recovery_period+4(2) > '12'.
*      ev_text = |Competenza fino a { lv_recovery_period } non valida: usare il formato AAAAMM.|.
*      RETURN.
*    ENDIF.
*
*    IF lv_recovery_period < ls_zprdp-zamco.
*      ev_text = |Competenza fino a { lv_recovery_period } precedente alla competenza documento { ls_zprdp-zamco }.|.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_currency) = COND waerk(
*      WHEN is_parameter-RecoveryCurrency IS NOT INITIAL THEN is_parameter-RecoveryCurrency
*      ELSE ls_zprdp-waerk ).
*
*    IF lv_currency <> ls_zprdp-waerk.
*      ev_text = |Valuta azione { lv_currency } diversa da valuta documento { ls_zprdp-waerk }.|.
*      RETURN.
*    ENDIF.
*
*    DATA(ls_target_zprdp) = ls_zprdp.
*    DATA(ls_advance_zprdp) = ls_zprdp.
*    CLEAR ls_advance_zprdp.
*
*    IF iv_mode = 'A'.
*
*      SELECT z~*
*        FROM /eacm/zprdp AS z
*        INNER JOIN /eacm/zpr08 AS r
*          ON r~zclpr = z~zclpr
*        WHERE z~bukrs = @ls_zprdp-bukrs
*          AND z~zcdaz = @ls_zprdp-zcdaz
*          AND z~vkorg = @ls_zprdp-vkorg
*          AND z~vtweg = @ls_zprdp-vtweg
*          AND z~waerk = @ls_zprdp-waerk
*          AND z~zamco <= @lv_recovery_period
*          AND r~zcaan = 'X'
*        INTO TABLE @DATA(lt_target_zprdp).
*
*      SORT lt_target_zprdp BY zamco fkdat vbeln posnr.
*
*      LOOP AT lt_target_zprdp INTO DATA(ls_open_zprdp).
*        IF ls_open_zprdp-ziman > ls_open_zprdp-zirec.
*          ls_advance_zprdp = ls_open_zprdp.
*          EXIT.
*        ENDIF.
*      ENDLOOP.
*
*      IF ls_advance_zprdp IS INITIAL.
*        ev_text = 'Nessuna riga anticipo aperta da attribuire.'.
*        RETURN.
*      ENDIF.
*
*    ENDIF.
*
*    DATA(lv_open_amount) = CONV /eacm/zprdp-zirec(
*      ls_target_zprdp-ziman - ls_target_zprdp-zirec ).
*
*    DATA(lv_advance_open_amount) = CONV /eacm/zprdp-zirec( 0 ).
*    IF iv_mode = 'A'.
*      lv_advance_open_amount = CONV /eacm/zprdp-zirec(
*        ls_advance_zprdp-ziman - ls_advance_zprdp-zirec ).
*    ENDIF.
*
*    DATA(lv_row_commission_available) = CONV /eacm/zprdp-zirec(
*      ls_zprdp-ziprv - ls_zprdp-zirec ).
*
*    IF iv_mode = 'D' AND ls_target_zprdp-zirec <= 0.
*      ev_text = 'Nessun importo recuperato da eliminare sulla riga selezionata.'.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_amount) = is_parameter-RecoveryAmount.
*
*    DATA(lv_summary_vkorg) = COND vkorg(
*      WHEN is_parameter-RecoveryVkorg IS NOT INITIAL THEN is_parameter-RecoveryVkorg
*      ELSE ls_zprdp-vkorg ).
*
*    DATA(lv_summary_vtweg) = COND vtweg(
*      WHEN is_parameter-RecoveryVtweg IS NOT INITIAL THEN is_parameter-RecoveryVtweg
*      ELSE ls_zprdp-vtweg ).
*
*    DATA(lv_tax_code) = is_parameter-TaxCode.
*    DATA(lv_empty_ztpan) = CONV /eacm/zprar-ztpan( space ).
*
*    IF iv_mode = 'A' OR iv_mode = 'D'.
*
*      IF ( ls_zprdp-vkorg <> lv_summary_vkorg OR ls_zprdp-vtweg <> lv_summary_vtweg )
*         AND is_parameter-ForceDifferentOrgTax <> abap_true.
*        ev_text = 'Org. vendite/canale diversi dalla riga anticipo. Rilanciare confermando la differenza.'.
*        RETURN.
*      ENDIF.
*
*      DATA(lv_summary_commission) = CONV /eacm/zprdp-ziprv( 0 ).
*      DATA(lv_summary_recovered)  = CONV /eacm/zprar-zirec( 0 ).
*      DATA(lv_summary_available)  = CONV /eacm/zprar-zirec( 0 ).
*      DATA(lv_max_amount)         = CONV /eacm/zprdp-zirec( 0 ).
*
*      IF lv_tax_code IS INITIAL.
*        SELECT SUM( zirec )
*          FROM /eacm/zprar
*          WHERE bukrs = @ls_zprdp-bukrs
*            AND vkorg = @lv_summary_vkorg
*            AND vtweg = @lv_summary_vtweg
*            AND zclpr = @lv_recovery_class
*            AND zcdaz = @ls_zprdp-zcdaz
*            AND zwaer = @ls_zprdp-waerk
*            AND zamco <= @lv_recovery_period
*            AND ztpan = @lv_empty_ztpan
*          INTO @lv_summary_recovered.
*      ELSE.
*        SELECT SUM( zirec )
*          FROM /eacm/zprar
*          WHERE bukrs = @ls_zprdp-bukrs
*            AND vkorg = @lv_summary_vkorg
*            AND vtweg = @lv_summary_vtweg
*            AND zclpr = @lv_recovery_class
*            AND zcdaz = @ls_zprdp-zcdaz
*            AND zwaer = @ls_zprdp-waerk
*            AND zamco <= @lv_recovery_period
*            AND ztpan = @lv_empty_ztpan
*            AND mwskz = @lv_tax_code
*          INTO @lv_summary_recovered.
*      ENDIF.
*
*      IF iv_mode = 'A'.
*
*        DATA(lv_empty_ztpcd)   = CONV /eacm/zprdp-ztpcd( space ).
*        DATA(lv_initial_zdtsf) = CONV /eacm/zprdp-zdtsf( '00000000' ).
*
*        SELECT z~ziprv, d~vbtyp
*          FROM /eacm/zprdp AS z
*          LEFT OUTER JOIN /eacm/prdo AS d
*            ON  d~vkorg = z~vkorg
*            AND d~vtweg = z~vtweg
*            AND d~zclpr = z~zclpr
*            AND d~vbeln = z~vbeln
*            AND d~posnr = z~posnr
*            AND d~zcdaz = z~zcdaz
*            AND d~zidag = z~zidag
*          WHERE z~bukrs = @ls_zprdp-bukrs
*            AND z~zcdaz = @ls_zprdp-zcdaz
*            AND z~vkorg = @lv_summary_vkorg
*            AND z~vtweg = @lv_summary_vtweg
*            AND z~zclpr = @lv_recovery_class
**            AND z~VBELN = @ls_zprdp-VBELN
**            AND z~waerk = @ls_zprdp-waerk
**            AND z~zamco <= @lv_recovery_period
**            AND z~ztpcd = @lv_empty_ztpcd
*             AND z~zstre <> 'D'
**            AND z~zdtsf = @lv_initial_zdtsf
*          INTO TABLE @DATA(lt_summary_source).
*
*        DATA lv_sign TYPE /eacm/zsegndc.
*        DATA lv_signed_ziprv TYPE /eacm/zprdp-ziprv.
*
*        LOOP AT lt_summary_source ASSIGNING FIELD-SYMBOL(<ls_summary_source>).
*          lv_sign = 1.
*
*          IF <ls_summary_source>-vbtyp IS NOT INITIAL.
*            SELECT SINGLE zsegn
*              FROM /eacm/zpr48
*              WHERE vbtyp = @<ls_summary_source>-vbtyp
*              INTO @lv_sign.
*
*            IF sy-subrc <> 0.
*              lv_sign = 1.
*            ENDIF.
*          ENDIF.
*
*          lv_signed_ziprv = CONV /eacm/zprdp-ziprv(
*            <ls_summary_source>-ziprv * lv_sign ).
*
*          ADD lv_signed_ziprv TO lv_summary_commission.
*        ENDLOOP.
*
*        IF lv_summary_commission < 0.
*          ev_text = 'Totale provvigioni riepilogo negativo: attribuzione non consentita.'.
*          RETURN.
*        ENDIF.
*
*        lv_summary_available = lv_summary_commission - lv_summary_recovered.
*
*        IF lv_summary_available <= 0.
*          ev_text = |Nessuna disponibilita sul riepilogo { lv_recovery_class } { lv_summary_vkorg }/{ lv_summary_vtweg }.|.
*          RETURN.
*        ENDIF.
*
*        IF lv_row_commission_available <= 0.
*          ev_text = 'Riga gia completamente recuperata: provvigione residua non disponibile.'.
*          RETURN.
*        ENDIF.
*
*        lv_max_amount = lv_advance_open_amount.
*
*        IF lv_summary_available < lv_max_amount.
*          lv_max_amount = lv_summary_available.
*        ENDIF.
*
*        IF lv_row_commission_available < lv_max_amount.
*          lv_max_amount = lv_row_commission_available.
*        ENDIF.
*
*        IF lv_amount IS INITIAL.
*          lv_amount = lv_max_amount.
*        ENDIF.
*
*        IF lv_amount <= 0.
*          ev_text = 'Inserire un importo da attribuire maggiore di zero.'.
*          RETURN.
*        ENDIF.
*
*        IF lv_amount > lv_advance_open_amount.
*          ev_text = |Importo superiore all'anticipo residuo: { lv_advance_open_amount } { ls_zprdp-waerk }.|.
*          RETURN.
*        ENDIF.
*
*        IF lv_amount > lv_row_commission_available.
*          ev_text = |Importo superiore alla provvigione residua della riga: { lv_row_commission_available } { ls_zprdp-waerk }.|.
*          RETURN.
*        ENDIF.
*
*        IF lv_amount > lv_summary_available.
*          ev_text = |Importo massimo attribuibile: { lv_max_amount } { ls_zprdp-waerk }.|.
*          RETURN.
*        ENDIF.
*
*      ELSE.
*
*        IF lv_summary_recovered <= 0.
*          ev_text = |Nessun recupero da eliminare sul riepilogo { lv_recovery_class } { lv_summary_vkorg }/{ lv_summary_vtweg }.|.
*          RETURN.
*        ENDIF.
*
*        lv_max_amount = COND #(
*          WHEN lv_summary_recovered <= ls_target_zprdp-zirec THEN lv_summary_recovered
*          ELSE ls_target_zprdp-zirec ).
*
*        IF lv_amount IS INITIAL.
*          lv_amount = lv_max_amount.
*        ENDIF.
*
*        IF lv_amount <= 0.
*          ev_text = 'Inserire un importo da eliminare maggiore di zero.'.
*          RETURN.
*        ENDIF.
*
*        IF lv_amount > lv_max_amount.
*          ev_text = |Importo massimo eliminabile: { lv_max_amount } { ls_zprdp-waerk }.|.
*          RETURN.
*        ENDIF.
*      ENDIF.
*
*    ELSE.
*
*      DATA(lv_direct_max_amount) = lv_open_amount.
*
*      IF lv_row_commission_available < lv_direct_max_amount.
*        lv_direct_max_amount = lv_row_commission_available.
*      ENDIF.
*
*      IF iv_mode = 'R' AND lv_amount IS INITIAL.
*        lv_amount = lv_direct_max_amount.
*      ENDIF.
*
*      IF lv_open_amount <= 0.
*        ev_text = 'Riga gia completamente recuperata: nessun anticipo residuo disponibile.'.
*        RETURN.
*      ENDIF.
*
*      IF lv_row_commission_available <= 0.
*        ev_text = 'Riga gia completamente recuperata: provvigione residua non disponibile.'.
*        RETURN.
*      ENDIF.
*
*      IF lv_amount IS INITIAL OR lv_amount <= 0.
*        ev_text = 'Inserire un importo recupero maggiore di zero.'.
*        RETURN.
*      ENDIF.
*
*      IF lv_amount > lv_open_amount.
*        ev_text = |Importo superiore all'anticipo residuo: { lv_open_amount } { ls_zprdp-waerk }.|.
*        RETURN.
*      ENDIF.
*
*      IF lv_amount > lv_row_commission_available.
*        ev_text = |Importo superiore alla provvigione residua della riga: { lv_row_commission_available } { ls_zprdp-waerk }.|.
*        RETURN.
*      ENDIF.
*    ENDIF.
*
*    DATA(lv_new_zirec) = CONV /eacm/zprdp-zirec(
*      ls_target_zprdp-zirec + lv_amount ).
*
*    DATA(lv_post_amount) = CONV /eacm/zprar-zirec( lv_amount ).
*
*    IF iv_mode = 'D'.
*      IF lv_amount > ls_target_zprdp-zirec.
*        ev_text = |Importo massimo eliminabile: { ls_target_zprdp-zirec } { ls_zprdp-waerk }.|.
*        RETURN.
*      ENDIF.
*
*      lv_new_zirec = CONV /eacm/zprdp-zirec(
*        ls_target_zprdp-zirec - lv_amount ).
*      lv_post_amount = lv_post_amount * -1.
*    ENDIF.
*
*    lcl_zprdp_buffer=>add_zprdp_update(
*      VALUE #(
*        vkorg = ls_target_zprdp-vkorg
*        vtweg = ls_target_zprdp-vtweg
*        zclpr = ls_target_zprdp-zclpr
*        vbeln = ls_target_zprdp-vbeln
*        posnr = ls_target_zprdp-posnr
*        zcdaz = ls_target_zprdp-zcdaz
*        zidag = ls_target_zprdp-zidag
*        zidrg = ls_target_zprdp-zidrg
*        zirec = lv_new_zirec
*        zcamd = sy-uname
*        zdtmd = sy-datum
*        zormd = sy-uzeit
*        tcode = 'RAP' ) ).
*
*    IF iv_mode = 'A'.
*      lcl_zprdp_buffer=>add_zprdp_update(
*        VALUE #(
*          vkorg = ls_advance_zprdp-vkorg
*          vtweg = ls_advance_zprdp-vtweg
*          zclpr = ls_advance_zprdp-zclpr
*          vbeln = ls_advance_zprdp-vbeln
*          posnr = ls_advance_zprdp-posnr
*          zcdaz = ls_advance_zprdp-zcdaz
*          zidag = ls_advance_zprdp-zidag
*          zidrg = ls_advance_zprdp-zidrg
*          zirec = CONV /eacm/zprdp-zirec( ls_advance_zprdp-zirec + lv_amount )
*          zcamd = sy-uname
*          zdtmd = sy-datum
*          zormd = sy-uzeit
*          tcode = 'RAP' ) ).
*    ENDIF.
*
*ev_new_zirec = lv_new_zirec.
*ev_ok = abap_true.
*
*    SELECT MAX( zprec )
*      FROM /eacm/zprar
*      WHERE vkorg = @lv_summary_vkorg
*        AND vtweg = @lv_summary_vtweg
*        AND zclpr = @lv_recovery_class
*        AND zcdaz = @ls_zprdp-zcdaz
*        AND zwaer = @ls_zprdp-waerk
*        AND zamco = @lv_recovery_period
*      INTO @DATA(lv_zprec).
*
*    LOOP AT lcl_zprdp_buffer=>gt_zprar_ins ASSIGNING FIELD-SYMBOL(<ls_buffer_zprar>).
*      IF <ls_buffer_zprar>-vkorg = lv_summary_vkorg
*         AND <ls_buffer_zprar>-vtweg = lv_summary_vtweg
*         AND <ls_buffer_zprar>-zclpr = lv_recovery_class
*         AND <ls_buffer_zprar>-zcdaz = ls_zprdp-zcdaz
*         AND <ls_buffer_zprar>-zwaer = ls_zprdp-waerk
*         AND <ls_buffer_zprar>-zamco = lv_recovery_period
*         AND <ls_buffer_zprar>-zprec > lv_zprec.
*        lv_zprec = <ls_buffer_zprar>-zprec.
*      ENDIF.
*    ENDLOOP.
*
*    lv_zprec = lv_zprec + 1.
*
*    lcl_zprdp_buffer=>add_zprar_insert(
*      VALUE /eacm/zprar(
*        client = sy-mandt
*        vkorg  = lv_summary_vkorg
*        vtweg  = lv_summary_vtweg
*        zclpr  = lv_recovery_class
*        zcdaz  = ls_zprdp-zcdaz
*        zwaer  = ls_zprdp-waerk
*        zamco  = lv_recovery_period
*        zprec  = lv_zprec
*        zirec  = lv_post_amount
*        bukrs  = ls_target_zprdp-bukrs
*        gjahr  = lv_recovery_period(4)
*        ziman  = 0
*        belnr  = ls_target_zprdp-belnr
*        ztpan  = space
*        zamca  = ls_target_zprdp-zamco
*        zesfa  = ls_target_zprdp-gjahr
*        znrfa  = ls_target_zprdp-vbeln
*        mwskz  = lv_tax_code
*        fkdat  = ls_target_zprdp-fkdat ) ).
*
*    ev_ok = abap_true.
*
*    ev_text = COND string(
*      WHEN iv_mode = 'A'
*      THEN |Attribuzione salvata: { lv_amount } { ls_zprdp-waerk } su riepilogo { lv_recovery_class }.|
*      WHEN iv_mode = 'D'
*      THEN |Eliminazione salvata: { lv_amount } { ls_zprdp-waerk } rimossi dal riepilogo { lv_recovery_class }.|
*      ELSE |Recupero salvato: { lv_amount } { ls_zprdp-waerk } su documento { ls_zprdp-vbeln }.| ).
*
*  ENDMETHOD.
*ENDCLASS.
*
*
*CLASS lhc_RecoveryLine DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
*
*    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
*      IMPORTING keys REQUEST requested_authorizations FOR RecoveryLine RESULT result.
*
*    METHODS lock FOR LOCK
*      IMPORTING keys FOR LOCK RecoveryLine.
*
*    METHODS update FOR MODIFY
*      IMPORTING entities FOR UPDATE RecoveryLine.
*
*    METHODS Recover FOR MODIFY
*      IMPORTING keys FOR ACTION RecoveryLine~Recover RESULT result.
*
*    METHODS Attribute FOR MODIFY
*      IMPORTING keys FOR ACTION RecoveryLine~Attribute RESULT result.
*
*    METHODS Remove FOR MODIFY
*      IMPORTING keys FOR ACTION RecoveryLine~Remove RESULT result.
*
*    METHODS SaveToSap FOR MODIFY
*      IMPORTING keys FOR ACTION RecoveryLine~SaveToSap RESULT result.
*
*ENDCLASS.
*
*CLASS lhc_RecoveryLine IMPLEMENTATION.
*
*  METHOD get_instance_authorizations.
*    result = VALUE #(
*      FOR key IN keys
*      ( %tky = key-%tky
*        %action-Recover   = if_abap_behv=>auth-allowed
*        %action-Attribute = if_abap_behv=>auth-allowed
*        %action-Remove    = if_abap_behv=>auth-allowed
*        %action-SaveToSap = if_abap_behv=>auth-allowed ) ).
*  ENDMETHOD.
*
*  METHOD lock.
*  ENDMETHOD.
*
*  METHOD update.
*    LOOP AT entities INTO DATA(entity).
*
*      lcl_zprdp_buffer=>add_zprdp_update(
*        VALUE #(
*          vkorg = entity-Vkorg
*          vtweg = entity-Vtweg
*          zclpr = entity-Zclpr
*          vbeln = entity-Vbeln
*          posnr = entity-Posnr
*          zcdaz = entity-Zcdaz
*          zidag = entity-Zidag
*          zidrg = entity-Zidrg
*          zirec = entity-Zirec ) ) .
**          zcamd = entity-Zcamd
**          zdtmd = entity-Zdtmd
**          zormd = entity-Zormd
**          tcode = entity-Tcode ) ).
*
*    ENDLOOP.
*  ENDMETHOD.
*
*  METHOD Recover.
*
*    LOOP AT keys INTO DATA(key).
*
*      lcl_zprdp_action=>process(
*        EXPORTING
*          is_key       = CORRESPONDING #( key )
*          is_parameter = key-%param
*          iv_mode      = 'R'
*        IMPORTING
*          ev_ok        = DATA(lv_ok)
*          ev_text      = DATA(lv_text)
*                  ev_new_zirec = DATA(lv_new_zirec) ).
*
*      IF lv_ok = abap_false.
*
*        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
*
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-error
*            text     = lv_text ) ) TO reported-recoveryline.
*      ELSE.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-success
*            text     = lv_text ) ) TO reported-recoveryline.
**      CONTINUE.
**
**      ENDIF.
**
**
**
**      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
**
**    ENDLOOP.
* CONTINUE.
*
*    ENDIF.
*
*    APPEND VALUE #(
*      %tky = key-%tky
*      %msg = new_message_with_text(
*        severity = if_abap_behv_message=>severity-success
*        text     = lv_text )
*    ) TO reported-recoveryline.
*
*    DATA ls_result LIKE LINE OF result.
*
*    ls_result-%tky = key-%tky.
*    ls_result-%param = CORRESPONDING #( key ).
*    ls_result-%param-Zirec = lv_new_zirec.
*
*    APPEND ls_result TO result.
*
*  ENDLOOP.
*
*  ENDMETHOD.
*
*  METHOD Attribute.
*
*    LOOP AT keys INTO DATA(key).
*
*      lcl_zprdp_action=>process(
*        EXPORTING
*          is_key       = CORRESPONDING #( key )
*          is_parameter = key-%param
*          iv_mode      = 'A'
*        IMPORTING
*          ev_ok        = DATA(lv_ok)
*          ev_text      = DATA(lv_text)
*
*        ev_new_zirec = DATA(lv_new_zirec) ).
*
*      IF lv_ok = abap_false.
**        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
**        APPEND VALUE #(
**          %tky = key-%tky
**          %msg = new_message_with_text(
**            severity = if_abap_behv_message=>severity-error
**            text     = lv_text ) ) TO reported-recoveryline.
**      ELSE.
**        APPEND VALUE #(
**          %tky = key-%tky
**          %msg = new_message_with_text(
**            severity = if_abap_behv_message=>severity-success
**            text     = lv_text ) ) TO reported-recoveryline.
**      ENDIF.
**
**      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
**
**    ENDLOOP.
**
**  ENDMETHOD.
*
*      APPEND VALUE #(
*        %tky = key-%tky
*      ) TO failed-recoveryline.
*
*      APPEND VALUE #(
*        %tky = key-%tky
*        %msg = new_message_with_text(
*          severity = if_abap_behv_message=>severity-error
*          text     = lv_text )
*      ) TO reported-recoveryline.
*
*      CONTINUE.
*
*    ENDIF.
*
*    APPEND VALUE #(
*      %tky = key-%tky
*      %msg = new_message_with_text(
*        severity = if_abap_behv_message=>severity-success
*        text     = lv_text )
*    ) TO reported-recoveryline.
*
*    DATA ls_result LIKE LINE OF result.
*
*    ls_result-%tky = key-%tky.
*    ls_result-%param = CORRESPONDING #( key ).
*    ls_result-%param-Zirec = lv_new_zirec.
*
*    APPEND ls_result TO result.
*
*  ENDLOOP.
*
*ENDMETHOD.
*
*  METHOD Remove.
*
*    LOOP AT keys INTO DATA(key).
*
*      lcl_zprdp_action=>process(
*        EXPORTING
*          is_key       = CORRESPONDING #( key )
*          is_parameter = key-%param
*          iv_mode      = 'D'
*        IMPORTING
*          ev_ok        = DATA(lv_ok)
*          ev_text      = DATA(lv_text)
*
*        ev_new_zirec = DATA(lv_new_zirec) ).
*
*      IF lv_ok = abap_false.
**        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
**        APPEND VALUE #(
**          %tky = key-%tky
**          %msg = new_message_with_text(
**            severity = if_abap_behv_message=>severity-error
**            text     = lv_text ) ) TO reported-recoveryline.
**      ELSE.
**        APPEND VALUE #(
**          %tky = key-%tky
**          %msg = new_message_with_text(
**            severity = if_abap_behv_message=>severity-success
**            text     = lv_text ) ) TO reported-recoveryline.
**      ENDIF.
**
**      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
**
**    ENDLOOP.
**
**  ENDMETHOD.
* APPEND VALUE #(
*        %tky = key-%tky
*      ) TO failed-recoveryline.
*
*      APPEND VALUE #(
*        %tky = key-%tky
*        %msg = new_message_with_text(
*          severity = if_abap_behv_message=>severity-error
*          text     = lv_text )
*      ) TO reported-recoveryline.
*
*      CONTINUE.
*
*    ENDIF.
*
*    APPEND VALUE #(
*      %tky = key-%tky
*      %msg = new_message_with_text(
*        severity = if_abap_behv_message=>severity-success
*        text     = lv_text )
*    ) TO reported-recoveryline.
*
*    DATA ls_result LIKE LINE OF result.
*
*    ls_result-%tky = key-%tky.
*    ls_result-%param = CORRESPONDING #( key ).
*    ls_result-%param-Zirec = lv_new_zirec.
*
*    APPEND ls_result TO result.
*
*  ENDLOOP.
*
*  endmethod.
*
*  METHOD SaveToSap.
*
*    LOOP AT keys INTO DATA(key).
*
*      lcl_zprdp_action=>process(
*        EXPORTING
*          is_key       = CORRESPONDING #( key )
*          is_parameter = key-%param
*          iv_mode      = 'S'
*        IMPORTING
*          ev_ok        = DATA(lv_ok)
*          ev_text      = DATA(lv_text) ).
*
*      IF lv_ok = abap_false.
*        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-error
*            text     = lv_text ) ) TO reported-recoveryline.
*      ELSE.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-success
*            text     = lv_text ) ) TO reported-recoveryline.
*      ENDIF.
*
*      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
*
*    ENDLOOP.
*
*  ENDMETHOD.
*
*ENDCLASS.
*
*
*CLASS lsc_/EACM/I_MFXN_ZPRDP DEFINITION INHERITING FROM cl_abap_behavior_saver.
*  PROTECTED SECTION.
*
*    METHODS save REDEFINITION.
*    METHODS cleanup REDEFINITION.
*    METHODS cleanup_finalize REDEFINITION.
*
*ENDCLASS.
*
*CLASS lsc_/EACM/I_MFXN_ZPRDP IMPLEMENTATION.
*
*  METHOD save.
*
*    LOOP AT lcl_zprdp_buffer=>gt_zprdp_upd INTO DATA(ls_upd).
*
*      UPDATE /eacm/zprdp
*        SET zirec = @ls_upd-zirec,
*            zcamd = @ls_upd-zcamd,
*            zdtmd = @ls_upd-zdtmd,
*            zormd = @ls_upd-zormd,
*            tcode = @ls_upd-tcode
*        WHERE vkorg = @ls_upd-vkorg
*          AND vtweg = @ls_upd-vtweg
*          AND zclpr = @ls_upd-zclpr
*          AND vbeln = @ls_upd-vbeln
*          AND posnr = @ls_upd-posnr
*          AND zcdaz = @ls_upd-zcdaz
*          AND zidag = @ls_upd-zidag
*          AND zidrg = @ls_upd-zidrg.
*
*    ENDLOOP.
*
*    IF lcl_zprdp_buffer=>gt_zprar_ins IS NOT INITIAL.
*      MODIFY /eacm/zprar FROM TABLE @lcl_zprdp_buffer=>gt_zprar_ins.
*    ENDIF.
*
*  ENDMETHOD.
*
*  METHOD cleanup.
*    lcl_zprdp_buffer=>clear( ).
*  ENDMETHOD.
*
*  METHOD cleanup_finalize.
*    lcl_zprdp_buffer=>clear( ).
*  ENDMETHOD.
*  ENDCLASS.

CLASS lcl_zprdp_buffer DEFINITION FINAL CREATE PRIVATE.
  PUBLIC SECTION.

    TYPES: BEGIN OF ty_zprdp_upd,
             vkorg TYPE /eacm/zprdp-vkorg,
             vtweg TYPE /eacm/zprdp-vtweg,
             zclpr TYPE /eacm/zprdp-zclpr,
             vbeln TYPE /eacm/zprdp-vbeln,
             posnr TYPE /eacm/zprdp-posnr,
             bukrs TYPE /eacm/zprdp-bukrs,
             zcdaz TYPE /eacm/zprdp-zcdaz,
             zidag TYPE /eacm/zprdp-zidag,
             zidrg TYPE /eacm/zprdp-zidrg,
             waerk TYPE /eacm/zprdp-waerk,
             zirec TYPE /eacm/zprdp-zirec,
             zcamd TYPE /eacm/zprdp-zcamd,
             zdtmd TYPE /eacm/zprdp-zdtmd,
             zormd TYPE /eacm/zprdp-zormd,
             tcode TYPE /eacm/zprdp-tcode,
           END OF ty_zprdp_upd.

    CLASS-DATA gt_zprdp_upd TYPE STANDARD TABLE OF ty_zprdp_upd WITH EMPTY KEY.
    CLASS-DATA gt_zprar_ins TYPE STANDARD TABLE OF /eacm/zprar WITH EMPTY KEY.

    CLASS-METHODS add_zprdp_update
      IMPORTING is_update TYPE ty_zprdp_upd.

    CLASS-METHODS add_zprar_insert
      IMPORTING is_zprar TYPE /eacm/zprar.

    CLASS-METHODS clear.
ENDCLASS.

CLASS lcl_zprdp_buffer IMPLEMENTATION.
  METHOD add_zprdp_update.
    APPEND is_update TO gt_zprdp_upd.
  ENDMETHOD.

  METHOD add_zprar_insert.
    APPEND is_zprar TO gt_zprar_ins.
  ENDMETHOD.

  METHOD clear.
    CLEAR gt_zprdp_upd.
    CLEAR gt_zprar_ins.
  ENDMETHOD.
ENDCLASS.


CLASS lcl_zprdp_action DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS process
      IMPORTING is_key       TYPE /EACM/I_MFXN_ZPRDP
                is_parameter TYPE /EACM/A_MFXN_ZPRDP
                iv_mode      TYPE /eacm/mfxn_char1
      EXPORTING ev_ok        TYPE abap_boolean
                ev_text      TYPE string
                ev_new_zirec TYPE /eacm/zprdp-zirec.
ENDCLASS.

CLASS lcl_zprdp_action IMPLEMENTATION.
  METHOD process.

    ev_ok = abap_false.
    CLEAR: ev_text, ev_new_zirec.

    SELECT SINGLE *
      FROM /eacm/zprdp
      WHERE vkorg = @is_key-Vkorg
        AND vtweg = @is_key-Vtweg
        AND zclpr = @is_key-Zclpr
        AND vbeln = @is_key-Vbeln
        AND posnr = @is_key-Posnr
        AND bukrs = @is_key-Bukrs
        AND zcdaz = @is_key-Zcdaz
        AND zidag = @is_key-Zidag
        AND zidrg = @is_key-Zidrg
        AND waerk = @is_key-Waerk
      INTO @DATA(ls_zprdp).

    IF sy-subrc <> 0.
      ev_text = 'Riga /EACM/ZPRDP non trovata.'.
      RETURN.
    ENDIF.

    DATA(lv_recovery_class) = COND /eacm/zclpr(
      WHEN is_parameter-RecoveryClass IS NOT INITIAL THEN is_parameter-RecoveryClass
      ELSE ls_zprdp-zclpr ).

    DATA(lv_recovery_period) = COND /eacm/zamco(
      WHEN is_parameter-RecoveryPeriod IS NOT INITIAL THEN is_parameter-RecoveryPeriod
      ELSE is_key-RecoveryPeriod ).

    IF lv_recovery_period IS INITIAL.
      ev_text = 'Inserire la competenza fino a per creare il documento di recupero.'.
      RETURN.
    ENDIF.

    IF lv_recovery_period+4(2) < '01' OR lv_recovery_period+4(2) > '12'.
      ev_text = |Competenza fino a { lv_recovery_period } non valida: usare il formato AAAAMM.|.
      RETURN.
    ENDIF.

    IF lv_recovery_period < ls_zprdp-zamco.
      ev_text = |Competenza fino a { lv_recovery_period } precedente alla competenza documento { ls_zprdp-zamco }.|.
      RETURN.
    ENDIF.

    DATA(lv_currency) = COND waerk(
      WHEN is_parameter-RecoveryCurrency IS NOT INITIAL THEN is_parameter-RecoveryCurrency
      ELSE ls_zprdp-waerk ).

    IF lv_currency <> ls_zprdp-waerk.
      ev_text = |Valuta azione { lv_currency } diversa da valuta documento { ls_zprdp-waerk }.|.
      RETURN.
    ENDIF.

    DATA(ls_target_zprdp) = ls_zprdp.
    DATA(ls_advance_zprdp) = ls_zprdp.
    DATA lt_advance_zprdp TYPE STANDARD TABLE OF /eacm/zprdp WITH EMPTY KEY.
    DATA lt_recovered_advance_zprdp TYPE STANDARD TABLE OF /eacm/zprdp WITH EMPTY KEY.
    CLEAR ls_advance_zprdp.

    IF iv_mode = 'A'.

      SELECT z~*
        FROM /eacm/zprdp AS z
        INNER JOIN /eacm/zpr08 AS r
          ON r~zclpr = z~zclpr
        WHERE z~bukrs = @ls_zprdp-bukrs
          AND z~zcdaz = @ls_zprdp-zcdaz
          AND z~vkorg = @ls_zprdp-vkorg
          AND z~vtweg = @ls_zprdp-vtweg
          AND z~waerk = @ls_zprdp-waerk
          AND z~zamco <= @lv_recovery_period
          AND r~zcaan = 'X'
        INTO TABLE @lt_advance_zprdp.

      SORT lt_advance_zprdp BY zamco fkdat vbeln posnr.

      LOOP AT lt_advance_zprdp INTO DATA(ls_open_zprdp).
        IF ls_open_zprdp-ziman > ls_open_zprdp-zirec.
          ls_advance_zprdp = ls_open_zprdp.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF ls_advance_zprdp IS INITIAL.
        ev_text = 'Nessuna riga anticipo aperta da attribuire.'.
        RETURN.
      ENDIF.

    ENDIF.

    DATA(lv_open_amount) = CONV /eacm/zprdp-zirec(
      ls_target_zprdp-ziman - ls_target_zprdp-zirec ).

    DATA(lv_advance_open_amount) = CONV /eacm/zprdp-zirec( 0 ).
    IF iv_mode = 'A'.
      lv_advance_open_amount = CONV /eacm/zprdp-zirec(
        ls_advance_zprdp-ziman - ls_advance_zprdp-zirec ).
    ENDIF.

    DATA(lv_row_commission_available) = CONV /eacm/zprdp-zirec(
      ls_zprdp-ziprv - ls_zprdp-zirec ).

    IF iv_mode = 'D' AND ls_target_zprdp-zirec <= 0.
      ev_text = 'Nessun importo recuperato da eliminare sulla riga selezionata.'.
      RETURN.
    ENDIF.

    DATA(lv_amount) = is_parameter-RecoveryAmount.

    DATA(lv_summary_vkorg) = COND vkorg(
      WHEN is_parameter-RecoveryVkorg IS NOT INITIAL THEN is_parameter-RecoveryVkorg
      ELSE ls_zprdp-vkorg ).

    DATA(lv_summary_vtweg) = COND vtweg(
      WHEN is_parameter-RecoveryVtweg IS NOT INITIAL THEN is_parameter-RecoveryVtweg
      ELSE ls_zprdp-vtweg ).

    DATA(lv_tax_code) = is_parameter-TaxCode.
    DATA(lv_empty_ztpan) = CONV /eacm/zprar-ztpan( space ).

    IF iv_mode = 'A' OR iv_mode = 'D'.

      IF ( ls_zprdp-vkorg <> lv_summary_vkorg OR ls_zprdp-vtweg <> lv_summary_vtweg )
         AND is_parameter-ForceDifferentOrgTax <> abap_true.
        ev_text = 'Org. vendite/canale diversi dalla riga anticipo. Rilanciare confermando la differenza.'.
        RETURN.
      ENDIF.

      DATA(lv_summary_commission) = CONV /eacm/zprdp-ziprv( 0 ).
      DATA(lv_summary_recovered)  = CONV /eacm/zprar-zirec( 0 ).
      DATA(lv_summary_available)  = CONV /eacm/zprar-zirec( 0 ).
      DATA(lv_max_amount)         = CONV /eacm/zprdp-zirec( 0 ).

      IF lv_tax_code IS INITIAL.
        SELECT SUM( zirec )
          FROM /eacm/zprar
          WHERE bukrs = @ls_zprdp-bukrs
            AND vkorg = @lv_summary_vkorg
            AND vtweg = @lv_summary_vtweg
            AND zclpr = @lv_recovery_class
            AND zcdaz = @ls_zprdp-zcdaz
            AND zwaer = @ls_zprdp-waerk
            AND zamco <= @lv_recovery_period
            AND ztpan = @lv_empty_ztpan
          INTO @lv_summary_recovered.
      ELSE.
        SELECT SUM( zirec )
          FROM /eacm/zprar
          WHERE bukrs = @ls_zprdp-bukrs
            AND vkorg = @lv_summary_vkorg
            AND vtweg = @lv_summary_vtweg
            AND zclpr = @lv_recovery_class
            AND zcdaz = @ls_zprdp-zcdaz
            AND zwaer = @ls_zprdp-waerk
            AND zamco <= @lv_recovery_period
            AND ztpan = @lv_empty_ztpan
            AND mwskz = @lv_tax_code
          INTO @lv_summary_recovered.
      ENDIF.

      IF iv_mode = 'A'.

        DATA(lv_empty_ztpcd)   = CONV /eacm/zprdp-ztpcd( space ).
        DATA(lv_initial_zdtsf) = CONV /eacm/zprdp-zdtsf( '00000000' ).

        SELECT z~ziprv, d~vbtyp
          FROM /eacm/zprdp AS z
          LEFT OUTER JOIN /eacm/prdo AS d
            ON  d~vkorg = z~vkorg
            AND d~vtweg = z~vtweg
            AND d~zclpr = z~zclpr
            AND d~vbeln = z~vbeln
            AND d~posnr = z~posnr
            AND d~zcdaz = z~zcdaz
            AND d~zidag = z~zidag
          WHERE z~bukrs = @ls_zprdp-bukrs
            AND z~zcdaz = @ls_zprdp-zcdaz
            AND z~vkorg = @lv_summary_vkorg
            AND z~vtweg = @lv_summary_vtweg
            AND z~zclpr = @lv_recovery_class
*            AND z~VBELN = @ls_zprdp-VBELN
*            AND z~waerk = @ls_zprdp-waerk
*            AND z~zamco <= @lv_recovery_period
*            AND z~ztpcd = @lv_empty_ztpcd
             AND z~zstre <> 'D'
*            AND z~zdtsf = @lv_initial_zdtsf
          INTO TABLE @DATA(lt_summary_source).

        DATA lv_sign TYPE /eacm/zsegndc.
        DATA lv_signed_ziprv TYPE /eacm/zprdp-ziprv.

        LOOP AT lt_summary_source ASSIGNING FIELD-SYMBOL(<ls_summary_source>).
          lv_sign = 1.

          IF <ls_summary_source>-vbtyp IS NOT INITIAL.
            SELECT SINGLE zsegn
              FROM /eacm/zpr48
              WHERE vbtyp = @<ls_summary_source>-vbtyp
              INTO @lv_sign.

            IF sy-subrc <> 0.
              lv_sign = 1.
            ENDIF.
          ENDIF.

          lv_signed_ziprv = CONV /eacm/zprdp-ziprv(
            <ls_summary_source>-ziprv * lv_sign ).

          ADD lv_signed_ziprv TO lv_summary_commission.
        ENDLOOP.

        IF lv_summary_commission < 0.
          ev_text = 'Totale provvigioni riepilogo negativo: attribuzione non consentita.'.
          RETURN.
        ENDIF.

        lv_summary_available = lv_summary_commission - lv_summary_recovered.

        IF lv_summary_available <= 0.
          ev_text = |Nessuna disponibilita sul riepilogo { lv_recovery_class } { lv_summary_vkorg }/{ lv_summary_vtweg }.|.
          RETURN.
        ENDIF.

        IF lv_row_commission_available <= 0.
          ev_text = 'Riga gia completamente recuperata: provvigione residua non disponibile.'.
          RETURN.
        ENDIF.

        lv_max_amount = lv_advance_open_amount.

        IF lv_summary_available < lv_max_amount.
          lv_max_amount = lv_summary_available.
        ENDIF.

        IF lv_row_commission_available < lv_max_amount.
          lv_max_amount = lv_row_commission_available.
        ENDIF.

        IF lv_amount IS INITIAL.
          lv_amount = lv_max_amount.
        ENDIF.

        IF lv_amount <= 0.
          ev_text = 'Inserire un importo da attribuire maggiore di zero.'.
          RETURN.
        ENDIF.

        IF lv_amount > lv_advance_open_amount.
          ev_text = |Importo superiore all'anticipo residuo: { lv_advance_open_amount } { ls_zprdp-waerk }.|.
          RETURN.
        ENDIF.

        IF lv_amount > lv_row_commission_available.
          ev_text = |Importo superiore alla provvigione residua della riga: { lv_row_commission_available } { ls_zprdp-waerk }.|.
          RETURN.
        ENDIF.

        IF lv_amount > lv_summary_available.
          ev_text = |Importo massimo attribuibile: { lv_max_amount } { ls_zprdp-waerk }.|.
          RETURN.
        ENDIF.

      ELSE.

        IF lv_summary_recovered <= 0.
          ev_text = |Nessun recupero da eliminare sul riepilogo { lv_recovery_class } { lv_summary_vkorg }/{ lv_summary_vtweg }.|.
          RETURN.
        ENDIF.

        lv_max_amount = COND #(
          WHEN lv_summary_recovered <= ls_target_zprdp-zirec THEN lv_summary_recovered
          ELSE ls_target_zprdp-zirec ).

        IF lv_amount IS INITIAL.
          lv_amount = lv_max_amount.
        ENDIF.

        IF lv_amount <= 0.
          ev_text = 'Inserire un importo da eliminare maggiore di zero.'.
          RETURN.
        ENDIF.

        IF lv_amount > lv_max_amount.
          ev_text = |Importo massimo eliminabile: { lv_max_amount } { ls_zprdp-waerk }.|.
          RETURN.
        ENDIF.

        SELECT z~*
          FROM /eacm/zprdp AS z
          INNER JOIN /eacm/zpr08 AS r
            ON r~zclpr = z~zclpr
          WHERE z~bukrs = @ls_zprdp-bukrs
            AND z~zcdaz = @ls_zprdp-zcdaz
            AND z~vkorg = @ls_zprdp-vkorg
            AND z~vtweg = @ls_zprdp-vtweg
            AND z~waerk = @ls_zprdp-waerk
            AND z~zamco <= @lv_recovery_period
            AND z~zirec > 0
            AND r~zcaan = 'X'
          INTO TABLE @lt_recovered_advance_zprdp.

        SORT lt_recovered_advance_zprdp BY zamco DESCENDING fkdat DESCENDING vbeln DESCENDING posnr DESCENDING.

        DATA(lv_recovered_advance_total) = CONV /eacm/zprdp-zirec( 0 ).
        LOOP AT lt_recovered_advance_zprdp INTO DATA(ls_recovered_advance_sum).
          lv_recovered_advance_total = lv_recovered_advance_total + ls_recovered_advance_sum-zirec.
        ENDLOOP.

        IF lv_recovered_advance_total < lv_amount.
          ev_text = |Importo recuperato su anticipi insufficiente: { lv_recovered_advance_total } { ls_zprdp-waerk }.|.
          RETURN.
        ENDIF.
      ENDIF.

    ELSE.

      DATA(lv_direct_max_amount) = lv_open_amount.

      IF lv_row_commission_available < lv_direct_max_amount.
        lv_direct_max_amount = lv_row_commission_available.
      ENDIF.

      IF iv_mode = 'R' AND lv_amount IS INITIAL.
        lv_amount = lv_direct_max_amount.
      ENDIF.

      IF lv_open_amount <= 0.
        ev_text = 'Riga gia completamente recuperata: nessun anticipo residuo disponibile.'.
        RETURN.
      ENDIF.

      IF lv_row_commission_available <= 0.
        ev_text = 'Riga gia completamente recuperata: provvigione residua non disponibile.'.
        RETURN.
      ENDIF.

      IF lv_amount IS INITIAL OR lv_amount <= 0.
        ev_text = 'Inserire un importo recupero maggiore di zero.'.
        RETURN.
      ENDIF.

      IF lv_amount > lv_open_amount.
        ev_text = |Importo superiore all'anticipo residuo: { lv_open_amount } { ls_zprdp-waerk }.|.
        RETURN.
      ENDIF.

      IF lv_amount > lv_row_commission_available.
        ev_text = |Importo superiore alla provvigione residua della riga: { lv_row_commission_available } { ls_zprdp-waerk }.|.
        RETURN.
      ENDIF.
    ENDIF.

    DATA(lv_new_zirec) = CONV /eacm/zprdp-zirec(
      ls_target_zprdp-zirec + lv_amount ).

    DATA(lv_post_amount) = CONV /eacm/zprar-zirec( lv_amount ).

    IF iv_mode = 'D'.
      IF lv_amount > ls_target_zprdp-zirec.
        ev_text = |Importo massimo eliminabile: { ls_target_zprdp-zirec } { ls_zprdp-waerk }.|.
        RETURN.
      ENDIF.

      lv_new_zirec = CONV /eacm/zprdp-zirec(
        ls_target_zprdp-zirec - lv_amount ).
      lv_post_amount = lv_post_amount * -1.
    ENDIF.

    lcl_zprdp_buffer=>add_zprdp_update(
      VALUE #(
        vkorg = ls_target_zprdp-vkorg
        vtweg = ls_target_zprdp-vtweg
        zclpr = ls_target_zprdp-zclpr
        vbeln = ls_target_zprdp-vbeln
        posnr = ls_target_zprdp-posnr
        bukrs = ls_target_zprdp-bukrs
        zcdaz = ls_target_zprdp-zcdaz
        zidag = ls_target_zprdp-zidag
        zidrg = ls_target_zprdp-zidrg
        waerk = ls_target_zprdp-waerk
        zirec = lv_new_zirec
        zcamd = sy-uname
        zdtmd = sy-datum
        zormd = sy-uzeit
        tcode = 'RAP' ) ).

    IF iv_mode = 'A'.
      lcl_zprdp_buffer=>add_zprdp_update(
        VALUE #(
          vkorg = ls_advance_zprdp-vkorg
          vtweg = ls_advance_zprdp-vtweg
          zclpr = ls_advance_zprdp-zclpr
          vbeln = ls_advance_zprdp-vbeln
          posnr = ls_advance_zprdp-posnr
          bukrs = ls_advance_zprdp-bukrs
          zcdaz = ls_advance_zprdp-zcdaz
          zidag = ls_advance_zprdp-zidag
          zidrg = ls_advance_zprdp-zidrg
          waerk = ls_advance_zprdp-waerk
          zirec = CONV /eacm/zprdp-zirec( ls_advance_zprdp-zirec + lv_amount )
          zcamd = sy-uname
          zdtmd = sy-datum
          zormd = sy-uzeit
          tcode = 'RAP' ) ).
    ENDIF.

    IF iv_mode = 'D'.
      DATA(lv_remaining_delete) = lv_amount.

      LOOP AT lt_recovered_advance_zprdp INTO DATA(ls_recovered_advance_zprdp).
        DATA(lv_advance_delete) = COND /eacm/zprdp-zirec(
          WHEN ls_recovered_advance_zprdp-zirec < lv_remaining_delete THEN ls_recovered_advance_zprdp-zirec
          ELSE lv_remaining_delete ).

        lcl_zprdp_buffer=>add_zprdp_update(
          VALUE #(
            vkorg = ls_recovered_advance_zprdp-vkorg
            vtweg = ls_recovered_advance_zprdp-vtweg
            zclpr = ls_recovered_advance_zprdp-zclpr
            vbeln = ls_recovered_advance_zprdp-vbeln
            posnr = ls_recovered_advance_zprdp-posnr
            bukrs = ls_recovered_advance_zprdp-bukrs
            zcdaz = ls_recovered_advance_zprdp-zcdaz
            zidag = ls_recovered_advance_zprdp-zidag
            zidrg = ls_recovered_advance_zprdp-zidrg
            waerk = ls_recovered_advance_zprdp-waerk
            zirec = CONV /eacm/zprdp-zirec( ls_recovered_advance_zprdp-zirec - lv_advance_delete )
            zcamd = sy-uname
            zdtmd = sy-datum
            zormd = sy-uzeit
            tcode = 'RAP' ) ).

        lv_remaining_delete = lv_remaining_delete - lv_advance_delete.

        IF lv_remaining_delete <= 0.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.

ev_new_zirec = lv_new_zirec.
ev_ok = abap_true.

    SELECT MAX( zprec )
      FROM /eacm/zprar
      WHERE vkorg = @lv_summary_vkorg
        AND vtweg = @lv_summary_vtweg
        AND zclpr = @lv_recovery_class
        AND zcdaz = @ls_zprdp-zcdaz
        AND zwaer = @ls_zprdp-waerk
        AND zamco = @lv_recovery_period
      INTO @DATA(lv_zprec).

    LOOP AT lcl_zprdp_buffer=>gt_zprar_ins ASSIGNING FIELD-SYMBOL(<ls_buffer_zprar>).
      IF <ls_buffer_zprar>-vkorg = lv_summary_vkorg
         AND <ls_buffer_zprar>-vtweg = lv_summary_vtweg
         AND <ls_buffer_zprar>-zclpr = lv_recovery_class
         AND <ls_buffer_zprar>-zcdaz = ls_zprdp-zcdaz
         AND <ls_buffer_zprar>-zwaer = ls_zprdp-waerk
         AND <ls_buffer_zprar>-zamco = lv_recovery_period
         AND <ls_buffer_zprar>-zprec > lv_zprec.
        lv_zprec = <ls_buffer_zprar>-zprec.
      ENDIF.
    ENDLOOP.

    lv_zprec = lv_zprec + 1.

    lcl_zprdp_buffer=>add_zprar_insert(
      VALUE /eacm/zprar(
        client = sy-mandt
        vkorg  = lv_summary_vkorg
        vtweg  = lv_summary_vtweg
        zclpr  = lv_recovery_class
        zcdaz  = ls_zprdp-zcdaz
        zwaer  = ls_zprdp-waerk
        zamco  = lv_recovery_period
        zprec  = lv_zprec
        zirec  = lv_post_amount
        bukrs  = ls_target_zprdp-bukrs
        gjahr  = lv_recovery_period(4)
        ziman  = 0
        belnr  = ls_target_zprdp-belnr
        ztpan  = space
        zamca  = ls_target_zprdp-zamco
        zesfa  = ls_target_zprdp-gjahr
        znrfa  = ls_target_zprdp-vbeln
        mwskz  = lv_tax_code
        fkdat  = ls_target_zprdp-fkdat ) ).

    ev_ok = abap_true.

    ev_text = COND string(
      WHEN iv_mode = 'A'
      THEN |Attribuzione salvata: { lv_amount } { ls_zprdp-waerk } su riepilogo { lv_recovery_class }.|
      WHEN iv_mode = 'D'
      THEN |Eliminazione salvata: { lv_amount } { ls_zprdp-waerk } rimossi dal riepilogo { lv_recovery_class }.|
      ELSE |Recupero salvato: { lv_amount } { ls_zprdp-waerk } su documento { ls_zprdp-vbeln }.| ).

  ENDMETHOD.
ENDCLASS.


CLASS lhc_RecoveryLine DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR RecoveryLine RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK RecoveryLine.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE RecoveryLine.

    METHODS Recover FOR MODIFY
      IMPORTING keys FOR ACTION RecoveryLine~Recover RESULT result.

    METHODS Attribute FOR MODIFY
      IMPORTING keys FOR ACTION RecoveryLine~Attribute RESULT result.

    METHODS Remove FOR MODIFY
      IMPORTING keys FOR ACTION RecoveryLine~Remove RESULT result.

    METHODS SaveToSap FOR MODIFY
      IMPORTING keys FOR ACTION RecoveryLine~SaveToSap RESULT result.

ENDCLASS.

CLASS lhc_RecoveryLine IMPLEMENTATION.

  METHOD get_instance_authorizations.
    result = VALUE #(
      FOR key IN keys
      ( %tky = key-%tky
        %action-Recover   = if_abap_behv=>auth-allowed
        %action-Attribute = if_abap_behv=>auth-allowed
        %action-Remove    = if_abap_behv=>auth-allowed
        %action-SaveToSap = if_abap_behv=>auth-allowed ) ).
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(entity).

      lcl_zprdp_buffer=>add_zprdp_update(
        VALUE #(
          vkorg = entity-Vkorg
          vtweg = entity-Vtweg
          zclpr = entity-Zclpr
          vbeln = entity-Vbeln
          posnr = entity-Posnr
          bukrs = entity-Bukrs
          zcdaz = entity-Zcdaz
          zidag = entity-Zidag
          zidrg = entity-Zidrg
          waerk = entity-Waerk
          zirec = entity-Zirec ) ) .
*          zcamd = entity-Zcamd
*          zdtmd = entity-Zdtmd
*          zormd = entity-Zormd
*          tcode = entity-Tcode ) ).

    ENDLOOP.
  ENDMETHOD.

  METHOD Recover.

    LOOP AT keys INTO DATA(key).

      lcl_zprdp_action=>process(
        EXPORTING
          is_key       = CORRESPONDING #( key )
          is_parameter = key-%param
          iv_mode      = 'R'
        IMPORTING
          ev_ok        = DATA(lv_ok)
          ev_text      = DATA(lv_text)
                  ev_new_zirec = DATA(lv_new_zirec) ).

      IF lv_ok = abap_false.

        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.

        APPEND VALUE #(
          %tky = key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_text ) ) TO reported-recoveryline.
      ELSE.
        APPEND VALUE #(
          %tky = key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text     = lv_text ) ) TO reported-recoveryline.
*      CONTINUE.
*
*      ENDIF.
*
*
*
*      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
*
*    ENDLOOP.
 CONTINUE.

    ENDIF.

    APPEND VALUE #(
      %tky = key-%tky
      %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-success
        text     = lv_text )
    ) TO reported-recoveryline.

    DATA ls_result LIKE LINE OF result.

    ls_result-%tky = key-%tky.
    ls_result-%param = CORRESPONDING #( key ).
    ls_result-%param-Zirec = lv_new_zirec.

    APPEND ls_result TO result.

  ENDLOOP.

  ENDMETHOD.

  METHOD Attribute.

    LOOP AT keys INTO DATA(key).

      lcl_zprdp_action=>process(
        EXPORTING
          is_key       = CORRESPONDING #( key )
          is_parameter = key-%param
          iv_mode      = 'A'
        IMPORTING
          ev_ok        = DATA(lv_ok)
          ev_text      = DATA(lv_text)

        ev_new_zirec = DATA(lv_new_zirec) ).

      IF lv_ok = abap_false.
*        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-error
*            text     = lv_text ) ) TO reported-recoveryline.
*      ELSE.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-success
*            text     = lv_text ) ) TO reported-recoveryline.
*      ENDIF.
*
*      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
*
*    ENDLOOP.
*
*  ENDMETHOD.

      APPEND VALUE #(
        %tky = key-%tky
      ) TO failed-recoveryline.

      APPEND VALUE #(
        %tky = key-%tky
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = lv_text )
      ) TO reported-recoveryline.

      CONTINUE.

    ENDIF.

    APPEND VALUE #(
      %tky = key-%tky
      %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-success
        text     = lv_text )
    ) TO reported-recoveryline.

    DATA ls_result LIKE LINE OF result.

    ls_result-%tky = key-%tky.
    ls_result-%param = CORRESPONDING #( key ).
    ls_result-%param-Zirec = lv_new_zirec.

    APPEND ls_result TO result.

  ENDLOOP.

ENDMETHOD.

  METHOD Remove.

    LOOP AT keys INTO DATA(key).

      lcl_zprdp_action=>process(
        EXPORTING
          is_key       = CORRESPONDING #( key )
          is_parameter = key-%param
          iv_mode      = 'D'
        IMPORTING
          ev_ok        = DATA(lv_ok)
          ev_text      = DATA(lv_text)

        ev_new_zirec = DATA(lv_new_zirec) ).

      IF lv_ok = abap_false.
*        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-error
*            text     = lv_text ) ) TO reported-recoveryline.
*      ELSE.
*        APPEND VALUE #(
*          %tky = key-%tky
*          %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-success
*            text     = lv_text ) ) TO reported-recoveryline.
*      ENDIF.
*
*      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.
*
*    ENDLOOP.
*
*  ENDMETHOD.
 APPEND VALUE #(
        %tky = key-%tky
      ) TO failed-recoveryline.

      APPEND VALUE #(
        %tky = key-%tky
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = lv_text )
      ) TO reported-recoveryline.

      CONTINUE.

    ENDIF.

    APPEND VALUE #(
      %tky = key-%tky
      %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-success
        text     = lv_text )
    ) TO reported-recoveryline.

    DATA ls_result LIKE LINE OF result.

    ls_result-%tky = key-%tky.
    ls_result-%param = CORRESPONDING #( key ).
    ls_result-%param-Zirec = lv_new_zirec.

    APPEND ls_result TO result.

  ENDLOOP.

  endmethod.

  METHOD SaveToSap.

    LOOP AT keys INTO DATA(key).

      lcl_zprdp_action=>process(
        EXPORTING
          is_key       = CORRESPONDING #( key )
          is_parameter = key-%param
          iv_mode      = 'S'
        IMPORTING
          ev_ok        = DATA(lv_ok)
          ev_text      = DATA(lv_text) ).

      IF lv_ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-recoveryline.
        APPEND VALUE #(
          %tky = key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_text ) ) TO reported-recoveryline.
      ELSE.
        APPEND VALUE #(
          %tky = key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text     = lv_text ) ) TO reported-recoveryline.
      ENDIF.

      APPEND VALUE #( %tky = key-%tky %param = CORRESPONDING #( key ) ) TO result.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.


CLASS lsc_/EACM/I_MFXN_ZPRDP DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_/EACM/I_MFXN_ZPRDP IMPLEMENTATION.

  METHOD save.

    LOOP AT lcl_zprdp_buffer=>gt_zprdp_upd INTO DATA(ls_upd).

      UPDATE /eacm/zprdp
        SET zirec = @ls_upd-zirec,
            zcamd = @ls_upd-zcamd,
            zdtmd = @ls_upd-zdtmd,
            zormd = @ls_upd-zormd,
            tcode = @ls_upd-tcode
        WHERE vkorg = @ls_upd-vkorg
          AND vtweg = @ls_upd-vtweg
          AND zclpr = @ls_upd-zclpr
          AND vbeln = @ls_upd-vbeln
          AND posnr = @ls_upd-posnr
          AND bukrs = @ls_upd-bukrs
          AND zcdaz = @ls_upd-zcdaz
          AND zidag = @ls_upd-zidag
          AND zidrg = @ls_upd-zidrg
          AND waerk = @ls_upd-waerk.

    ENDLOOP.

    IF lcl_zprdp_buffer=>gt_zprar_ins IS NOT INITIAL.
      MODIFY /eacm/zprar FROM TABLE @lcl_zprdp_buffer=>gt_zprar_ins.
    ENDIF.

  ENDMETHOD.

  METHOD cleanup.
    lcl_zprdp_buffer=>clear( ).
  ENDMETHOD.

  METHOD cleanup_finalize.
    lcl_zprdp_buffer=>clear( ).
  ENDMETHOD.
  ENDCLASS.

