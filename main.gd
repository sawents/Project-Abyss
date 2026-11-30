extends Node2D

var p := Vector2(220, 410)
var velocity := 0.0
var facing := 1
var hp := 100.0
var mp := 100.0
var enemy_hp := 100.0
var enemy := Vector2(710, 410)
var attack := 0.0
var dash := 0.0
var lightning := 0.0
var combo := 0
var anim_time := 0.0
var moving := false
var fingers := {}
var buttons := [Vector2(85,475),Vector2(195,475),Vector2(655,475),Vector2(765,475),Vector2(875,475),Vector2(875,365)]
var labels := ["<",">","SALTO","ESPADA","RAYO","DASH"]
var font := ThemeDB.fallback_font

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			if (hp <= 0 or enemy_hp <= 0) and event.position.distance_to(Vector2(480,230)) < 95:
				hp = 100
				mp = 100
				enemy_hp = 100
				p = Vector2(220,410)
				enemy = Vector2(710,410)
				return
			fingers[event.index] = event.position
			for i in range(2,6):
				if event.position.distance_to(buttons[i]) < 50:
					action(i)
		else:
			fingers.erase(event.index)
	elif event is InputEventScreenDrag:
		fingers[event.index] = event.position
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: action(2)
			KEY_Z: action(3)
			KEY_X: action(4)
			KEY_C: action(5)

func action(i):
	match i:
		2:
			if p.y >= 409: velocity = -490
		3:
			if attack <= 0:
				combo = combo % 3 + 1
				attack = 0.25
				if abs(enemy.x-p.x) < 110 and abs(enemy.y-p.y) < 70: enemy_hp = maxf(0,enemy_hp-15)
		4:
			if mp >= 20 and lightning <= 0:
				mp -= 20
				lightning = 0.35
				if abs(enemy.x-p.x) < 350: enemy_hp = maxf(0,enemy_hp-35)
		5:
			if dash <= 0 and mp >= 10:
				mp -= 10
				dash = 0.18

func _process(dt):
	var move := float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	for pos in fingers.values():
		if pos.distance_to(buttons[0]) < 50: move = -1
		if pos.distance_to(buttons[1]) < 50: move = 1
	anim_time += dt
	moving = move != 0
	if move != 0: facing = int(move)
	p.x = clampf(p.x + (facing*800 if dash > 0 else move*230)*dt,30,930)
	velocity += 1250*dt
	p.y = minf(410,p.y+velocity*dt)
	if p.y >= 410: velocity = 0
	attack = maxf(0,attack-dt)
	dash = maxf(0,dash-dt)
	lightning = maxf(0,lightning-dt)
	mp = minf(100,mp+8*dt)
	if enemy_hp > 0:
		enemy.x = move_toward(enemy.x,p.x,55*dt)
		if abs(enemy.x-p.x)<35 and abs(enemy.y-p.y)<40 and dash<=0: hp = maxf(0,hp-12*dt)
	if hp <= 0 or enemy_hp <= 0:
		if Input.is_key_pressed(KEY_R):
			hp=100
			mp=100
			enemy_hp=100
			p=Vector2(220,410)
			enemy=Vector2(710,410)
	queue_redraw()

func _draw():
	draw_rect(Rect2(0,0,960,540),Color("#090e1c"))
	for y in range(70,410,24):
		for x in range(-40,960,64):
			var xx := x + (32 if y % 48 == 22 else 0)
			draw_rect(Rect2(xx,y,62,22),Color("#172234"))
			draw_line(Vector2(xx,y),Vector2(xx+62,y),Color("#26364c"),1)
	for i in range(4):
		var cx := 120+i*240
		for r in range(65,5,-5):
			draw_circle(Vector2(cx,160),r,Color(0.08,0.35,0.8,0.018))
		draw_colored_polygon(PackedVector2Array([Vector2(cx,132),Vector2(cx+12,153),Vector2(cx,183),Vector2(cx-12,153)]),Color("#55baff"))
	for i in range(12):
		draw_rect(Rect2(i*85,70,25,340),Color("#202b40"))
		draw_rect(Rect2(i*85+25,190,48,210),Color("#141e30"))
	draw_rect(Rect2(0,410,960,130),Color("#263247"))
	draw_line(Vector2(0,410),Vector2(960,410),Color("#526781"),3)
	for x in range(0,960,48):
		draw_rect(Rect2(x,414,46,18),Color("#39465b"))
		draw_line(Vector2(x,414),Vector2(x+46,414),Color("#65768c"),2)
	draw_ellipse_shadow(p)
	draw_set_transform(p,0,Vector2(facing*1.45,1.45))
	draw_colored_polygon(PackedVector2Array([Vector2(-12,-45),Vector2(12,-45),Vector2(23,-5),Vector2(-20,-5)]),Color("#080d18"))
	draw_line(Vector2(-12,-43),Vector2(-19,-10),Color("#416b9b"),2)
	draw_line(Vector2(12,-43),Vector2(21,-10),Color("#416b9b"),2)
	draw_rect(Rect2(-9,-39,18,20),Color("#242d40"))
	draw_rect(Rect2(-10,-22,20,4),Color("#69788c"))
	draw_rect(Rect2(-3,-23,6,6),Color("#b0bfd3"))
	draw_rect(Rect2(-10,-60,20,18),Color("#d2b7b1"))
	draw_colored_polygon(PackedVector2Array([Vector2(-15,-54),Vector2(-12,-73),Vector2(-3,-67),Vector2(5,-76),Vector2(16,-65),Vector2(12,-54)]),Color("#e5eaff"))
	draw_line(Vector2(-10,-64),Vector2(4,-70),Color("#a4b3d5"),3)
	draw_line(Vector2(4,-70),Vector2(12,-60),Color("#ffffff"),2)
	draw_rect(Rect2(3,-55,7,3),Color("#40caff"))
	draw_rect(Rect2(5,-55,2,2),Color.WHITE)
	var stride := sin(anim_time*15)*9 if moving else 0.0
	draw_line(Vector2(-6,-15),Vector2(-8+stride,0),Color("#202a3b"),8)
	draw_line(Vector2(6,-15),Vector2(9-stride,0),Color("#101725"),8)
	draw_line(Vector2(-11+stride,0),Vector2(-3+stride,0),Color("#64758b"),3)
	draw_line(Vector2(5-stride,0),Vector2(14-stride,0),Color("#64758b"),3)
	draw_line(Vector2(10,-30),Vector2(36,-65),Color(0.1,0.5,1.0,0.2),12)
	draw_line(Vector2(10,-30),Vector2(36,-65),Color("#368dff"),6)
	draw_line(Vector2(10,-30),Vector2(36,-65),Color("#d6f7ff"),2)
	draw_line(Vector2(5,-34),Vector2(16,-25),Color("#a5b7cc"),4)
	if attack>0: draw_arc(Vector2(12,-30),55,-1.5,1.3,24,Color("#62caff"),7,true)
	if lightning>0:
		for i in range(5):
			draw_polyline(PackedVector2Array([Vector2(20,-30),Vector2(65,-55+i*8),Vector2(110,-20-i*5),Vector2(170,-50),Vector2(300,-30)]),Color("#54baff"),3,true)
	draw_set_transform(Vector2.ZERO)
	if enemy_hp>0:
		draw_rect(Rect2(enemy.x-20,enemy.y-45,40,45),Color("#582d50"))
		draw_rect(Rect2(enemy.x-12,enemy.y-35,7,4),Color.RED)
		draw_rect(Rect2(enemy.x-20,enemy.y-55,40*enemy_hp/100,4),Color.RED)
	draw_string(font,Vector2(30,30),"RYU KUROSAKI | LV.1 | RANGO E",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color.WHITE)
	draw_rect(Rect2(30,42,240,12),Color("#42202c"))
	draw_rect(Rect2(30,42,240*hp/100,12),Color("#df4555"))
	draw_rect(Rect2(30,62,240,10),Color("#203252"))
	draw_rect(Rect2(30,62,240*mp/100,10),Color("#388bff"))
	for i in range(6):
		draw_circle(buttons[i],48,Color("#304867"))
		draw_arc(buttons[i],48,0,TAU,48,Color("#729bc9"),2,true)
		draw_string(font,buttons[i]+Vector2(-46,7),labels[i],HORIZONTAL_ALIGNMENT_CENTER,92,18,Color.WHITE)
	if hp<=0 or enemy_hp<=0:
		draw_string(font,Vector2(310,170),"VICTORIA" if enemy_hp<=0 else "DERROTA",HORIZONTAL_ALIGNMENT_LEFT,-1,32,Color.WHITE)

		draw_rect(Rect2(385,200,190,60),Color("#304867"))
		draw_string(font,Vector2(385,238),"REINTENTAR",HORIZONTAL_ALIGNMENT_CENTER,190,22,Color.WHITE)

func draw_ellipse_shadow(at: Vector2):
	draw_set_transform(Vector2(at.x,410),0,Vector2(1,0.22))
	draw_circle(Vector2.ZERO,30,Color(0,0,0,0.45))
	draw_set_transform(Vector2.ZERO)
