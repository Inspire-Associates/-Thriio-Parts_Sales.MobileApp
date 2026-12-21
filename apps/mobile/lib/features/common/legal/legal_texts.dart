/// DRAFT Terms of Service and Privacy Policy, in English and French.
///
/// They describe what the app does today, but they are not legal advice:
/// a lawyer must review them, and every [bracketed] value must be filled in,
/// before Thriio launches.
class LegalSection {
  const LegalSection(this.title, this.body);

  final String title;
  final String body;
}

const List<LegalSection> termsEn = [
  LegalSection(
    '1. Who we are',
    'Thriio is operated by [company name], [legal form], registered under [SIREN], with its registered office at [address]. Contact: [email].',
  ),
  LegalSection(
    '2. The service',
    'Thriio is a marketplace for vehicle parts. It connects buyers (individuals and workshops) with sellers. Unless an order page says otherwise, the contract of sale is between the buyer and the seller.',
  ),
  LegalSection(
    '3. Accounts',
    'You must give accurate information and keep access to your email address private, because login codes are sent to it. One email address can be used for one account. Workshop accounts require a valid company number (SIRET in France), and you must be authorised to act for the business.',
  ),
  LegalSection(
    '4. Orders, prices and payment',
    'Prices, taxes, delivery costs and payment terms are shown before you confirm an order. [Describe payment provider, commission and invoicing.]',
  ),
  LegalSection(
    '5. Returns and warranties',
    'Consumers keep their legal rights, including the 14-day right of withdrawal for distance sales where it applies and the legal guarantees of conformity and against hidden defects. [Describe the return procedure and the terms for professional buyers.]',
  ),
  LegalSection(
    '6. Fitting parts',
    'Check that a part is compatible with your vehicle before ordering or fitting it. Safety-related work should be carried out by a qualified professional.',
  ),
  LegalSection(
    '7. Acceptable use',
    'Do not list or request illegal, stolen or counterfeit parts, mislead other users, upload content you have no right to use, or interfere with the service. We may suspend accounts that break these rules.',
  ),
  LegalSection(
    '8. Liability',
    '[Limitations of liability to be drafted by counsel.] Nothing in these terms limits rights that the law does not allow to be limited.',
  ),
  LegalSection(
    '9. Changes, law and disputes',
    'We will tell you about important changes to these terms. They are governed by French law. Consumers may use a consumer mediator free of charge: [mediator name and website].',
  ),
];

const List<LegalSection> termsFr = [
  LegalSection(
    '1. Qui sommes-nous',
    'Thriio est exploité par [raison sociale], [forme juridique], immatriculée sous le numéro [SIREN], dont le siège est situé [adresse]. Contact : [e-mail].',
  ),
  LegalSection(
    '2. Le service',
    'Thriio est une place de marché de pièces automobiles. Elle met en relation des acheteurs (particuliers et garages) et des vendeurs. Sauf mention contraire sur la page de commande, le contrat de vente est conclu entre l’acheteur et le vendeur.',
  ),
  LegalSection(
    '3. Comptes',
    'Vous devez fournir des informations exactes et protéger l’accès à votre adresse e-mail, car les codes de connexion y sont envoyés. Une adresse e-mail correspond à un seul compte. Un compte garage exige un numéro d’entreprise valide (SIRET en France) et une habilitation à agir pour l’entreprise.',
  ),
  LegalSection(
    '4. Commandes, prix et paiement',
    'Les prix, taxes, frais de livraison et conditions de paiement sont affichés avant la confirmation d’une commande. [Décrire le prestataire de paiement, la commission et la facturation.]',
  ),
  LegalSection(
    '5. Retours et garanties',
    'Les consommateurs conservent leurs droits légaux, notamment le droit de rétractation de 14 jours en vente à distance lorsqu’il s’applique, la garantie légale de conformité et la garantie des vices cachés. [Décrire la procédure de retour et les conditions pour les acheteurs professionnels.]',
  ),
  LegalSection(
    '6. Montage des pièces',
    'Vérifiez la compatibilité de la pièce avec votre véhicule avant de la commander ou de la monter. Les interventions touchant à la sécurité doivent être confiées à un professionnel qualifié.',
  ),
  LegalSection(
    '7. Usages interdits',
    'Il est interdit de proposer ou de demander des pièces illégales, volées ou contrefaites, de tromper d’autres utilisateurs, de publier des contenus sans en avoir les droits ou de perturber le service. Nous pouvons suspendre les comptes qui enfreignent ces règles.',
  ),
  LegalSection(
    '8. Responsabilité',
    '[Clauses de responsabilité à rédiger par un avocat.] Rien dans ces conditions ne limite les droits que la loi ne permet pas de limiter.',
  ),
  LegalSection(
    '9. Modifications, droit applicable et litiges',
    'Nous vous informerons des modifications importantes. Ces conditions sont régies par le droit français. Les consommateurs peuvent saisir gratuitement un médiateur de la consommation : [nom et site du médiateur].',
  ),
];

const List<LegalSection> privacyEn = [
  LegalSection(
    '1. Data controller',
    '[Company name], [address], is responsible for your personal data. Privacy questions: [privacy email].',
  ),
  LegalSection(
    '2. What we collect',
    'Your name, email address and, if you give it, your phone number. If you sign in with Google, your Google account identifier, name and email. A profile photo if you add one. For workshops: workshop name, company and VAT numbers, billing and delivery addresses, and a logo if you add one. Technical data needed to run and protect the service, such as your IP address.',
  ),
  LegalSection(
    '3. Why we use it',
    'To create your account and sign you in, to process requests and orders, to prevent abuse, and to meet our legal obligations such as invoicing. The legal bases are the performance of our contract with you, our legitimate interests and the law.',
  ),
  LegalSection(
    '4. Who receives it',
    'Service providers that host the app, store files and send our emails: [list providers and countries]. Sellers receive what they need to fulfil your order. We do not sell your personal data.',
  ),
  LegalSection(
    '5. How long we keep it',
    'Account data is kept while your account is open. Login codes expire after 5 minutes. A replaced or removed photo is deleted from our storage. [Set retention periods for closed accounts, logs, backups and invoices.]',
  ),
  LegalSection(
    '6. Photos',
    'Location and camera details embedded in uploaded photos are removed before they are stored. Profile photos and logos can be viewed by anyone who has their link.',
  ),
  LegalSection(
    '7. Your rights',
    'You can ask to access, correct, delete or export your data, and object to or restrict its use, by writing to [privacy email]. You can also complain to the CNIL (cnil.fr).',
  ),
];

const List<LegalSection> privacyFr = [
  LegalSection(
    '1. Responsable du traitement',
    '[Raison sociale], [adresse], est responsable de vos données personnelles. Questions relatives à la vie privée : [e-mail].',
  ),
  LegalSection(
    '2. Données collectées',
    'Votre nom, votre adresse e-mail et, si vous le donnez, votre numéro de téléphone. Si vous vous connectez avec Google : l’identifiant de votre compte Google, votre nom et votre e-mail. Une photo de profil si vous en ajoutez une. Pour les garages : nom du garage, numéros d’entreprise et de TVA, adresses de facturation et de livraison, et un logo si vous en ajoutez un. Les données techniques nécessaires au fonctionnement et à la sécurité du service, comme votre adresse IP.',
  ),
  LegalSection(
    '3. Finalités',
    'Créer votre compte et vous connecter, traiter les demandes et les commandes, prévenir les abus et respecter nos obligations légales, comme la facturation. Les bases légales sont l’exécution du contrat, notre intérêt légitime et la loi.',
  ),
  LegalSection(
    '4. Destinataires',
    'Les prestataires qui hébergent l’application, stockent les fichiers et envoient nos e-mails : [liste des prestataires et pays]. Les vendeurs reçoivent ce qui est nécessaire pour exécuter votre commande. Nous ne vendons pas vos données personnelles.',
  ),
  LegalSection(
    '5. Durée de conservation',
    'Les données du compte sont conservées tant que le compte est ouvert. Les codes de connexion expirent après 5 minutes. Une photo remplacée ou supprimée est effacée de notre stockage. [Définir les durées pour les comptes fermés, journaux, sauvegardes et factures.]',
  ),
  LegalSection(
    '6. Photos',
    'Les informations de localisation et d’appareil contenues dans les photos envoyées sont supprimées avant leur stockage. Les photos de profil et les logos sont visibles par toute personne disposant de leur lien.',
  ),
  LegalSection(
    '7. Vos droits',
    'Vous pouvez demander l’accès, la rectification, l’effacement ou la portabilité de vos données, et vous opposer à leur traitement ou le faire limiter, en écrivant à [e-mail]. Vous pouvez aussi saisir la CNIL (cnil.fr).',
  ),
];
