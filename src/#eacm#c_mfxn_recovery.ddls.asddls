@EndUserText.label: 'MFXN recuperi diretti ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
//@Search.searchable: true
define root view entity /EACM/C_MFXN_RECOVERY
  as select from /EACM/I_MFXN_RECOVERY as r
  association [0..*] to /EACM/C_MFXN_DSUM as _Summaries
    on  _Summaries.Bukrs = $projection.Bukrs
    and _Summaries.Zcdaz = $projection.Zcdaz
    and _Summaries.Zamco = $projection.Zamco
    and _Summaries.Waerk = $projection.Waerk
  association [0..*] to /EACM/C_MFXN_AOPEN as _Advances
    on  _Advances.Bukrs = $projection.Bukrs
    and _Advances.Zcdaz = $projection.Zcdaz
    and _Advances.RecoveryPeriod = $projection.Zamco
    and _Advances.Waerk = $projection.Waerk
{
      @Search.defaultSearchElement: true
  key r.Bukrs as Bukrs,

      @Search.defaultSearchElement: true
  key r.Zcdaz as Zcdaz,

      @Search.defaultSearchElement: true
  key r.Zamco as Zamco,

  key r.Waerk as Waerk,

      r.AdvanceCount as AdvanceCount,
      r.FirstBillingDate as FirstBillingDate,
      r.LastBillingDate as LastBillingDate,
      r.TotalAdvance as TotalAdvance,
      r.TotalRecovered as TotalRecovered,
      r.TotalCommission as TotalCommission,

      _Summaries,
      _Advances
}

