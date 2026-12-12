;;===============================================================
;; SECCION: Lectura del pad
;;===============================================================
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Lee la cruceta y los botones. Deja en input_held lo que esta pulsado y en
;; input_pressed lo que se acaba de pulsar en este frame (bits BTN_xxx, 1 = pulsado).
;; MODIFICA: A, B
input_update:
    ld a, $20                   ;; \ selecciona la cruceta
    ldh [rP1], a                ;; /
    ldh a, [rP1]                ;; \ leemos varias veces para que
    ldh a, [rP1]                ;; | la lectura se estabilice
    ldh a, [rP1]                ;; /
    cpl                         ;; el pad da 0 = pulsado: lo invertimos
    and $0F
    ld b, a                     ;; B = cruceta en los bits 0-3
    ld a, $10                   ;; \ selecciona los botones
    ldh [rP1], a                ;; /
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    cpl
    and $0F
    swap a                      ;; los botones van a los bits 4-7
    or b
    ld b, a                     ;; B = todo lo que esta pulsado
    ld a, $30                   ;; \ deselecciona los dos grupos
    ldh [rP1], a                ;; /
    ld a, [input_held]          ;; \ recien pulsados: los que antes
    xor b                       ;; | estaban a 0 y ahora estan a 1
    and b                       ;; |
    ld [input_pressed], a       ;; /
    ld a, b
    ld [input_held], a
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Vector de una direccion (tabla DirVec).
;; ENTRADA: A = direccion (0-7)
;; DEVUELVE: D = dx, E = dy (-1, 0 o 1)
;; MODIFICA: A, DE
get_dir_vector:
    push hl
    add a                       ;; cada entrada de DirVec son 2 bytes
    ld e, a
    ld d, 0
    ld hl, DirVec
    add hl, de
    ld a, [hl+]
    ld d, a
    ld e, [hl]
    pop hl
    ret
