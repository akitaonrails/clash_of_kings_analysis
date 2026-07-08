--[[
    GuideEternalNightNpcTile
    永夜城前置龙 
]]

GuideEternalNightNpcTile = class('GuideEternalNightNpcTile', function()
    return NewBaseTileLuaInfo:call("create")
end)

function GuideEternalNightNpcTile:create(cityIndex)
    local view = GuideEternalNightNpcTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end

function GuideEternalNightNpcTile:initView(cityIndex)
    self.cityIndex = cityIndex
    self.cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", self.cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self = tolua.cast(self, "cc.Node")
    self:registerScriptHandler(onNodeEvent)
    self = tolua.cast(self, "NewBaseTileLuaInfo")

    self:call("setTitlePointPosition", cc.p(0, -150))
    self:setPositionY(60)
    self:initButton()

    self:call("addToParent")
    return true
end

function GuideEternalNightNpcTile:initButton()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    self:call("setButtonCount", 2)

    local index = 2
    self:call("setButtonName", index, getLang("103600")) -- 103600=攻击
    self:call("setButtonState", index, TileButtonState.ButtonMarch)
    local function callback()
        self:clickEternalNightNpc()
    end
    self:call("setButtonCallback", index, cc.CallFunc:create(callback))

    index = 3
    self:call("setButtonName", index, getLang("108100")) -- 108100=排行榜
    self:call("setButtonState", index, TileButtonState.ButtonBossRank)
    local function callback()
        self:clickRankView()
    end
    self:call("setButtonCallback", index, cc.CallFunc:create(callback))
end

function GuideEternalNightNpcTile:clickEternalNightNpc()
    self:closeTile()
    WorldController:call("openMarchDeploy", self.cityIndex, 0, 0, MarchMethodType.ANNUA_SEVEN_NAP_MARCH)
end

function GuideEternalNightNpcTile:clickRankView()
    self:closeTile()
    local view = Drequire('game.guide.GuideEternalNightNpcRank'):create()
    PopupViewController:addPopupInView(view)
end

function GuideEternalNightNpcTile:onEnter()

end

function GuideEternalNightNpcTile:onExit()

end

function GuideEternalNightNpcTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
