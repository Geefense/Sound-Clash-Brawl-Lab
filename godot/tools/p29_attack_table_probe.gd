extends SceneTree
## PART XXIX C — does each fighter really get his own `BaseFighter.attacks` table?
##
##   godot --headless --path godot --script res://tools/p29_attack_table_probe.gd
##
## The move review saw L!ckshot's J report Feedback's `open_slap` animation name, which his
## SpriteFrames does not contain. Either the per-instance attack table is shared and being
## written through, or one roster entry is missing its own jab art. This prints the facts.

const QAMatch := preload("res://tools/qa_match.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var arena = await QAMatch.boot(self, &"lickshot", &"feedback", 0, false)
	if arena == null:
		print("FAIL: no arena")
		quit(1)
		return
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	print("p1 key=%s  p2 key=%s" % [str(p1.fighter_key), str(p2.fighter_key)])
	print("same attacks dict:      %s" % str(is_same(p1.attacks, p2.attacks)))
	for id in [&"jab", &"strong", &"tump", &"upper_box"]:
		print("same inner %-10s %s" % [str(id), str(is_same(p1.attacks[id], p2.attacks[id]))])
	print("")
	for f in [p1, p2]:
		var tag := "p1" if f == p1 else "p2"
		for id in [&"jab", &"strong", &"tump", &"upper_box"]:
			var a: Dictionary = f.attacks[id]
			print("%s %-9s %-10s anim=%s/%s/%s box=%s %s dmg=%s" % [
				tag, str(f.fighter_key), str(id), String(a["anim_startup"]),
				String(a["anim_active"]), String(a["anim_recovery"]),
				str(a["hitbox_pos"]), str(a["hitbox_size"]), str(a["damage"])])
		print("%s animations: %s" % [tag, str(f.sprite.sprite_frames.get_animation_names())])
	quit(0)
