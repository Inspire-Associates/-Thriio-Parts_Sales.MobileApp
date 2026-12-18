/**
 * The parts the app shows today (its sample data), so the server sets the
 * price of an order instead of trusting the phone. Replace with the real
 * listings table once sellers can list parts.
 */
export interface CatalogPart {
  id: string;
  name: string;
  vehicle: string;
  priceCents: number;
}

const PARTS: CatalogPart[] = [
  {
    id: 'p-1001',
    name: 'Alternator (Valeo)',
    vehicle: 'Renault Clio IV',
    priceCents: 11900,
  },
  {
    id: 'p-1002',
    name: 'Engine Oil Filter',
    vehicle: 'Renault Clio V',
    priceCents: 8500,
  },
  {
    id: 'p-1003',
    name: 'Air Filter',
    vehicle: 'Peugeot 208',
    priceCents: 3900,
  },
  {
    id: 'p-1004',
    name: 'LED Headlight (Left)',
    vehicle: 'Peugeot 308',
    priceCents: 18900,
  },
  {
    id: 'p-1005',
    name: 'Car Battery 12V 70Ah',
    vehicle: 'Citroën C3',
    priceCents: 10900,
  },
  {
    id: 'p-1006',
    name: 'Spark Plug Set (4)',
    vehicle: 'Volkswagen Golf 7',
    priceCents: 3200,
  },
];

const BY_ID = new Map(PARTS.map((part) => [part.id, part]));

export function findPart(id: string): CatalogPart | undefined {
  return BY_ID.get(id);
}
