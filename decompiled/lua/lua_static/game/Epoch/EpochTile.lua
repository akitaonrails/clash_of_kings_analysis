--[[
    EpochTile
    世界地图-纪元建筑
]]

EpochTile = class('EpochTile', function()
    return NewBaseTileLuaInfo:call("create")
end)

function EpochTile:create(cityIndex)
    local view = EpochTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end

function EpochTile:initView(cityIndex)
    if not CCCommonUtilsForLua:isFunOpenByKey("granary_open") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313")) --146313=功能暂未开放，敬请期待！
        return false
    end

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

    self.m_leftResLabel = cc.Label:create()
    self.m_leftResLabel:setSystemFontSize(20)
    self.m_leftResLabel:setPositionY(-125)
    self:call("addNewNodeToRootNode", self.m_leftResLabel)

    self:initButton()

    self:call("addToParent")
    return true
end

function EpochTile:initButton()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    self:call("setButtonCount", 3)

    local index = 1
    self:call("setButtonName", index, getLang("6910007")) -- 6910007=记录
    self:call("setButtonState", index, TileButtonState.ButtonGranaryRecord)
    local function callback()
        self:onOpenEpochInfo()
    end
    self:call("setButtonCallback", index, cc.CallFunc:create(callback))
end

function EpochTile:onOpenEpochInfo()
    self:closeTile()

    local view = Drequire("game.Epoch.EpochInfoView"):create()
    PopupViewController:addPopupInView(view)
end

function EpochTile:onEnter()

end

function EpochTile:onExit()

end

function EpochTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
