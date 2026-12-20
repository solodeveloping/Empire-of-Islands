@tool
extends AnimatedSprite2D
class_name SoldierAnimatedSprite2D

# TODO: open issue: name is not serialized properly
# Maybe
# Maybe it was my mistake
# It has to be verified
#class AnimationAndFrameCount extends Resource:

@export
var atlas_texture: Texture2D

@export
var horizontal_count: int = 32

@export
var vertical_count: int = 8

#@export
#var anim_prefix: String = ""

# Normal order
@export
var atlas_direction_order: Array[String] = [
	"west",
	"north_west",
	"north",
	"north_east",
	"east",
	"south_east",
	"south",
	"south_west",
]

# Each animations
@export
var animation_order: Array[AnimationAndFrameCount] = [
	AnimationAndFrameCount.new(
		"stance",
		4,
		5.0,
		SpriteFrames.LoopMode.LOOP_LINEAR,
	),
	AnimationAndFrameCount.new(
		"run",
		8,
		5.0,
		SpriteFrames.LoopMode.LOOP_LINEAR,
	),
	AnimationAndFrameCount.new(
		"melee_swing",
		4,
		5.0,
		SpriteFrames.LoopMode.LOOP_NONE,
	),
	AnimationAndFrameCount.new(
		"block",
		2,
		2.0,
		SpriteFrames.LoopMode.LOOP_PINGPONG,
	),
	AnimationAndFrameCount.new(
		"death",
		6,
		5.0,
		SpriteFrames.LoopMode.LOOP_NONE,
	),
	AnimationAndFrameCount.new(
		"cast_spell",
		4,
		3.0,
		SpriteFrames.LoopMode.LOOP_PINGPONG,
	),
	AnimationAndFrameCount.new(
		"shoot_bow",
		4,
		5.0,
		SpriteFrames.LoopMode.LOOP_NONE,
	),
]

@export_tool_button("generate")
var generate_action = _generate

func _generate():
	var frames: SpriteFrames= SpriteFrames.new()
	
	var frame_size: Vector2 = Vector2(
		atlas_texture.get_size().x / horizontal_count,
		atlas_texture.get_size().y / vertical_count,
	)
	
	print("frame_size %s" % [
		frame_size,
	])
	
	var start: int = 0
	
	for i in animation_order.size():
		var anim: AnimationAndFrameCount = animation_order[i]
		for j in atlas_direction_order.size():
			var dir: String = atlas_direction_order[j]
			var name_: StringName = StringName("%s_%s" % [
				anim.animation_name,
				dir,
			])
			
			frames.add_animation(name_)
			frames.set_animation_speed(
				name_,
				anim.animation_speed
			)
			frames.set_animation_loop_mode(
				name_,
				anim.animation_loop_mode,
			)
	
			for t in anim.animation_count:
				var atlas: AtlasTexture = AtlasTexture.new()
				atlas.atlas = atlas_texture
				var region_pos: Vector2 = Vector2(
					start * frame_size.x + t * frame_size.x,
					j * frame_size.y
				)
				print("anim and region %s %s %s" % [
					name_,
					region_pos,
					anim.animation_loop_mode,
				])
				atlas.region = Rect2(
					region_pos,
					frame_size
				)
				frames.add_frame(name_, atlas)
		
		start += anim.animation_count
		
	sprite_frames = frames
