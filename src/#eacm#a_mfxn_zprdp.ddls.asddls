@EndUserText.label: 'MFXN parametro azione ZPRDP'
define abstract entity /EACM/A_MFXN_ZPRDP
{
  @EndUserText.label: 'Importo recupero'
  @Semantics.amount.currencyCode: 'RecoveryCurrency'
  RecoveryAmount   : abap.curr(15,2);

  @EndUserText.label: 'Valuta recupero'
  @UI.hidden: true
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Waerk' )
  RecoveryCurrency : waerk;

  @EndUserText.label: 'Societa'
  @UI.hidden: true
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Bukrs' )
  Bukrs            : bukrs;

  @EndUserText.label: 'Agente'
  @UI.hidden: true
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Zcdaz' )
  Zcdaz            : /eacm/zcdaz;

  @EndUserText.label: 'Classe provvigionale da recuperare'
  @Consumption.valueHelpDefinition: [{
    entity: { name: '/EACM/H_MFXN_RCLPR', element: 'Zclpr' },
    additionalBinding: [
      { localElement: 'Bukrs', element: 'Bukrs', usage: #FILTER },
      { localElement: 'Zcdaz', element: 'Zcdaz', usage: #FILTER },
      { localElement: 'RecoveryPeriod', element: 'RecoveryPeriod', usage: #FILTER },
      { localElement: 'RecoveryCurrency', element: 'Waerk', usage: #FILTER },
      { localElement: 'RecoveryVkorg', element: 'Vkorg', usage: #FILTER },
      { localElement: 'RecoveryVtweg', element: 'Vtweg', usage: #FILTER }
    ],
    useForValidation: true
  }]
  RecoveryClass    : /eacm/zclpr;

  @EndUserText.label: 'Org. vendite riepilogo'
  @UI.hidden: true
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Vkorg' )
  RecoveryVkorg    : vkorg;

  @EndUserText.label: 'Canale riepilogo'
  @UI.hidden: true
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Vtweg' )
  RecoveryVtweg    : vtweg;

  @EndUserText.label: 'Competenza recupero fino a'
  @UI.hidden: true
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: RecoveryPeriod' )
  RecoveryPeriod   : /eacm/zamco;

  @EndUserText.label: 'Codice IVA'
  @UI.hidden: true
  TaxCode          : mwskz;

  @EndUserText.label: 'Conferma differenza org./IVA'
  @UI.hidden: true
  ForceDifferentOrgTax : abap_boolean;
}

