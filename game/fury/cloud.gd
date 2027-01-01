extends Node
# An optional account: Google sign-in through Supabase, and one save row for each player.
# Without the two [cloud] lines in project.godot nothing here is shown or sent, and the game never waits for the network.
const SCHEME="com.apps.winka.piratefury://login-callback"
const FILE="user://cloud.cfg"
const GET=HTTPClient.METHOD_GET
const POST=HTTPClient.METHOD_POST
var g
var url=""
var key=""
var session={}       # refresh, access, until, id, email
var verifier=""      # half of the sign-in handshake, kept until the browser returns
var waiting=false    # the browser is open for sign-in
var busy=false
var note=""          # one line for the account page
var choice={}        # the cloud save, when it and this phone disagree
var dirty=false
var last_push=-999.
var beat=0.
var seen_link=""
var saved_at=0

func now():return Time.get_ticks_msec()*.001
func clock():return Time.get_unix_time_from_system()
func enabled():return url!="" and key!=""
func signed():return str(session.get("refresh",""))!=""

func setup(game):
	g=game
	url=str(ProjectSettings.get_setting("cloud/general/url","")).rstrip("/")
	key=str(ProjectSettings.get_setting("cloud/general/key",""))
	if not enabled() or g.test:return
	var f=ConfigFile.new()
	if f.load(FILE)==OK:
		session={"refresh":str(f.get_value("cloud","refresh","")),"id":str(f.get_value("cloud","id","")),"email":str(f.get_value("cloud","email","")),"access":"","until":0.}
		verifier=str(f.get_value("cloud","verifier",""))
		seen_link=str(f.get_value("cloud","seen",""))
		saved_at=int(f.get_value("cloud","saved_at",0))
	if signed():call_deferred("resume")

func store():
	if g.test:return
	var f=ConfigFile.new()
	for k in ["refresh","id","email"]:f.set_value("cloud",k,str(session.get(k,"")))
	f.set_value("cloud","verifier",verifier)
	f.set_value("cloud","seen",seen_link)
	f.set_value("cloud","saved_at",saved_at)
	f.save(FILE)

func forget():
	session={}
	verifier=""
	waiting=false
	choice={}
	dirty=false
	saved_at=0
	store()

func _process(dt):
	beat+=dt
	if beat<.5:return
	beat=0.
	if not g or not enabled() or busy:return
	var at=link()
	if at!="" and at!=seen_link and at.begins_with(SCHEME):
		seen_link=at
		print("Cloud: sign-in link received")
		take(at)
	elif dirty and signed() and choice.is_empty() and g.mode in ["home","result"] and now()-last_push>30.:push()

# ---- the wire

func ask(method,path,body=null,bearer_token=""):
	var http=HTTPRequest.new()
	http.timeout=20.
	add_child(http)
	var head=PackedStringArray(["apikey: "+key,"Content-Type: application/json","Authorization: Bearer "+(bearer_token if bearer_token else key)])
	if method==POST and path.begins_with("/rest/"):head.append("Prefer: resolution=merge-duplicates,return=minimal")
	if http.request(url+path,head,method,"" if body==null else JSON.stringify(body))!=OK:
		http.queue_free()
		return [0,null]
	var answer=await http.request_completed
	http.queue_free()
	var text=answer[3].get_string_from_utf8()
	return [answer[1] if answer[0]==HTTPRequest.RESULT_SUCCESS else 0,JSON.parse_string(text) if text!="" else null]

# Keeps the session a token answer carries. False when it carries none.
func keep(answer):
	var d=answer[1]
	if answer[0]!=200 or not d is Dictionary or str(d.get("refresh_token",""))=="":return false
	var who=d.get("user",{})
	session={"refresh":str(d.refresh_token),"access":str(d.get("access_token","")),"until":clock()+float(d.get("expires_in",3600))-60.,
		"id":str(who.get("id",session.get("id",""))) if who is Dictionary else str(session.get("id","")),
		"email":str(who.get("email",session.get("email",""))) if who is Dictionary else str(session.get("email",""))}
	store()
	return true

# A pass that is still good, or "" when there is none to be had right now.
func bearer():
	if not signed():return ""
	if clock()<float(session.get("until",0.)) and str(session.get("access",""))!="":return session.access
	var answer=await ask(POST,"/auth/v1/token?grant_type=refresh_token",{"refresh_token":session.refresh})
	if keep(answer):return session.access
	# The account was removed, or signed out everywhere: this phone forgets it too.
	if answer[0] in [400,401,403]:forget()
	return ""

# ---- signing in: the browser does it and comes back through one link

func begin():
	if not enabled() or busy:return
	verifier=web64(Crypto.new().generate_random_bytes(48))
	var h=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(verifier.to_ascii_buffer())
	var challenge=web64(h.finish())
	waiting=true
	note=""
	store()
	OS.shell_open(url+"/auth/v1/authorize?provider=google&redirect_to="+SCHEME.uri_encode()+"&code_challenge="+challenge+"&code_challenge_method=s256&prompt=select_account")

func web64(bytes):return Marshalls.raw_to_base64(bytes).replace("+","-").replace("/","_").replace("=","")

func cancel():
	waiting=false
	verifier=""
	store()

# The link the game was last opened with, on Android.
func link():
	if OS.get_name()!="Android" or not Engine.has_singleton("AndroidRuntime"):return ""
	var activity=Engine.get_singleton("AndroidRuntime").getActivity()
	if activity==null:return ""
	var intent=activity.getIntent()
	if intent==null:return ""
	var data=intent.getDataString()
	return "" if data==null else str(data)

func take(at):
	var q={}
	for part in at.get_slice("?",1).get_slice("#",0).split("&",false):q[part.get_slice("=",0)]=part.get_slice("=",1).uri_decode()
	if not q.has("code") or verifier=="":
		waiting=false
		note="Đăng nhập chưa xong  ·  Thử lại"
		store()
		return
	busy=true
	var answer=await ask(POST,"/auth/v1/token?grant_type=pkce",{"auth_code":q.code,"code_verifier":verifier})
	verifier=""
	waiting=false
	busy=false
	if not keep(answer):
		note="Đăng nhập chưa xong  ·  Thử lại"
		store()
		return
	note=""
	await meet(true)

# ---- the save

# What this phone holds, in three numbers. Stars count every tier, so a harder win is progress too.
func mine():
	var port=g.story_port
	return {"cleared":port.coral.cleared,"voyages":port.voyages,"stars":port.coral.all_stars()}

func score(row):return {"cleared":int(row.get("cleared",0)),"voyages":int(row.get("voyages",0)),"stars":int(row.get("stars",stars_in(row)))}

# A row from before there were stars: its save text still tells what was won.
func stars_in(row):
	var file=ConfigFile.new()
	var story=g.Coral.new()
	if file.parse(str(row.get("text","")))==OK and file.has_section("coral"):story.restore(file)
	else:story.cleared=clampi(int(row.get("cleared",0)),0,story.STAGES)
	return story.all_stars()

# The player's row: null when the network fails, {} when there is none yet.
func pull():
	var pass_now=await bearer()
	if pass_now=="":
		if signed():note="Chưa kết nối được  ·  Thử lại sau"
		return null
	var answer=await ask(GET,"/rest/v1/saves?select=data&user_id=eq."+str(session.id),null,pass_now)
	if answer[0]!=200 or not answer[1] is Array:
		note="Chưa kết nối được  ·  Thử lại sau"
		return null
	if answer[1].is_empty() or not answer[1][0].get("data") is Dictionary:return {}
	return answer[1][0].data

func push():
	if busy or not signed():return false
	var port=g.story_port
	if port.path=="":return false
	busy=true
	port.save()
	var text=FileAccess.get_file_as_string(port.path)
	var pass_now=await bearer()
	var ok=false
	if pass_now!="" and text!="":
		var here=mine()
		var answer=await ask(POST,"/rest/v1/saves",{"user_id":str(session.id),"data":{"v":1,"cleared":here.cleared,"voyages":here.voyages,"stars":here.stars,"text":text},"updated_at":Time.get_datetime_string_from_system(true)+"Z"},pass_now)
		ok=answer[0] in [200,201,204]
	busy=false
	last_push=now()
	if ok:
		dirty=false
		saved_at=int(clock())
		note=""
		store()
	elif signed():note="Chưa lưu được lên mây  ·  Sẽ thử lại"
	return ok

# Puts a cloud save in place of this phone's.
func adopt(data):
	var port=g.story_port
	var text=str(data.get("text",""))
	var probe=ConfigFile.new()
	if text=="" or port.path=="" or probe.parse(text)!=OK:return false
	var f=FileAccess.open(port.path,FileAccess.WRITE)
	if f==null:return false
	f.store_string(text)
	f.close()
	var fresh=g.Dock.new()
	fresh.campaign()
	fresh.path=port.path
	fresh.restore()
	var sailing=g.dock==g.story_port
	g.story_port=fresh
	if sailing:g.dock=fresh
	g.trial_port.english=fresh.english
	choice={}
	dirty=false
	saved_at=int(clock())
	store()
	g.apply_settings()
	g.home()
	return true

# After signing in, or at the start of the game: bring the phone and the cloud together.
# Fresh from sign-in nothing is overwritten without asking. On a phone already signed in, whichever is further along wins.
func meet(fresh_login=false):
	var row=await pull()
	if row==null:return
	if row.is_empty():
		await push()
		return
	var here=mine()
	var there=score(row)
	if there==here:
		saved_at=maxi(saved_at,1)
		return
	if here.cleared==0 and here.voyages==0:
		adopt(row)
		return
	var behind=there.cleared<=here.cleared and there.voyages<=here.voyages and there.stars<=here.stars
	var ahead=there.cleared>=here.cleared and there.voyages>=here.voyages and there.stars>=here.stars
	if not fresh_login and behind:await push()
	elif not fresh_login and ahead and g.mode=="home":adopt(row)
	else:
		choice=row
		g.ui.feedback("Bản lưu trên mây khác máy này  ·  Mở Cài đặt")

func resume():
	await get_tree().create_timer(2.).timeout
	await meet()

func keep_here():
	choice={}
	await push()

func keep_cloud():
	if not choice.is_empty():adopt(choice)

func sign_out():
	if busy:return
	var pass_now=str(session.get("access",""))
	if pass_now!="":ask(POST,"/auth/v1/logout",null,pass_now)
	forget()
	note=""

# Removes the account and its save for good.
func erase():
	if busy or not signed():return false
	busy=true
	var pass_now=await bearer()
	var answer=[0,null]
	if pass_now!="":answer=await ask(POST,"/functions/v1/delete-account",{},pass_now)
	busy=false
	if answer[0]!=200:
		note="Chưa xoá được  ·  Thử lại sau"
		return false
	forget()
	note="Đã xoá tài khoản và bản lưu trên mây"
	return true
