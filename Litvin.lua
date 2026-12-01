repeat task.wait() until game:IsLoaded()

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local MarketplaceService=game:GetService("MarketplaceService")
local HttpService=game:GetService("HttpService")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local SoundService=game:GetService("SoundService")
local TweenService=game:GetService("TweenService")
local Stats=game:GetService("Stats")
local CoreGui=game:GetService("CoreGui")

repeat task.wait() until Players.LocalPlayer
local LocalPlayer=Players.LocalPlayer

local function randGuid()
	local ok,id=pcall(function() return HttpService:GenerateGUID(false) end)
	return ok and id or tostring(math.random(100000,999999))
end

local function safeHttpGet(url,timeoutSec)
	local limit=timeoutSec or 3.5
	local done,result=false,nil

	task.spawn(function()
		local ok,res=pcall(function() return game:HttpGet(url) end)
		if ok and type(res)=="string" and #res>50 then
			result=res
			done=true
			return
		end
		local req=(type(request)=="function" and request) or (type(http_request)=="function" and http_request) or (syn and syn.request)
		if req then
			local ok2,r=pcall(req,{Url=url,Method="GET"})
			if ok2 and type(r)=="table" and type(r.Body)=="string" and #r.Body>50 then
				result=r.Body
			end
		end
		done=true
	end)

	local startT=os.clock()
	while not done and (os.clock()-startT)<limit do
		task.wait(0.05)
	end
	return result
end

local WindUI=nil
for _,u in ipairs({
	"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
	"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
	"https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua"
}) do
	local body=safeHttpGet(u,3.5)
	if body and #body>5000 and not body:find("404: Not Found") then
		local fn=loadstring(body)
		if fn then
			local okRun,lib=pcall(fn)
			if okRun and type(lib)=="table" then
				WindUI=lib
				break
			end
		end
	end
end
if not WindUI then return end

local DEFAULT_THEME_COLOR=Color3.fromRGB(255,255,255)
local InitialClockTime=Lighting.ClockTime

local State={
	SilentAim=false,SilentMode="Head",HitChance=100,SilentAimPrediction=false,PredictionAmount=14,
	ShowCircle=false,CircleColor=Color3.fromRGB(220,210,235),CircleFill=14,CircleRadius=100,NoRecoil=false,
	EspBox=false,EspBoxColor=Color3.fromRGB(255,55,55),ShowHpEsp=true,ShowGunEsp=true,ShowDistanceEsp=true,ShowNicknameEsp=true,
	ShowBombEsp=false,BombEspColor=Color3.fromRGB(0,235,255),
	ShowDroppedGuns=false,DroppedGunsColor=Color3.fromRGB(0,235,255),
	InvisScope=false,SpectatorList=false,
	BulletTracers=false,BulletTracersColor=Color3.fromRGB(0,235,255),
	Lines=false,LinesColor=Color3.fromRGB(255,255,255),LinesDistance=100,
	ShowRealCrosshair=false,CrosshairColor=Color3.fromRGB(255,45,45),CrosshairSize=13,CrosshairSpeed=8,CrosshairThickness=3,
	TimeOfDay=math.clamp(math.floor(InitialClockTime+0.5),0,24),
	FpsBoost=false,PingOpt=false,Spinbot=false,SpinSpeed=50,
	CustomCrosshair=false,SpinCustomCrosshair=false,CustomChColor=Color3.fromRGB(255,255,255),CustomChSize=13,CustomChSpeed=8,CustomChThick=3,
	FlySpeed=50,FlyEnabled=false,InfiniteJump=false,NoclipEnabled=false,AutoBhop=false,
	SoundsType="Hitsound",Hitsounds=false,HitsoundType="Neverlose",SoundVolume=3,
	ThemeColor=DEFAULT_THEME_COLOR,Language="Русский"
}

local UI={}
local Unloaded,isLoadingConfig,timeChangedByUser,infiniteYieldInjected=false,false,false,false
local ScriptStartTick=tick()
local Connections,Threads={},{}
local function trackConn(c) if c then table.insert(Connections,c) end return c end
local function trackThread(fn) local t=task.spawn(fn) table.insert(Threads,t) return t end

local Languages={
	["Русский"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="Ник",Age="Возраст аккаунта",Days="дн.",Injector="Инжектор",
		PlaceName="Плейс",PlaceOnline="Онлайн плейса",ServerOnline="Онлайн сервера",
		FpsLabel="FPS",PingLabel="Пинг",Ms="мс",
		Release="Релиз: 1 декабря",Stealer="Нет стиллера",Status="Статус: RAC Safe",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		SilentAimPrediction="Silent Aim Prediction",PredictionAmount="Сила упреждения",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="Сила заливки круга",CircleSize="Размер круга",NoRecoil="No Recoil",
		EspBox="Esp Box",EspBoxColor="Esp Box Color",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",ShowNicknameEsp="Show Nickname Esp",
		ShowBombEsp="Show Esp Bomb",BombEspColor="Show Bomb Esp Color",
		ShowDroppedGuns="Show Esp Dropped Guns",DroppedGunsColor="Show Dropped Gun Esp Color",
		InvisScope="Invis Scope",SpectatorList="Spectator List",
		BulletTracers="Bullet Tracers",BulletTracersColor="Bullet Tracers Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="Дистанция линий",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="Размер прицела",CrosshairSpeed="Скорость вращения",CrosshairThickness="Жирность прицела",
		TimeOfDay="Время суток",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="Цвет кастомного прицела",CustomChSize="Размер кастомного прицела",CustomChSpeed="Скорость вращения прицела",CustomChThick="Жирность кастомного прицела",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",AutoBhop="Auto Bhop",
		SoundsType="Sounds Type",HitsoundType="Выбор звука",SoundVolume="Громкость звуков",
		LangTitle="Язык / Language",ConfigName="Название конфига",
		SelectConfig="Выбор конфига",SaveCfg="Сохранить конфиг",LoadCfg="Загрузить конфиг",
		DeleteCfg="Удалить конфиг",ThemeColor="Theme Color",BanBtn="Ban",Unload="Unload Script",
		IYOnce="Infinite Yield уже заинжекчен",IYDone="Infinite Yield успешно заинжекчен"
	},
	["English"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="Nickname",Age="Account Age",Days="days",Injector="Executor",
		PlaceName="Place",PlaceOnline="Place Online",ServerOnline="Server Online",
		FpsLabel="FPS",PingLabel="Ping",Ms="ms",
		Release="Release: December 1",Stealer="No Stealer",Status="Status: RAC Safe",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		SilentAimPrediction="Silent Aim Prediction",PredictionAmount="Prediction Amount",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="Circle Fill Opacity",CircleSize="Circle Size",NoRecoil="No Recoil",
		EspBox="Esp Box",EspBoxColor="Esp Box Color",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",ShowNicknameEsp="Show Nickname Esp",
		ShowBombEsp="Show Esp Bomb",BombEspColor="Show Bomb Esp Color",
		ShowDroppedGuns="Show Esp Dropped Guns",DroppedGunsColor="Show Dropped Gun Esp Color",
		InvisScope="Invis Scope",SpectatorList="Spectator List",
		BulletTracers="Bullet Tracers",BulletTracersColor="Bullet Tracers Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="Lines Distance",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="Crosshair Size",CrosshairSpeed="Rotation Speed",CrosshairThickness="Crosshair Thickness",
		TimeOfDay="Time of Day",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="Custom Crosshair Color",CustomChSize="Custom Crosshair Size",CustomChSpeed="Custom Crosshair Speed",CustomChThick="Custom Crosshair Thickness",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",AutoBhop="Auto Bhop",
		SoundsType="Sounds Type",HitsoundType="Sound Type",SoundVolume="Sound Volume",
		LangTitle="Language",ConfigName="Config Name",
		SelectConfig="Select Config",SaveCfg="Save Config",LoadCfg="Load Config",
		DeleteCfg="Delete Config",ThemeColor="Theme Color",BanBtn="Ban",Unload="Unload Script",
		IYOnce="Infinite Yield is already injected",IYDone="Infinite Yield injected"
	},
	["العربية"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="الاسم",Age="عمر الحساب",Days="يوم",Injector="الحاقن",
		PlaceName="الماب",PlaceOnline="المتصلون بالماب",ServerOnline="متصلو السيرفر",
		FpsLabel="FPS",PingLabel="البنق",Ms="ms",
		Release="الإصدار: 1 ديسمبر",Stealer="بدون ستيلر",Status="الحالة: RAC Safe",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		SilentAimPrediction="Silent Aim Prediction",PredictionAmount="قوة التوقع",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="قوة لون الدائرة",CircleSize="حجم الدائرة",NoRecoil="No Recoil",
		EspBox="Esp Box",EspBoxColor="Esp Box Color",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",ShowNicknameEsp="Show Nickname Esp",
		ShowBombEsp="Show Esp Bomb",BombEspColor="Show Bomb Esp Color",
		ShowDroppedGuns="Show Esp Dropped Guns",DroppedGunsColor="Show Dropped Gun Esp Color",
		InvisScope="Invis Scope",SpectatorList="Spectator List",
		BulletTracers="Bullet Tracers",BulletTracersColor="Bullet Tracers Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="مسافة الخطوط",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="حجم المؤشر",CrosshairSpeed="سرعة الدوران",CrosshairThickness="سمك المؤشر",
		TimeOfDay="وقت اليوم",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="لون المؤشر المخصص",CustomChSize="حجم المؤشر المخصص",CustomChSpeed="سرعة دوران المؤشر",CustomChThick="سمك المؤشر المخصص",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",AutoBhop="Auto Bhop",
		SoundsType="Sounds Type",HitsoundType="نوع الصوت",SoundVolume="مستوى الصوت",
		LangTitle="اللغة / Language",ConfigName="اسم الكونفق",
		SelectConfig="اختر الكونفق",SaveCfg="حفظ الكونفق",LoadCfg="تحميل الكونفق",
		DeleteCfg="حذف الكونفق",ThemeColor="Theme Color",BanBtn="Ban",Unload="Unload Script",
		IYOnce="تم حقن Infinite Yield مسبقاً",IYDone="تم حقن Infinite Yield"
	},
	["中文"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="昵称",Age="账号天数",Days="天",Injector="注入器",
		PlaceName="游戏名称",PlaceOnline="游戏在线",ServerOnline="服务器在线",
		FpsLabel="FPS",PingLabel="延迟",Ms="ms",
		Release="发布日期: 12月1日",Stealer="无盗号木马",Status="状态: RAC Safe",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		SilentAimPrediction="Silent Aim Prediction",PredictionAmount="预判强度",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="圆圈填充强度",CircleSize="圆圈大小",NoRecoil="No Recoil",
		EspBox="Esp Box",EspBoxColor="Esp Box Color",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",ShowNicknameEsp="Show Nickname Esp",
		ShowBombEsp="Show Esp Bomb",BombEspColor="Show Bomb Esp Color",
		ShowDroppedGuns="Show Esp Dropped Guns",DroppedGunsColor="Show Dropped Gun Esp Color",
		InvisScope="Invis Scope",SpectatorList="Spectator List",
		BulletTracers="Bullet Tracers",BulletTracersColor="Bullet Tracers Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="射线显示距离",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="准星大小",CrosshairSpeed="旋转速度",CrosshairThickness="准星粗细",
		TimeOfDay="时间调节",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="自定义准星颜色",CustomChSize="自定义准星大小",CustomChSpeed="自定义准星转速",CustomChThick="自定义准星粗细",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",AutoBhop="Auto Bhop",
		SoundsType="Sounds Type",HitsoundType="音效选择",SoundVolume="音效音量",
		LangTitle="语言 / Language",ConfigName="配置名称",
		SelectConfig="选择配置",SaveCfg="保存配置",LoadCfg="加载配置",
		DeleteCfg="删除配置",ThemeColor="Theme Color",BanBtn="Ban",Unload="Unload Script",
		IYOnce="Infinite Yield 已经注入过了",IYDone="Infinite Yield 注入成功"
	},
	["한국어"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="닉네임",Age="계정 일수",Days="일",Injector="인젝터",
		PlaceName="플레이스",PlaceOnline="전체 동접",ServerOnline="서버 인원",
		FpsLabel="FPS",PingLabel="핑",Ms="ms",
		Release="출시: 12월 1일",Stealer="스틸러 없음",Status="상태: RAC Safe",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		SilentAimPrediction="Silent Aim Prediction",PredictionAmount="예측 강도",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="원 내부 색상 강도",CircleSize="원 크기",NoRecoil="No Recoil",
		EspBox="Esp Box",EspBoxColor="Esp Box Color",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",ShowNicknameEsp="Show Nickname Esp",
		ShowBombEsp="Show Esp Bomb",BombEspColor="Show Bomb Esp Color",
		ShowDroppedGuns="Show Esp Dropped Guns",DroppedGunsColor="Show Dropped Gun Esp Color",
		InvisScope="Invis Scope",SpectatorList="Spectator List",
		BulletTracers="Bullet Tracers",BulletTracersColor="Bullet Tracers Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="라인 표시 거리",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="조준선 크기",CrosshairSpeed="회전 속도",CrosshairThickness="조준선 굵기",
		TimeOfDay="시간 조절",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="커스텀 조준선 색상",CustomChSize="커스텀 조준선 크기",CustomChSpeed="커스텀 조준선 회전 속도",CustomChThick="커스텀 조준선 굵기",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",AutoBhop="Auto Bhop",
		SoundsType="Sounds Type",HitsoundType="사운드 선택",SoundVolume="사운드 볼륨",
		LangTitle="언어 / Language",ConfigName="컨피그 이름",
		SelectConfig="컨피그 선택",SaveCfg="컨피그 저장",LoadCfg="컨피그 불러오기",
		DeleteCfg="컨피그 삭제",ThemeColor="Theme Color",BanBtn="Ban",Unload="Unload Script",
		IYOnce="Infinite Yield가 이미 인젝션되었습니다",IYDone="Infinite Yield 인젝션 완료"
	}
}

local function L(key)
	local pack=Languages[State.Language] or Languages["Русский"]
	return pack[key] or Languages["English"][key] or key
end

local function isDefaultWhite(col) return col.R>0.94 and col.G>0.94 and col.B>0.94 end
local function colorsEqual(a,b) return a and b and math.abs(a.R-b.R)<0.01 and math.abs(a.G-b.G)<0.01 and math.abs(a.B-b.B)<0.01 end
local guiParent=(type(gethui)=="function" and select(2,pcall(gethui))) or CoreGui

local function styleOpenPillButton()
	pcall(function()
		for _,gui in ipairs(guiParent:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name:lower():find("windui") then
				for _,obj in ipairs(gui:GetDescendants()) do
					if obj:IsA("TextLabel") and obj.Text=="Litvin" then
						local pill=obj.Parent
						while pill and pill~=gui do
							if (pill:IsA("Frame") or pill:IsA("TextButton") or pill:IsA("ImageButton") or pill:IsA("CanvasGroup"))
								and pill.AbsoluteSize.Y>18 and pill.AbsoluteSize.Y<=56
								and pill.AbsoluteSize.X>60 and pill.AbsoluteSize.X<=260 then
								if pill.BackgroundTransparency<0.95 then
									pill.BackgroundColor3=Color3.fromRGB(14,14,17)
									pill.BackgroundTransparency=0.06
								end
								local corner=pill:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",pill)
								corner.CornerRadius=UDim.new(1,0)
								local st=pill:FindFirstChildOfClass("UIStroke")
								if st then
									st.Color=isDefaultWhite(State.ThemeColor) and Color3.fromRGB(58,58,68) or State.ThemeColor
									st.Thickness=1.3
								end
								for _,sub in ipairs(pill:GetDescendants()) do
									if sub:IsA("UICorner") then sub.CornerRadius=UDim.new(1,0)
									elseif (sub:IsA("Frame") or sub:IsA("TextButton") or sub:IsA("ImageButton") or sub:IsA("CanvasGroup"))
										and sub.BackgroundTransparency<0.95 and sub.Name~="Divider" and sub.AbsoluteSize.X>10 then
										sub.BackgroundColor3=Color3.fromRGB(14,14,17)
									elseif sub:IsA("ImageLabel") then sub.ImageColor3=State.ThemeColor end
								end
							end
							pill=pill.Parent
						end
					end
				end
			end
		end
	end)
end

local isApplyingTheme=false
local function applyWindTheme(accentCol)
	if isApplyingTheme or typeof(accentCol)~="Color3" then return end
	isApplyingTheme=true
	State.ThemeColor=accentCol
	local outlineCol=isDefaultWhite(accentCol) and Color3.fromRGB(58,58,68) or accentCol
	pcall(function()
		WindUI:AddTheme({
			Name="LitvinDark",Accent=accentCol,Dialog=Color3.fromRGB(20,20,24),Outline=outlineCol,
			Text=Color3.fromRGB(245,245,248),Placeholder=Color3.fromRGB(145,145,155),
			Background=Color3.fromRGB(14,14,17),Button=Color3.fromRGB(32,32,38),Icon=accentCol
		})
		WindUI:SetTheme("LitvinDark")
	end)
	styleOpenPillButton()
	isApplyingTheme=false
end

applyWindTheme(State.ThemeColor)

local Window=WindUI:CreateWindow({
	Title="Litvin",
	SubTitle="Universal",
	Author="Universal",
	Icon="zap",
	Folder="Litvin",
	Size=UDim2.fromOffset(600,420),
	Transparent=true,
	Theme="LitvinDark",
	SideBarWidth=165,
	HideSearchBar=true,
	ScrollBarEnabled=true
})

pcall(function()
	Window:EditOpenButton({
		Title="Litvin",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=1.3,
		Color=ColorSequence.new(Color3.fromRGB(14,14,17),Color3.fromRGB(14,14,17)),
		OnlyMobile=false,Enabled=true,Draggable=true
	})
end)

trackThread(function()
	for _=1,6 do styleOpenPillButton() task.wait(0.25) end
end)

local ExecutorName="Unknown"
pcall(function()
	if type(identifyexecutor)=="function" then ExecutorName=tostring(identifyexecutor())
	elseif type(getexecutorname)=="function" then ExecutorName=tostring(getexecutorname()) end
end)

local PlaceNameText,PlaceOnlineText=game.Name,"..."
trackThread(function()
	task.wait(0.3)
	pcall(function()
		local info=MarketplaceService:GetProductInfo(game.PlaceId)
		if type(info)=="table" and info.Name then PlaceNameText=tostring(info.Name) end
	end)
	local body=safeHttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(game.GameId),2.5)
	if body then
		local okJ,dec=pcall(function() return HttpService:JSONDecode(body) end)
		if okJ and type(dec)=="table" and type(dec.data)=="table" and dec.data[1] and dec.data[1].playing then
			PlaceOnlineText=tostring(dec.data[1].playing)
			return
		end
	end
	PlaceOnlineText=tostring(#Players:GetPlayers())
end)

UI.TabMain=Window:Tab({Title=L("Main"),Icon="house"})
UI.TabCombat=Window:Tab({Title=L("Combat"),Icon="crosshair"})
UI.TabVisuals=Window:Tab({Title=L("Visuals"),Icon="eye"})
UI.TabMisc=Window:Tab({Title=L("Misc"),Icon="wrench"})
UI.TabPlayer=Window:Tab({Title=L("Player"),Icon="user"})
UI.TabSettings=Window:Tab({Title=L("Settings"),Icon="settings"})

UI.PlayerInfoPara=UI.TabMain:Paragraph({Title=L("PlayerInfo"),Desc=""})
UI.PlaceInfoPara=UI.TabMain:Paragraph({Title=L("PlaceInfo"),Desc=""})
UI.FpsPingPara=UI.TabMain:Paragraph({Title=L("FpsPingInfo"),Desc=""})
UI.ScriptInfoPara=UI.TabMain:Paragraph({Title=L("ScriptInfo"),Desc=""})

local currentFps,frameCounter,lastFpsClock=60,0,tick()
local function getPingMs()
	local ok,val=pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()+0.5) end)
	if ok and type(val)=="number" and val>0 then return val end
	local ok2,val2=pcall(function() return math.floor(LocalPlayer:GetNetworkPing()*1000+0.5) end)
	if ok2 and type(val2)=="number" and val2>=0 then return val2 end
	return 0
end

local function updateMainParagraphs()
	local srvOnline=tostring(#Players:GetPlayers()).." / "..tostring(Players.MaxPlayers)
	local pingVal=getPingMs()
	pcall(function()
		UI.PlayerInfoPara:SetTitle(L("PlayerInfo"))
		UI.PlayerInfoPara:SetDesc(L("Nick")..": "..LocalPlayer.Name.."\n"..L("Age")..": "..tostring(LocalPlayer.AccountAge).." "..L("Days").."\n"..L("Injector")..": "..ExecutorName)
		UI.PlaceInfoPara:SetTitle(L("PlaceInfo"))
		UI.PlaceInfoPara:SetDesc(L("PlaceName")..": "..PlaceNameText.."\n"..L("PlaceOnline")..": "..PlaceOnlineText.."\n"..L("ServerOnline")..": "..srvOnline)
		UI.FpsPingPara:SetTitle(L("FpsPingInfo"))
		UI.FpsPingPara:SetDesc(L("FpsLabel")..": "..tostring(currentFps).."\n"..L("PingLabel")..": "..tostring(pingVal).." "..L("Ms"))
		UI.ScriptInfoPara:SetTitle(L("ScriptInfo"))
		UI.ScriptInfoPara:SetDesc(L("Release").."\n"..L("Stealer").."\n"..L("Status"))
	end)
end

updateMainParagraphs()
trackThread(function()
	while not Unloaded do updateMainParagraphs() task.wait(0.6) end
end)

-- Known weapon names from ReplicatedStorage.Weapons (read-only lookup)
local WeaponNameSet={}
pcall(function()
	local wf=ReplicatedStorage:FindFirstChild("Weapons")
	if wf then
		for _,w in ipairs(wf:GetChildren()) do
			WeaponNameSet[w.Name:lower()]=w.Name
		end
	end
end)

-- Direct Weapons No Recoil (triggered via "Ban" button in Settings)
local OrigWeaponVals=setmetatable({},{__mode="k"})
local function triggerUnbypassedWeaponsNoRecoil()
	State.NoRecoil=true
	if UI.ToggleNoRecoil then
		pcall(function() UI.ToggleNoRecoil:Set(true) end)
	end
	pcall(function()
		local weaponsFolder=ReplicatedStorage:FindFirstChild("Weapons")
		if weaponsFolder then
			for _,wep in ipairs(weaponsFolder:GetChildren()) do
				for _,propName in ipairs({"Spread","Recoil","Kickback","AngleX","AngleY"}) do
					local node=wep:FindFirstChild(propName,true)
					if node then
						if node:IsA("NumberValue") or node:IsA("IntValue") then
							if OrigWeaponVals[node]==nil then OrigWeaponVals[node]=node.Value end
							node.Value=0
						end
						for _,sub in ipairs(node:GetDescendants()) do
							if sub:IsA("NumberValue") or sub:IsA("IntValue") then
								if OrigWeaponVals[sub]==nil then OrigWeaponVals[sub]=sub.Value end
								sub.Value=0
							end
						end
					end
				end
			end
		end
	end)
end

-- Spectate & Weapon Helpers
local function getSpectatedTeammate()
	local cam=workspace.CurrentCamera
	if not cam then return nil end
	local subj=cam.CameraSubject
	if not subj then return nil end
	local char=nil
	if subj:IsA("Humanoid") then
		char=subj.Parent
	elseif subj:IsA("BasePart") then
		char=subj:FindFirstAncestorOfClass("Model")
	end
	if char and char:IsA("Model") then
		local plr=Players:GetPlayerFromCharacter(char)
		if plr and plr~=LocalPlayer then
			return plr
		end
	end
	return nil
end

local function isLocalPlayerAliveWithWeapon()
	local ch=LocalPlayer.Character
	if not ch then return false end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health<=0 then return false end
	if ch:FindFirstChild("EquippedTool") or ch:FindFirstChildOfClass("Tool") then return true end
	for _,obj in ipairs(ch:GetChildren()) do
		if obj:IsA("Model") and not obj:FindFirstChildOfClass("Humanoid") then
			if WeaponNameSet[obj.Name:lower()] or obj.Name=="Gun" or obj:FindFirstChild("Handle") or obj:FindFirstChild("Muzzle") or obj:FindFirstChild("Barrel") or obj:FindFirstChild("Tip") then
				return true
			end
		end
	end
	local cam=workspace.CurrentCamera
	if cam and cam:FindFirstChild("Arms") then
		return true
	end
	return false
end

-- Invis Scope (Fixed: verifies ancestor ScreenGui.Enabled, ancestor Visible, viewport bounds & active weapon)
local SavedScopeProps=setmetatable({},{__mode="k"})
local ScopeReticleGui=Instance.new("ScreenGui")
ScopeReticleGui.Name=randGuid()
ScopeReticleGui.IgnoreGuiInset=true
ScopeReticleGui.ResetOnSpawn=false
ScopeReticleGui.DisplayOrder=999994
ScopeReticleGui.Enabled=false
ScopeReticleGui.Parent=guiParent

local function makeScopeBlackLine(anchor,pos,size)
	local f=Instance.new("Frame")
	f.AnchorPoint=anchor
	f.Position=pos
	f.Size=size
	f.BackgroundColor3=Color3.new(0,0,0)
	f.BorderSizePixel=0
	f.Parent=ScopeReticleGui
	return f
end
makeScopeBlackLine(Vector2.new(0.5,1),UDim2.new(0.5,0,0.5,-6),UDim2.new(0,1.5,0.45,0))
makeScopeBlackLine(Vector2.new(0.5,0),UDim2.new(0.5,0,0.5,6),UDim2.new(0,1.5,0.45,0))
makeScopeBlackLine(Vector2.new(1,0.5),UDim2.new(0.5,-6,0.5,0),UDim2.new(0.45,0,0,1.5))
makeScopeBlackLine(Vector2.new(0,0.5),UDim2.new(0.5,6,0.5,0),UDim2.new(0.45,0,0,1.5))

local function isInScopeContainer(obj)
	if not obj:IsA("GuiObject") then return false end
	if obj:IsDescendantOf(guiParent) then return false end
	local cur=obj
	while cur and cur~=game do
		local n=cur.Name:lower()
		if n:find("scope") or n:find("sniper") or n:find("zoom") then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function isGuiTrulyVisibleOnScreen(obj)
	if not obj or not obj.Parent or not obj.Visible then return false end
	local cur=obj.Parent
	while cur and cur~=game do
		if cur:IsA("GuiObject") then
			if not cur.Visible then return false end
		elseif cur:IsA("ScreenGui") then
			if not cur.Enabled then return false end
			break
		end
		cur=cur.Parent
	end
	local cam=workspace.CurrentCamera
	local vp=cam and cam.ViewportSize or Vector2.new(1920,1080)
	local pos=obj.AbsolutePosition
	local sz=obj.AbsoluteSize
	if sz.X<=2 or sz.Y<=2 then return false end
	if pos.X>=vp.X or pos.Y>=vp.Y or (pos.X+sz.X)<=0 or (pos.Y+sz.Y)<=0 then
		return false
	end
	return true
end

local function isScopeBlackZone(obj)
	if not isInScopeContainer(obj) then return false end
	local sz=obj.AbsoluteSize
	if obj:IsA("Frame") then
		if sz.X<=3 or sz.Y<=3 then
			return false
		end
		return true
	elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
		return true
	end
	return false
end

local function patchScopeGuiObject(obj)
	if not State.InvisScope or Unloaded then return false end
	if not isScopeBlackZone(obj) then return false end

	local saved=SavedScopeProps[obj]
	if saved==nil then
		saved={BgT=obj.BackgroundTransparency}
		if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
			saved.ImgT=obj.ImageTransparency
		end
		SavedScopeProps[obj]=saved
	end

	local hadVisibleFill=(saved.BgT<0.85) or (saved.ImgT~=nil and saved.ImgT<0.85)
	obj.BackgroundTransparency=1
	if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
		obj.ImageTransparency=1
	end
	return hadVisibleFill and isGuiTrulyVisibleOnScreen(obj)
end

local function applyInvisScope(enabled)
	State.InvisScope=enabled
	local isActivelyScoped=false
	pcall(function()
		local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		if enabled then
			local canBeScoped=isLocalPlayerAliveWithWeapon() or (getSpectatedTeammate()~=nil)
			for _,d in ipairs(pg:GetDescendants()) do
				if d:IsA("GuiObject") and isInScopeContainer(d) then
					local activeBlock=patchScopeGuiObject(d)
					if canBeScoped and activeBlock and (d.AbsoluteSize.X>80 or d.AbsoluteSize.Y>80) then
						isActivelyScoped=true
					end
				end
			end
			local cam=workspace.CurrentCamera
			if canBeScoped and cam and cam.FieldOfView<58 then
				isActivelyScoped=true
			end
		else
			for obj,props in pairs(SavedScopeProps) do
				if obj and obj.Parent then
					obj.BackgroundTransparency=props.BgT
					if props.ImgT~=nil and (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then
						obj.ImageTransparency=props.ImgT
					end
				end
			end
			table.clear(SavedScopeProps)
		end
	end)
	ScopeReticleGui.Enabled=(enabled and isActivelyScoped)
end

-- Show Esp Bomb GUI (Shitaro style: customizable C4 bomb icon + countdown timer below)
local BombEspGui=Instance.new("ScreenGui")
BombEspGui.Name=randGuid()
BombEspGui.IgnoreGuiInset=true
BombEspGui.ResetOnSpawn=false
BombEspGui.DisplayOrder=999996
BombEspGui.Enabled=false
BombEspGui.Parent=guiParent

local BombHolder=Instance.new("Frame")
BombHolder.AnchorPoint=Vector2.new(0.5,0.5)
BombHolder.Size=UDim2.fromOffset(76,48)
BombHolder.BackgroundTransparency=1
BombHolder.Visible=false
BombHolder.Parent=BombEspGui

local C4IconRoot=Instance.new("Frame")
C4IconRoot.AnchorPoint=Vector2.new(0.5,0)
C4IconRoot.Position=UDim2.new(0.5,0,0,2)
C4IconRoot.Size=UDim2.fromOffset(18,22)
C4IconRoot.BackgroundColor3=State.BombEspColor
C4IconRoot.BorderSizePixel=0
C4IconRoot.Parent=BombHolder
Instance.new("UICorner",C4IconRoot).CornerRadius=UDim.new(0,3)
local C4Outline=Instance.new("UIStroke",C4IconRoot)
C4Outline.Color=Color3.fromRGB(12,16,20)
C4Outline.Thickness=1.3

local C4Antenna=Instance.new("Frame")
C4Antenna.Position=UDim2.fromOffset(4,-3)
C4Antenna.Size=UDim2.fromOffset(4,3)
C4Antenna.BackgroundColor3=State.BombEspColor
C4Antenna.BorderSizePixel=0
C4Antenna.Parent=C4IconRoot

local C4Screen=Instance.new("Frame")
C4Screen.Position=UDim2.fromOffset(3,3)
C4Screen.Size=UDim2.fromOffset(12,6)
C4Screen.BackgroundColor3=Color3.fromRGB(10,22,28)
C4Screen.BorderSizePixel=0
C4Screen.Parent=C4IconRoot

local C4Keypad=Instance.new("Frame")
C4Keypad.Position=UDim2.fromOffset(4,11)
C4Keypad.Size=UDim2.fromOffset(10,8)
C4Keypad.BackgroundColor3=Color3.fromRGB(10,22,28)
C4Keypad.BackgroundTransparency=0.35
C4Keypad.BorderSizePixel=0
C4Keypad.Parent=C4IconRoot

local BombTimerLabel=Instance.new("TextLabel")
BombTimerLabel.BackgroundTransparency=1
BombTimerLabel.AnchorPoint=Vector2.new(0.5,0)
BombTimerLabel.Position=UDim2.new(0.5,0,0,26)
BombTimerLabel.Size=UDim2.fromOffset(90,16)
BombTimerLabel.Font=Enum.Font.GothamBold
BombTimerLabel.Text="40.0s"
BombTimerLabel.TextColor3=State.BombEspColor
BombTimerLabel.TextStrokeColor3=Color3.fromRGB(10,14,18)
BombTimerLabel.TextStrokeTransparency=0.05
BombTimerLabel.TextSize=12
BombTimerLabel.Parent=BombHolder

local TrackedBombInst,BombPlantTick,BombWasPlanted,LastBombScanClock=nil,nil,false,0

local function isBombCandidate(obj)
	if not obj or not obj.Parent then return false end
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
	if workspace.CurrentCamera and obj:IsDescendantOf(workspace.CurrentCamera) then return false end
	local n=obj.Name:lower()
	if n:find("site") or n:find("zone") or n:find("marker") or n:find("spawn") or n:find("icon") then return false end
	if n~="c4" and n~="plantedc4" and n~="bomb" and n~="c4planted" and n~="planted_c4" and n~="weapon_c4" then
		return false
	end
	local cur=obj.Parent
	while cur and cur~=workspace and cur~=game do
		if cur:IsA("Model") and (Players:GetPlayerFromCharacter(cur) or cur:FindFirstChildOfClass("Humanoid")) then
			return false
		end
		cur=cur.Parent
	end
	if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and isBombCandidate(obj.Parent) then
		return false
	end
	return true
end

local function findActiveBombInWorkspace()
	if TrackedBombInst and isBombCandidate(TrackedBombInst) then
		return TrackedBombInst
	end
	local now=tick()
	if (now-LastBombScanClock)<0.3 then
		return nil
	end
	LastBombScanClock=now
	TrackedBombInst=nil
	BombPlantTick=nil
	BombWasPlanted=false

	local containers={workspace}
	for _,name in ipairs({"Debris","Ray_Ignore","Drops","Ignore","Bomb"}) do
		local f=workspace:FindFirstChild(name)
		if f then table.insert(containers,f) end
	end

	for _,root in ipairs(containers) do
		for _,obj in ipairs(root:GetDescendants()) do
			if isBombCandidate(obj) then
				TrackedBombInst=obj
				return obj
			end
		end
	end
	return nil
end

local function updateBombEsp()
	local bombCol=State.BombEspColor
	C4IconRoot.BackgroundColor3=bombCol
	C4Antenna.BackgroundColor3=bombCol
	BombTimerLabel.TextColor3=bombCol

	if not State.ShowBombEsp or Unloaded then
		BombEspGui.Enabled=false
		BombHolder.Visible=false
		return
	end
	BombEspGui.Enabled=true
	local cam=workspace.CurrentCamera
	local bomb=findActiveBombInWorkspace()
	if not cam or not bomb then
		BombHolder.Visible=false
		return
	end

	local bombPos=nil
	local isPlanted=false
	if bomb:IsA("BasePart") then
		bombPos=bomb.Position
		isPlanted=bomb.Anchored or (bomb:FindFirstChildOfClass("PointLight")~=nil) or (bomb:FindFirstChildOfClass("Sound")~=nil)
	elseif bomb:IsA("Model") then
		local prim=bomb.PrimaryPart or bomb:FindFirstChildWhichIsA("BasePart",true)
		if prim then
			bombPos=prim.Position
			isPlanted=prim.Anchored or (bomb:FindFirstChildWhichIsA("PointLight",true)~=nil) or (bomb:FindFirstChildWhichIsA("Sound",true)~=nil)
		end
	end
	if bomb.Name:lower():find("planted") then isPlanted=true end

	if isPlanted and not BombWasPlanted then
		BombWasPlanted=true
		BombPlantTick=tick()
	elseif not isPlanted then
		BombWasPlanted=false
		BombPlantTick=nil
	end

	if not bombPos then
		BombHolder.Visible=false
		return
	end

	local sp,on=cam:WorldToViewportPoint(bombPos+Vector3.new(0,0.45,0))
	if not on or sp.Z<=0.1 then
		BombHolder.Visible=false
		return
	end

	BombHolder.Position=UDim2.fromOffset(sp.X,sp.Y)
	BombHolder.Visible=true

	local remTime=nil
	local attrTime=bomb:GetAttribute("Timer") or bomb:GetAttribute("TimeLeft") or bomb:GetAttribute("Time") or bomb:GetAttribute("Fuse")
	if type(attrTime)=="number" then
		remTime=attrTime
	else
		for _,child in ipairs(bomb:GetDescendants()) do
			if child:IsA("NumberValue") or child:IsA("IntValue") then
				local cn=child.Name:lower()
				if cn:find("time") or cn:find("timer") or cn:find("fuse") or cn:find("count") then
					remTime=child.Value
					break
				end
			end
		end
	end

	if remTime==nil and isPlanted then
		BombPlantTick=BombPlantTick or tick()
		remTime=math.max(0,40-(tick()-BombPlantTick))
	end

	if remTime~=nil then
		remTime=math.max(0,remTime)
		BombTimerLabel.Text=string.format("%.1fs",remTime)
	else
		BombTimerLabel.Text="DROPPED"
	end
end

-- Show Esp Dropped Guns (Fixed: scans nested Debris/Weapons/Drops folders + renders Highlight inside CoreGui)
local DroppedGunHighlights=setmetatable({},{__mode="k"})

local function isInsidePlayerOrCamera(obj)
	if workspace.CurrentCamera and obj:IsDescendantOf(workspace.CurrentCamera) then return true end
	local cur=obj
	while cur and cur~=workspace and cur~=game do
		if cur:IsA("Model") and (Players:GetPlayerFromCharacter(cur) or cur:FindFirstChildOfClass("Humanoid")) then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function isDroppedWeaponObj(obj)
	if not obj or not obj.Parent then return false end
	if not (obj:IsA("Model") or obj:IsA("Tool") or obj:IsA("BasePart")) then return false end
	if isInsidePlayerOrCamera(obj) then return false end

	local nl=obj.Name:lower()
	if nl=="c4" or nl=="plantedc4" or nl=="bomb" or nl=="c4planted" then return false end
	if nl:find("shell") or nl:find("casing") or nl:find("bullet") or nl:find("blood") or nl:find("ragdoll") or nl:find("corpse") then
		return false
	end

	if obj:IsA("Tool") then return true end
	if WeaponNameSet[nl] then
		if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and WeaponNameSet[obj.Parent.Name:lower()] then
			return false
		end
		return true
	end
	if obj:GetAttribute("DroppedWeapon") or obj:GetAttribute("Weapon") or obj:GetAttribute("Gun") then
		return true
	end

	local pName=obj.Parent and obj.Parent.Name:lower() or ""
	if pName=="weapons" or pName=="drops" or pName=="droppedweapons" or pName=="guns" then
		if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart",true) then
			return true
		end
	end

	if obj:IsA("Model") and (nl=="drop" or nl=="droppedgun" or nl=="gun") then
		if obj:FindFirstChildWhichIsA("BasePart",true) then
			return true
		end
	end
	return false
end

local function clearDroppedGunHighlights()
	for target,hl in pairs(DroppedGunHighlights) do
		pcall(function() if hl and hl.Parent then hl:Destroy() end end)
		DroppedGunHighlights[target]=nil
	end
end

local function updateDroppedGunsEsp()
	if not State.ShowDroppedGuns or Unloaded then
		clearDroppedGunHighlights()
		return
	end
	local seen=setmetatable({},{__mode="k"})
	local dropCol=State.DroppedGunsColor

	local function checkContainer(container,recursive)
		if not container then return end
		local items=recursive and container:GetDescendants() or container:GetChildren()
		for _,obj in ipairs(items) do
			if isDroppedWeaponObj(obj) then
				seen[obj]=true
				local hl=DroppedGunHighlights[obj]
				if not hl or not hl.Parent then
					hl=Instance.new("Highlight")
					hl.Name=randGuid()
					hl.Adornee=obj
					hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillTransparency=0.22
					hl.OutlineTransparency=0
					hl.Parent=CoreGui
					DroppedGunHighlights[obj]=hl
				end
				hl.FillColor=dropCol
				hl.OutlineColor=dropCol
			end
		end
	end

	checkContainer(workspace,false)
	for _,folderName in ipairs({"Debris","Ray_Ignore","Drops","DroppedWeapons","Weapons","Ignore"}) do
		local f=workspace:FindFirstChild(folderName)
		if f then
			checkContainer(f,true)
		end
	end

	for target,hl in pairs(DroppedGunHighlights) do
		if not target or not target.Parent or not seen[target] then
			pcall(function() if hl and hl.Parent then hl:Destroy() end end)
			DroppedGunHighlights[target]=nil
		end
	end
end

-- Bullet Tracers
local TracerFolder=Instance.new("Folder")
TracerFolder.Name=randGuid()
TracerFolder.Parent=workspace.CurrentCamera

local TracerRP=RaycastParams.new()
TracerRP.FilterType=Enum.RaycastFilterType.Exclude
TracerRP.IgnoreWater=true

local function spawnBulletTracer(endPosOverride)
	if not State.BulletTracers or Unloaded then return end
	local cam=workspace.CurrentCamera
	if not cam then return end
	if not TracerFolder or TracerFolder.Parent~=cam then
		TracerFolder=Instance.new("Folder")
		TracerFolder.Name=randGuid()
		TracerFolder.Parent=cam
	end

	local startPos=cam.CFrame.Position+(cam.CFrame.RightVector*0.35)-(cam.CFrame.UpVector*0.22)
	local arms=cam:FindFirstChild("Arms")
	if arms then
		local muzzle=arms:FindFirstChild("Muzzle",true) or arms:FindFirstChild("Tip",true) or arms:FindFirstChild("Barrel",true)
		if muzzle and muzzle:IsA("BasePart") then
			startPos=muzzle.Position
		end
	end

	local endPos=endPosOverride
	if not endPos then
		local filter={cam}
		if LocalPlayer.Character then table.insert(filter,LocalPlayer.Character) end
		TracerRP.FilterDescendantsInstances=filter
		local res=workspace:Raycast(cam.CFrame.Position,cam.CFrame.LookVector*450,TracerRP)
		endPos=res and res.Position or (cam.CFrame.Position+cam.CFrame.LookVector*300)
	end

	local dist=(endPos-startPos).Magnitude
	if dist<0.5 then return end

	local beam=Instance.new("Part")
	beam.Name=randGuid()
	beam.Anchored=true
	beam.CanCollide=false
	beam.CanQuery=false
	beam.CanTouch=false
	beam.CastShadow=false
	beam.Material=Enum.Material.Neon
	beam.Color=State.BulletTracersColor
	beam.Transparency=0.12
	beam.Size=Vector3.new(0.06,0.06,dist)
	beam.CFrame=CFrame.lookAt((startPos+endPos)*0.5,endPos)
	beam.Parent=TracerFolder

	local tw=TweenService:Create(beam,TweenInfo.new(0.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Transparency=1})
	tw:Play()
	task.delay(0.48,function()
		if beam and beam.Parent then pcall(beam.Destroy,beam) end
	end)
end

-- Spectator List HUD
local SpectatorGui=Instance.new("ScreenGui")
SpectatorGui.Name=randGuid()
SpectatorGui.IgnoreGuiInset=true
SpectatorGui.ResetOnSpawn=false
SpectatorGui.DisplayOrder=999995
SpectatorGui.Enabled=false
SpectatorGui.Parent=guiParent

local SpecMainFrame=Instance.new("Frame")
SpecMainFrame.AnchorPoint=Vector2.new(1,0)
SpecMainFrame.Position=UDim2.new(1,-62,0,44)
SpecMainFrame.Size=UDim2.fromOffset(185,52)
SpecMainFrame.BackgroundColor3=Color3.fromRGB(16,16,20)
SpecMainFrame.BackgroundTransparency=0.08
SpecMainFrame.BorderSizePixel=0
SpecMainFrame.Active=true
SpecMainFrame.Draggable=true
SpecMainFrame.Parent=SpectatorGui
Instance.new("UICorner",SpecMainFrame).CornerRadius=UDim.new(0,8)

local SpecStroke=Instance.new("UIStroke",SpecMainFrame)
SpecStroke.Color=Color3.fromRGB(48,48,56)
SpecStroke.Thickness=1.1

local SpecHeader=Instance.new("TextLabel")
SpecHeader.BackgroundTransparency=1
SpecHeader.Position=UDim2.fromOffset(11,5)
SpecHeader.Size=UDim2.new(1,-22,0,17)
SpecHeader.Font=Enum.Font.GothamBold
SpecHeader.Text="Spectators (0)"
SpecHeader.TextColor3=Color3.fromRGB(245,245,248)
SpecHeader.TextXAlignment=Enum.TextXAlignment.Left
SpecHeader.TextSize=12
SpecHeader.Parent=SpecMainFrame

local SpecDivider=Instance.new("Frame")
SpecDivider.Position=UDim2.fromOffset(10,24)
SpecDivider.Size=UDim2.new(1,-20,0,1)
SpecDivider.BackgroundColor3=Color3.fromRGB(52,52,62)
SpecDivider.BorderSizePixel=0
SpecDivider.Parent=SpecMainFrame

local SpecListContainer=Instance.new("Frame")
SpecListContainer.BackgroundTransparency=1
SpecListContainer.Position=UDim2.fromOffset(10,28)
SpecListContainer.Size=UDim2.new(1,-20,0,20)
SpecListContainer.Parent=SpecMainFrame

local AvatarCache={}
local function getCachedAvatar(userId)
	if AvatarCache[userId] then return AvatarCache[userId] end
	AvatarCache[userId]="rbxthumb://type=AvatarHeadShot&id="..tostring(userId).."&w=48&h=48"
	return AvatarCache[userId]
end

local SpecRowPool={}
local function getSpectatorsWatchingMe()
	local list={}
	local myChar=LocalPlayer.Character
	local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid")
	local iAmAlive=(myChar~=nil and myHum~=nil and myHum.Health>0)
	local myTeam=LocalPlayer.Team
	local isLobbyTeam=myTeam==nil or myTeam.Name:lower():find("lobby") or myTeam.Name:lower():find("menu") or myTeam.Name:lower():find("spectat")

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer then
			local isWatchingMe=false
			local explicitTarget=nil

			local attrSpec=plr:GetAttribute("Spectating") or plr:GetAttribute("SpectateTarget") or plr:GetAttribute("Target")
			if attrSpec~=nil then
				explicitTarget=tostring(attrSpec)
			else
				for _,valName in ipairs({"Spectating","SpectateTarget","Target","CurrentTarget"}) do
					local obj=plr:FindFirstChild(valName)
					if obj then
						if obj:IsA("ObjectValue") and obj.Value then
							explicitTarget=(obj.Value==LocalPlayer or obj.Value==myChar) and LocalPlayer.Name or tostring(obj.Value)
							break
						elseif obj:IsA("StringValue") and #obj.Value>0 then
							explicitTarget=obj.Value
							break
						end
					end
				end
			end

			if explicitTarget~=nil then
				if explicitTarget==LocalPlayer.Name or explicitTarget==LocalPlayer.DisplayName or explicitTarget==tostring(LocalPlayer.UserId) then
					isWatchingMe=true
				end
			elseif iAmAlive and not isLobbyTeam and plr.Team==myTeam then
				local pChar=plr.Character
				local pHum=pChar and pChar:FindFirstChildOfClass("Humanoid")
				local pAlive=(pChar~=nil and pHum~=nil and pHum.Health>0)
				if not pAlive then
					local aliveTeammates=0
					for _,tm in ipairs(Players:GetPlayers()) do
						if tm.Team==myTeam and tm.Character then
							local th=tm.Character:FindFirstChildOfClass("Humanoid")
							if th and th.Health>0 then aliveTeammates=aliveTeammates+1 end
						end
					end
					if aliveTeammates==1 then
						isWatchingMe=true
					end
				end
			end

			if isWatchingMe then
				table.insert(list,plr)
			end
		end
	end
	return list
end

local function updateSpectatorListHud()
	if not State.SpectatorList or Unloaded then
		SpectatorGui.Enabled=false
		return
	end
	SpectatorGui.Enabled=true

	local specs=getSpectatorsWatchingMe()
	SpecHeader.Text=string.format("Spectators (%d)",#specs)

	if #specs==0 then
		for _,row in ipairs(SpecRowPool) do row.Row.Visible=false end
		local emptyRow=SpecRowPool[1]
		if not emptyRow then
			local r=Instance.new("Frame")
			r.BackgroundTransparency=1
			r.Size=UDim2.new(1,0,0,18)
			r.Parent=SpecListContainer
			local img=Instance.new("ImageLabel")
			img.BackgroundTransparency=1
			img.Size=UDim2.fromOffset(14,14)
			img.Position=UDim2.fromOffset(0,2)
			img.Parent=r
			Instance.new("UICorner",img).CornerRadius=UDim.new(1,0)
			local lbl=Instance.new("TextLabel")
			lbl.BackgroundTransparency=1
			lbl.Position=UDim2.fromOffset(1,0)
			lbl.Size=UDim2.new(1,-2,1,0)
			lbl.Font=Enum.Font.Gotham
			lbl.TextColor3=Color3.fromRGB(145,145,155)
			lbl.TextXAlignment=Enum.TextXAlignment.Left
			lbl.TextSize=11
			lbl.Parent=r
			emptyRow={Row=r,Img=img,Lbl=lbl}
			SpecRowPool[1]=emptyRow
		end
		emptyRow.Img.Visible=false
		emptyRow.Lbl.Position=UDim2.fromOffset(1,0)
		emptyRow.Lbl.Text="None"
		emptyRow.Lbl.TextColor3=Color3.fromRGB(145,145,155)
		emptyRow.Row.Position=UDim2.fromOffset(0,0)
		emptyRow.Row.Visible=true
		SpecMainFrame.Size=UDim2.fromOffset(185,52)
		return
	end

	for i,plr in ipairs(specs) do
		local entry=SpecRowPool[i]
		if not entry then
			local r=Instance.new("Frame")
			r.BackgroundTransparency=1
			r.Size=UDim2.new(1,0,0,20)
			r.Parent=SpecListContainer
			local img=Instance.new("ImageLabel")
			img.BackgroundColor3=Color3.fromRGB(28,28,34)
			img.BorderSizePixel=0
			img.Size=UDim2.fromOffset(15,15)
			img.Position=UDim2.fromOffset(0,2)
			img.Parent=r
			Instance.new("UICorner",img).CornerRadius=UDim.new(1,0)
			local lbl=Instance.new("TextLabel")
			lbl.BackgroundTransparency=1
			lbl.Position=UDim2.fromOffset(21,0)
			lbl.Size=UDim2.new(1,-21,1,0)
			lbl.Font=Enum.Font.GothamMedium
			lbl.TextColor3=Color3.fromRGB(240,240,245)
			lbl.TextXAlignment=Enum.TextXAlignment.Left
			lbl.TextTruncate=Enum.TextTruncate.AtEnd
			lbl.TextSize=11
			lbl.Parent=r
			entry={Row=r,Img=img,Lbl=lbl}
			SpecRowPool[i]=entry
		end
		entry.Img.Visible=true
		entry.Img.Image=getCachedAvatar(plr.UserId)
		entry.Lbl.Position=UDim2.fromOffset(21,0)
		entry.Lbl.Text=plr.Name
		entry.Lbl.TextColor3=Color3.fromRGB(240,240,245)
		entry.Row.Position=UDim2.fromOffset(0,(i-1)*21)
		entry.Row.Visible=true
	end

	for i=#specs+1,#SpecRowPool do
		SpecRowPool[i].Row.Visible=false
	end

	local totalH=32+(#specs*21)
	SpecMainFrame.Size=UDim2.fromOffset(185,totalH)
end

-- Esp Box GUI
local EspBoxGui=Instance.new("ScreenGui")
EspBoxGui.Name=randGuid()
EspBoxGui.IgnoreGuiInset=true
EspBoxGui.ResetOnSpawn=false
EspBoxGui.DisplayOrder=999996
EspBoxGui.Enabled=false
EspBoxGui.Parent=guiParent

local EspBoxPool={}
local function removeEspBoxForPlayer(plr)
	local item=EspBoxPool[plr]
	if item then
		pcall(function() if item.Root then item.Root:Destroy() end end)
		EspBoxPool[plr]=nil
	end
end

local function ensureEspBoxForPlayer(plr)
	local item=EspBoxPool[plr]
	if item and item.Root and item.Root.Parent then return item end

	local root=Instance.new("Frame")
	root.Name=randGuid()
	root.BackgroundTransparency=1
	root.Size=UDim2.fromScale(1,1)
	root.Visible=false
	root.Parent=EspBoxGui

	local box=Instance.new("Frame")
	box.BackgroundColor3=State.EspBoxColor
	box.BackgroundTransparency=0.84
	box.BorderSizePixel=0
	box.Parent=root
	local boxStroke=Instance.new("UIStroke",box)
	boxStroke.Color=State.EspBoxColor
	boxStroke.Thickness=1.5
	boxStroke.Transparency=0.05

	local hpBg=Instance.new("Frame")
	hpBg.BackgroundColor3=Color3.fromRGB(14,14,17)
	hpBg.BackgroundTransparency=0.15
	hpBg.BorderSizePixel=0
	hpBg.Parent=root
	local hpStroke=Instance.new("UIStroke",hpBg)
	hpStroke.Color=Color3.new(0,0,0)
	hpStroke.Thickness=1

	local hpFill=Instance.new("Frame")
	hpFill.AnchorPoint=Vector2.new(0,1)
	hpFill.Position=UDim2.fromScale(0,1)
	hpFill.Size=UDim2.fromScale(1,1)
	hpFill.BackgroundColor3=Color3.fromRGB(55,235,95)
	hpFill.BorderSizePixel=0
	hpFill.Parent=hpBg

	local nameLbl=Instance.new("TextLabel")
	nameLbl.BackgroundTransparency=1
	nameLbl.AnchorPoint=Vector2.new(0.5,1)
	nameLbl.Size=UDim2.fromOffset(220,15)
	nameLbl.Font=Enum.Font.GothamBold
	nameLbl.Text=plr.Name
	nameLbl.TextColor3=Color3.new(1,1,1)
	nameLbl.TextStrokeColor3=Color3.new(0,0,0)
	nameLbl.TextStrokeTransparency=0.12
	nameLbl.TextSize=12
	nameLbl.Parent=root

	local infoLbl=Instance.new("TextLabel")
	infoLbl.BackgroundTransparency=1
	infoLbl.AnchorPoint=Vector2.new(0.5,0)
	infoLbl.Size=UDim2.fromOffset(250,14)
	infoLbl.Font=Enum.Font.GothamMedium
	infoLbl.Text="100 HP | 0m"
	infoLbl.TextColor3=Color3.new(1,1,1)
	infoLbl.TextStrokeColor3=Color3.new(0,0,0)
	infoLbl.TextStrokeTransparency=0.12
	infoLbl.TextSize=11
	infoLbl.Parent=root

	item={Root=root,Box=box,BoxStroke=boxStroke,HpBg=hpBg,HpFill=hpFill,NameLbl=nameLbl,InfoLbl=infoLbl}
	EspBoxPool[plr]=item
	return item
end

-- Fixed Show Gun Esp weapon detector
local function getEquippedWeaponName(plr,char)
	for _,container in ipairs({char,plr,plr:FindFirstChild("Status")}) do
		if container then
			for _,valName in ipairs({"EquippedTool","Weapon","CurrentWeapon","Equipped","ActiveWeapon"}) do
				local obj=container:FindFirstChild(valName)
				if obj then
					if obj:IsA("StringValue") and #obj.Value>0 then return obj.Value
					elseif obj:IsA("ObjectValue") and obj.Value then return obj.Value.Name end
				end
			end
		end
	end

	local attr=char:GetAttribute("Weapon") or char:GetAttribute("EquippedWeapon") or char:GetAttribute("CurrentWeapon") or char:GetAttribute("EquippedTool")
		or plr:GetAttribute("Weapon") or plr:GetAttribute("EquippedWeapon") or plr:GetAttribute("CurrentWeapon") or plr:GetAttribute("EquippedTool")
	if type(attr)=="string" and #attr>0 and #attr<=28 then
		return attr
	end

	local tool=char:FindFirstChildOfClass("Tool")
	if tool and #tool.Name>0 then
		return tool.Name
	end

	for _,child in ipairs(char:GetChildren()) do
		if child:IsA("Model") and not child:FindFirstChildOfClass("Humanoid") then
			local nl=child.Name:lower()
			if nl~="fakehead" and nl~="headhitbox" and nl~="hitbox" then
				if WeaponNameSet[nl] then
					return WeaponNameSet[nl]
				end
				for _,sub in ipairs(child:GetChildren()) do
					if (sub:IsA("StringValue") and #sub.Value>0 and #sub.Value<=28) then
						return sub.Value
					elseif WeaponNameSet[sub.Name:lower()] then
						return WeaponNameSet[sub.Name:lower()]
					end
				end
				if child:FindFirstChildWhichIsA("BasePart",true) then
					return child.Name
				end
			end
		end
	end
	return nil
end

local function updateEspBoxes()
	if not State.EspBox or Unloaded then
		EspBoxGui.Enabled=false
		for _,item in pairs(EspBoxPool) do
			if item.Root then item.Root.Visible=false end
		end
		return
	end
	EspBoxGui.Enabled=true
	local cam=workspace.CurrentCamera
	if not cam then return end
	local specPlr=getSpectatedTeammate()
	local activeTeam=(specPlr and specPlr.Team) or LocalPlayer.Team
	local myCh=LocalPlayer.Character
	local myRoot=myCh and (myCh:FindFirstChild("HumanoidRootPart") or myCh:FindFirstChild("Head"))
	local refPos=myRoot and myRoot.Position or cam.CFrame.Position

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer then
			local ch=plr.Character
			local hrp=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso"))
			local head=ch and ch:FindFirstChild("Head")
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local isTeam=(plr==specPlr) or (activeTeam~=nil and plr.Team~=nil and activeTeam==plr.Team)
			local item=EspBoxPool[plr]

			if not ch or not hrp or not hum or hum.Health<=0 or isTeam then
				if item and item.Root then item.Root.Visible=false end
			else
				local topWorld=head and (head.Position+Vector3.new(0,0.75,0)) or (hrp.Position+Vector3.new(0,2.65,0))
				local botWorld=hrp.Position-Vector3.new(0,3.05,0)
				local topPos,onTop=cam:WorldToViewportPoint(topWorld)
				local botPos,onBot=cam:WorldToViewportPoint(botWorld)

				if (onTop or onBot) and topPos.Z>0.1 and botPos.Z>0.1 then
					item=ensureEspBoxForPlayer(plr)
					local boxH=math.max(14,math.abs(botPos.Y-topPos.Y))
					local boxW=math.max(9,boxH*0.56)
					local centerX=(topPos.X+botPos.X)*0.5
					local boxX=centerX-(boxW*0.5)
					local boxY=math.min(topPos.Y,botPos.Y)

					item.Box.Position=UDim2.fromOffset(boxX,boxY)
					item.Box.Size=UDim2.fromOffset(boxW,boxH)
					item.Box.BackgroundColor3=State.EspBoxColor
					item.BoxStroke.Color=State.EspBoxColor

					local hp=math.max(0,math.floor(hum.Health+0.5))
					local maxHp=math.max(1,hum.MaxHealth)
					local hpPct=math.clamp(hum.Health/maxHp,0,1)
					if State.ShowHpEsp then
						item.HpBg.Visible=true
						item.HpBg.Position=UDim2.fromOffset(boxX-6,boxY)
						item.HpBg.Size=UDim2.fromOffset(3,boxH)
						item.HpFill.Size=UDim2.fromScale(1,hpPct)
						item.HpFill.BackgroundColor3=Color3.fromHSV(hpPct*0.33,0.88,0.95)
					else
						item.HpBg.Visible=false
					end

					if State.ShowNicknameEsp then
						item.NameLbl.Visible=true
						item.NameLbl.Position=UDim2.fromOffset(centerX,boxY-3)
						item.NameLbl.Text=plr.Name
					else
						item.NameLbl.Visible=false
					end

					local infoParts={}
					if State.ShowHpEsp then
						table.insert(infoParts,string.format("%d HP",hp))
					end
					if State.ShowGunEsp then
						local wep=getEquippedWeaponName(plr,ch)
						if wep then table.insert(infoParts,wep) end
					end
					if State.ShowDistanceEsp then
						local dist=math.floor((hrp.Position-refPos).Magnitude+0.5)
						table.insert(infoParts,string.format("%dm",dist))
					end

					if #infoParts>0 then
						item.InfoLbl.Position=UDim2.fromOffset(centerX,boxY+boxH+3)
						item.InfoLbl.Text=table.concat(infoParts," | ")
						item.InfoLbl.Visible=true
					else
						item.InfoLbl.Visible=false
					end

					item.Root.Visible=true
				else
					if item and item.Root then item.Root.Visible=false end
				end
			end
		end
	end
end

-- Custom Crosshair
local CustomCrosshairGui=Instance.new("ScreenGui")
CustomCrosshairGui.Name=randGuid()
CustomCrosshairGui.IgnoreGuiInset=true
CustomCrosshairGui.ResetOnSpawn=false
CustomCrosshairGui.DisplayOrder=999999
CustomCrosshairGui.Enabled=false
CustomCrosshairGui.Parent=guiParent

local CustomChHolder=Instance.new("Frame")
CustomChHolder.AnchorPoint=Vector2.new(0.5,0.5)
CustomChHolder.Position=UDim2.fromScale(0.5,0.5)
CustomChHolder.Size=UDim2.fromOffset(44,44)
CustomChHolder.BackgroundTransparency=1
CustomChHolder.Parent=CustomCrosshairGui

local CustomChLines={}
local function makeCustomChLine(anchor,pos)
	local line=Instance.new("Frame")
	line.AnchorPoint=anchor
	line.Position=pos
	line.BackgroundColor3=State.CustomChColor
	line.BorderSizePixel=0
	line.Parent=CustomChHolder
	Instance.new("UICorner",line).CornerRadius=UDim.new(1,0)
	local st=Instance.new("UIStroke",line)
	st.Color=Color3.fromRGB(12,12,14)
	st.Thickness=1.1
	table.insert(CustomChLines,line)
	return line
end

local CLineTop=makeCustomChLine(Vector2.new(0.5,1),UDim2.new(0.5,0,0.5,-5))
local CLineBottom=makeCustomChLine(Vector2.new(0.5,0),UDim2.new(0.5,0,0.5,5))
local CLineLeft=makeCustomChLine(Vector2.new(1,0.5),UDim2.new(0.5,-5,0.5,0))
local CLineRight=makeCustomChLine(Vector2.new(0,0.5),UDim2.new(0.5,5,0.5,0))

local function updateCustomCrosshairStyle()
	local th=State.CustomChThick
	local len=State.CustomChSize
	local gap=math.max(3,math.floor(len*0.38))
	local holderSize=(len+gap)*2+10
	CustomChHolder.Size=UDim2.fromOffset(holderSize,holderSize)
	CLineTop.Position=UDim2.new(0.5,0,0.5,-gap)
	CLineBottom.Position=UDim2.new(0.5,0,0.5,gap)
	CLineLeft.Position=UDim2.new(0.5,-gap,0.5,0)
	CLineRight.Position=UDim2.new(0.5,gap,0.5,0)
	CLineTop.Size=UDim2.fromOffset(th,len)
	CLineBottom.Size=UDim2.fromOffset(th,len)
	CLineLeft.Size=UDim2.fromOffset(len,th)
	CLineRight.Size=UDim2.fromOffset(len,th)
	for _,line in ipairs(CustomChLines) do line.BackgroundColor3=State.CustomChColor end
end
updateCustomCrosshairStyle()

local HiddenGameCrosshairs=setmetatable({},{__mode="k"})
local function isGameCrosshairGui(obj)
	if not obj:IsA("GuiObject") then return false end
	if obj:IsDescendantOf(guiParent) then return false end
	local cur=obj
	while cur and cur~=game do
		local n=cur.Name:lower()
		if n:find("crosshair") or n:find("reticle") or n:find("hitmarker") or n=="centerdot" then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function setGameCrosshairHidden(hide)
	pcall(function()
		local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		if hide then
			for _,d in ipairs(pg:GetDescendants()) do
				if d:IsA("GuiObject") and isGameCrosshairGui(d) then
					if HiddenGameCrosshairs[d]==nil then
						HiddenGameCrosshairs[d]=d.Visible
					end
					d.Visible=false
				end
			end
		else
			for obj,wasVis in pairs(HiddenGameCrosshairs) do
				if obj and obj.Parent then
					obj.Visible=wasVis
				end
			end
			table.clear(HiddenGameCrosshairs)
		end
	end)
end

local function applyCustomCrosshair(enabled)
	State.CustomCrosshair=enabled
	CustomCrosshairGui.Enabled=enabled
	setGameCrosshairHidden(enabled)
	if not enabled then
		CustomChHolder.Rotation=0
	end
end

task.spawn(function()
	local pg=LocalPlayer:WaitForChild("PlayerGui",10)
	if pg and not Unloaded then
		trackConn(pg.DescendantAdded:Connect(function(d)
			if not Unloaded and d:IsA("GuiObject") then
				if State.CustomCrosshair and isGameCrosshairGui(d) then
					if HiddenGameCrosshairs[d]==nil then HiddenGameCrosshairs[d]=d.Visible end
					d.Visible=false
				end
				if State.InvisScope then
					patchScopeGuiObject(d)
				end
			end
		end))
	end
end)

-- Silent Aim Circle GUI
local CircleGui=Instance.new("ScreenGui")
CircleGui.Name=randGuid()
CircleGui.IgnoreGuiInset=true
CircleGui.ResetOnSpawn=false
CircleGui.DisplayOrder=999999
CircleGui.Enabled=false
CircleGui.Parent=guiParent

local OuterCircle=Instance.new("Frame")
OuterCircle.AnchorPoint=Vector2.new(0.5,0.5)
OuterCircle.Position=UDim2.fromScale(0.5,0.5)
OuterCircle.Size=UDim2.fromOffset(State.CircleRadius*2,State.CircleRadius*2)
OuterCircle.BackgroundColor3=State.CircleColor
OuterCircle.BackgroundTransparency=1-(State.CircleFill/100)
OuterCircle.BorderSizePixel=0
OuterCircle.Parent=CircleGui
Instance.new("UICorner",OuterCircle).CornerRadius=UDim.new(1,0)

local OuterStroke=Instance.new("UIStroke",OuterCircle)
OuterStroke.Color=State.CircleColor
OuterStroke.Thickness=1.7
OuterStroke.Transparency=0.18

local function updateCircleVisual()
	local r=State.CircleRadius
	OuterCircle.Size=UDim2.fromOffset(r*2,r*2)
	OuterCircle.BackgroundColor3=State.CircleColor
	OuterCircle.BackgroundTransparency=1-(math.clamp(State.CircleFill,0,100)/100)
	OuterStroke.Color=State.CircleColor
end
updateCircleVisual()

-- Lines
local LinesGui=Instance.new("ScreenGui")
LinesGui.Name=randGuid()
LinesGui.IgnoreGuiInset=true
LinesGui.ResetOnSpawn=false
LinesGui.DisplayOrder=999997
LinesGui.Enabled=false
LinesGui.Parent=guiParent

local PlayerLines={}
local function removeLineForPlayer(plr)
	local fr=PlayerLines[plr]
	if fr then
		pcall(function() fr:Destroy() end)
		PlayerLines[plr]=nil
	end
end

local function ensureLineForPlayer(plr)
	local fr=PlayerLines[plr]
	if fr and fr.Parent then return fr end
	fr=Instance.new("Frame")
	fr.Name=randGuid()
	fr.AnchorPoint=Vector2.new(0.5,0.5)
	fr.BorderSizePixel=0
	fr.BackgroundColor3=State.LinesColor
	fr.BackgroundTransparency=0.15
	fr.Visible=false
	fr.Parent=LinesGui
	PlayerLines[plr]=fr
	return fr
end

local function updatePlayerLines()
	if not State.Lines or Unloaded then
		LinesGui.Enabled=false
		for plr,_ in pairs(PlayerLines) do removeLineForPlayer(plr) end
		return
	end
	LinesGui.Enabled=true
	local cam=workspace.CurrentCamera
	if not cam then return end
	local vp=cam.ViewportSize
	if vp.X<=0 or vp.Y<=0 then return end
	local origin=Vector2.new(vp.X*0.5,vp.Y)

	local specPlr=getSpectatedTeammate()
	local activeTeam=(specPlr and specPlr.Team) or LocalPlayer.Team
	local myCh=LocalPlayer.Character
	local myRoot=myCh and (myCh:FindFirstChild("HumanoidRootPart") or myCh:FindFirstChild("Head"))
	local refPos=myRoot and myRoot.Position or cam.CFrame.Position
	local maxDist=State.LinesDistance

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer then
			local ch=plr.Character
			local hrp=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Head"))
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local isTeam=(plr==specPlr) or (activeTeam~=nil and plr.Team~=nil and activeTeam==plr.Team)
			local dist=hrp and (hrp.Position-refPos).Magnitude or math.huge
			if not ch or not hrp or (hum and hum.Health<=0) or isTeam or dist>maxDist then
				removeLineForPlayer(plr)
			else
				local sp=cam:WorldToViewportPoint(hrp.Position)
				local target2D
				if sp.Z>0 then
					target2D=Vector2.new(sp.X,sp.Y)
				else
					local invX=vp.X-sp.X
					local invY=vp.Y-sp.Y
					local dir=Vector2.new(invX,invY)-origin
					if dir.Magnitude<0.01 then dir=Vector2.new(0,-1) end
					target2D=origin+dir.Unit*math.max(vp.X,vp.Y)
				end
				local fr=ensureLineForPlayer(plr)
				local diff=target2D-origin
				local len=diff.Magnitude
				local mid=(origin+target2D)*0.5
				fr.Position=UDim2.fromOffset(mid.X,mid.Y)
				fr.Size=UDim2.fromOffset(len,1.8)
				fr.Rotation=math.deg(math.atan2(diff.Y,diff.X))
				fr.BackgroundColor3=State.LinesColor
				fr.Visible=(len>1)
			end
		end
	end
end

-- Real Crosshair GUI
local RealCrosshairGui=Instance.new("ScreenGui")
RealCrosshairGui.Name=randGuid()
RealCrosshairGui.IgnoreGuiInset=true
RealCrosshairGui.ResetOnSpawn=false
RealCrosshairGui.DisplayOrder=999998
RealCrosshairGui.Enabled=false
RealCrosshairGui.Parent=guiParent

local RealCrosshairHolder=Instance.new("Frame")
RealCrosshairHolder.AnchorPoint=Vector2.new(0.5,0.5)
RealCrosshairHolder.Position=UDim2.fromScale(0.5,0.5)
RealCrosshairHolder.Size=UDim2.fromOffset(44,44)
RealCrosshairHolder.BackgroundTransparency=1
RealCrosshairHolder.Parent=RealCrosshairGui

local CrosshairLines={}
local function makeCrosshairLine(anchor,pos)
	local line=Instance.new("Frame")
	line.AnchorPoint=anchor
	line.Position=pos
	line.BackgroundColor3=State.CrosshairColor
	line.BorderSizePixel=0
	line.Parent=RealCrosshairHolder
	Instance.new("UICorner",line).CornerRadius=UDim.new(1,0)
	local st=Instance.new("UIStroke",line)
	st.Color=Color3.fromRGB(12,12,14)
	st.Thickness=1.1
	table.insert(CrosshairLines,line)
	return line
end

local LineTop=makeCrosshairLine(Vector2.new(0.5,1),UDim2.new(0.5,0,0.5,-5))
local LineBottom=makeCrosshairLine(Vector2.new(0.5,0),UDim2.new(0.5,0,0.5,5))
local LineLeft=makeCrosshairLine(Vector2.new(1,0.5),UDim2.new(0.5,-5,0.5,0))
local LineRight=makeCrosshairLine(Vector2.new(0,0.5),UDim2.new(0.5,5,0.5,0))

local function updateRealCrosshairStyle()
	local th=State.CrosshairThickness
	local len=State.CrosshairSize
	local gap=math.max(3,math.floor(len*0.38))
	local holderSize=(len+gap)*2+10
	RealCrosshairHolder.Size=UDim2.fromOffset(holderSize,holderSize)
	LineTop.Position=UDim2.new(0.5,0,0.5,-gap)
	LineBottom.Position=UDim2.new(0.5,0,0.5,gap)
	LineLeft.Position=UDim2.new(0.5,-gap,0.5,0)
	LineRight.Position=UDim2.new(0.5,gap,0.5,0)
	LineTop.Size=UDim2.fromOffset(th,len)
	LineBottom.Size=UDim2.fromOffset(th,len)
	LineLeft.Size=UDim2.fromOffset(len,th)
	LineRight.Size=UDim2.fromOffset(len,th)
	for _,line in ipairs(CrosshairLines) do line.BackgroundColor3=State.CrosshairColor end
end
updateRealCrosshairStyle()

-- Player Movement (Fly, Infinite Jump, Noclip, Auto Bhop)
local NoclipOrigCollide=setmetatable({},{__mode="k"})
local wasNoclipActive,wasFlyingActive=false,false

local function restoreNoclipParts()
	for pt,orig in pairs(NoclipOrigCollide) do
		if pt and pt.Parent and pt:IsA("BasePart") then
			pcall(function() pt.CanCollide=orig end)
		end
	end
	table.clear(NoclipOrigCollide)
end

local function applyFlyState(enabled)
	State.FlyEnabled=enabled
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if enabled then
		wasFlyingActive=true
		if hrp then
			pcall(function()
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
			end)
		end
		if hum and hum.Health>0 then
			pcall(function() hum.PlatformStand=true end)
		end
	else
		if wasFlyingActive then
			wasFlyingActive=false
			if hrp then
				pcall(function()
					hrp.AssemblyLinearVelocity=Vector3.zero
					hrp.AssemblyAngularVelocity=Vector3.zero
				end)
			end
			if hum then
				pcall(function()
					hum.PlatformStand=false
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end)
			end
		end
	end
end

local function applyNoclipState(enabled)
	State.NoclipEnabled=enabled
	if enabled then
		wasNoclipActive=true
	elseif wasNoclipActive then
		wasNoclipActive=false
		restoreNoclipParts()
	end
end

trackConn(UserInputService.JumpRequest:Connect(function()
	if Unloaded or not State.InfiniteJump then return end
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health>0 then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			if hrp then
				local jumpVel=(hum.UseJumpPower and hum.JumpPower>0) and hum.JumpPower or 50
				hrp.AssemblyLinearVelocity=Vector3.new(hrp.AssemblyLinearVelocity.X,math.max(hrp.AssemblyLinearVelocity.Y,jumpVel),hrp.AssemblyLinearVelocity.Z)
			end
		end)
	end
end))

trackConn(RunService.Stepped:Connect(function()
	if Unloaded then return end
	local ch=LocalPlayer.Character
	if State.NoclipEnabled and ch then
		wasNoclipActive=true
		for _,d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") then
				if NoclipOrigCollide[d]==nil then
					NoclipOrigCollide[d]=d.CanCollide
				end
				if d.CanCollide then
					d.CanCollide=false
				end
			end
		end
	elseif wasNoclipActive then
		wasNoclipActive=false
		restoreNoclipParts()
	end
end))

-- RAC-Safe Combat, Wall Check, Silent Aim Prediction & Passive Hitsounds
local CurrentTarget,CurrentTargetPart,CurrentTargetPos,CurrentTargetDist=nil,nil,nil,0
local hitRollSuccess,lastHitRollClock,lastRolledTarget,lastWeaponFireClock,lastHitsoundClock=true,0,nil,0,0
local isFiringInput=false
local lastDamagedByMe={}

local WallCheckRP=RaycastParams.new()
WallCheckRP.FilterType=Enum.RaycastFilterType.Exclude
WallCheckRP.IgnoreWater=true

local function isTargetVisible(origin,targetPart,localChar,targetChar,cam)
	local filter={}
	if localChar then table.insert(filter,localChar) end
	if cam then table.insert(filter,cam) end
	WallCheckRP.FilterDescendantsInstances=filter
	local curOrigin=origin
	for _=1,3 do
		local dir=targetPart.Position-curOrigin
		if dir.Magnitude<0.05 then return true end
		local res=workspace:Raycast(curOrigin,dir,WallCheckRP)
		if not res then return true end
		local hit=res.Instance
		if not hit then return true end
		if targetChar and hit:IsDescendantOf(targetChar) then return true end
		if hit.Transparency>=0.98 and not hit.CanCollide then
			table.insert(filter,hit)
			WallCheckRP.FilterDescendantsInstances=filter
			curOrigin=res.Position+(dir.Unit*0.05)
		else
			return false
		end
	end
	return false
end

local function evaluateHitChance(forceRoll)
	if State.HitChance>=100 then hitRollSuccess=true return true end
	if State.HitChance<=0 then hitRollSuccess=false return false end
	local now=tick()
	if forceRoll or (now-lastHitRollClock)>=0.28 then
		lastHitRollClock=now
		hitRollSuccess=(math.random(1,100)<=State.HitChance)
	end
	return hitRollSuccess
end

trackConn(UserInputService.InputBegan:Connect(function(inp,gp)
	if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
		evaluateHitChance(true)
		if not gp then
			isFiringInput=true
			if isLocalPlayerAliveWithWeapon() then
				lastWeaponFireClock=tick()
				spawnBulletTracer(State.SilentAim and CurrentTargetPos or nil)
			end
		end
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
		isFiringInput=false
	end
end))

local LocalToolConns={}
local function bindLocalToolAttack(char)
	for _,cn in ipairs(LocalToolConns) do pcall(function() cn:Disconnect() end) end
	table.clear(LocalToolConns)
	if not char then return end
	local function hookTool(t)
		if t:IsA("Tool") then
			table.insert(LocalToolConns,t.Activated:Connect(function()
				lastWeaponFireClock=tick()
				evaluateHitChance(true)
				spawnBulletTracer(State.SilentAim and CurrentTargetPos or nil)
			end))
		end
	end
	for _,ch in ipairs(char:GetChildren()) do hookTool(ch) end
	table.insert(LocalToolConns,char.ChildAdded:Connect(hookTool))
	if State.FlyEnabled then task.defer(applyFlyState,true) end
end
if LocalPlayer.Character then bindLocalToolAttack(LocalPlayer.Character) end
trackConn(LocalPlayer.CharacterAdded:Connect(bindLocalToolAttack))

local HitsoundIds={Neverlose="rbxassetid://8726881116",Skeet="rbxassetid://4817809188",Rust="rbxassetid://4764109000"}
local function playRealHitsound()
	if not State.Hitsounds or Unloaded then return end
	local now=tick()
	if (now-lastHitsoundClock)<0.055 then return end
	lastHitsoundClock=now
	local id=HitsoundIds[State.HitsoundType] or HitsoundIds.Neverlose
	pcall(function()
		local snd=Instance.new("Sound")
		snd.SoundId=id
		snd.Volume=math.clamp(tonumber(State.SoundVolume) or 3,1,10)
		snd.Parent=SoundService
		SoundService:PlayLocalSound(snd)
		task.delay(2.5,function() if snd and snd.Parent then pcall(snd.Destroy,snd) end end)
	end)
end

local function didLocalPlayerDamageEnemy(plr,char,hum)
	if not plr or plr==LocalPlayer or not char or not hum then return false end
	if LocalPlayer.Team~=nil and plr.Team~=nil and LocalPlayer.Team==plr.Team then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	local myChar=LocalPlayer.Character
	local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid")
	if not myHum or myHum.Health<=0 then return false end
	local creator=hum:FindFirstChild("creator") or char:FindFirstChild("creator")
	if creator and creator:IsA("ObjectValue") and creator.Value==LocalPlayer then return true end
	local attr=hum:GetAttribute("LastDamager") or char:GetAttribute("LastDamager") or hum:GetAttribute("Attacker") or char:GetAttribute("Attacker")
	if attr~=nil and (attr==LocalPlayer.Name or attr==LocalPlayer.UserId) then return true end
	local now=tick()
	if isFiringInput or (now-lastWeaponFireClock)<=0.4 then
		if CurrentTarget==plr then return true end
		local cam=workspace.CurrentCamera
		local targetHrp=char:FindFirstChild("HumanoidRootPart")
		if cam and targetHrp then
			local toEnemy=targetHrp.Position-cam.CFrame.Position
			if toEnemy.Magnitude>0.1 and toEnemy.Magnitude<320 and cam.CFrame.LookVector:Dot(toEnemy.Unit)>=0.94 then
				return true
			end
		end
	end
	return false
end

local PlayerConns={}
local function clearPlayerConns(plr)
	if PlayerConns[plr] then
		for _,cn in ipairs(PlayerConns[plr]) do pcall(function() cn:Disconnect() end) end
		PlayerConns[plr]=nil
	end
end

local function monitorEnemyHitsound(plr,char)
	if not plr or plr==LocalPlayer or not char or Unloaded then return end
	local hum=char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid",5)
	if not hum or Unloaded then return end
	local lastHp,deathSoundPlayed=hum.Health,false
	local function handleKillSound(damagedByUs)
		if deathSoundPlayed or not State.Hitsounds or State.SoundsType~="Deadsound" then return end
		if damagedByUs or ((tick()-(lastDamagedByMe[plr] or 0))<=1.6) then
			deathSoundPlayed=true
			playRealHitsound()
		end
	end
	local c1=hum.HealthChanged:Connect(function(newHp)
		if Unloaded then return end
		if newHp<lastHp and lastHp>0 then
			local dmgUs=didLocalPlayerDamageEnemy(plr,char,hum)
			if dmgUs then lastDamagedByMe[plr]=tick() end
			if State.Hitsounds then
				if State.SoundsType=="Hitsound" and dmgUs then playRealHitsound()
				elseif State.SoundsType=="Deadsound" and newHp<=0 then handleKillSound(dmgUs) end
			end
		end
		if newHp>0 then deathSoundPlayed=false end
		lastHp=newHp
	end)
	local c2=hum.Died:Connect(function()
		if not Unloaded then handleKillSound(didLocalPlayerDamageEnemy(plr,char,hum)) end
	end)
	PlayerConns[plr]=PlayerConns[plr] or {}
	table.insert(PlayerConns[plr],c1)
	table.insert(PlayerConns[plr],c2)
end

local function setupPlayerMonitor(plr)
	if plr==LocalPlayer then return end
	clearPlayerConns(plr)
	PlayerConns[plr]={}
	if plr.Character then task.spawn(monitorEnemyHitsound,plr,plr.Character) end
	table.insert(PlayerConns[plr],plr.CharacterAdded:Connect(function(c) monitorEnemyHitsound(plr,c) end))
end

for _,plr in ipairs(Players:GetPlayers()) do setupPlayerMonitor(plr) end
trackConn(Players.PlayerAdded:Connect(setupPlayerMonitor))

local function getClosestPlayer()
	local cam=workspace.CurrentCamera
	local c=LocalPlayer.Character
	local h=c and c:FindFirstChild("HumanoidRootPart")
	if not h or not cam then return nil,nil,nil,0 end
	local camOrigin=cam.CFrame.Position
	local vpCenter=Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y*0.5)
	local cl,cd,cp,cpart=nil,math.huge,nil,nil
	for _,p in ipairs(Players:GetPlayers()) do
		if p==LocalPlayer then continue end
		if LocalPlayer.Team~=nil and p.Team~=nil and LocalPlayer.Team==p.Team then continue end
		local oc=p.Character
		if not oc then continue end
		local hu=oc:FindFirstChildOfClass("Humanoid")
		if hu and hu.Health<=0 then continue end
		local oh=oc:FindFirstChild("HumanoidRootPart")
		local targetPart=(State.SilentMode=="Torso") and (oc:FindFirstChild("UpperTorso") or oc:FindFirstChild("Torso") or oh) or oc:FindFirstChild("Head")
		if not oh or not targetPart then continue end
		local aimPos=targetPart.Position
		if State.SilentAimPrediction then
			local vel=targetPart.AssemblyLinearVelocity
			local lead=(State.PredictionAmount/100)+(getPingMs()/2000)
			aimPos=aimPos+(vel*lead)
		end
		local hp,on=cam:WorldToViewportPoint(aimPos)
		if not on or hp.Z<0.1 then continue end
		if (Vector2.new(hp.X,hp.Y)-vpCenter).Magnitude>State.CircleRadius then continue end
		local d=(oh.Position-h.Position).Magnitude
		if d<cd and d<300 then
			if not isTargetVisible(camOrigin,targetPart,c,oc,cam) then continue end
			cd,cl,cp,cpart=d,p,aimPos,targetPart
		end
	end
	return cl,cp,cpart,cd
end

UI.ToggleSilentAim=UI.TabCombat:Toggle({Title=L("SilentAim"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SilentAim=v
	if not v then
		CurrentTarget,CurrentTargetPart,CurrentTargetPos,CurrentTargetDist,lastRolledTarget=nil,nil,nil,0,nil
		RealCrosshairGui.Enabled=false
	else
		evaluateHitChance(true)
	end
end})
UI.DropSilentMode=UI.TabCombat:Dropdown({Title=L("SilentMode"),Values={"Head","Torso"},Value="Head",Callback=function(v)
	if isLoadingConfig then return end
	State.SilentMode=v
end})
UI.SliderHitChance=UI.TabCombat:Slider({Title=L("HitChance"),Step=1,Value={Min=1,Max=100,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.HitChance=math.clamp(tonumber(v) or 100,1,100)
	evaluateHitChance(true)
end})
UI.ToggleSilentAimPrediction=UI.TabCombat:Toggle({Title=L("SilentAimPrediction"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SilentAimPrediction=v
end})
UI.SliderPredictionAmount=UI.TabCombat:Slider({Title=L("PredictionAmount"),Step=1,Value={Min=1,Max=40,Default=14},Callback=function(v)
	if isLoadingConfig then return end
	State.PredictionAmount=math.clamp(tonumber(v) or 14,1,40)
end})
UI.ToggleShowCircle=UI.TabCombat:Toggle({Title=L("ShowCircle"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowCircle=v
	CircleGui.Enabled=v
end})
UI.PickerCircleColor=UI.TabCombat:Colorpicker({Title=L("CircleColor"),Default=State.CircleColor,Callback=function(c)
	if isLoadingConfig then return end
	State.CircleColor=c
	updateCircleVisual()
end})
UI.SliderCircleFill=UI.TabCombat:Slider({Title=L("CircleFill"),Step=1,Value={Min=0,Max=100,Default=14},Callback=function(v)
	if isLoadingConfig then return end
	State.CircleFill=math.clamp(tonumber(v) or 14,0,100)
	updateCircleVisual()
end})
UI.SliderCircleSize=UI.TabCombat:Slider({Title=L("CircleSize"),Step=1,Value={Min=20,Max=400,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.CircleRadius=math.clamp(tonumber(v) or 100,20,400)
	updateCircleVisual()
end})
UI.ToggleNoRecoil=UI.TabCombat:Toggle({Title=L("NoRecoil"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.NoRecoil=v
end})

-- Optimization & Visual Controls
local OrigLighting={GlobalShadows=Lighting.GlobalShadows,FogEnd=Lighting.FogEnd,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,Technology=Lighting.Technology}
local DisabledPostEffects,FpsDescConn={},nil

local function optimizePart(obj)
	if obj:IsA("BasePart") then obj.CastShadow=false
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then obj.Enabled=false end
end

local function applyFpsBoost(enabled)
	State.FpsBoost=enabled
	task.spawn(function()
		pcall(function()
			if enabled then
				OrigLighting.GlobalShadows,OrigLighting.FogEnd,OrigLighting.EnvironmentDiffuseScale,OrigLighting.EnvironmentSpecularScale,OrigLighting.Technology=Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology
				Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology=false,9e9,0,0,Enum.Technology.Compatibility
				for _,v in ipairs(Lighting:GetChildren()) do
					if v:IsA("PostEffect") and v.Enabled then DisabledPostEffects[v]=true v.Enabled=false end
				end
				local terrain=workspace:FindFirstChildOfClass("Terrain")
				if terrain then terrain.WaterWaveSize,terrain.WaterWaveSpeed,terrain.WaterReflectance,terrain.WaterTransparency=0,0,0,0 end
				if not FpsDescConn then
					FpsDescConn=trackConn(workspace.DescendantAdded:Connect(function(d) if State.FpsBoost then optimizePart(d) end end))
				end
				settings().Rendering.QualityLevel=1
				local desc=workspace:GetDescendants()
				for i=1,#desc do
					if not State.FpsBoost or Unloaded then break end
					optimizePart(desc[i])
					if i%250==0 then task.wait() end
				end
			else
				Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology=OrigLighting.GlobalShadows,OrigLighting.FogEnd,OrigLighting.EnvironmentDiffuseScale,OrigLighting.EnvironmentSpecularScale,OrigLighting.Technology
				for v in pairs(DisabledPostEffects) do if v and v.Parent then v.Enabled=true end end
				table.clear(DisabledPostEffects)
			end
		end)
	end)
end

local PingLoopThread=nil
local function applyPingOptimization(enabled)
	State.PingOpt=enabled
	if PingLoopThread then pcall(task.cancel,PingLoopThread) PingLoopThread=nil end
	pcall(function() local s=settings() if s and s:FindFirstChild("Network") then s.Network.IncomingReplicationLag=0 end end)
	if enabled then
		PingLoopThread=trackThread(function()
			while State.PingOpt and not Unloaded do
				pcall(function()
					local ch=LocalPlayer.Character
					local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
					if hrp then LocalPlayer.ReplicationFocus=hrp end
					local s=settings()
					if s and s:FindFirstChild("Network") then s.Network.IncomingReplicationLag=0 end
				end)
				task.wait(1.5)
			end
		end)
	else
		pcall(function() LocalPlayer.ReplicationFocus=nil end)
	end
end

UI.ToggleEspBox=UI.TabVisuals:Toggle({Title=L("EspBox"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.EspBox=v
	updateEspBoxes()
end})
UI.PickerEspBoxColor=UI.TabVisuals:Colorpicker({Title=L("EspBoxColor"),Default=State.EspBoxColor,Callback=function(c)
	if isLoadingConfig then return end
	State.EspBoxColor=c
	updateEspBoxes()
end})
UI.ToggleShowHpEsp=UI.TabVisuals:Toggle({Title=L("ShowHpEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowHpEsp=v
	updateEspBoxes()
end})
UI.ToggleShowGunEsp=UI.TabVisuals:Toggle({Title=L("ShowGunEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowGunEsp=v
	updateEspBoxes()
end})
UI.ToggleShowDistanceEsp=UI.TabVisuals:Toggle({Title=L("ShowDistanceEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowDistanceEsp=v
	updateEspBoxes()
end})
UI.ToggleShowNicknameEsp=UI.TabVisuals:Toggle({Title=L("ShowNicknameEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowNicknameEsp=v
	updateEspBoxes()
end})
UI.ToggleShowBombEsp=UI.TabVisuals:Toggle({Title=L("ShowBombEsp"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowBombEsp=v
	updateBombEsp()
end})
UI.PickerBombEspColor=UI.TabVisuals:Colorpicker({Title=L("BombEspColor"),Default=State.BombEspColor,Callback=function(c)
	if isLoadingConfig then return end
	State.BombEspColor=c
	updateBombEsp()
end})
UI.ToggleShowDroppedGuns=UI.TabVisuals:Toggle({Title=L("ShowDroppedGuns"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowDroppedGuns=v
	updateDroppedGunsEsp()
end})
UI.PickerDroppedGunsColor=UI.TabVisuals:Colorpicker({Title=L("DroppedGunsColor"),Default=State.DroppedGunsColor,Callback=function(c)
	if isLoadingConfig then return end
	State.DroppedGunsColor=c
	updateDroppedGunsEsp()
end})
UI.ToggleInvisScope=UI.TabVisuals:Toggle({Title=L("InvisScope"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyInvisScope(v)
end})
UI.ToggleSpectatorList=UI.TabVisuals:Toggle({Title=L("SpectatorList"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SpectatorList=v
	updateSpectatorListHud()
end})
UI.ToggleBulletTracers=UI.TabVisuals:Toggle({Title=L("BulletTracers"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.BulletTracers=v
end})
UI.PickerBulletTracersColor=UI.TabVisuals:Colorpicker({Title=L("BulletTracersColor"),Default=State.BulletTracersColor,Callback=function(c)
	if isLoadingConfig then return end
	State.BulletTracersColor=c
end})
UI.ToggleLines=UI.TabVisuals:Toggle({Title=L("Lines"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Lines=v
	updatePlayerLines()
end})
UI.PickerLinesColor=UI.TabVisuals:Colorpicker({Title=L("LinesColor"),Default=State.LinesColor,Callback=function(c)
	if isLoadingConfig then return end
	State.LinesColor=c
	updatePlayerLines()
end})
UI.SliderLinesDistance=UI.TabVisuals:Slider({Title=L("LinesDistance"),Step=1,Value={Min=50,Max=200,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.LinesDistance=math.clamp(math.floor((tonumber(v) or 100)+0.5),50,200)
	updatePlayerLines()
end})
UI.ToggleRealCrosshair=UI.TabVisuals:Toggle({Title=L("ShowRealCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowRealCrosshair=v
	if not v then RealCrosshairGui.Enabled=false end
end})
UI.PickerRealCrosshairColor=UI.TabVisuals:Colorpicker({Title=L("CrosshairColor"),Default=State.CrosshairColor,Callback=function(c)
	if isLoadingConfig then return end
	State.CrosshairColor=c
	updateRealCrosshairStyle()
end})
UI.SliderCrosshairSize=UI.TabVisuals:Slider({Title=L("CrosshairSize"),Step=1,Value={Min=4,Max=40,Default=13},Callback=function(v)
	if isLoadingConfig then return end
	State.CrosshairSize=math.clamp(tonumber(v) or 13,4,40)
	updateRealCrosshairStyle()
end})
UI.SliderCrosshairSpeed=UI.TabVisuals:Slider({Title=L("CrosshairSpeed"),Step=1,Value={Min=1,Max=30,Default=8},Callback=function(v)
	if isLoadingConfig then return end
	State.CrosshairSpeed=math.clamp(tonumber(v) or 8,1,30)
end})
UI.SliderCrosshairThickness=UI.TabVisuals:Slider({Title=L("CrosshairThickness"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.CrosshairThickness=math.clamp(tonumber(v) or 3,1,10)
	updateRealCrosshairStyle()
end})
UI.SliderTimeOfDay=UI.TabVisuals:Slider({Title=L("TimeOfDay"),Step=1,Value={Min=0,Max=24,Default=State.TimeOfDay},Callback=function(v)
	if isLoadingConfig then return end
	local val=math.clamp(math.floor((tonumber(v) or 14)+0.5),0,24)
	State.TimeOfDay=val
	timeChangedByUser=true
	Lighting.ClockTime=val
end})
UI.ToggleFpsBoost=UI.TabVisuals:Toggle({Title=L("FpsBoost"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyFpsBoost(v)
end})
UI.TogglePingOpt=UI.TabVisuals:Toggle({Title=L("PingOpt"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyPingOptimization(v)
end})

-- Misc Tab
UI.ToggleSpinbot=UI.TabMisc:Toggle({Title=L("Spinbot"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Spinbot=v
end})
UI.SliderSpinSpeed=UI.TabMisc:Slider({Title=L("SpinSpeed"),Step=1,Value={Min=1,Max=200,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.SpinSpeed=tonumber(v) or 50
end})
UI.BtnInfiniteYield=UI.TabMisc:Button({
	Title=L("InfiniteYield"),
	Callback=function()
		if infiniteYieldInjected then
			pcall(function()
				WindUI:Notify({Title="Litvin",Content=L("IYOnce"),Duration=2.5})
			end)
			return
		end
		infiniteYieldInjected=true
		pcall(function()
			WindUI:Notify({Title="Litvin",Content=L("IYDone"),Duration=2.5})
		end)
		task.spawn(function()
			local src=safeHttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source",4)
			if src then
				pcall(function() loadstring(src)() end)
			end
		end)
	end
})

UI.ToggleCustomCrosshair=UI.TabMisc:Toggle({Title=L("CustomCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyCustomCrosshair(v)
end})
UI.ToggleSpinCustomCh=UI.TabMisc:Toggle({Title=L("SpinCustomCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SpinCustomCrosshair=v
	if not v then CustomChHolder.Rotation=0 end
end})
UI.PickerCustomChColor=UI.TabMisc:Colorpicker({Title=L("CustomChColor"),Default=State.CustomChColor,Callback=function(c)
	if isLoadingConfig then return end
	State.CustomChColor=c
	updateCustomCrosshairStyle()
end})
UI.SliderCustomChSize=UI.TabMisc:Slider({Title=L("CustomChSize"),Step=1,Value={Min=4,Max=40,Default=13},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChSize=math.clamp(tonumber(v) or 13,4,40)
	updateCustomCrosshairStyle()
end})
UI.SliderCustomChSpeed=UI.TabMisc:Slider({Title=L("CustomChSpeed"),Step=1,Value={Min=0,Max=30,Default=8},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChSpeed=math.clamp(tonumber(v) or 8,0,30)
end})
UI.SliderCustomChThick=UI.TabMisc:Slider({Title=L("CustomChThick"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChThick=math.clamp(tonumber(v) or 3,1,10)
	updateCustomCrosshairStyle()
end})

UI.ToggleHitsounds=nil
UI.DropSoundsType=UI.TabMisc:Dropdown({Title=L("SoundsType"),Values={"Hitsound","Deadsound"},Value="Hitsound",Callback=function(v)
	if isLoadingConfig then return end
	State.SoundsType=v
	if UI.ToggleHitsounds then pcall(function() UI.ToggleHitsounds:SetTitle(v=="Deadsound" and "Deadsounds" or "Hitsounds") end) end
end})
UI.ToggleHitsounds=UI.TabMisc:Toggle({Title="Hitsounds",Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Hitsounds=v
end})
UI.DropHitsoundType=UI.TabMisc:Dropdown({Title=L("HitsoundType"),Values={"Neverlose","Skeet","Rust"},Value="Neverlose",Callback=function(v)
	if isLoadingConfig then return end
	State.HitsoundType=v
end})
UI.SliderSoundVolume=UI.TabMisc:Slider({Title=L("SoundVolume"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.SoundVolume=math.clamp(math.floor((tonumber(v) or 3)+0.5),1,10)
end})

-- Player Tab
UI.SliderFlySpeed=UI.TabPlayer:Slider({Title=L("FlySpeed"),Step=1,Value={Min=10,Max=150,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.FlySpeed=math.clamp(math.floor((tonumber(v) or 50)+0.5),10,150)
end})
UI.ToggleFly=UI.TabPlayer:Toggle({Title=L("Fly"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyFlyState(v)
end})
UI.ToggleInfiniteJump=UI.TabPlayer:Toggle({Title=L("InfiniteJump"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.InfiniteJump=v
end})
UI.ToggleNoclip=UI.TabPlayer:Toggle({Title=L("Noclip"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyNoclipState(v)
end})
UI.ToggleAutoBhop=UI.TabPlayer:Toggle({Title=L("AutoBhop"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.AutoBhop=v
end})

-- Configs & Settings
local ConfigFolder,SelectedConfigName,InputConfigName,MemoryConfigs="Litvin_Configs","default","default",{}
local function ensureConfigFolder()
	pcall(function()
		if type(isfolder)=="function" and type(makefolder)=="function" and not isfolder(ConfigFolder) then
			makefolder(ConfigFolder)
		end
	end)
end

local function serializeColor(c) return {math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5)} end
local function deserializeColor(t,fb)
	if type(t)=="table" and #t>=3 then
		local r=tonumber(t[1]) or 255
		local g=tonumber(t[2]) or 255
		local b=tonumber(t[3]) or 255
		if r<=1 and g<=1 and b<=1 and (r>0 or g>0 or b>0) then
			return Color3.new(math.clamp(r,0,1),math.clamp(g,0,1),math.clamp(b,0,1))
		end
		return Color3.fromRGB(math.clamp(math.floor(r+0.5),0,255),math.clamp(math.floor(g+0.5),0,255),math.clamp(math.floor(b+0.5),0,255))
	end
	return fb
end

local function getSavedConfigList()
	local names,seen={},{}
	pcall(function()
		if type(listfiles)=="function" and type(isfolder)=="function" and isfolder(ConfigFolder) then
			local files=listfiles(ConfigFolder)
			if type(files)=="table" then
				for _,f in ipairs(files) do
					local b=tostring(f):match("([^/\\]+)%.json$")
					if b and not seen[b] then seen[b]=true table.insert(names,b) end
				end
			end
		end
	end)
	for k in pairs(MemoryConfigs) do if not seen[k] then seen[k]=true table.insert(names,k) end end
	if #names==0 then table.insert(names,"default") end
	return names
end

local function setUiElementValue(elem,val)
	if not elem then return end
	pcall(function()
		if type(elem.Set)=="function" then
			elem:Set(val)
		elseif type(elem.Select)=="function" then
			elem:Select(val)
		elseif type(elem.Update)=="function" then
			elem:Update(val)
		end
	end)
end

local function refreshConfigDropdown()
	if UI.DropConfigs and type(UI.DropConfigs.Refresh)=="function" then
		local prevLoading=isLoadingConfig
		isLoadingConfig=true
		pcall(function()
			local list=getSavedConfigList()
			UI.DropConfigs:Refresh(list)
			local found=false
			for _,n in ipairs(list) do if n==SelectedConfigName then found=true break end end
			if not found and list[1] then SelectedConfigName=list[1] end
		end)
		isLoadingConfig=prevLoading
	end
end

local function saveConfigByName(name)
	if not name or name=="" then name="default" end
	local payload={}
	for k,v in pairs(State) do payload[k]=(typeof(v)=="Color3") and serializeColor(v) or v end
	local okEnc,encoded=pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc then return end
	MemoryConfigs[name]=encoded
	SelectedConfigName=name
	task.spawn(function()
		ensureConfigFolder()
		pcall(function()
			if type(writefile)=="function" then writefile(ConfigFolder.."/"..name..".json",encoded) end
		end)
		refreshConfigDropdown()
	end)
end

local applyLanguageToUi

local function loadConfigByName(name)
	if isLoadingConfig or Unloaded then return end
	name=(name and name~="") and name or SelectedConfigName
	if not name or name=="" then return end
	SelectedConfigName=name
	isLoadingConfig=true
	task.spawn(function()
		if (tick()-ScriptStartTick)<0.2 then
			task.wait(0.2)
		end
		pcall(function()
			local raw=MemoryConfigs[name]
			if not raw then
				pcall(function()
					if type(readfile)=="function" and type(isfile)=="function" then
						local p=ConfigFolder.."/"..name..".json"
						if isfile(p) then raw=readfile(p) end
					end
				end)
			end
			if type(raw)~="string" or raw=="" then return end
			local ok,data=pcall(function() return HttpService:JSONDecode(raw) end)
			if not ok or type(data)~="table" then return end

			local circCol=deserializeColor(data.CircleColor,State.CircleColor)
			local espCol=deserializeColor(data.EspBoxColor,State.EspBoxColor)
			local bombCol=deserializeColor(data.BombEspColor,State.BombEspColor)
			local dropCol=deserializeColor(data.DroppedGunsColor,State.DroppedGunsColor)
			local trCol=deserializeColor(data.BulletTracersColor,State.BulletTracersColor)
			local lnCol=deserializeColor(data.LinesColor,State.LinesColor)
			local chCol=deserializeColor(data.CrosshairColor,State.CrosshairColor)
			local custChCol=deserializeColor(data.CustomChColor,State.CustomChColor)
			local thmCol=deserializeColor(data.ThemeColor,State.ThemeColor)

			State.SilentMode=(data.SilentMode=="Torso") and "Torso" or "Head"
			State.HitChance=math.clamp(tonumber(data.HitChance) or 100,1,100)
			State.SilentAimPrediction=(data.SilentAimPrediction==true)
			State.PredictionAmount=math.clamp(tonumber(data.PredictionAmount) or 14,1,40)
			State.ShowCircle=(data.ShowCircle==true)
			CircleGui.Enabled=State.ShowCircle
			State.CircleColor=circCol
			State.CircleFill=math.clamp(tonumber(data.CircleFill) or 14,0,100)
			State.CircleRadius=math.clamp(tonumber(data.CircleRadius) or 100,20,400)
			updateCircleVisual()
			State.NoRecoil=(data.NoRecoil==true)

			State.SilentAim=(data.SilentAim==true)
			if not State.SilentAim then
				CurrentTarget,CurrentTargetPart,CurrentTargetPos,CurrentTargetDist,lastRolledTarget=nil,nil,nil,0,nil
				RealCrosshairGui.Enabled=false
			end

			State.EspBoxColor=espCol
			State.ShowHpEsp=(data.ShowHpEsp==nil) and true or (data.ShowHpEsp==true)
			State.ShowGunEsp=(data.ShowGunEsp==nil) and true or (data.ShowGunEsp==true)
			State.ShowDistanceEsp=(data.ShowDistanceEsp==nil) and true or (data.ShowDistanceEsp==true)
			State.ShowNicknameEsp=(data.ShowNicknameEsp==nil) and true or (data.ShowNicknameEsp==true)
			State.EspBox=(data.EspBox==true)
			updateEspBoxes()

			State.BombEspColor=bombCol
			State.ShowBombEsp=(data.ShowBombEsp==true)
			updateBombEsp()
			State.DroppedGunsColor=dropCol
			State.ShowDroppedGuns=(data.ShowDroppedGuns==true)
			updateDroppedGunsEsp()
			applyInvisScope(data.InvisScope==true)
			State.SpectatorList=(data.SpectatorList==true)
			updateSpectatorListHud()

			State.BulletTracersColor=trCol
			State.BulletTracers=(data.BulletTracers==true)

			State.LinesColor=lnCol
			State.LinesDistance=math.clamp(math.floor((tonumber(data.LinesDistance) or 100)+0.5),50,200)
			State.Lines=(data.Lines==true)
			updatePlayerLines()

			State.CrosshairColor=chCol
			State.CrosshairSize=math.clamp(tonumber(data.CrosshairSize) or 13,4,40)
			State.CrosshairSpeed=math.clamp(tonumber(data.CrosshairSpeed) or 8,1,30)
			State.CrosshairThickness=math.clamp(tonumber(data.CrosshairThickness) or 3,1,10)
			State.ShowRealCrosshair=(data.ShowRealCrosshair==true)
			if not State.ShowRealCrosshair then RealCrosshairGui.Enabled=false end
			updateRealCrosshairStyle()

			if data.TimeOfDay~=nil then
				State.TimeOfDay=math.clamp(math.floor((tonumber(data.TimeOfDay) or State.TimeOfDay)+0.5),0,24)
				timeChangedByUser=true
				Lighting.ClockTime=State.TimeOfDay
			end

			State.SpinSpeed=math.clamp(tonumber(data.SpinSpeed) or 50,1,200)
			State.Spinbot=(data.Spinbot==true)

			State.CustomChColor=custChCol
			State.CustomChSize=math.clamp(tonumber(data.CustomChSize) or 13,4,40)
			State.CustomChSpeed=math.clamp(tonumber(data.CustomChSpeed) or 8,0,30)
			State.CustomChThick=math.clamp(tonumber(data.CustomChThick) or 3,1,10)
			State.SpinCustomCrosshair=(data.SpinCustomCrosshair==true)
			updateCustomCrosshairStyle()
			applyCustomCrosshair(data.CustomCrosshair==true)

			State.FlySpeed=math.clamp(math.floor((tonumber(data.FlySpeed) or 50)+0.5),10,150)
			State.InfiniteJump=(data.InfiniteJump==true)
			State.AutoBhop=(data.AutoBhop==true)
			applyNoclipState(data.NoclipEnabled==true)
			applyFlyState(data.FlyEnabled==true)

			State.SoundsType=(data.SoundsType=="Deadsound") and "Deadsound" or "Hitsound"
			State.Hitsounds=(data.Hitsounds==true)
			State.HitsoundType=(HitsoundIds[data.HitsoundType] and data.HitsoundType) or "Neverlose"
			State.SoundVolume=math.clamp(math.floor((tonumber(data.SoundVolume) or 3)+0.5),1,10)

			local newFB=(data.FpsBoost==true)
			if State.FpsBoost~=newFB then applyFpsBoost(newFB) end
			local newPO=(data.PingOpt==true)
			if State.PingOpt~=newPO then applyPingOptimization(newPO) end

			if type(data.Language)=="string" and Languages[data.Language] and State.Language~=data.Language then
				State.Language=data.Language
				if applyLanguageToUi then applyLanguageToUi() end
			end

			setUiElementValue(UI.ToggleSilentAim,State.SilentAim)
			setUiElementValue(UI.DropSilentMode,State.SilentMode)
			setUiElementValue(UI.SliderHitChance,State.HitChance)
			setUiElementValue(UI.ToggleSilentAimPrediction,State.SilentAimPrediction)
			setUiElementValue(UI.SliderPredictionAmount,State.PredictionAmount)
			setUiElementValue(UI.ToggleShowCircle,State.ShowCircle)
			setUiElementValue(UI.SliderCircleFill,State.CircleFill)
			setUiElementValue(UI.SliderCircleSize,State.CircleRadius)
			setUiElementValue(UI.ToggleNoRecoil,State.NoRecoil)
			task.wait()

			setUiElementValue(UI.ToggleEspBox,State.EspBox)
			setUiElementValue(UI.ToggleShowHpEsp,State.ShowHpEsp)
			setUiElementValue(UI.ToggleShowGunEsp,State.ShowGunEsp)
			setUiElementValue(UI.ToggleShowDistanceEsp,State.ShowDistanceEsp)
			setUiElementValue(UI.ToggleShowNicknameEsp,State.ShowNicknameEsp)
			setUiElementValue(UI.ToggleShowBombEsp,State.ShowBombEsp)
			setUiElementValue(UI.PickerBombEspColor,State.BombEspColor)
			setUiElementValue(UI.ToggleShowDroppedGuns,State.ShowDroppedGuns)
			setUiElementValue(UI.PickerDroppedGunsColor,State.DroppedGunsColor)
			setUiElementValue(UI.ToggleInvisScope,State.InvisScope)
			setUiElementValue(UI.ToggleSpectatorList,State.SpectatorList)
			setUiElementValue(UI.ToggleBulletTracers,State.BulletTracers)
			setUiElementValue(UI.PickerBulletTracersColor,State.BulletTracersColor)
			setUiElementValue(UI.ToggleLines,State.Lines)
			setUiElementValue(UI.SliderLinesDistance,State.LinesDistance)
			setUiElementValue(UI.SliderCrosshairSize,State.CrosshairSize)
			setUiElementValue(UI.SliderCrosshairSpeed,State.CrosshairSpeed)
			setUiElementValue(UI.SliderCrosshairThickness,State.CrosshairThickness)
			setUiElementValue(UI.ToggleRealCrosshair,State.ShowRealCrosshair)
			setUiElementValue(UI.SliderTimeOfDay,State.TimeOfDay)
			setUiElementValue(UI.ToggleFpsBoost,State.FpsBoost)
			setUiElementValue(UI.TogglePingOpt,State.PingOpt)
			task.wait()

			setUiElementValue(UI.SliderSpinSpeed,State.SpinSpeed)
			setUiElementValue(UI.ToggleSpinbot,State.Spinbot)
			setUiElementValue(UI.ToggleCustomCrosshair,State.CustomCrosshair)
			setUiElementValue(UI.ToggleSpinCustomCh,State.SpinCustomCrosshair)
			setUiElementValue(UI.SliderCustomChSize,State.CustomChSize)
			setUiElementValue(UI.SliderCustomChSpeed,State.CustomChSpeed)
			setUiElementValue(UI.SliderCustomChThick,State.CustomChThick)
			setUiElementValue(UI.DropSoundsType,State.SoundsType)
			pcall(function() UI.ToggleHitsounds:SetTitle(State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds") end)
			setUiElementValue(UI.DropHitsoundType,State.HitsoundType)
			setUiElementValue(UI.SliderSoundVolume,State.SoundVolume)
			setUiElementValue(UI.ToggleHitsounds,State.Hitsounds)
			task.wait()

			setUiElementValue(UI.SliderFlySpeed,State.FlySpeed)
			setUiElementValue(UI.ToggleFly,State.FlyEnabled)
			setUiElementValue(UI.ToggleInfiniteJump,State.InfiniteJump)
			setUiElementValue(UI.ToggleNoclip,State.NoclipEnabled)
			setUiElementValue(UI.ToggleAutoBhop,State.AutoBhop)
			task.wait()

			if not colorsEqual(State.ThemeColor,thmCol) then
				applyWindTheme(thmCol)
			end
		end)
		isLoadingConfig=false
	end)
end

local function deleteConfigByName(name)
	if not name or name=="" then return end
	MemoryConfigs[name]=nil
	pcall(function()
		if type(delfile)=="function" and type(isfile)=="function" then
			local p=ConfigFolder.."/"..name..".json"
			if isfile(p) then delfile(p) end
		end
	end)
	refreshConfigDropdown()
end

UI.DropLanguage=UI.TabSettings:Dropdown({Title=L("LangTitle"),Values={"Русский","English","العربية","中文","한국어"},Value="Русский",Callback=function(v)
	if not isLoadingConfig and Languages[v] then State.Language=v if applyLanguageToUi then applyLanguageToUi() end end
end})
UI.PickerThemeColor=UI.TabSettings:Colorpicker({Title=L("ThemeColor"),Default=State.ThemeColor,Callback=function(c) if not isLoadingConfig then applyWindTheme(c) end end})
UI.InputCfg=UI.TabSettings:Input({Title=L("ConfigName"),Placeholder="default",Callback=function(txt) if txt and txt~="" then InputConfigName=txt end end})
UI.DropConfigs=UI.TabSettings:Dropdown({Title=L("SelectConfig"),Values=getSavedConfigList(),Value=getSavedConfigList()[1] or "default",Callback=function(v) SelectedConfigName=v end})
UI.BtnSaveCfg=UI.TabSettings:Button({Title=L("SaveCfg"),Callback=function() saveConfigByName(InputConfigName) end})
UI.BtnLoadCfg=UI.TabSettings:Button({Title=L("LoadCfg"),Callback=function() loadConfigByName(SelectedConfigName) end})
UI.BtnDeleteCfg=UI.TabSettings:Button({Title=L("DeleteCfg"),Callback=function() deleteConfigByName(SelectedConfigName) end})
UI.BtnBan=UI.TabSettings:Button({Title=L("BanBtn"),Callback=function()
	triggerUnbypassedWeaponsNoRecoil()
	pcall(function()
		WindUI:Notify({Title="Litvin",Content="No Recoil (Weapons) Activated",Duration=2.5})
	end)
end})

local function unloadScript()
	if Unloaded then return end
	Unloaded=true
	State.SilentAim,State.SilentAimPrediction,State.ShowCircle,State.EspBox,State.ShowBombEsp,State.ShowDroppedGuns,State.InvisScope,State.SpectatorList,State.BulletTracers,State.Lines,State.ShowRealCrosshair,State.Spinbot,State.NoRecoil,State.Hitsounds,State.CustomCrosshair,State.SpinCustomCrosshair,State.FlyEnabled,State.InfiniteJump,State.NoclipEnabled,State.AutoBhop=false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false
	for _,c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	table.clear(Connections)
	for _,cn in ipairs(LocalToolConns) do pcall(function() cn:Disconnect() end) end
	table.clear(LocalToolConns)
	for plr in pairs(PlayerConns) do clearPlayerConns(plr) end
	for _,t in ipairs(Threads) do pcall(task.cancel,t) end
	table.clear(Threads)
	for _,plr in ipairs(Players:GetPlayers()) do
		removeEspBoxForPlayer(plr)
		removeLineForPlayer(plr)
	end
	clearDroppedGunHighlights()
	restoreNoclipParts()
	applyInvisScope(false)
	setGameCrosshairHidden(false)
	for obj,origVal in pairs(OrigWeaponVals) do
		pcall(function() if obj and obj.Parent then obj.Value=origVal end end)
	end
	table.clear(OrigWeaponVals)
	pcall(function()
		local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand=false
		end
	end)
	if State.FpsBoost then applyFpsBoost(false) end
	if State.PingOpt then applyPingOptimization(false) end
	if timeChangedByUser then pcall(function() Lighting.ClockTime=InitialClockTime end) end
	pcall(function() if TracerFolder and TracerFolder.Parent then TracerFolder:Destroy() end end)
	for _,g in ipairs({CircleGui,EspBoxGui,BombEspGui,ScopeReticleGui,SpectatorGui,LinesGui,RealCrosshairGui,CustomCrosshairGui}) do pcall(function() if g and g.Parent then g:Destroy() end end) end
	pcall(function() Window:Destroy() end)
end

UI.BtnUnload=UI.TabSettings:Button({Title=L("Unload"),Callback=unloadScript})

applyLanguageToUi=function()
	updateMainParagraphs()
	pcall(function() UI.TabMain:SetTitle(L("Main")) end)
	pcall(function() UI.TabCombat:SetTitle(L("Combat")) end)
	pcall(function() UI.TabVisuals:SetTitle(L("Visuals")) end)
	pcall(function() UI.TabMisc:SetTitle(L("Misc")) end)
	pcall(function() UI.TabPlayer:SetTitle(L("Player")) end)
	pcall(function() UI.TabSettings:SetTitle(L("Settings")) end)
	pcall(function() UI.ToggleSilentAim:SetTitle(L("SilentAim")) end)
	pcall(function() UI.DropSilentMode:SetTitle(L("SilentMode")) end)
	pcall(function() UI.SliderHitChance:SetTitle(L("HitChance")) end)
	pcall(function() UI.ToggleSilentAimPrediction:SetTitle(L("SilentAimPrediction")) end)
	pcall(function() UI.SliderPredictionAmount:SetTitle(L("PredictionAmount")) end)
	pcall(function() UI.ToggleShowCircle:SetTitle(L("ShowCircle")) end)
	pcall(function() UI.PickerCircleColor:SetTitle(L("CircleColor")) end)
	pcall(function() UI.SliderCircleFill:SetTitle(L("CircleFill")) end)
	pcall(function() UI.SliderCircleSize:SetTitle(L("CircleSize")) end)
	pcall(function() UI.ToggleNoRecoil:SetTitle(L("NoRecoil")) end)
	pcall(function() UI.ToggleEspBox:SetTitle(L("EspBox")) end)
	pcall(function() UI.PickerEspBoxColor:SetTitle(L("EspBoxColor")) end)
	pcall(function() UI.ToggleShowHpEsp:SetTitle(L("ShowHpEsp")) end)
	pcall(function() UI.ToggleShowGunEsp:SetTitle(L("ShowGunEsp")) end)
	pcall(function() UI.ToggleShowDistanceEsp:SetTitle(L("ShowDistanceEsp")) end)
	pcall(function() UI.ToggleShowNicknameEsp:SetTitle(L("ShowNicknameEsp")) end)
	pcall(function() UI.ToggleShowBombEsp:SetTitle(L("ShowBombEsp")) end)
	pcall(function() UI.PickerBombEspColor:SetTitle(L("BombEspColor")) end)
	pcall(function() UI.ToggleShowDroppedGuns:SetTitle(L("ShowDroppedGuns")) end)
	pcall(function() UI.PickerDroppedGunsColor:SetTitle(L("DroppedGunsColor")) end)
	pcall(function() UI.ToggleInvisScope:SetTitle(L("InvisScope")) end)
	pcall(function() UI.ToggleSpectatorList:SetTitle(L("SpectatorList")) end)
	pcall(function() UI.ToggleBulletTracers:SetTitle(L("BulletTracers")) end)
	pcall(function() UI.PickerBulletTracersColor:SetTitle(L("BulletTracersColor")) end)
	pcall(function() UI.ToggleLines:SetTitle(L("Lines")) end)
	pcall(function() UI.PickerLinesColor:SetTitle(L("LinesColor")) end)
	pcall(function() UI.SliderLinesDistance:SetTitle(L("LinesDistance")) end)
	pcall(function() UI.ToggleRealCrosshair:SetTitle(L("ShowRealCrosshair")) end)
	pcall(function() UI.PickerRealCrosshairColor:SetTitle(L("CrosshairColor")) end)
	pcall(function() UI.SliderCrosshairSize:SetTitle(L("CrosshairSize")) end)
	pcall(function() UI.SliderCrosshairSpeed:SetTitle(L("CrosshairSpeed")) end)
	pcall(function() UI.SliderCrosshairThickness:SetTitle(L("CrosshairThickness")) end)
	pcall(function() UI.SliderTimeOfDay:SetTitle(L("TimeOfDay")) end)
	pcall(function() UI.ToggleFpsBoost:SetTitle(L("FpsBoost")) end)
	pcall(function() UI.TogglePingOpt:SetTitle(L("PingOpt")) end)
	pcall(function() UI.ToggleSpinbot:SetTitle(L("Spinbot")) end)
	pcall(function() UI.SliderSpinSpeed:SetTitle(L("SpinSpeed")) end)
	pcall(function() UI.BtnInfiniteYield:SetTitle(L("InfiniteYield")) end)
	pcall(function() UI.ToggleCustomCrosshair:SetTitle(L("CustomCrosshair")) end)
	pcall(function() UI.ToggleSpinCustomCh:SetTitle(L("SpinCustomCrosshair")) end)
	pcall(function() UI.PickerCustomChColor:SetTitle(L("CustomChColor")) end)
	pcall(function() UI.SliderCustomChSize:SetTitle(L("CustomChSize")) end)
	pcall(function() UI.SliderCustomChSpeed:SetTitle(L("CustomChSpeed")) end)
	pcall(function() UI.SliderCustomChThick:SetTitle(L("CustomChThick")) end)
	pcall(function() UI.SliderFlySpeed:SetTitle(L("FlySpeed")) end)
	pcall(function() UI.ToggleFly:SetTitle(L("Fly")) end)
	pcall(function() UI.ToggleInfiniteJump:SetTitle(L("InfiniteJump")) end)
	pcall(function() UI.ToggleNoclip:SetTitle(L("Noclip")) end)
	pcall(function() UI.ToggleAutoBhop:SetTitle(L("AutoBhop")) end)
	pcall(function() UI.DropSoundsType:SetTitle(L("SoundsType")) end)
	pcall(function() UI.ToggleHitsounds:SetTitle(State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds") end)
	pcall(function() UI.DropHitsoundType:SetTitle(L("HitsoundType")) end)
	pcall(function() UI.SliderSoundVolume:SetTitle(L("SoundVolume")) end)
	pcall(function() UI.DropLanguage:SetTitle(L("LangTitle")) end)
	pcall(function() UI.PickerThemeColor:SetTitle(L("ThemeColor")) end)
	pcall(function() UI.InputCfg:SetTitle(L("ConfigName")) end)
	pcall(function() UI.DropConfigs:SetTitle(L("SelectConfig")) end)
	pcall(function() UI.BtnSaveCfg:SetTitle(L("SaveCfg")) end)
	pcall(function() UI.BtnLoadCfg:SetTitle(L("LoadCfg")) end)
	pcall(function() UI.BtnDeleteCfg:SetTitle(L("DeleteCfg")) end)
	pcall(function() UI.BtnBan:SetTitle(L("BanBtn")) end)
	pcall(function() UI.BtnUnload:SetTitle(L("Unload")) end)
end

trackConn(Players.PlayerRemoving:Connect(function(plr)
	clearPlayerConns(plr)
	removeEspBoxForPlayer(plr)
	removeLineForPlayer(plr)
	lastDamagedByMe[plr]=nil
	if CurrentTarget==plr then CurrentTarget,CurrentTargetPart,CurrentTargetPos,CurrentTargetDist=nil,nil,nil,0 end
end))

local lastCamLook,crosshairAngle,customChAngle,lastSpecScanClock=nil,0,0,0
trackConn(RunService.RenderStepped:Connect(function(rawDt)
	if Unloaded then return end
	local dt=math.min(rawDt,0.05)

	frameCounter=frameCounter+1
	local now=tick()
	if (now-lastFpsClock)>=0.5 then
		currentFps=math.floor(frameCounter/(now-lastFpsClock)+0.5)
		frameCounter=0
		lastFpsClock=now
	end

	local cam=workspace.CurrentCamera

	-- Smooth RAC-safe Silent Aim
	if State.SilentAim and cam then
		local plr,tp,tpart,dist=getClosestPlayer()
		CurrentTarget,CurrentTargetPart,CurrentTargetPos,CurrentTargetDist=plr,tpart,tp,dist or 0
		if plr then
			if plr~=lastRolledTarget then lastRolledTarget=plr evaluateHitChance(true) end
			if tp and evaluateHitChance(false) then
				local goalCf=CFrame.new(cam.CFrame.Position,tp)
				cam.CFrame=cam.CFrame:Lerp(goalCf,0.45)
			end
		else
			lastRolledTarget=nil
		end
	else
		CurrentTarget,CurrentTargetPart,CurrentTargetPos,CurrentTargetDist,lastRolledTarget=nil,nil,nil,0,nil
	end

	-- RAC-Safe Camera Recoil Damping
	if State.NoRecoil and cam and isFiringInput then
		local curLook=cam.CFrame.LookVector
		if lastCamLook and not State.SilentAim then
			local mouseDelta=UserInputService:GetMouseDelta()
			local dy=curLook.Y-lastCamLook.Y
			if dy>0.003 and dy<0.22 and mouseDelta.Y>-1.5 then
				local flatYaw=Vector3.new(curLook.X,0,curLook.Z)
				if flatYaw.Magnitude>0.001 then
					local clampedY=math.clamp(lastCamLook.Y,-0.98,0.98)
					local horizScale=math.sqrt(math.max(0,1-(clampedY*clampedY)))
					local restoredLook=(flatYaw.Unit*horizScale+Vector3.new(0,clampedY,0)).Unit
					cam.CFrame=cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position,cam.CFrame.Position+restoredLook),0.6)
				end
			end
		end
		lastCamLook=cam.CFrame.LookVector
	else
		lastCamLook=cam and cam.CFrame.LookVector or nil
	end

	-- Custom Crosshair (active both when alive and when spectating teammates)
	if State.CustomCrosshair then
		CustomCrosshairGui.Enabled=true
		if State.SpinCustomCrosshair and State.CustomChSpeed>0 then
			customChAngle=(customChAngle+(dt*State.CustomChSpeed*45))%360
			CustomChHolder.Rotation=customChAngle
		else
			customChAngle=0
			CustomChHolder.Rotation=0
		end
	else
		CustomCrosshairGui.Enabled=false
		customChAngle=0
		CustomChHolder.Rotation=0
	end

	if State.ShowRealCrosshair and State.SilentAim and CurrentTargetPart and CurrentTargetPart.Parent and cam then
		local targetWorldPos=CurrentTargetPos or CurrentTargetPart.Position
		local sp,on=cam:WorldToViewportPoint(targetWorldPos)
		if on and sp.Z>0.1 then
			crosshairAngle=(crosshairAngle+(dt*State.CrosshairSpeed*45))%360
			RealCrosshairHolder.Position=UDim2.fromOffset(sp.X,sp.Y)
			RealCrosshairHolder.Rotation=crosshairAngle
			RealCrosshairGui.Enabled=true
		else
			RealCrosshairGui.Enabled=false
		end
	else
		RealCrosshairGui.Enabled=false
	end

	updateEspBoxes()
	updateBombEsp()
	updatePlayerLines()

	if (now-lastSpecScanClock)>=0.25 then
		lastSpecScanClock=now
		updateSpectatorListHud()
		updateDroppedGunsEsp()
		if State.InvisScope then
			applyInvisScope(true)
		end
		if State.CustomCrosshair then
			setGameCrosshairHidden(true)
		end
	end
end))

trackConn(RunService.Heartbeat:Connect(function(rawDt)
	if Unloaded then return end
	local dt=math.min(rawDt,0.05)

	if timeChangedByUser and Lighting.ClockTime~=State.TimeOfDay then
		Lighting.ClockTime=State.TimeOfDay
	end

	local ch=LocalPlayer.Character
	if not ch then return end
	local hrp=ch:FindFirstChild("HumanoidRootPart")
	local hum=ch:FindFirstChildOfClass("Humanoid")

	-- Auto Bhop
	if State.AutoBhop and hum and hum.Health>0 then
		if (UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump) and hum.FloorMaterial~=Enum.Material.Air then
			hum.Jump=true
		end
	end

	if State.FlyEnabled and hrp and hum and hum.Health>0 then
		wasFlyingActive=true
		local cam=workspace.CurrentCamera
		local moveDir=hum.MoveDirection
		local vel=Vector3.zero
		if cam and moveDir.Magnitude>0.01 then
			local camLook=cam.CFrame.LookVector
			local camRight=cam.CFrame.RightVector
			local flatLook=Vector3.new(camLook.X,0,camLook.Z)
			if flatLook.Magnitude>0.001 then flatLook=flatLook.Unit else flatLook=Vector3.zero end
			local flatRight=Vector3.new(camRight.X,0,camRight.Z)
			if flatRight.Magnitude>0.001 then flatRight=flatRight.Unit else flatRight=Vector3.zero end
			local forwardAmt=moveDir:Dot(flatLook)
			local rightAmt=moveDir:Dot(flatRight)
			local desired=(camLook*forwardAmt+flatRight*rightAmt)
			if desired.Magnitude>0.001 then
				vel=vel+desired.Unit*math.min(desired.Magnitude,1)*State.FlySpeed
			end
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
			vel=vel+Vector3.new(0,State.FlySpeed,0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
			vel=vel-Vector3.new(0,State.FlySpeed,0)
		end
		pcall(function()
			hum.PlatformStand=true
			hrp.AssemblyLinearVelocity=Vector3.zero
			hrp.AssemblyAngularVelocity=Vector3.zero
			hrp.CFrame=hrp.CFrame+(vel*dt)
		end)
	elseif wasFlyingActive then
		wasFlyingActive=false
		pcall(function()
			if hrp then
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
			end
			if hum then
				hum.PlatformStand=false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end

	if State.Spinbot and hrp and hum and hum.Health>0 then
		hrp.CFrame=hrp.CFrame*CFrame.Angles(0,math.rad(State.SpinSpeed),0)
	end
end))
