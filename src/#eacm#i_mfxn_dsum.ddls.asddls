@EndUserText.label: 'MFXN riepilogo diretto ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity /EACM/I_MFXN_DSUM
  as select from /EACM/I_MFXN_ZPRDP as z
{
  key z.Bukrs as Bukrs,
  key z.Zcdaz as Zcdaz,
  key z.RecoveryPeriod as Zamco,
  key z.Waerk as Waerk,
  key z.Vkorg as Vkorg,
  key z.Vtweg as Vtweg,
  key z.Zclpr as Zclpr,

      count( * ) as LineCount,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( z.Ziman ) as TotalAdvance,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( z.Zirec ) as TotalRecovered,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( z.Ziprv ) as TotalCommission
}
where z.Zcaan = ' '
group by
  z.Bukrs,
  z.Zcdaz,
  z.RecoveryPeriod,
  z.Waerk,
  z.Vkorg,
  z.Vtweg,
  z.Zclpr
