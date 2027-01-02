extends SceneTree
# Offscreen portrait renders from the actual 3D fleet. Re-bake when changing rigs.
func _initialize():call_deferred("run")
func run():
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.switch_port()
    g.ui.sheet="fleet"
    var stage=SubViewport.new()
    stage.size=Vector2i(768,624)
    stage.transparent_bg=true
    stage.own_world_3d=true
    stage.msaa_3d=Viewport.MSAA_4X
    stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(stage)
    var camera=Camera3D.new()
    stage.add_child(camera)
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.rotation_degrees.x=-24.
    # BOSSES=1 redraws all bosses and keeps the ships as they are. BOSSES=28 draws from that number on and keeps the rest.
    # BOSSES=21,26 redraws just those.
    # SHIP=4 redraws the five tiers of that one ship.
    # PRIZE=1 redraws the ships sold for diamonds, on their own sheet: a ship a column, a tier a row.
    # TRADE=1 does the same for the two that gold buys.
    var trade=OS.get_environment("TRADE")!=""
    var prize=OS.get_environment("PRIZE")!="" or trade
    var first=23 if trade else 20
    var wide=2 if trade else 3
    var shelf=Image.create(384*wide,312*5,false,Image.FORMAT_RGBA8)
    var ship=OS.get_environment("SHIP")
    var only=OS.get_environment("BOSSES")!="" or ship!=""
    var from=101 if ship!="" else (maxi(20,OS.get_environment("BOSSES").get_slice(",",0).to_int())+80 if only else 0)
    var atlas=Image.create(384*9,312*13,false,Image.FORMAT_RGBA8)
    if only:
        atlas=load("res://art/fury_fleet.png").get_image()
        atlas.decompress()
        atlas.convert(Image.FORMAT_RGBA8)
        atlas.crop(384*9,312*13)
    var bosses=Image.create(768*4,624*4,false,Image.FORMAT_RGBA8)
    if from>100:
        # The source file, not the texture the game packs: cells that stay must not lose anything.
        for pair in [[atlas,"fury_fleet"],[bosses,"fury_bosses"]]:
            var old=Image.load_from_file(ProjectSettings.globalize_path("res://art/%s.png"%pair[1]))
            old.convert(Image.FORMAT_RGBA8)
            pair[0].fill(Color(0,0,0,0))
            pair[0].blit_rect(old,Rect2i(Vector2i.ZERO,old.get_size()),Vector2i.ZERO)
    var gallery="gallery" in OS.get_cmdline_user_args()
    var grid
    var board
    if gallery:
        stage.size=Vector2i(388,292)
        grid=SubViewport.new()
        grid.size=Vector2i(2240,1760)
        grid.disable_3d=true
        grid.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(grid)
        board=Sheet.new()
        grid.add_child(board)
    for index in (5*wide if prize else (100 if gallery else 116)):
        if ship!="":
            if index>=100 or index%20!=ship.to_int():continue
        elif only and index<from:continue
        elif "," in OS.get_environment("BOSSES") and not str(index-80) in OS.get_environment("BOSSES").split(","):continue
        var i=first+index%wide if prize else (int(index/5) if gallery else (index%20 if index<100 else index-80))
        var rank=1+int(index/wide) if prize else (index%5+1 if gallery else 1+int(index/20))
        var ours=i<20 or prize
        var craft
        if ours:
            g.studio.change(g,i)
            g.studio.preview_tier=rank
            g.visuals(.04)
            craft=g.views[g.player.id].node.duplicate()
        else:
            craft=g.models.make(["tier_corsair_5","titan0","titan1","titan2","titan3","tier_ghost_5","titan4","titan5","titan7","titan6","titan8","titan9","tier_model_5","titan10","titan11","titan12"][i-20],1.,true)
            craft.material_override.set_shader_parameter("vessel",true)
            if i==25:craft.material_override.set_shader_parameter("spectral",true)
        stage.add_child(craft)
        craft.position=Vector3.ZERO
        craft.scale=Vector3.ONE*(g.player.size if ours else 1.)
        craft.rotation=Vector3(.04,.39 if ours or i in [20,25,32] else [0,-.98,-1.25,-1.12,-1.02,0,-2.0,-1.12,-.95,-1.35,-1.05,-1.35,0,0.,-1.05,-1.57][i-20],.03)
        if not ours and i in [21,22,23,24,26,27,28,29,30,31,33,34,35]:
            var rig=g.abyss.beast(g,craft,"beast"+str([0,0,1,2,3,0,4,5,7,6,8,9,0,10,11,12][i-20]),true)
            if rig.has("rig"):rig.act={"breath":.55} if i==21 else ({"breath":.4} if i in [23,27] else {})
            elif rig.has("beast"):rig.act={"windup":[0,.55,0,.35,.55,0,0,.75,.15,-.3,0,0,0,0,.35,0][i-20],"breath":.25}
            rig.dt=0.
            g.tides.night=0.
            g.abyss.pose(g,rig,1. if i!=24 else .3,.5 if i==22 else -3.,.2,0.)
            if rig.has("shadow"):rig.shadow.hide()
        var cast=craft.get_node_or_null("shade")
        if cast:cast.hide()
        var bounds=craft.mesh.get_aabb() if craft.mesh else AABB()
        camera.size=7.8
        camera.position=Vector3(.13,2.49 if ours else bounds.get_center().y,0)+camera.basis.z*22.
        if not ours and i>20 and not i in [25,32]:
            camera.size=[0,7.6,9.2,8.0,9.6,0,12.6,7.8,8.6,9.0,11.2,15.,0,15.,8.8,11.6][i-20]
            camera.position=Vector3([0,.0,.13,-.3,-.2,0,.13,.2,.3,.1,0.,0.,0.,-1.6,.1,.3][i-20],[0,1.15,2.2,2.6,2.2,0,4.3,1.7,1.6,1.4,2.1,4.6,0.,4.2,1.9,4.1][i-20],0)+camera.basis.z*22.
        if i==32:camera.size=10.5
        if ours:
            # One orthographic projection for every ship. The waterline is fixed.
            camera.size=9.25
            camera.position=camera.basis*Vector3(0,2.88,22.)
        await process_frame
        await RenderingServer.frame_post_draw
        var icon=stage.get_texture().get_image()
        icon.convert(Image.FORMAT_RGBA8)
        if i==33:
            # The sleeves come from far above: they fade out toward the corner they enter by.
            for y in icon.get_height():
                for x in icon.get_width():
                    var c=icon.get_pixel(x,y)
                    c.a*=smoothstep(.04,.42,(float(x)/icon.get_width()*.8+float(y)/icon.get_height())*.62)
                    icon.set_pixel(x,y,c)
        if ours:
            var bounds2d=icon.get_used_rect()
            if bounds2d.position.x==0 or bounds2d.position.y==0 or bounds2d.end.x>=icon.get_width() or bounds2d.end.y>=icon.get_height()-(15 if gallery else 0):
                print("Margin ",i," tier ",rank," ",bounds2d)
        craft.queue_free()
        if gallery:
            board.textures.append(ImageTexture.create_from_image(icon))
            if index%25==24:
                board.page=int(index/25)
                board.queue_redraw()
                await process_frame
                await RenderingServer.frame_post_draw
                var path="res://../tmp/fury/fleet-%d.png"%(board.page+1)
                var err=grid.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
                assert(err==OK)
                board.textures.clear()
        else:
            # Centre the occupied pixels in each card without changing the scale.
            if not ours:
                var full=icon.get_used_rect()
                bosses.fill_rect(Rect2i(768*((i-20)%4),624*int((i-20)/4),768,624),Color(0,0,0,0))
                bosses.blit_rect(icon,full,Vector2i(768*((i-20)%4),624*int((i-20)/4))+Vector2i(384,312)-full.size/2)
            icon.resize(384,312,Image.INTERPOLATE_LANCZOS)
            var area=icon.get_used_rect()
            var offset=Vector2i(192,156)-area.size/2
            if prize:
                shelf.blit_rect(icon,area,Vector2i(384*(index%wide),312*int(index/wide))+offset)
                continue
            atlas.fill_rect(Rect2i(384*(index%9),312*int(index/9),384,312),Color(0,0,0,0))
            atlas.fill_rect(Rect2i(384*(index%9),312*int(index/9),384,312),Color(0,0,0,0))
            atlas.blit_rect(icon,area,Vector2i(384*(index%9),312*int(index/9))+offset)
    var status=OK if gallery else (shelf.save_png(ProjectSettings.globalize_path("res://art/fury_%s.png"%("trade" if trade else "prize"))) if prize else atlas.save_png(ProjectSettings.globalize_path("res://art/fury_fleet.png")))
    if not gallery and not prize:bosses.save_png(ProjectSettings.globalize_path("res://art/fury_bosses.png"))
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.32).timeout
    quit(status)


class Sheet extends Node2D:
    const Dock=preload("res://fury/loadout.gd")
    const FontBody=preload("res://art/BeVietnamPro-SemiBold.ttf")
    const FontTitle=preload("res://art/Bevan.ttf")
    const GOLD=Color("edc184")
    const INK=Color("071521")
    var textures=[]
    var page=0

    func _draw():
        draw_rect(Rect2(0,0,2240,1760),INK)
        if textures.size()!=25:return
        draw_string(FontTitle,Vector2(50,78),"Pirate Fury • Ship Battle",HORIZONTAL_ALIGNMENT_LEFT,-1,52,GOLD)
        draw_string(FontBody,Vector2(50,76),"XƯỞNG TÀU      /      0%d    –    04"%(page+1),HORIZONTAL_ALIGNMENT_RIGHT,2140,26,Color("a7bec8"))
        draw_line(Vector2(50,114),Vector2(2190,114),Color("926e43"),2.)
        var captions=["Dáng gốc","Giáp đồng","Buồm thêu","Lầu lái","Cờ chiến"]
        for j in 5:
            var x=278+384*j
            draw_string(FontBody,Vector2(x,179),["I","II","III","IV","V"][j]+"    /    "+captions[j],HORIZONTAL_ALIGNMENT_CENTER,384,25,GOLD)
        for row in 5:
            var i=page*5+row
            var y=214+row*302
            draw_rect(Rect2(40,y,2160,298),Color("102938") if row%2==0 else Color("0b1e2c"))
            draw_string(FontBody,Vector2(71,y+100),"%02d"%(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,23,GOLD)
            draw_string(FontTitle,Vector2(70,y+153),Dock.HULLS[i],HORIZONTAL_ALIGNMENT_LEFT,-1,33,Color("fff3da"))
            draw_string(FontBody,Vector2(71,y+203),Dock.NAMES[i],HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("9ebdc6"))
            for j in 5:
                var cell=Vector2(275+384*j,y-7)
                draw_texture(textures[row*5+j],cell)
                var values="%.1f m    ·    %d pháo    ·    %d ô"%[Dock.meters(i,j+1),2*Dock.pairs(i,j+1),Dock.slot_count(i,j+1)]
                draw_string(FontBody,cell+Vector2(0,288),values,HORIZONTAL_ALIGNMENT_CENTER,388,18,Color("f1ddb1"))
