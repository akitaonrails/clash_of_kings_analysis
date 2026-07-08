-- 英雄觉醒试炼建筑弹出圈
HeroAwakenTrialPopView = class("HeroAwakenTrialPopView",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function HeroAwakenTrialPopView.create( index )
    local ret = HeroAwakenTrialPopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function HeroAwakenTrialPopView:initView( index )
    self.hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo

    local luaMap = cityInfo:call("getLuaMap")
    self.m_luaMap = luaMap
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

function HeroAwakenTrialPopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function HeroAwakenTrialPopView:onEnter()
    
end

function HeroAwakenTrialPopView:onExit()
    
end

function HeroAwakenTrialPopView:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self.inSelfServer = WorldController:call("isInSelfServer", self.m_cityInfo:getProperty("tileServerId"))
    if self.inSelfServer == false then
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
        return 
    end

    self:call("setButtonCount", 2)
    setCallBack(getLang("683510"), 2, self.information, TileButtonState.ButtonInformation)
    setCallBack(getLang("683511"), 3, self.trial, TileButtonState.ButtonHeroAwakenTrial)
end

function HeroAwakenTrialPopView:trial()
    self.hatCtrl:openMainView()
    self:closeTile()
end

function HeroAwakenTrialPopView:information()
    local params = {}
	params.title = getLang("683512")
    params.info = getLang("683513") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function HeroAwakenTrialPopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function HeroAwakenTrialPopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

