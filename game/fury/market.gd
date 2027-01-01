extends Node
# Real money and adverts. Live only in the Android build with its two plugins; on a desk nothing here reaches the network,
# and in a test every answer comes at once so the pages can be looked at.
const GOODS={
	"piratefury_noads":{"name":"Gỡ quảng cáo","note":"Không còn quảng cáo xen kẽ","flag":"no_ads","art":"ic_check"},
	"piratefury_starter":{"name":"Gói khởi đầu","note":"60 kim cương  ·  2.000 vàng","flag":"starter","gems":60,"gold":2000,"art":"chest0"},
	"piratefury_ship_pack":{"name":"Gói Hỏa Long","note":"Tàu Hỏa Long  ·  100 kim cương","flag":"dragon","ship":10,"gems":100,"art":"chest1"},
	"piratefury_captain_pack":{"name":"Gói thuyền trưởng","note":"300 kim cương  ·  10.000 vàng","flag":"captain","gems":300,"gold":10000,"art":"chest1"},
	"piratefury_gems_s":{"name":"Túi kim cương","note":"30 kim cương","gems":30,"art":"gem"},
	"piratefury_gems_m":{"name":"Hòm kim cương","note":"180 kim cương","gems":180,"art":"gem"},
	"piratefury_gems_l":{"name":"Kho kim cương","note":"400 kim cương","gems":400,"art":"gem"},
	"piratefury_gems_xl":{"name":"Núi kim cương","note":"900 kim cương","gems":900,"art":"gem"}}
const ORDER=["piratefury_noads","piratefury_starter","piratefury_ship_pack","piratefury_captain_pack","piratefury_gems_s","piratefury_gems_m","piratefury_gems_l","piratefury_gems_xl"]
# The shop's second and third pages, as places in ORDER.
const PAGES=[[0,1,2,3],[4,5,6,7]]
# Google's public test units. The owner's own units replace these two lines and the app id in project.godot.
const UNITS={"reward":"ca-app-pub-3940256099942544/5224354917","between":"ca-app-pub-3940256099942544/1033173712"}
const FREE_A_DAY=5
const FREE_GEMS=3
const GOLD_A_DAY=3
var g
var fake=false
var store=false      # Play Billing is there
var ads=false        # the advert plugin is there
var client
var prices={}
var waiting={}       # purchase token -> product, until Play confirms it is used up
var reward_ad
var between_ad
var loading={}
var again={}
var earned=false
var then=Callable()
var busy=false
var last_between=-999.
var beat=0.
var ready_ads=false
var starting=false
var drill=false      # a test switches this on to see the rescue card

func now():return Time.get_ticks_msec()*.001
func shop():return g.dock.shop

func setup(game):
	g=game
	fake=g.test
	if fake:
		for i in ORDER.size():prices[ORDER[i]]=["78.000 ₫","52.000 ₫","130.000 ₫","260.000 ₫","26.000 ₫","130.000 ₫","260.000 ₫","520.000 ₫"][i]
		return
	if OS.get_name()!="Android":return
	store=Engine.has_singleton("GodotGooglePlayBilling")
	ads=Engine.has_singleton("PoingGodotAdMob")
	if store:
		client=BillingClient.new()
		add_child(client)
		client.connected.connect(func():call_deferred("on_connected"))
		client.disconnected.connect(func():again["store"]=now()+20.)
		client.connect_error.connect(func(_code,_text):again["store"]=now()+40.)
		client.query_product_details_response.connect(func(a):call_deferred("on_details",a))
		client.query_purchases_response.connect(func(a):call_deferred("on_purchases",a))
		client.on_purchase_updated.connect(func(a):call_deferred("on_purchases",a))
		client.consume_purchase_response.connect(func(a):call_deferred("on_used",a))
		client.start_connection()
	if ads:ask_consent()

func _process(dt):
	beat+=dt
	if beat<2.:return
	beat=0.
	if not g or fake:return
	if store and again.get("store",INF)<now():
		again.erase("store")
		client.start_connection()
	if ready_ads and not busy:
		for kind in ["reward","between"]:
			if again.get(kind,0.)<now() and not loading.get(kind,false) and (reward_ad if kind=="reward" else between_ad)==null:fetch(kind)

# ---- consent, then the adverts

func ask_consent():
	UserMessagingPlatform.consent_information.update(ConsentRequestParameters.new(),func():call_deferred("consent_known"),func(_e):call_deferred("start_ads"))

func consent_known():
	var info=UserMessagingPlatform.consent_information
	if not info.get_is_consent_form_available() or info.get_consent_status()!=ConsentInformation.ConsentStatus.REQUIRED:
		start_ads()
		return
	UserMessagingPlatform.load_consent_form(func(form):call_deferred("show_form",form),func(_e):call_deferred("start_ads"))

func show_form(form):
	form.show(func(_e):call_deferred("start_ads"))

# The SDK must say it is ready before the first advert is asked for: asking sooner stops the whole game.
func start_ads():
	if starting:return
	starting=true
	var done=OnInitializationCompleteListener.new()
	done.on_initialization_complete=func(_status):call_deferred("ads_ready")
	MobileAds.initialize(done)

func ads_ready():
	ready_ads=true
	fetch("reward")
	fetch("between")

# True when the player may change the advert privacy choice (needed in Europe).
func privacy_choice():
	return ads and UserMessagingPlatform.consent_information.get_privacy_options_requirement_status()==ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED

func open_privacy():
	if ads:UserMessagingPlatform.show_privacy_options_form()

func fetch(kind):
	if not ads or not ready_ads or loading.get(kind,false):return
	if kind=="between" and shop().no_ads:return
	loading[kind]=true
	if kind=="reward":
		var back=RewardedAdLoadCallback.new()
		back.on_ad_loaded=func(ad):call_deferred("fetched",kind,ad)
		back.on_ad_failed_to_load=func(_e):call_deferred("fetched",kind,null)
		RewardedAdLoader.new().load(UNITS.reward,AdRequest.new(),back)
	else:
		var back=InterstitialAdLoadCallback.new()
		back.on_ad_loaded=func(ad):call_deferred("fetched",kind,ad)
		back.on_ad_failed_to_load=func(_e):call_deferred("fetched",kind,null)
		InterstitialAdLoader.new().load(UNITS.between,AdRequest.new(),back)

func fetched(kind,ad):
	loading[kind]=false
	if ad==null:
		again[kind]=now()+30.
		return
	if kind=="reward":reward_ad=ad
	else:between_ad=ad

func hush(on):
	AudioServer.set_bus_mute(0,on or not g.d.sound)

# A prize for watching. With adverts bought off, or in a test, the prize comes at once.
func can_watch():return fake or shop().no_ads or (ads and reward_ad!=null and not busy)

func watch(prize:Callable):
	if fake or shop().no_ads:
		prize.call()
		return
	if not can_watch():
		tell("Chưa có quảng cáo  ·  Thử lại sau")
		return
	var ad=reward_ad
	reward_ad=null
	then=prize
	earned=false
	busy=true
	hush(true)
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content=func():call_deferred("closed",ad)
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content=func(_e):call_deferred("closed",ad)
	var got=OnUserEarnedRewardListener.new()
	got.on_user_earned_reward=func(_item):earned=true
	ad.show(got)

func closed(ad):
	# The prize can arrive a moment after the advert shuts.
	await get_tree().create_timer(.35).timeout
	ad.destroy()
	busy=false
	hush(false)
	var prize=then
	then=Callable()
	if earned and prize.is_valid():prize.call()
	earned=false
	fetch("reward")
	if between_ad==null:fetch("between")

# Between voyages, never in one: every third return to port, not in the first stages, not twice in a short while.
func between():
	var s=shop()
	s.rounds=int(s.rounds)+1
	if fake or not ads or s.no_ads or busy or between_ad==null:return
	if not g.dock.coral or g.dock.coral.cleared<5 or s.rounds%3!=0 or now()-last_between<150.:return
	last_between=now()
	var ad=between_ad
	between_ad=null
	busy=true
	hush(true)
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content=func():call_deferred("closed",ad)
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content=func(_e):call_deferred("closed",ad)
	ad.show()

# ---- the free gems of the day

func today():return int(Time.get_unix_time_from_system()/86400.)

func day_state():
	var s=shop()
	if int(s.day)!=today():
		s.day=today()
		s.free=0
		s.coins=0
	return s

func free_left():
	var s=shop()
	return FREE_A_DAY-(int(s.free) if int(s.day)==today() else 0)

func claim_free():
	if free_left()<=0 or not g.dock.coral:return
	watch(func():
		var s=day_state()
		s.free=int(s.free)+1
		g.dock.coral.diamonds+=FREE_GEMS
		g.persist()
		tell("+%d kim cương"%FREE_GEMS))

# ---- the free gold of the day: more the further the captain has sailed

func free_gold():return 300+20*(g.dock.coral.cleared if g.dock.coral else 0)

func gold_left():
	var s=shop()
	return GOLD_A_DAY-(int(s.coins) if int(s.day)==today() else 0)

func claim_gold():
	if gold_left()<=0:return
	watch(func():
		var s=day_state()
		s.coins=int(s.coins)+1
		var sum=free_gold()
		g.dock.gold+=sum
		g.persist()
		tell("+%d vàng"%sum))

# ---- one rescue a voyage. Offered only when an advert is ready, so the card never promises what it cannot give.
func may_rescue():return drill or (not fake and can_watch())

# In port the words go to the port's own line; at sea to the sea's.
func tell(text):
	if g.mode=="play":g.say(text)
	else:g.ui.feedback(text)

# ---- the shop

func price(id):return prices.get(id,"")
func has(id):return GOODS[id].has("flag") and bool(shop().get(GOODS[id].flag,false))
func open():return fake or (store and client.is_ready() and not prices.is_empty())

func on_connected():
	client.query_product_details(PackedStringArray(ORDER),BillingClient.ProductType.INAPP)
	client.query_purchases(BillingClient.ProductType.INAPP)

func on_details(answer):
	if answer.get("response_code",-1)!=BillingClient.BillingResponseCode.OK:return
	for item in answer.get("product_details",[]):
		var offers=item.get("one_time_purchase_offer_details_list",null)
		if offers is Array and not offers.is_empty():prices[item.product_id]=str(offers[0].get("formatted_price",""))

func buy(id):
	if not GOODS.has(id) or has(id):return
	if fake:
		grant(id)
		return
	if not open() or not prices.has(id):
		tell("Cửa hàng chưa sẵn sàng  ·  Kiểm tra mạng")
		return
	var answer=client.purchase(id)
	if answer is Dictionary and answer.get("response_code",0)!=BillingClient.BillingResponseCode.OK:tell("Chưa mua được  ·  Thử lại sau")

# Every paid purchase Play knows about comes through here: a fresh one, one held up yesterday, or one from an old phone.
func on_purchases(answer):
	if answer.get("response_code",-1)!=BillingClient.BillingResponseCode.OK:return
	for bought in answer.get("purchases",[]):
		if int(bought.get("purchase_state",0))!=BillingClient.PurchaseState.PURCHASED:continue
		for id in bought.get("product_ids",[]):
			if not GOODS.has(id):continue
			if GOODS[id].has("flag"):
				if not has(id):grant(id)
				if not bought.get("is_acknowledged",false):client.acknowledge_purchase(bought.purchase_token)
			elif not waiting.has(bought.purchase_token):
				waiting[bought.purchase_token]=id
				client.consume_purchase(bought.purchase_token)

func on_used(answer):
	var token=str(answer.get("token",""))
	if not waiting.has(token):return
	var id=waiting[token]
	waiting.erase(token)
	if answer.get("response_code",-1)==BillingClient.BillingResponseCode.OK:grant(id)

func grant(id):
	var goods=GOODS[id]
	var s=shop()
	if goods.has("flag"):s[goods.flag]=true
	if id=="piratefury_noads":between_ad=null
	if goods.has("ship"):
		s.ships=int(s.ships)|(1<<int(goods.ship))
		g.dock.muster()
	if g.dock.coral:g.dock.coral.diamonds+=int(goods.get("gems",0))
	g.dock.gold+=int(goods.get("gold",0))
	g.persist()
	tell("Cảm ơn thuyền trưởng  ·  "+goods.name)
