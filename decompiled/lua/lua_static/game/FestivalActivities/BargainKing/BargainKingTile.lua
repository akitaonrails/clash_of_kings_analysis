--[[
    BargainKingTile
    砍价王-地图环形菜单
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")

BargainKingTile = class('BargainKingTile', function()
    return NewBaseTileLuaInfo:call("create")
end)

BargainKingTile.__index = BargainKingTile

function BargainKingTile:create(cityIndex)
    local view = BargainKingTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end

function BargainKingTile:initView(cityIndex)
    if not CCCommonUtilsForLua:isFunOpenByKey("bargain_king") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313")) --146313=功能暂未开放，敬请期待！
        return false
    end

    -- BargainKingController.getInstance():sendGetInfoCmd(cityIndex)

    self.cityIndex = cityIndex
    self.cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", self.cityInfo)

    if self.cityInfo then
        local dataMap = self.cityInfo:call("getLuaMap")
        local selfUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
        if dataMap and dataMap.uid ~= selfUid then
            local view = Drequire("game.FestivalActivities.BargainKing.BargainKingOtherView"):create(dataMap.uid)
            PopupViewController:addPopupView(view)
            return false
        end
    end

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

    self:initButton()

    self:call("addToParent")
    return true
end

function BargainKingTile:initButton()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap == nil then
       return nil
    end

    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("BargainKingTile:refreshView playerInfo is nil")
        return
    end

    local uuid = dataMap.uid
    if uuid == self.m_playerInfo:getProperty("uid") then
        self:call("setButtonCount", 3)

        local index = 2
        self:call("setButtonName", index, getLang("102271")) --102271=详情
        self:call("setButtonState", index, TileButtonState.ButtonInformation)
        local function callback2()
            self:clickInformation()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback2))

        index = 3
        self:call("setButtonName", index, getLang("139082")) --移动
        self:call("setButtonState", index, TileButtonState.ButtonRally)
        local function callback1()
            self:clickMove()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback1))
    end
end

function BargainKingTile:parseData(param_dict)
    self.m_bargainKingInfo = BargainKingController.getInstance():getBargainKingInfo()
    if self.m_bargainKingInfo == nil then
        return
    end
end

function BargainKingTile:refreshView(param_dict)

end

function BargainKingTile:clickMove()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        LuaWorldController:setPlaceData(
            {
                type = 8
            }
        )
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
end

function BargainKingTile:clickInformation()
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == -1 then
        local fesId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
        require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(fesId, "57619")
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
end

function BargainKingTile:onEnter()
    -- registerScriptObserver(self, self.refreshView, "BargainKing.refreshView")
end

function BargainKingTile:onExit()
    -- unregisterScriptObserver(self, "BargainKing.refreshView")
end

function BargainKingTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
