extends AnimationPlayer

@onready var model: Node3D = get_parent().get_node_or_null("RulerModel") as Node3D

func _ready():
    if model == null:
        push_warning("PickupRuler: RulerModel not found for rotation animation")
        return

    var anim_lib := AnimationLibrary.new()
    var anim := Animation.new()
    anim.length = 0.01

    var rot_track := anim.add_track(Animation.TYPE_ROTATION_3D)
    anim.track_set_path(rot_track, "RulerModel")
    anim.track_insert_key(rot_track, 0.0, Vector3(0.0, deg_to_rad(90.0), 0.0))

    anim_lib.add_animation("rotate_90", anim)
    add_animation_library("default", anim_lib)
    play("default/rotate_90")


