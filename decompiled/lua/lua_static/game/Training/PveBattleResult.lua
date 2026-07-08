
local PveBattleResult = class("PveBattleResult", 
	function() 
		return PopupBaseView:create() 
	end
)

PveBattleResult.__index = PveBattleResult


function PveBattleResult:create(data,win,param)
	MyPrint("-------call PveBattleResult:create -----")
	local view = PveBattleResult.new()
	if view:initBase(data,win,param) == true then
		return view
	end
	return nil
end

function PveBattleResult:initBase(data,win,param)
    if self:init(true, 0) == false then
        return false    
    end
    --dump(param,"PveBattleResult data  param")
    self.m_data = data or {}
    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/HeroPveResultView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveBattleResult loadccb error")
        return false
    end
    MyPrint("PveBattleResult:initBase")
    self:addChild(nodeccb)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self:registerScriptHandler(onNodeEvent)

    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end
    --self.m_winDesLabel:setString(getLang("4502020"))
    CCCommonUtilsForLua:setButtonTitle(self.m_okButton, getLang("5000168")) 
    CCCommonUtilsForLua:setButtonTitle(self.m_goOutButton, getLang("4502006"))
    --Dprint("@@ PveBattleResult", win)
    if win then
        self.m_winNode:setVisible(true)
        self.m_lostNode:setVisible(false)
    else
        self.m_winNode:setVisible(false)
        self.m_lostNode:setVisible(true)
    end
    self:setInfo()

    self.heroId = param
    return true
end

function PveBattleResult:onEnter( ... )
end

function PveBattleResult:onExit( ... )
end


function PveBattleResult:setInfo( )
    self.m_lostDesLabel1:setString(getLang("4502021")) -- 4502021=如何变强
    self.m_lostIconLabel1:setString(getLang("4502022")) -- 4502022=英雄招募
    self.m_lostIconLabel2:setString(getLang("4502023")) -- 4502023=英雄升级
    self.m_lostIconLabel3:setString(getLang("4502024")) -- 4502024=提升英雄星级
    self.m_lostDesLabel2:setString(getLang("4502025")) -- 4502025=快速成长

    local icon1 = CCLoadSprite:call("createSprite", "quest_wb_army.png")
    local icon2 = CCLoadSprite:call("createSprite", "quest_wb_battle.png")
    local icon3 = CCLoadSprite:call("createSprite", "quest_wb_score.png")
    self.m_lostIconNode1:addChild(icon1)
    self.m_lostIconNode2:addChild(icon2)
    self.m_lostIconNode3:addChild(icon3)
    icon1:setScale(0.8)
    icon2:setScale(0.8)
    icon3:setScale(0.8)
end

function PveBattleResult:onLostButton1Click( ... )--英雄招募
    local view = Drequire("game.hero.LuckDraw.HeroLuckDrawView").create()
    PopupViewController:addPopupInView(view)
    PopupViewController:call("removePopupView",self)
end


function PveBattleResult:onLostButton2Click( ... )--英雄升级
    local heroId = self:getCurrentHeroNotMax(self.heroId)
    local PveController = require("game.Training.PveController")
    local data =  
    { 
        [1]  =  heroId
    }
    local lua_path = "game.hero.NewUI_v2.HeroMainView"
    local view = Drequire(lua_path):create(heroId, data, false)
    PopupViewController:addPopupInView(view)
    PopupViewController:call("removePopupView",self)
end

function PveBattleResult:onLostButton3Click( ... )--英雄升星

   local view = myRequire("game.hero.NewUI.HeroStarUpView").create(self.heroId)
    PopupViewController:call("addPopupInView", view)
    PopupViewController:call("removePopupView",self)
end

function PveBattleResult:getCurrentHeroNotMax( heroId )
  local heroInfo = HeroManager.getHeroInfoById(heroId)
    if nil == heroInfo then
        return heroId
    end
    local nowLevel = heroInfo:getLevel()
    local maxLevel = heroInfo:getMaxLevel()
    if nowLevel < maxLevel then 
        return heroId
    end
    local PveController = require("game.Training.PveController")
    local data =  PveDataController:getInstance():getHeroIdBy(-1)
    for k,v in pairs (data) do 
        local heroInfo = HeroManager.getHeroInfoById(v)
        if nil ~= heroInfo then
            local nowLevel = heroInfo:getLevel()
            local maxLevel = heroInfo:getMaxLevel()
            if nowLevel < maxLevel then 
                return v
            end
        end
    end
    return heroId
end


function PveBattleResult:onOkButtonClick( ... )
    CCSafeNotificationCenter:postNotification("MsgRiseStarAniInBattle")
    -- PopupViewController:call("goBackPopupView")
    if self.m_data ~= nil then 
        local ret = luaToArray(self.m_data)
        PortActController:call("flyReward", ret, true)
    end
     PopupViewController:call("removePopupView",self)
end

function PveBattleResult:onGoOutButtonClick( ... )
    PopupViewController:call("removePopupView",self)
    PopupViewController:call("goBackPopupView")
end

return PveBattleResult