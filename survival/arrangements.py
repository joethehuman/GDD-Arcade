"""Royal Court Chaos · answering phrases for the four original bass parts.

Each line is two bars. A cell is an eighth note at the wave's tempo.
'-' is deliberate silence. The player and the alarm bell own pulse 2
whenever they need it. A missed note never queues behind a warning.
"""

# The last three entrances start at the boss bell, independent of how
# long it took to survive the wave. Each has a separate answering call.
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
    # Last Call · bright turn over the darker progression
    """- - D5 - G5 F5 - D5  - - Bb4 - - - F5 -
       - - E5 - C5 - G4 -   D5 - - - - - - -
       - - D5 - G5 F5 - D5  - - C5 - - - A4 -
       - G4 - C5 - - E5 -   F5 - - D5 - - - -""",
    # Championship · the crown
    """G4 - - D5 - - G5 -   F5 - - Bb4 - - D5 -
       - G4 - C5 - E5 - -   - A4 - - D5 - - -
       G4 - - Bb4 - - D5 -  F5 - - A4 - - C5 -
       - G4 - C5 - E5 - -   D5 - - - - - - -""",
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
]


def score(notes, parts):
    leads = [notes[0]] + [n[:-1] + str(int(n[-1])+2) for n in notes[1:]]
    assert len(ANSWERS) == 12 and len(leads) <= 16
    for track, line in enumerate(ANSWERS):
        bass = parts[track//3].split()
        answer = line.split()
        assert len(answer) == len(bass) == 64
        for low, high in zip(bass, answer):
            yield notes.index(low) | (leads.index(high) << 4)
