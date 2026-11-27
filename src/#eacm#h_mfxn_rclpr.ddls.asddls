@EndUserText.label: 'MFXN value help classi recuperabili'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Search.searchable: true
define view entity /EACM/H_MFXN_RCLPR
  as select from /EACM/I_MFXN_DSUM as s
{
      @Search.defaultSearchElement: true
  key s.Zclpr as Zclpr,

  key s.Bukrs as Bukrs,
  key s.Zcdaz as Zcdaz,
  key s.Zamco as RecoveryPeriod,
  key s.Waerk as Waerk,
  key s.Vkorg as Vkorg,
  key s.Vtweg as Vtweg,

      @Semantics.amount.currencyCode: 'Waerk'
      s.TotalCommission as TotalCommission,

      @Semantics.amount.currencyCode: 'Waerk'
      s.TotalRecovered as TotalRecovered
}
