; Memory for the independent ROM. Entity positions are pixel centers.
DEF rP1  = $ff00
DEF rNR10 = $ff10
DEF rNR11 = $ff11
DEF rNR12 = $ff12
DEF rNR13 = $ff13
DEF rNR14 = $ff14
DEF rNR21 = $ff16
DEF rNR22 = $ff17
DEF rNR23 = $ff18
DEF rNR24 = $ff19
DEF rNR41 = $ff20
DEF rNR42 = $ff21
DEF rNR43 = $ff22
DEF rNR44 = $ff23
DEF rLCDC = $ff40
DEF rLY   = $ff44
DEF rVBK  = $ff4f
DEF rBGPI = $ff68
DEF rBGPD = $ff69
DEF rOBPI = $ff6a
DEF rOBPD = $ff6b
DEF READY = 0
DEF PLAY = 1
DEF CHOOSE = 2
DEF DEAD = 3
DEF WON = 4
DEF PAUSED = 5
DEF NEXT = 6
DEF VICTORY = 7
DEF POWERS = 8
DEF FEEDING = 1
DEF DOZER = 2
DEF DOCK = 3
DEF NIGHT = 4
DEF KEEPER = 5
DEF PEN = 6
DEF CHAMPIONSHIP = 7
DEF FINAL = 8
DEF LAST_WAVE = FINAL
DEF RUNNER = 3
DEF QUILL = 4
DEF HUNTER_HP = 160
DEF BASE_PURSE = 9   ; units of 500
DEF TITLE_PURSE = 13
DEF HUNT_PURSE = 19
ASSERT HUNT_PURSE * 5 < 100 ; the pause card has four digits
DEF SCYTHE_TILE = 128
DEF QUILL_TILE = SCYTHE_TILE + 8*9
DEF SIGHT_TILE = QUILL_TILE + 4
DEF CUT_TILE = SIGHT_TILE + 1
DEF THORN_TILE = SIGHT_TILE + 2
DEF BLADE_TILE = SIGHT_TILE + 3
DEF WATCH = 0
DEF MARK = 1
DEF LEAP = 2
DEF OPEN_SHELL = 3
DEF FAN = 4
DEF SLASH = 5
DEF PROWL = 6
DEF VOLLEY = 7
DEF CONFIRM = %10010000
DEF A_PRESS = %00010000
DEF B_PRESS = %00100000
DEF HEARTS = 3
DEF MOBS = 14
DEF DROPS = 32
DEF SHOTS = 3
DEF SPARKS = 4
DEF TRIPLICATE = 3
DEF TRIPLE_SPARKS = SPARKS - 1
DEF MAPLEN = 32*18
DEF CROWD_CAP = 5  ; two objects each for Donut and Dozer, one aim marker
DEF NOVA_STEPS = 10
DEF HASTE = 156
DEF FINAL_HASTE = 96 ; shorter bursts in the two waves with crystal trails
; Each actor uses 8 bytes, each shot, drop or animation uses 4.
DEF MOB_SIZE = 8   ; HP, X, Y, type, step accumulator, hit flash, bite timer, burst stamp
DEF BOSS_HP = 32
DEF CHAMPION_HP = 88
DEF BOSS = 3
DEF BOSS_SLOT = MOBS*MOB_SIZE
DEF EMPTY = $ff
DEF SPLIT = 3
DEF GOLD = 5
DEF MINT = 6
DEF ROSE = 4
DEF LILAC = 7

SECTION UNION "Game work", WRAM0[$c000]
shadow: ds 160

    ds $c100 - @
enemies: ds MOBS*MOB_SIZE
boss: ds MOB_SIZE
DEF bx EQUS "boss+1"
DEF by EQUS "boss+2"

    ds $c200 - @
traffic: ds 160
    ds $c300 - @
lines: ds 160
    ds $c400 - @
drops: ds DROPS*4   ; stacked quantity, X, Y, life in half-rate ticks
    ds $c500 - @
edits: ds 64*3      ; VRAM high, low, tile
    ds $c600 - @
floorMap: ds MAPLEN
    ds $c900 - @
floorColors: ds MAPLEN
    ds $cc00 - @
cardMap: ds MAPLEN
SECTION "Card colors", WRAMX[$d000], BANK[1]
cardColors: ds MAPLEN
; Stays resident while the game runs. Separate from both card planes.
courtArt: ds 16
courtHunt: ds 16
ASSERT @ <= $d300

SECTION "Runtime", WRAMX[$d300], BANK[1]
allVars:
input_held: ds 1
input_pressed: ds 1
mode: ds 1
confirmGuard: ds 1
swapScene: ds 1
best: ds 3          ; score in tens, 6 packed decimal digits, little-endian
tune: ds 2
tuneWait: ds 1
bass: ds 1
bassBeat: ds 1
logicTick: ds 1
lastLine: ds 1
heroRamp: ds 1
runVars:
wave: ds 1          ; zero based
banked: ds 3        ; direct run total through the previous completed stage
pickupBank: ds 2
bestBank: ds 1
upgrades:
rapid: ds 1
mongo: ds 1
impact: ds 1
waveVars:
score: ds 3
stars: ds 2         ; collected XP, 4 packed decimal digits
bestChain: ds 1
DEF SCORE_SNAPSHOT = @ - score
ASSERT SCORE_SNAPSHOT == upgrades - banked
cursor: ds 1
    ds 1             ; keep the standalone combat fields at their original addresses
heart: ds 1
px: ds 1
py: ds 1
facing: ds 1
stride: ds 1
moveDir: ds 1
lastX: ds 1
lastY: ds 1
dashDir: ds 1
dashTime: ds 1
dashWait: ds 1
novaWait: ds 1
dashBuffer: ds 1
novaBuffer: ds 1
invincible: ds 1
hurt: ds 1
xp: ds 1
surge: ds 1
proc: ds 1
blastX: ds 1
blastY: ds 1
blastStep: ds 1
blastSize: ds 1
blastPower: ds 1
blastChain: ds 1
chainTime: ds 1
chainSize: ds 1
blastStamp: ds 1
fireWait: ds 1
rockets: ds SHOTS*4    ; life, X, Y, target actor slot
pals: ds TRIPLICATE*2  ; X, Y for each orbiting Mongo
spark: ds SPARKS*4     ; timer, X, Y, visual family
sparkNext: ds 1
time: ds 1
seconds:: ds 1
subsecond: ds 1
spawnWait: ds 1
spawnIndex: ds 1
typeIndex: ds 1
dockSide: ds 1      ; 0 left, 2 right
dockPose: ds 1      ; active side plus preview pulse for the opposite doors
dockLast: ds 1
dockGuards: ds 1      ; vent flags in the ordinary actor pool. 1 below, 2 above
dropHead: ds 1
reach: ds 1
bossState: ds 1
bossDelay: ds 1
rushX: ds 1
rushY: ds 1
rushDX: ds 1
rushDY: ds 1
rushMajor: ds 1
rushErrors: ds 2
aimX: ds 1
aimY: ds 1
aimFixed: ds 1      ; end of tracking, before the first moving tick
shieldCarry: ds 1   ; Keeper banks thirds of a point across front hits
orbitY: ds 1       ; tangent uses the ring center, including near a rail
    ds 3              ; keep subsequent offsets stable
bossDown: ds 1
; Transient work variables
entity: ds 1
tempX: ds 1
tempY: ds 1
distX: ds 1
distY: ds 1
distance: ds 1
nearest: ds 1
source: ds 1
slot: ds 1
tileCount: ds 1
oamPos: ds 1
stamp: ds 1
attr: ds 1
ringIndex: ds 1
tally: ds 1
runnerDue: ds 1     ; first slot is reserved for an announced straight run
runnerDir: ds 1
runnerGate: ds 1    ; fixed Y of an announced Night Shift entrance
runnerWind: ds 1
cutoff: ds 1
cutWait: ds 1
sectionBeat: ds 1
flankLeft: ds 1
flankX: ds 1
flankY: ds 1        ; midpoint of the announced gate pair
bossAdds: ds 1
lastPack: ds 1
rushIndex: ds 1     ; 0, 1, 2 in a Championship sequence
guardFace: ds 1     ; shield right, left, down, up
curtain: ds 1
leadWait: ds 1
alertWait: ds 1
cueCount: ds 1
cueTile: ds 1
cueMap: ds 3*2      ; high, low VRAM address for each of three marks
storedEnd: ds 1
storedCues: ds 3*4  ; original palette, tile, low, high
ASSERT HIGH(cueMap) == HIGH(storedCues+3*4)
ASSERT LOW(storedCues) > 0
ASSERT LOW(storedCues + 3*4) > LOW(storedCues)

bossBite: ds 1
bossPrize: ds 1     ; post-bell clear award in steps of 500
bellHold: ds 1
noiseHold: ds 1
pendingSurge: ds 1
duelMusic: ds 1
chainNote: ds 1
takenX: ds 1
takenY: ds 1
takenTicks: ds 1
entryTicks: ds MOBS
ASSERT HIGH(entryTicks) == HIGH(entryTicks + MOBS - 1)
; A heart shares an existing crystal stack and its entire payout.
heartOffers: ds 1   ; ordinary hearts offered this stage
waveHeart: ds 1     ; at most one drop per wave, even after expiry
heartSlot: ds 1     ; low byte of the stack's life counter, zero if absent
heartCell: ds 2     ; BG address, high then low
heartInk: ds 1      ; bit 7 requests one attribute write
endVars:
ASSERT endVars <= $d400 ; collection profiles start here

SECTION UNION "DMA code", HRAM[$ff80]
transfer: ds 16

; The launcher calls each map stop a stage (legacy variable "wave").
; bout is the one-based wave inside it. No interim data enters SRAM.
DEF FAVOR = 9
DEF SURVIVE = 0
DEF DEFEAT = 1
DEF HUNT = 2
DEF DUEL = 3
DEF QUICK_DASH = 1
DEF MAGNET = 2
DEF LONG_SURGE = 3

; Ordinary entrance routes. Overlay attacks have a separate cue and budget.
DEF PERIMETER = 0
DEF DOORS = 1
DEF DIAGONALS = 2
DEF SIDES = 3
DEF FLIGHT = 4
DEF LANES = 5
DEF PARADE = 6

SECTION "Court encounters", WRAMX[$dc00], BANK[1]
tour:
bout:: ds 1
boutCount: ds 1
favor:: ds 1
wasHit:: ds 1
noLoot: ds 1 ; Hunt escorts and their drops never pay, even after the bell
healed: ds 1
restTicks: ds 1
barTint: ds 1
; Per-wave authored fields, copied from the art bank at each announcement.
boutData:
objective:: ds 1
targetCount: ds 1
cadence: ds 1
packetSize: ds 1
gatePlan: ds 1
recoverAfter: ds 1
castList: ds 8
waveTitle: ds 15
; Indexed by remaining seconds. Byte 0 unused.
events: ds 27
boutDataEnd:
remaining:: ds 1
stock: ds 1
packetLeft: ds 1
packetIndex: ds 1
huntWait: ds 1
eliteSide: ds 1
bounty: ds 1
huntAge: ds 1
huntTick: ds 1
eliteEntry: ds 1
runnerRest: ds 1
specialWait: ds 1
special: ds 1
formationWait: ds 1
; Stage 9 only. Per-actor hunting strides and the final duel are disjoint.
; loadBout clears both. Nothing below this line enters the saved profile.
quillPhase: ds MOBS
quillX: ds MOBS
quillY: ds MOBS
hunterPose: ds 1
hunterPass: ds 1
hunterEcho: ds 1     ; 0 single, 1 red hooks, 2 quicker return cut
hunterEvent: ds 1
hunterX: ds 1
hunterY: ds 1
jumpVelX: ds 2
jumpVelY: ds 2
jumpSubX: ds 1
jumpSubY: ds 1
thornDir: ds 1
; Three thorns. Life, x, y, x/y fraction, x/y signed velocity, unused.
thorns: ds 3*8
ASSERT HIGH(thorns)==HIGH(thorns+3*8)
ASSERT HIGH(quillPhase)==HIGH(quillY+MOBS-1)
tourEnd:
ASSERT @ <= $df00
