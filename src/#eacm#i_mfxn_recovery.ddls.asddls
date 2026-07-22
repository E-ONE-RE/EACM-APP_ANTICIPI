@EndUserText.label: 'MFXN recuperi diretti ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/I_MFXN_RECOVERY
  as select from /EACM/I_MFXN_ZPRDP as z
  association [0..*] to /EACM/I_MFXN_DSUM as _Summaries
    on  _Summaries.Bukrs = $projection.Bukrs
    and _Summaries.Zcdaz = $projection.Zcdaz
    and _Summaries.Zamco = $projection.Zamco
    and _Summaries.Waerk = $projection.Waerk
  association [0..*] to /EACM/I_MFXN_ZPRDP as _Advances
    on  _Advances.Bukrs = $projection.Bukrs
    and _Advances.Zcdaz = $projection.Zcdaz
    and _Advances.RecoveryPeriod = $projection.Zamco
    and _Advances.Waerk = $projection.Waerk
{
  key z.Bukrs as Bukrs,
  key z.Zcdaz as Zcdaz,
  key z.RecoveryPeriod as Zamco,
  key z.Waerk as Waerk,

      count( * )   as AdvanceCount,
      min( z.Fkdat ) as FirstBillingDate,
      max( z.Fkdat ) as LastBillingDate,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( z.Ziman ) as TotalAdvance,

      @Semantics.amount.currencyCode: 'Waerk'
//      sum( z.Zirec ) as TotalRecovered,
sum( case
       when z.Zcaan = 'X' then z.Zirec
       else cast( 0 as abap.curr(15,2) )
     end ) as TotalRecovered,

      @Semantics.amount.currencyCode: 'Waerk'
      sum( z.Ziprv ) as TotalCommission,

      _Summaries,
      _Advances
}
group by
  z.Bukrs,
  z.Zcdaz,
  z.RecoveryPeriod,
  z.Waerk
