;;===============================================================
;; SECCION: Efectos de sonido
;;===============================================================
;; Cada efecto escribe los registros de un canal y lo hace sonar (bit 7 de rNR14 o
;; rNR44). Todas guardan AF, asi se pueden llamar en medio de cualquier rutina.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Disparo de flecha (canal 1: pitido corto que sube rapido).
sfx_shoot:
    push af
    ld a, $16                   ;; barrido: sube el tono rapido (tiempo 1, paso 6)
    ldh [rNR10], a
    ld a, $40                   ;; onda al 25%
    ldh [rNR11], a
    ld a, $A1                   ;; volumen 10 que baja enseguida
    ldh [rNR12], a
    ld a, $90                   ;; \ frecuencia $790 (agudo)
    ldh [rNR13], a              ;; |
    ld a, $87                   ;; | bit 7: suena
    ldh [rNR14], a              ;; /
    pop af
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Flecha que da a un monstruo o a un santuario (canal 4: golpe seco de ruido).
sfx_hit:
    push af
    ld a, 0                     ;; duracion
    ldh [rNR41], a
    ld a, $A1                   ;; volumen 10 que baja enseguida
    ldh [rNR42], a
    ld a, $32                   ;; ruido medio-agudo
    ldh [rNR43], a
    ld a, $80                   ;; bit 7: suena
    ldh [rNR44], a
    pop af
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; El jugador recibe un golpe (canal 4: ruido grave y mas largo).
sfx_hurt:
    push af
    ld a, 0                     ;; duracion
    ldh [rNR41], a
    ld a, $F2                   ;; volumen 15 que baja mas despacio
    ldh [rNR42], a
    ld a, $55                   ;; ruido grave
    ldh [rNR43], a
    ld a, $80                   ;; bit 7: suena
    ldh [rNR44], a
    pop af
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Coger llave o pocion, abrir puerta o subir de rango (canal 1: tono que sube).
sfx_item:
    push af
    ld a, $15                   ;; barrido: sube el tono (tiempo 1, paso 5)
    ldh [rNR10], a
    ld a, $80                   ;; onda al 50%
    ldh [rNR11], a
    ld a, $D2                   ;; volumen 13 que baja despacio
    ldh [rNR12], a
    ld a, $60                   ;; \ frecuencia $660
    ldh [rNR13], a              ;; |
    ld a, $86                   ;; | bit 7: suena
    ldh [rNR14], a              ;; /
    pop af
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Coger el orbe o matar al jefe (canal 1: tono que sube mas lento y dura mas).
sfx_orb:
    push af
    ld a, $24                   ;; barrido: sube el tono (tiempo 2, paso 4)
    ldh [rNR10], a
    ld a, $80                   ;; onda al 50%
    ldh [rNR11], a
    ld a, $F3                   ;; volumen 15 que baja lento
    ldh [rNR12], a
    ld a, $30                   ;; \ frecuencia $630
    ldh [rNR13], a              ;; |
    ld a, $86                   ;; | bit 7: suena
    ldh [rNR14], a              ;; /
    pop af
    ret
