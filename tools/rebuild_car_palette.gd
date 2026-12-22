extends SceneTree
func _initialize() -> void:
 var palette: Array[Color] = [Color("333d47"),Color("24516c"),Color("893439"),Color("b29b54"),Color("bdb3a1"),Color("a76035"),Color("616f78"),Color("3c6459"),Color("11161e"),Color("151a21"),Color("183444"),Color("79848b"),Color("94b9c9"),Color("dce4df"),Color("b6c0c6"),Color("b5323b")]
 var image := Image.create(128,128,false,Image.FORMAT_RGBA8)
 for y in range(128):
  for x in range(128):
   var color := palette[x/8]
   var gradient := 0.8+0.2*(1-float(y)/127)
   image.set_pixel(x,y,Color(color.r*gradient,color.g*gradient,color.b*gradient,1))
 DirAccess.make_dir_recursive_absolute("res://assets/models/Textures")
 print("PALETTE_SAVE=",image.save_png("res://assets/models/Textures/colormap.png"))
 quit()
