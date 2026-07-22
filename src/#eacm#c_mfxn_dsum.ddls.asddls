//@EndUserText.label: 'MFXN riepilogo diretto ZPRDP'
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.allowExtensions: true
//define view entity /EACM/C_MFXN_DSUM
//  as select from /EACM/I_MFXN_DSUM as s
//{
//  key s.Bukrs as Bukrs,
//  key s.Zcdaz as Zcdaz,
//  key s.Zamco as Zamco,
//  key s.Waerk as Waerk,
//  key s.Vkorg as Vkorg,
//  key s.Vtweg as Vtweg,
//  key s.Zclpr as Zclpr,
//
//      s.LineCount as LineCount,
//      s.TotalAdvance as TotalAdvance,
//      s.TotalRecovered as TotalRecovered,
//      s.TotalCommission as TotalCommission
//}

@EndUserText.label: 'MFXN riepilogo diretto ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/C_MFXN_DSUM
  as select from /EACM/I_MFXN_DSUM as s
  association [0..*] to /EACM/C_MFXN_DLINE as _Lines
    on  _Lines.Bukrs = $projection.Bukrs
    and _Lines.Zcdaz = $projection.Zcdaz
    and _Lines.RecoveryPeriod = $projection.Zamco
    and _Lines.Waerk = $projection.Waerk
    and _Lines.Vkorg = $projection.Vkorg
    and _Lines.Vtweg = $projection.Vtweg
    and _Lines.Zclpr = $projection.Zclpr
{
  key s.Bukrs as Bukrs,
  key s.Zcdaz as Zcdaz,
  key s.Zamco as Zamco,
  key s.Waerk as Waerk,
  key s.Vkorg as Vkorg,
  key s.Vtweg as Vtweg,
  key s.Zclpr as Zclpr,

      s.LineCount as LineCount,
      s.TotalAdvance as TotalAdvance,
      s.TotalRecovered as TotalRecovered,
      s.TotalCommission as TotalCommission,

      _Lines
}
