//@EndUserText.label: 'MFXN - lettura diretta ZPRDP'
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.allowExtensions: true
//define root view entity /EACM/I_MFXN_ZPRDP
//  as select from /EACM/I_MFXN_CUTOFF as c
//    inner join /eacm/zprdp as z
//      on  z.bukrs = c.Bukrs
//      and z.zcdaz = c.Zcdaz
//      and z.waerk = c.Waerk
//      and z.zamco <= c.RecoveryPeriod
//{
//  key c.Bukrs as Bukrs,
//  key c.Zcdaz as Zcdaz,
//  key c.RecoveryPeriod as RecoveryPeriod,
//  key c.Waerk as Waerk,
//  key z.vkorg as Vkorg,
//  key z.vtweg as Vtweg,
//  key z.zclpr as Zclpr,
//  key z.vbeln as Vbeln,
//  key z.posnr as Posnr,
//  key z.zidag as Zidag,
//  key z.zidrg as Zidrg,
//
//      z.gjahr as Gjahr,
//      z.belnr as Belnr,
//      z.kunrg as Kunrg,
//      z.fkdat as Fkdat,
//      z.zamco as Zamco,
//      z.ztpcd as Ztpcd,
//      z.zstre as Zstre,
//      z.zdtsf as Zdtsf,
//      z.zcamd as Zcamd,
//z.zdtmd as Zdtmd,
//z.zormd as Zormd,
//z.tcode as Tcode,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      z.ziman as Ziman,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      z.zirec as Zirec,
//
//      @Semantics.amount.currencyCode: 'Waerk'
//      z.ziprv as Ziprv,
//
//      case
//        when z.ziman > z.zirec then cast( 'X' as abap_boolean )
//        else cast( ' ' as abap_boolean )
//      end as HasOpenAmount
//}

@EndUserText.label: 'MFXN - lettura diretta ZPRDP'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/I_MFXN_ZPRDP
  as select from /EACM/I_MFXN_CUTOFF as c
    inner join /eacm/zprdp as z
      on  z.bukrs = c.Bukrs
      and z.zcdaz = c.Zcdaz
      and z.waerk = c.Waerk
      and z.zamco <= c.RecoveryPeriod
    inner join /eacm/zpr08 as r
      on r.zclpr = z.zclpr
{
  key c.Bukrs as Bukrs,
  key c.Zcdaz as Zcdaz,
  key c.RecoveryPeriod as RecoveryPeriod,
  key c.Waerk as Waerk,
  key z.vkorg as Vkorg,
  key z.vtweg as Vtweg,
  key z.zclpr as Zclpr,
  key z.vbeln as Vbeln,
  key z.posnr as Posnr,
  key z.zidag as Zidag,
  key z.zidrg as Zidrg,

      z.gjahr as Gjahr,
      z.belnr as Belnr,
      z.kunrg as Kunrg,
      z.fkdat as Fkdat,
      z.zamco as Zamco,
      z.ztpcd as Ztpcd,
      z.zstre as Zstre,
      z.zdtsf as Zdtsf,
      r.zcaan as Zcaan,

      @Semantics.amount.currencyCode: 'Waerk'
      z.ziman as Ziman,

      @Semantics.amount.currencyCode: 'Waerk'
      z.zirec as Zirec,

      @Semantics.amount.currencyCode: 'Waerk'
      z.ziprv as Ziprv,

      case
        when z.ziman > z.zirec then cast( 'X' as abap_boolean )
        else cast( ' ' as abap_boolean )
      end as HasOpenAmount
}


