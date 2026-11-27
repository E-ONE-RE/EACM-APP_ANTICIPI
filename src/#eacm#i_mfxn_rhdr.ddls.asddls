@EndUserText.label: 'MFXN testata recuperabili diretti ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_MFXN_RHDR
  as select from /EACM/I_MFXN_ZPRDP as z
{
  key z.Bukrs as Bukrs,
  key z.Zcdaz as Zcdaz,
  key z.RecoveryPeriod as Zamco,
  key z.Waerk as Waerk,

      count( * ) as AdvanceCount,
      min( z.Fkdat ) as FirstBillingDate,
      max( z.Fkdat ) as LastBillingDate,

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
  z.Waerk
