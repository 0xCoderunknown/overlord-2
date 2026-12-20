typedef BanterPair = ({String enemy, String hero});

/// Static combat banter, exploration quips, and Overseer radio chatter.
///
/// Tone rules:
/// - **Mutated Rat / Feral Hound:** Non-verbal critter noises or `"....."` only;
///   comedy comes from the scout's dry reaction.
/// - **Featherless Turkey:** Allowed the signature deadpan martial-arts gag.
/// - **Feral Ghouls:** Raspy guttural noises (never random English memes).
/// - **Robots & Bosses:** Seeded pools with zero hardcoded scout names or floors.
class BanterDatabase {
  BanterDatabase._();

  // Signature apex-boss gag for Featherless Turkey.
  static const List<BanterPair> turkeyOpening = [
    (
      enemy: '...Truce?',
      hero: 'Did a naked turkey just ask for a truce?! Nope.',
    ),
    (
      enemy: '*kung-fu gobble*',
      hero: 'Oh great. It knows poultry karate.',
    ),
    (
      enemy: '*stares in karate*',
      hero: 'Put the headband down and fight me, dinner.',
    ),
  ];

  // Animals: strictly non-verbal critter noises / silence.
  static const List<BanterPair> animalRound1 = [
    (
      enemy: '.....',
      hero: 'Strong, silent type? Cool, talk to my barrel.',
    ),
    (
      enemy: '*chitter-hiss*',
      hero: 'Sorry pal, I don\'t speak rabies.',
    ),
    (
      enemy: '*wet snarl*',
      hero: 'Yeah, yeah, big teeth. Stay back!',
    ),
    (
      enemy: '*angry squeak*',
      hero: 'Easy, squeaks—wrong room to mug someone.',
    ),
  ];

  static const List<BanterPair> animalRound2 = [
    (
      enemy: '......',
      hero: 'Still buffering? Let me speed this up.',
    ),
    (
      enemy: '*teeth clack*',
      hero: 'Hey! Stop chewing on my laces!',
    ),
    (
      enemy: '*low growl*',
      hero: 'Bad breath, worse attitude. Eat lead!',
    ),
  ];

  static const BanterPair animalLowHp = (
    enemy: '*frantic hiss*',
    hero: 'Not becoming pest food today!',
  );

  static const List<BanterPair> animalRound3 = [
    (
      enemy: '*screech-hiss*',
      hero: 'Just drop already, you overgrown flea!',
    ),
    (
      enemy: '.......',
      hero: 'Are you intimidating me with blinking?',
    ),
  ];

  // Feral Ghouls: raspy guttural noises only.
  static const List<BanterPair> ghoulRound1 = [
    (
      enemy: '*gurgling hiss*',
      hero: 'Hard pass on the radiation hug, pal.',
    ),
    (
      enemy: '*rattling rasp*',
      hero: 'Use a breath mint before charging me!',
    ),
    (
      enemy: '*wet click-snarl*',
      hero: 'Ugh. Smells like burnt tires and regret.',
    ),
  ];

  static const List<BanterPair> ghoulRound2 = [
    (
      enemy: '*frenzied snarl*',
      hero: 'Hey! Personal space, corpse-face!',
    ),
    (
      enemy: '*raspy gurgle*',
      hero: 'Yeah, that sounds contagious. Staying back.',
    ),
  ];

  static const BanterPair ghoulLowHp = (
    enemy: '*hungry screech*',
    hero: 'Not on today\'s ghoul menu!',
  );

  static const List<BanterPair> ghoulRound3 = [
    (
      enemy: '*snapping jaw*',
      hero: 'Stubborn bastard. Just stay down!',
    ),
    (
      enemy: '*hollow wheeze*',
      hero: 'Even your lungs are begging you to quit.',
    ),
  ];

  // Human enemies (Scappers, Raider Enforcers).
  static const List<BanterPair> humanRound1 = [
    (
      enemy: 'Empty your pack, vault rat!',
      hero: 'How about you empty your pockets first?',
    ),
    (
      enemy: 'Wrong door to kick in, scavenger.',
      hero: 'Funny, I was about to say the same thing.',
    ),
    (
      enemy: 'Fresh meat! Hold still!',
      hero: 'Bad news, pal—I shoot back.',
    ),
  ];

  static const List<BanterPair> humanRound2 = [
    (
      enemy: 'That scrap armor won\'t save you!',
      hero: 'Saved me just fine so far!',
    ),
    (
      enemy: 'Stop dodging and take a hit!',
      hero: 'Not how a gunfight works, buddy.',
    ),
    (
      enemy: 'I call dibs on your boots!',
      hero: 'Too bad, they\'re staying on my feet.',
    ),
  ];

  static const BanterPair humanLowHp = (
    enemy: 'You\'re bleeding out! Drop it!',
    hero: 'Still breathing... that\'s all I need!',
  );

  static const List<BanterPair> humanRound3 = [
    (
      enemy: 'Why won\'t you just drop?!',
      hero: 'Pure spite. Ask the guys downstairs.',
    ),
    (
      enemy: 'I\'m out of jokes—just die!',
      hero: 'Same. Let\'s wrap this up.',
    ),
  ];

  // Robot enemies (Security Drone, Pre-War Battlemech).
  static const List<BanterPair> robotRound1 = [
    (
      enemy: '[INTRUDER DETECTED. LETHAL FORCE.]',
      hero: 'Tell your programmer I have a visitor pass!',
    ),
    (
      enemy: '[WARNING: UNSCHEDULED HUMAN.]',
      hero: 'Check my calendar. I\'m right on time.',
    ),
    (
      enemy: '[SCAN COMPLETE: ZERO CHANCE.]',
      hero: 'Your sensors clearly need a reboot.',
    ),
  ];

  static const List<BanterPair> robotRound2 = [
    (
      enemy: '[TARGET PERSISTS. RECALIBRATING.]',
      hero: 'Recalibrate this, tin can!',
    ),
    (
      enemy: '[FILING COMPLAINT... DENIED.]',
      hero: 'Classic pre-war customer service.',
    ),
  ];

  static const BanterPair robotLowHp = (
    enemy: '[VITALITY CRITICAL. PREPARING MOP.]',
    hero: 'A mop?! Oh, that\'s cold, tin can!',
  );

  static const List<BanterPair> robotRound3 = [
    (
      enemy: '[BATTERY CRITICAL. OVERDRIVE.]',
      hero: 'Just short-circuit already!',
    ),
    (
      enemy: '[ERROR: HOSTILE TOO STUBBORN.]',
      hero: 'That\'s a feature, not a bug.',
    ),
  ];

  // Apex / Alpha Bosses (floor-agnostic, scout-name-agnostic).
  static const List<BanterPair> bossRound1 = [
    (
      enemy: 'YOU GOT A DEATH WISH, RAT? PUNISH TIME!',
      hero: 'Whoa... big guy, tiny temper. Steady.',
    ),
    (
      enemy: 'MY FLOOR. MY RULES. YOUR GRAVE.',
      hero: 'Cute speech. Mind if I loot first?',
    ),
    (
      enemy: 'FINALLY! SOMETHING WORTH CRUSHING!',
      hero: 'Flattered, really. Still shooting.',
    ),
  ];

  static const List<BanterPair> bossRound2 = [
    (
      enemy: 'ANGRY NOW! SMASH YOU FLAT!',
      hero: 'Yeah, yeah—less talking, more dodging!',
    ),
    (
      enemy: 'STOP SQUIRMING, BUG!',
      hero: 'Would you hold still for a giant club?',
    ),
  ];

  static const BanterPair bossLowHp = (
    enemy: 'ONE MORE SWING AND YOU\'RE PASTE!',
    hero: 'Bleeding out... come on, one clean shot!',
  );

  static const List<BanterPair> bossRound3 = [
    (
      enemy: 'NO ONE WALKS OUT OF HERE ALIVE!',
      hero: 'Funny. Watch me walk.',
    ),
    (
      enemy: 'MY TURF. GET OUT. FOREVER.',
      hero: 'You really need better anger management.',
    ),
  ];

  // Playable Sentry Bot replies (overrides human slang).
  static const List<String> sentryBotReplies = [
    '[THREAT LOGGED. ENGAGING.]',
    '[HUMOR MODULE: 0%. FIRE.]',
    '[ADVICE: RETREAT. PROBABILITY: LOW.]',
    '[SARCASM DETECTED. IGNORING.]',
    '[TARGET: ANNOYING. REMOVING.]',
  ];
  static const String sentryBotLowHp = '[HULL CRITICAL. RUDE.]';

  // Playable Alley Cat replies (non-verbal feral cat attitude).
  static const List<String> alleyCatReplies = [
    '*hiss* ...',
    '*ears flat, claws out*',
    '*angry yowl*',
    '*low feral growl*',
    '*tail flicks* ...',
  ];
  static const String alleyCatLowHp = '*ragged hiss*';

  static const List<String> emptyScrapQuips = [
    '"Nothing but rusted tins and rat droppings."',
    '"Picked clean already. Waste of time."',
    '"Just bent metal and ash."',
    '"Empty. Better luck in the next room."',
  ];

  static const List<String> overseerQuips = [
    '"Vault 42 air filters at 64%. Try not to get anyone eaten."',
    '"Reminder: Mutated rats are NOT Vault-Tec approved pets."',
    '"Caps keep the lights on. Bring back something shiny."',
    '"Radio check: Surface radiation nominal. Which means lethal."',
  ];

  static const List<String> idleFourthWallQuips = [
    '"Hey... staring at the screen. Tap a room or watch me breathe?"',
    '"Wait. Is the Overseer real, or just a thumb hovering over glass?"',
    '"Hello? Finger-god? My knees hurt standing in this corridor."',
    '"If the Overseer blew the budget on this sequel, why am I on standby?"',
    '"Day 42: Waiting for you to pick which door looks less lethal."',
    '"Did you grab coffee while I\'m stuck in a radiation zone?"',
    '"Plot twist: there is no Vault 42. Just rectangles and bad decisions."',
  ];
}
