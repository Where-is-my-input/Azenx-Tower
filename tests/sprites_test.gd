extends WimiTestCase
## The figures cut by tools/sprites.gd.


## A figure taller than its frame shows its head under the feet of the one above.
func test_walkers_stay_inside_their_frames() -> void:
	for called: String in ["climber", "boss"]:
		var image: Image = (load("res://assets/sprites/%s.png" % called) as Texture2D).get_image()
		if image.is_compressed(): image.decompress()
		var frame: Vector2i = image.get_size() / Vector2i(3, 4)
		check_eq(frame.x, frame.y, called + " has square frames")
		for i: int in 12:
			var used: Rect2i = image.get_region(Rect2i(Vector2i(i % 3, i / 3) * frame, frame)).get_used_rect()
			check(used.size.y > frame.y / 2, "%s frame %d is drawn" % [called, i])
			check(used.position.y > 0 && used.end.y < frame.y, "%s frame %d fits upright" % [called, i])
			check(used.position.x > 0 && used.end.x < frame.x, "%s frame %d fits across" % [called, i])
