//@EndUserText.label: 'MFXN riepilogo diretto ZPRDP'
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.allowExtensions: true
//define view entity /EACM/I_MFXN_DSUM
//  as select from /EACM/I_MFXN_CUTOFF as c
//    inner join /eacm/zprdp as z
//      on  z.bukrs = c.Bukrs
//      and z.zcdaz = c.Zcdaz
//      and z.waerk = c.Waerk
//      and z.zamco <= c.RecoveryPeriod
//    inner join /eacm/zpr08 as t
//      on  t.zclpr = z.zclpr
//      and t.zant <> 'X'
//{
//  key c.Bukrs as Bukrs,
//  key c.Zcdaz as Zcdaz,
//  key c.RecoveryPeriod as Zamco,
//  key c.Waerk as Waerk,
//  key z.vkorg as Vkorg,
//  key z.vtweg as Vtweg,
//  key z.zclpr as Zclpr,
//
//      count( * ) as LineCount,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      cast( 0 as abap.curr(15,2) ) as TotalAdvance,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      cast( 0 as abap.curr(15,2) ) as TotalRecovered,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      sum( z.ziprv ) as TotalCommission
//}
//where z.zstre <> 'D'
//  and z.zdtsf = '00000000'
//group by
//  c.Bukrs,
//  c.Zcdaz,
//  c.RecoveryPeriod,
//  c.Waerk,
//  z.vkorg,
//  z.vtweg,
//  z.zclpr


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
group by
  z.Bukrs,
  z.Zcdaz,
  z.RecoveryPeriod,
  z.Waerk,
  z.Vkorg,
  z.Vtweg,
  z.Zclpr
