extends AudioStreamPlayer

const ATTACK = preload("res://sfx/attack.ogg")
const CRIT = preload("res://sfx/crit.ogg")
const HIT = preload("res://sfx/hit.ogg")
const MISS = preload("res://sfx/miss.ogg")
const PICKUP = preload("res://sfx/pickup.ogg")
const PORTAL = preload("res://sfx/portal.ogg")
const SFX_TYPER = preload("uid://dxnyaqr2keogt")
const SFX_VOICE_HUMAN_MAN = preload("uid://dlwmde1e15oyx")
const SFX_VOICE_HUMAN_WOMAN = preload("uid://dnain75ea8chs")

func play_track(sfx: AudioStream):
    stream = sfx
    play()
