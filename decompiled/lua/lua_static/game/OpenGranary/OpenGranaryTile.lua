--[[
    OpenGranaryTile
    开仓放粮-地图环形菜单
]]

local GranaryOwnerType = {
    SELF_ALLIANCE = 0,
    OTHER_ALLIANCE = 1,
}

local OpenGranaryController = require("game.OpenGranary.OpenGranaryController")

OpenGranaryTile = class('OpenGranaryTile', function()
    return NewBaseTileLuaInfo:call("create")
end)

OpenGranaryTile.__index = OpenGranaryTile

function OpenGranaryTile:create(cityIndex)
    local view = OpenGranaryTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end

function OpenGranaryTile:initView(cityIndex)
    if not CCCommonUtilsForLua:isFunOpenByKey("granary_open") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313")) --146313=功能暂未开放，敬请期待！
        return false
    end

    OpenGranaryController.getInstance():sendGetInfoCmd(cityIndex)

    self.cityIndex = cityIndex
    self.cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", self.cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    local function onNodeEvent(event)
        MyPrint("OpenGranaryTile:onNodeEvent event is " .. tostring(event))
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

    -- 进度条
    self.m_progress_root = cc.Node:create()
    self.m_progress_root:setPosition(cc.p(30, -90))
    self:call("addNewNodeToRootNode", self.m_progress_root)

    local progress_bg = CCLoadSprite:createSprite("PRO_diban03.png")
    progress_bg:setSpriteWrapType(2) -- SpriteWrapType_stretch
    progress_bg:setWrappingRect(cc.rect(0, 0, 140, 20))
    self.m_progress_root:addChild(progress_bg)

    self.m_progress = cc.ProgressTimer:create(CCLoadSprite:createSprite("PRO_lanse.png"))
    self.m_progress:setType(1)  -- cocos2d::ProgressTimer::Type::BAR
    self.m_progress:setBarChangeRate(cc.p(1, 0))
    self.m_progress:setMidpoint(cc.p(0, 0))
    self.m_progress:setPercentage(100)
    self.m_progress:setStretchEnable(true)
    self.m_progress:setStretchSize(CCSize(140, 18))
    self.m_progress_root:addChild(self.m_progress)

    self.m_timeLabel = cc.Label:create()
    self.m_progress_root:addChild(self.m_timeLabel)
    -- self.m_timeLabel:setColor(cc.c3b(147, 122, 92))
    self.m_timeLabel:setSystemFontSize(18)
    self.m_timeLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.m_timeLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

    self.m_timeTitleLabel = cc.Label:create()
    self.m_progress_root:addChild(self.m_timeTitleLabel)
    self.m_timeTitleLabel:setSystemFontSize(18)
    self.m_timeTitleLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
    self.m_timeTitleLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self.m_timeTitleLabel:setAnchorPoint(cc.p(1, 0.5))
    self.m_timeTitleLabel:setPositionX(-80)
    self.m_timeTitleLabel:setString(getLang("6910008")) -- 6910008=消失时间

    self.m_progress_root:setVisible(false)

    self:initButton()

    self:call("addToParent")
    return true
end

function OpenGranaryTile:initButton()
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
        MyPrint("OpenGranaryTile:refreshView playerInfo is nil")
        return
    end

    local allianceId =  dataMap.allianceId
    if allianceId == self.m_playerInfo:call("getAllianceId") then
        self.m_alliance_type = GranaryOwnerType.SELF_ALLIANCE

        self:call("setButtonCount", 3)

        local index = 1
        self:call("setButtonName", index, getLang("6910007")) -- 6910007=记录
        self:call("setButtonState", index, TileButtonState.ButtonGranaryRecord)
        local function callback()
            self:clickRecord()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))

        index = 2
        self:call("setButtonName", index, getLang("6910009")) -- 6910009=说明
        self:call("setButtonState", index, TileButtonState.ButtonInformation)
        local function callback2()
            self:clickInformation()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback2))

        index = 3
        self:call("setButtonName", index, getLang("6910005")) -- 6910005=搬运
        self:call("setButtonState", index, TileButtonState.ButtonOccupy)
        local function callback3()
            self:clickMarch()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback3))

    else
        self.m_alliance_type = GranaryOwnerType.OTHER_ALLIANCE

        self:call("setButtonCount", 3)

        local index = 1
        self:call("setButtonName", index, getLang("6910007")) -- 6910007=记录
        self:call("setButtonState", index, TileButtonState.ButtonGranaryRecord)
        local function callback()
            self:clickRecord()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))

        index = 2
        self:call("setButtonName", index, getLang("6910009")) -- 6910009=说明
        self:call("setButtonState", index, TileButtonState.ButtonInformation)
        local function callback2()
            self:clickInformation()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback2))

        index = 3
        self:call("setButtonName", index, getLang("6910006")) -- 6910006=掠夺
        self:call("setButtonState", index, TileButtonState.ButtonOccupy)
        local function callback3()
            self:clickMarch()
        end
        self:call("setButtonCallback", index, cc.CallFunc:create(callback3))
    end
end

function OpenGranaryTile:parseData(param_dict)
    self.m_granary_info = OpenGranaryController.getInstance():getGranaryInfo(self.cityIndex)
    if self.m_granary_info == nil then
        return
    end
end

function OpenGranaryTile:refreshView(param_dict)
    self:parseData(param_dict)
    local left_rate = 100 - self.m_granary_info.all_collect*100
    self.m_leftResLabel:setString(string.join("", getLang("6910004"), ": ", left_rate, "%")) -- 6910004=剩余资源
    self:resetScheduler()
end

function OpenGranaryTile:refreshTime(dt)
    if self.m_granary_info then
        local left_time = self.m_granary_info.endTime - getTimeStamp()
        if left_time >= 0 then
            self.m_timeLabel:setString(format_time(left_time))
            self.m_progress:setPercentage(left_time/self.m_granary_info.duringTime*100)
            self.m_progress_root:setVisible(true)
        else
            self.m_progress_root:setVisible(false)
            self:removeScheduler()
        end
    else
        self.m_progress_root:setVisible(false)
        self:removeScheduler()
    end
end

function OpenGranaryTile:clickInformation()
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == -1 then
        local view = Drequire("game.OpenGranary.OpenGranaryIntroView"):create(self.cityIndex)
        if view then
            PopupViewController:addPopupView(view)
        end
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
end

function OpenGranaryTile:clickRecord()
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == -1 then
        local view = Drequire("game.OpenGranary.OpenGranaryHistoryView"):create(self.cityIndex)
        if view then
            PopupViewController:addPopupView(view)
        end
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
end

function OpenGranaryTile:clickMarch()
    if self.m_granary_info == nil or self.m_granary_info.endTime < getTimeStamp() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("571504")) -- 571504=这个粮仓已经搬完了
        return
    end

    if self.m_granary_info.all_collect >= 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("571504")) -- 571504=这个粮仓已经搬完了
        return
    end

    if self.m_granary_info.self_collect >= self.m_granary_info.self_collect_limit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("571505")) -- 571505=已达到粮仓资源搬运上限
        return
    end

    if self.m_granary_info.myLord and self.m_granary_info.myLordLimit and self.m_granary_info.myLord >= self.m_granary_info.myLordLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("571525")) -- 571525=今日粮仓搬运已达上限，无法继续搬运。
        return
    end

    if self.m_granary_info.self_collect_time >= self.m_granary_info.self_collect_time_limit then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("571509", self.m_granary_info.self_collect_time_limit)) -- 571509=今天最多可采集{0}个粮仓
        return
    end

    if self.m_alliance_type == GranaryOwnerType.OTHER_ALLIANCE then
        local function confirm() self:confirmMarch() end
        local warningTips = ToolController:call("getBeforeBattleWarning")
        if warningTips ~= "" then
            YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
        else
            self:confirmMarch()
        end
    else
        self:confirmMarch()
    end
end

function OpenGranaryTile:confirmMarch()
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodGranary)
    self:closeTile()
end

function OpenGranaryTile:resetScheduler()
    self:removeScheduler()
    self:refreshTime()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:refreshTime(dt) end, 1, false)
end

function OpenGranaryTile:removeScheduler()
    if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function OpenGranaryTile:onEnter()
    self:resetScheduler()
    -- registerScriptObserver(self, self.refreshView, "GET_WORLD_DETAIL_CMD_BACK")
    registerScriptObserver(self, self.refreshView, "OpenGranary.refreshView")
end

function OpenGranaryTile:onExit()
    -- unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    unregisterScriptObserver(self, "OpenGranary.refreshView")
    self:removeScheduler()
end

function OpenGranaryTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
