@EndUserText.label: 'MFXN totale anticipi diretto ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_MFXN_ASUM
  as select from /EACM/I_MFXN_ZPRDP as z
{
  key z.Bukrs as Bukrs,
  key z.Zcdaz as Zcdaz,
  key z.RecoveryPeriod as Zamco,
  key z.Waerk as Waerk,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( z.Ziman ) as TotalAdvance
}
where z.Zcaan = 'X'
group by
  z.Bukrs,
  z.Zcdaz,
  z.RecoveryPeriod,
  z.Waerk
