"""Royal Court Chaos · answering phrases for the five original bass parts.

Each line is two bars. A cell is an eighth note at the wave's tempo.
'-' is deliberate silence. The player and the alarm bell own pulse 2
whenever they need it. A missed note never queues behind a warning.
"""

# Tracks 9–12 start at the boss bell, independent of elapsed time.
# Track 13 brings back the original Last Call on the last pre-title wave.
ANSWERS = [
    # Green Room · call from behind the curtain
    """- - - - E5 - C5 -    - - - G4 A4 - - -
       - B4 - D5 - - B4 -   - - G4 - E5 - D5 C5
       - - - A4 C5 - E5 -   - - - G5 E5 - C5 -
       - A4 - - D5 - C5 -   B4 - - - - - - -""",
    # Feeding Time · offbeats
    """- A4 - - E5 - - C5   - A4 - E5 - - - -
       - G4 - B4 - D5 - -   C5 - - E5 - - - -
       - C5 - - A4 - - E5   - G5 - E5 - - - C5
       - F5 - - D5 - - A4   B4 - - - E5 - - -""",
    # Murder Dozer · hammer stroke
    """- - A4 - - - A4 -    - - E5 - - C5 - -
       G4 - - - B4 - - -    C5 - E5 - G5 - - -
       - - A4 - - - C5 -    - - E5 - G5 - E5 -
       D5 - - - A4 - - -    B4 - - E5 - - - -""",
    # Loading Dock · a pair of crossing whistles
    """- - - F5 - E5 D5 -   - A4 - - - - D5 -
       - - - D5 - C5 B4 -   - A4 - - - E5 - -
       - - D5 - A4 - C5 -   - G4 - - C5 - E5 -
       - - Bb4 - - A4 G4 -  - - A4 - - - - -""",
    # Night Shift · long shadows
    """- - - - A4 - - -     D5 - - - - C5 - -
       - Bb4 - - G4 - - -   - - A4 - C5 - E5 -
       - - F5 - - E5 - -    - D5 - - C5 - - -
       - - - - G4 - Bb4 -   - A4 - - - - - -""",
    # Keeper · watch change
    """D5 - - A4 - - D5 -   - - F5 - E5 - - -
       - G4 - D5 - - Bb4 -  A4 - - E5 - - C5 -
       D5 - - F5 - - A5 -   - - G5 - E5 - - -
       G4 - - Bb4 - D5 - -  E5 - - - A4 - - -""",
    # Pen Break · broken chain
    """- G4 - - D5 - - Bb4  - - D5 - - F5 - -
       - - E5 G5 - - E5 -   D5 - - A4 - - - -
       - G4 - - D5 - Bb4 -  - A4 - - C5 - F5 -
       - - E5 - C5 - - G4   - - A4 - - D5 - -""",
    # Championship · the crown
    """G4 - - D5 - - G5 -   F5 - - Bb4 - - D5 -
       - G4 - C5 - E5 - -   - A4 - - D5 - - -
       G4 - - Bb4 - - D5 -  F5 - - A4 - - C5 -
       - G4 - C5 - E5 - -   D5 - - - - - - -""",
    # Hunting Grounds · a distant two-note answer
    """- - - - A4 - - -    - D5 - - - - - -
       - - A4 - - - G4 -   - - - - E5 D5 - -
       - - - - D5 - - -    - F5 - - - - - -
       - - Bb4 - - - G4 -  - - E5 - - - - -""",
    # Dozer · the hammer answers in D
    """- - D5 - - - D5 -    - - C5 - - A4 - -
       - - A4 - - - D5 -    - - F5 - - - - -
       - - D5 - - - D5 -    - - F5 - - C5 - -
       - - Bb4 - - - G4 -   - A4 - - - - - -""",
    # Keeper · behind the shield
    """- A4 - - D5 - F5 -   - - C5 - - - A4 -
       - - D5 - - - A4 -    - C5 - - - - - -
       - A4 - - F5 - D5 -   - - C5 - - F5 - -
       - Bb4 - - D5 - G4 -  - - A4 - - - - -""",
    # Champion · two short calls and a rising response
    """- - D5 D5 - A4 - -   - - F5 F5 - C5 - -
       - - D5 - - F5 - A5   - - - - - - - -
       - - A4 A4 - D5 - -   - - C5 C5 - F5 - -
       - Bb4 - D5 G5 - - -  - - A4 - - - - -""",
    # The hidden blades · three notes on the offbeat
    """- - D5 - - F5 - -   - - E5 - - C5 - -
       - - A4 - - - D5 -   F5 E5 - - - A4 - -
       - - D5 - - A5 - -   - - G5 - - F5 - -
       - - D5 - - G4 - -   - - E5 - D5 - - -""",
    # Last Call · bright turn over the darker progression
    """- - D5 - G5 F5 - D5  - - Bb4 - - - F5 -
       - - E5 - C5 - G4 -   D5 - - - - - - -
       - - D5 - G5 F5 - D5  - - C5 - - - A4 -
       - G4 - C5 - - E5 -   F5 - - D5 - - - -""",
]


def score(notes, parts):
    leads = [notes[0]] + [n[:-1] + str(int(n[-1])+2) for n in notes[1:]]
    assert len(ANSWERS) == 14 and len(leads) <= 16
    # Nine stages, four duels, then the separate Last Call answer.
    backing = (0, 0, 0, 1, 1, 1, 2, 2, 4, 3, 3, 3, 4, 2)
    for line, part in zip(ANSWERS, backing, strict=True):
        bass = parts[part].split()
        answer = line.split()
        assert len(answer) == len(bass) == 64
        for low, high in zip(bass, answer):
            yield notes.index(low) | (leads.index(high) << 4)
