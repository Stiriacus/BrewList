/// App-weite Konstanten.
library;

const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.1.0');

/// Flavor-Notizen, die im Formular als Schnellauswahl angeboten werden.
const commonTastingNotes = [
  'Schokolade', 'Karamell', 'Nuss', 'Beeren', 'Zitrus', 'Blüten', 'Honig', 'Steinobst',
  'Tropische Früchte', 'Gewürze', 'Kakao', 'Vanille', 'Rote Äpfel', 'Schwarztee',
];

/// Gängige Handmühlen/Mühlen für Autovervollständigung.
const commonGrinders = [
  'Comandante C40', 'Timemore C2', 'Timemore C3', '1Zpresso JX-Pro', '1Zpresso K-Ultra',
  'Kinu M47', 'Baratza Encore', 'Fellow Ode', 'Niche Zero', 'DF64', 'Eureka Mignon',
];
