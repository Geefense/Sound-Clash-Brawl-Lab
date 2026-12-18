extends Node3D
const Jet = preload("jet.gd")
const LENGTH := [206,166]
const AUDIO := [preload("A.wav"),preload("B.wav")]
var jet := Jet.new()
var base := MeshInstance3D.new()
var sound := AudioStreamPlayer.new()
var backing := StandardMaterial3D.new()
var image_texture: ImageTexture
var tracks: Array[FileAccess] = []
var offsets := [[],[]]
var track := 0
var tick := -1
var elapsed := 0.0
var live := true
var left := false

func _ready() -> void:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 7.2
	cam.position.z = 10
	add_child(cam)
	cam.current = true
	base.mesh = QuadMesh.new()
	base.mesh.size = Vector2(12.8,7.2)
	backing.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	backing.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	backing.disable_fog = true
	base.material_override = backing
	add_child(base)
	add_child(jet)
	add_child(sound)
	for i in range(2):
		var f := FileAccess.open("res://bun33/%s.bin" % ("A" if i==0 else "B"),FileAccess.READ)
		if f==null:
			push_error("Missing V33 plate data")
			set_process(false)
			return
		tracks.append(f)
		for n in range(LENGTH[i]):
			offsets[i].append(f.get_position())
			var count := f.get_32()
			f.seek(f.get_position()+count)
		assert(f.get_position()==f.get_length())
	start(0)

func start(which:int) -> void:
	track=which
	sound.stream=AUDIO[track]
	seek_tick(0)
	if live and DisplayServer.get_name() != "headless":
		sound.play()

func seek_tick(n:int) -> void:
	tick=clampi(n,0,LENGTH[track]-1)
	var f := tracks[track]
	f.seek(offsets[track][tick])
	var count := f.get_32()
	var img := Image.new()
	var status := img.load_jpg_from_buffer(f.get_buffer(count))
	if status!=OK:
		push_error("Bad plate at tick %d" % tick)
		return
	if not image_texture:
		image_texture=ImageTexture.create_from_image(img)
		backing.albedo_texture=image_texture
	else:
		image_texture.update(img)
	backing.uv1_scale.x=-1.0 if left else 1.0
	backing.uv1_offset.x=1.0 if left else 0.0
	jet.present(tick,track==0,left,Vector3(2.09 if left else -2.09,0.95,0.02),Basis.IDENTITY,0.01)

func _process(dt:float) -> void:
	if not live:
		return
	elapsed+=dt*60.0
	if elapsed>=1.0:
		var next:=tick+int(elapsed)
		elapsed-=floor(elapsed)
		if next>=LENGTH[track]:
			start(1-track)
		else:
			seek_tick(next)

func _unhandled_key_input(event:InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1,KEY_2:
			live=true
			elapsed=0
			start(0 if event.keycode==KEY_1 else 1)
		KEY_SPACE:
			live=not live
			if live and DisplayServer.get_name() != "headless":
				sound.play(tick/60.0)
			else:
				sound.stop()
		KEY_LEFT,KEY_RIGHT:
			live=false
			sound.stop()
			seek_tick(tick+(-1 if event.keycode==KEY_LEFT else 1))
		KEY_M:
			left=not left
			seek_tick(tick)
