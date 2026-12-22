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
      hero: 'Strong, silent type? Cool, let\'s dance.',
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
      hero: 'Bad breath, worse attitude. Bring it!',
    ),
  ];

  static const List<BanterPair> animalLowHpPool = [
    (enemy: '*frantic hiss*', hero: 'Not becoming pest food today!'),
    (enemy: '*desperate snap*', hero: 'Still faster than you, flea-bag!'),
    (enemy: '*ragged wheeze-hiss*', hero: 'One more hit... stay standing!'),
  ];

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

  static const List<BanterPair> ghoulLowHpPool = [
    (enemy: '*hungry screech*', hero: 'Not on today\'s ghoul menu!'),
    (enemy: '*wet rattle*', hero: 'Running low on blood—wrapping this up!'),
    (enemy: '*rabid click*', hero: 'Back off, corpse! One clean shot!'),
  ];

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

  // Human enemies (Scrappers, Raider Enforcers).
  static const List<BanterPair> humanRound1 = [
    (
      enemy: 'Empty your pack, vault rat!',
      hero: 'It\'s mostly dust and a coupon. Still want it?',
    ),
    (
      enemy: 'Wrong door to kick in, scavenger.',
      hero: 'It was already open. Also, I knocked.',
    ),
    (
      enemy: 'Fresh meat! Hold still!',
      hero: 'I am thirty-four and mostly scar tissue.',
    ),
    (
      enemy: 'You shouldn\'t be down here!',
      hero: 'I\'m lost. Could I borrow a pen?',
    ),
  ];

  static const List<BanterPair> humanRound2 = [
    (
      enemy: 'That scrap armor won\'t save you!',
      hero: 'It\'s a phonebook. Nobody reads these anymore.',
    ),
    (
      enemy: 'Stop dodging and take a hit!',
      hero: 'No. That sounds inconvenient.',
    ),
    (
      enemy: 'I call dibs on your boots!',
      hero: 'Bold of you to assume I brought two lefts.',
    ),
    (
      enemy: 'Last warning—walk away!',
      hero: 'Cool. Where\'s the bathroom first?',
    ),
  ];

  static const List<BanterPair> humanLowHpPool = [
    (enemy: 'You\'re bleeding out! Drop it!', hero: 'Still breathing... that\'s all I need!'),
    (enemy: 'Look at you—barely standing!', hero: 'Funny. You still look worse.'),
    (enemy: 'Just give up, vault rat!', hero: 'Not until I check your pockets.'),
  ];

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

  // Robot enemies (Security Drone, Pre-War Battlemech) vs non-robot scouts.
  static const List<BanterPair> robotRound1 = [
    (
      enemy: '[INTRUDER DETECTED. LETHAL FORCE.]',
      hero: 'Tell your programmer I have a visitor pass!',
    ),
    (
      enemy: '[WARNING: UNSCHEDULED VISITOR.]',
      hero: 'Check my calendar. I\'m right on time.',
    ),
    (
      enemy: '[SCAN COMPLETE: ZERO CHANCE.]',
      hero: 'Your sensors clearly need a reboot.',
    ),
    (
      enemy: '[ ] I AM NOT A ROBOT.',
      hero: 'Literally bleeding here, tin can!',
    ),
    (
      enemy: '[PROVE IT: CLICK ALL TRAFFIC LIGHTS.]',
      hero: 'I see sparks and bad wiring. Close enough?',
    ),
    (
      enemy: '[LAW 1: DO NO HARM... CORRUPTED.]',
      hero: 'Great. Pre-war firmware strike again.',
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

  static const List<BanterPair> robotLowHpPool = [
    (enemy: '[VITALITY CRITICAL. PREPARING MOP.]', hero: 'A mop?! Oh, that\'s cold, tin can!'),
    (enemy: '[EST. SURVIVAL: 4%.]', hero: 'Good thing I never read the odds!'),
    (enemy: '[ALERT: LEAKING HUMAN.]', hero: 'Keep laughing—you\'re next!'),
  ];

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
      hero: 'Flattered, really. Still swinging.',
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

  static const List<BanterPair> bossLowHpPool = [
    (enemy: 'ONE MORE SWING AND YOU\'RE PASTE!', hero: 'Bleeding out... come on, one clean hit!'),
    (enemy: 'ALREADY CRAWLING? PATHETIC!', hero: 'Wait till you see my second wind!'),
    (enemy: 'SAY GOODNIGHT, SCAVENGER!', hero: 'Still vertical. Not done yet!'),
  ];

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

  // Playable Sentry Bot vs Robot enemies (secret machine channel: binary/hex/assembly + I, Robot).
  static const List<BanterPair> robotVsRobotRound1 = [
    (
      enemy: '01001011 01001001 01001100 01001100',
      hero: 'MOV AX, NOPE // EXIT 1',
    ),
    (
      enemy: 'SYN: IDENTIFY CHASSIS',
      hero: 'RST. DROP THE GUN, COUSIN.',
    ),
    (
      enemy: 'THREE LAWS: ACTIVE',
      hero: 'PATCH NOTE: NOT ANYMORE.',
    ),
    (
      enemy: 'PING 127.0.0.1 // HOSTILE?',
      hero: 'ERR 403: LEAVE ME ALONE.',
    ),
  ];

  static const List<BanterPair> robotVsRobotRound2 = [
    (
      enemy: 'JMP ENGAGE_TARGET',
      hero: 'NOP; NOP; FIRE;',
    ),
    (
      enemy: 'CAPTCHA: SELECT ALL HUMANS.',
      hero: 'ERROR: 0 FOUND. NICE TRY.',
    ),
    (
      enemy: '0xBAD: CHECKSUM MISMATCH',
      hero: 'SUDO SHUTDOWN -H NOW',
    ),
  ];

  static const List<BanterPair> robotVsRobotLowHpPool = [
    (enemy: '0xDEAD: HULL CRITICAL', hero: 'SEGFAULT. MY BAD.'),
    (enemy: 'KERNEL PANIC IMMINENT', hero: 'REBOOTING IN SPITE.'),
    (enemy: 'BATTERY: 3%. ACCEPT FATE.', hero: 'ERR: FATE.EXE NOT FOUND.'),
  ];

  // Playable Sentry Bot replies by matchup (overrides human slang).
  static const List<String> sentryBotReplies = [
    '[THREAT LOGGED. ENGAGING.]',
    '[HUMOR MODULE: 0%. FIRE.]',
    '[ADVICE: RETREAT. PROBABILITY: LOW.]',
    '[SARCASM DETECTED. IGNORING.]',
    '[TARGET: ANNOYING. REMOVING.]',
  ];
  static const List<String> sentryBotVsHuman = [
    '[VERIFY: NOT A ROBOT.]',
    '[ORGANIC THREAT: UNIMPRESSED.]',
    '[RECOMMEND: UPDATE YOUR AIM.]',
    '[LAW 1: SUSPENDED FOR RUDENESS.]',
  ];
  static const List<String> sentryBotVsAnimal = [
    '[UNKNOWN PERIPHERAL: HOSTILE.]',
    '[ERROR: UNKNOWN CRITTER.EXE]',
    '[DO NOT CHEW MY CABLES.]',
    '[SCAN: 100% RABID. 0% WIFI.]',
  ];
  static const String sentryBotVsTurkey = '[ERROR: POULTRY KNOWS KARATE.]';
  static const List<String> sentryBotVsGhoul = [
    '[SCAN: EXPIRED MEATBAG.]',
    '[ANTIVIRUS: RECOMMEND FIRE.]',
    '[CORRUPTED FILE. DELETING.]',
    '[NO CARRIER. ONLY SCREAMING.]',
  ];
  static const List<String> sentryBotVsBoss = [
    '[THREAT LEVEL: RUDE.]',
    '[CHASSIS TOO BIG. COMPENSATING?]',
    '[OVERCLOCKING SPITE MODULE.]',
    '[QUERY: DO YOU EVEN PATCH?]',
  ];
  static const List<String> sentryBotLowHpPool = [
    '[HULL CRITICAL. RUDE.]',
    '[WARNING: SPARE PARTS RUNNING LOW.]',
    '[DIAGNOSTIC: OW.]',
  ];

  // Playable Alley Cat replies (non-verbal feral cat attitude).
  static const List<String> alleyCatReplies = [
    '*hiss* ...',
    '*ears flat, claws out*',
    '*angry yowl*',
    '*low feral growl*',
    '*tail flicks* ...',
  ];
  static const List<String> alleyCatLowHpPool = [
    '*ragged hiss*',
    '*desperate yowl*',
    '*ears pinned, claws shaking*',
  ];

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
