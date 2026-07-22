@EndUserText.label: 'MFXN parametro azione ZPRDP'
define abstract entity /EACM/A_MFXN_ZPRDP
{
  @EndUserText.label: 'Importo recupero'
  @Semantics.amount.currencyCode: 'RecoveryCurrency'
  RecoveryAmount   : abap.curr(15,2);

  @EndUserText.label: 'Valuta recupero'
  @UI.hidden: true
  RecoveryCurrency : waerk;

  @EndUserText.label: 'Classe recupero'
  @UI.hidden: true
  RecoveryClass    : /eacm/zclpr;

  @EndUserText.label: 'Org. vendite riepilogo'
  @UI.hidden: true
  RecoveryVkorg    : vkorg;

  @EndUserText.label: 'Canale riepilogo'
  @UI.hidden: true
  RecoveryVtweg    : vtweg;

  @EndUserText.label: 'Competenza recupero fino a'
  @UI.hidden: true
  RecoveryPeriod   : /eacm/zamco;

  @EndUserText.label: 'Codice IVA'
  @UI.hidden: true
  TaxCode          : mwskz;

  @EndUserText.label: 'Conferma differenza org./IVA'
  @UI.hidden: true
  ForceDifferentOrgTax : abap_boolean;
}

