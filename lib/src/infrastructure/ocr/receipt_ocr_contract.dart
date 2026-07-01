const receiptOcrJsonSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': [
    'data',
    'ora',
    'importo_totale',
    'partita_iva_emittente',
    'merchant_name',
    'categoria_spesa',
    'payment_method',
    'confidence',
    'field_confidence',
    'warnings',
    'raw_text',
  ],
  'properties': {
    'data': {
      'type': ['string', 'null'],
      'pattern': r'^\d{4}-\d{2}-\d{2}$',
    },
    'ora': {
      'type': ['string', 'null'],
      'pattern': r'^\d{2}:\d{2}$',
    },
    'importo_totale': {
      'type': ['number', 'null'],
    },
    'partita_iva_emittente': {
      'type': ['string', 'null'],
      'pattern': r'^\d{11}$',
    },
    'merchant_name': {
      'type': ['string', 'null'],
    },
    'categoria_spesa': {
      'enum': [
        'carburante',
        'pedaggio',
        'parcheggio',
        'ristorante',
        'bar_autogrill',
        'hotel',
        'dogana',
        'vignetta',
        'traforo',
        'traghetto',
        'ztl',
        'lavaggio',
        'manutenzione',
        'ricarica_elettrica',
        'altro',
      ],
    },
    'payment_method': {
      'enum': ['cash', 'card', 'telepass', 'company_card', 'unknown'],
    },
    'confidence': {'type': 'number', 'minimum': 0, 'maximum': 1},
    'field_confidence': {'type': 'object'},
    'warnings': {
      'type': 'array',
      'items': {'type': 'string'},
    },
    'raw_text': {'type': 'string'},
  },
};
