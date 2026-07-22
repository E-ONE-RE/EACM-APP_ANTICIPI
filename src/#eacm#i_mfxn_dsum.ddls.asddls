//@EndUserText.label: 'MFXN riepilogo diretto ZPRDP'
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.allowExtensions: true
//define view entity /EACM/I_MFXN_DSUM
//  as select from /EACM/I_MFXN_ZPRDP as z
//    left outer join /EACM/I_MFXN_RSUM as r
//      on  r.Bukrs = z.Bukrs
//      and r.Zcdaz = z.Zcdaz
//      and r.Zamco = z.RecoveryPeriod
//      and r.Waerk = z.Waerk
//      and r.Vkorg = z.Vkorg
//      and r.Vtweg = z.Vtweg
//      and r.Zclpr = z.Zclpr
//{
//  key z.Bukrs as Bukrs,
//  key z.Zcdaz as Zcdaz,
//  key z.RecoveryPeriod as Zamco,
//  key z.Waerk as Waerk,
//  key z.Vkorg as Vkorg,
//  key z.Vtweg as Vtweg,
//  key z.Zclpr as Zclpr,
//
//      count( * ) as LineCount,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      sum( z.Ziman ) as TotalAdvance,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      coalesce( max( r.TotalRecovered ), cast( 0 as abap.curr(15,2) ) ) as TotalRecovered,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      sum( z.Ziprv ) as TotalCommission
//}
//where z.Zclpr <> 'ANTICIPI'
//group by
//  z.Bukrs,
//  z.Zcdaz,
//  z.RecoveryPeriod,
//  z.Waerk,
//  z.Vkorg,
//  z.Vtweg,
//  z.Zclpr

@EndUserText.label: 'MFXN riepilogo diretto ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity /EACM/I_MFXN_DSUM
  as select from /EACM/I_MFXN_ZPRDP as z
    left outer join /EACM/I_MFXN_RSUM as r
      on  r.Bukrs = z.Bukrs
      and r.Zcdaz = z.Zcdaz
      and r.Zamco = z.RecoveryPeriod
      and r.Waerk = z.Waerk
      and r.Vkorg = z.Vkorg
      and r.Vtweg = z.Vtweg
      and r.Zclpr = z.Zclpr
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
      coalesce( max( r.TotalRecovered ), cast( 0 as abap.curr(15,2) ) ) as TotalRecovered,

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

