extends SceneTree
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var lab = load("res://bun33/Review.tscn").instantiate()
	root.add_child(lab)
	lab.set_process(false)
	lab.live = false
	for flip in [false,true]:
		lab.left=flip
		for i in range(2):
			lab.start(i)
			assert(abs(lab.sound.stream.get_length()-lab.LENGTH[i]/60.0)<0.03)
			for n in range(lab.LENGTH[i]):
				lab.seek_tick(n)
				assert(lab.image_texture.get_size()==Vector2(1280,720))
				assert(lab.jet.visible==(n>=39 and n<(71 if i==0 else 76)))
				if lab.jet.visible:
					assert(lab.jet.mat.get_shader_parameter("mirror")==flip)
					assert(lab.jet.mat.get_shader_parameter("phase")==(0 if n<41 else i+1))
					var pos = lab.jet.global_position
					var expected_x = 431+(31 if n==39 else 115 if n==40 else 364 if i==0 else 271)
					assert(abs(pos.x*100-(expected_x-640)*(-1 if flip else 1))<0.001)
			print("PASS track ",i," mirror ",flip," ticks ",lab.LENGTH[i])
	lab.queue_free()
	await process_frame
	quit()
