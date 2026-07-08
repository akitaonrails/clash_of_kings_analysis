-- 地块数据结构：
-- name        奇迹名字 默认为空
-- level       奇迹等级
-- maxdef      奇迹最大建筑值
-- curdef      奇迹当前建筑值
-- state       奇迹状态 对应KingdomMiracleManager的KingdomMiracleState
-- skin        奇迹皮肤 默认为空
-- speed       奇迹建筑值增减速度
-- updatetime  奇迹建筑值增减结束时间戳
-- starttime   奇迹建筑值增减开始时间戳
-- owner       奇迹归属方服务器id
-- occupy      奇迹占领方服务器id
-- allianceid  奇迹占领方联盟id
-- maxcontains 奇迹可容纳兵力最大上限
-- worldid     奇迹的最初归属方
-- maxCharge      奇迹最大充能值
-- curCharge      奇迹当前充能值
-- chargeSpeed    奇迹充能值增减速度

local KingdomMiracleManager = require("game.KingdomMiracle.KingdomMiracleManager")

KingdomMiracleTile = class("KingdomMiracleTile",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
KingdomMiracleTile.__index = KingdomMiracleTile

function KingdomMiracleTile:create(cityIndex)
    local view = KingdomMiracleTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function KingdomMiracleTile:initView(cityIndex)

    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "neutral_server_fight") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return false
    end

    local function onNodeEvent(event)
        MyPrint("KingdomMiracleTile:onNodeEvent event is "..tostring(event))
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self = tolua.cast(self, "cc.Node")
    self:registerScriptHandler(onNodeEvent)

    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("setTitleIcon", "territory_def.png")
    -- self:call("getTileInfoDetail")
    self:call("addToParent")
    self:refreshView(nil)
    return true
end

function KingdomMiracleTile:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("KingdomMiracleTile:refreshView")
    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("KingdomMiracleTile:refreshView playerInfo is nil")
        return
    end

    if self.m_playerInfo:getProperty("crossFightSrcServerId") == -1 then
        return
    end
    self.m_selfSrcServerId = self.m_playerInfo:getProperty("crossFightSrcServerId")
    MyPrint("KingdomMiracleTile:refreshView selfSrcServerId is "..tostring(self.m_selfSrcServerId))

    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap == nil then
        self:call("setButtonCount", 1)
        self:call("setButtonName", 1, getLang("115331"))
        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
        local function callback() self:clickInformation() end
        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
    else
        local state = KingdomMiracleState.Initing
        if dataMap.state ~= nil then
            state = tonumber(dataMap.state)
        end

        local owner = -1
        if dataMap.owner ~= nil then
            owner = tonumber(dataMap.owner)
        end

        local occupy = -1
        if dataMap.occupy ~= nil then
            occupy = tonumber(dataMap.occupy)
        end

        local maxDef = 1
        if dataMap.maxdef ~= nil then
            maxDef = tonumber(dataMap.maxdef)
        end

        local curDef = 1
        if dataMap.curdef ~= nil then
            curDef = tonumber(dataMap.curdef)
        end
        MyPrint("KingdomMiracleTile:refreshView state is "..tostring(state))
        local watchTowerEnabel = FunBuildController:call("isExistBuildByTypeLv", 417000, 2) -- 417000战争大厅

        local protectTime = tonumber(dataMap.protectTime) or 0
        local endProtectTime = tonumber(dataMap.endProtectTime) or 0
        state = self:setNewFightState(state, protectTime, endProtectTime)

        --开关为开启状态时 超级集结模式 占领为非同盟就可以攻击 
        --开关关闭 王国集结模式 只可以攻打非本国
        local superRally = CCCommonUtilsForLua:call("isFunOpenByKey", "neutral_superarmy")
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local selfAllianceId = playerInfo:call("getAllianceId")
        local isSelfBuild = (selfAllianceId == dataMap.allianceid)
        if state == KingdomMiracleState.Creating or state == KingdomMiracleState.Protecting then
            self:call("setButtonCount", 1)
            self:call("setButtonName", 1, getLang("115331"))
            self:call("setButtonState", 1, TileButtonState.ButtonInformation)
            local function callback() self:clickInformation() end
            self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
        elseif state == KingdomMiracleState.Defending or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying then
            local attack = owner ~= self.m_selfSrcServerId -- 奇迹在防御中和修理中的状态，地块的归属权非我的服务器时 我为攻击方
            if state == KingdomMiracleState.Destroying then
                attack = self.m_selfSrcServerId ~= occupy -- 奇迹在摧毁中的状态时且我不是奇迹的占领方 我为攻击方
            end

            if superRally and not isSelfBuild then attack = true end

            MyPrint("KingdomMiracleTile:refreshView attack is "..tostring(attack))
            if attack then
                if watchTowerEnabel then
                    self:call("setButtonCount", 5)

                    self:call("setButtonName", 2, getLang("115331")) -- 查看详情
                    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                    local function callback() self:clickInformation() end
                    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                    self:call("setButtonName", 5, getLang("108722")) -- 侦查
                    self:call("setButtonState", 5, TileButtonState.ButtonScout)
                    local function callback1() self:clickScout() end
                    self:call("setButtonCallback", 5, cc.CallFunc:create(callback1))
                    if superRally then
                        self:call("setButtonName", 4, getLang("108726")) -- 宣战
                        self:call("setButtonState", 4, TileButtonState.ButtonRally)
                        local function callback2() self:clickRally() end
                        self:call("setButtonCallback", 4, cc.CallFunc:create(callback2))
                    else
                        self:call("setButtonName", 4, getLang("165056")) -- 王国集结
                        self:call("setButtonState", 4, TileButtonState.ButtonKingdomRally)
                        local function callback2() self:clickKingdomRally() end
                        self:call("setButtonCallback", 4, cc.CallFunc:create(callback2))
                    end
                    self:call("setButtonName", 3, getLang("108723")) -- 攻击
                    self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                    local function callback3() self:clickMarch() end
                    self:call("setButtonCallback", 3, cc.CallFunc:create(callback3))
                else
                    self:call("setButtonCount", 4)

                    self:call("setButtonName", 2, getLang("115331")) -- 查看详情
                    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                    local function callback() self:clickInformation() end
                    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                    if superRally then
                        self:call("setButtonName", 1, getLang("108726")) -- 宣战
                        self:call("setButtonState", 1, TileButtonState.ButtonRally)
                        local function callback1() self:clickRally() end
                        self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                    else
                        self:call("setButtonName", 1, getLang("165056")) -- 侦查
                        self:call("setButtonState", 1, TileButtonState.ButtonKingdomRally)
                        local function callback1() self:clickKingdomRally() end -- 王国集结
                        self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                    end
                    self:call("setButtonName", 3, getLang("108723")) -- 攻击
                    self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                    local function callback2() self:clickMarch() end
                    self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
                end
            else
                if WorldController:call("isSelfMarchAtCityIndex", self.cityIndex) ~= "" then
                    self:call("setButtonCount", 3)

                    self:call("setButtonName", 2, getLang("115331"))
                    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                    local function callback() self:clickInformation() end
                    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                    if state == KingdomMiracleState.Destroying then
                        self:call("setButtonName", 1, getLang("108728"))
                        self:call("setButtonState", 1, TileButtonState.ButtonSupport)
                        local function callback1() self:clickSupport() end
                        self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                    else
                        if curDef >= maxDef then
                            self:call("setButtonName", 1, getLang("115333"))
                            self:call("setButtonState", 1, TileButtonState.ButtonStation)
                            local function callback1() self:clickStation() end
                            self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                        else
                            self:call("setButtonName", 1, getLang("115334"))
                            self:call("setButtonState", 1, TileButtonState.ButtonRepair)
                            local function callback1() self:clickRepair() end
                            self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                        end
                    end
                    self:call("setButtonName", 3, getLang("108725"))
                    self:call("setButtonState", 3, TileButtonState.ButtonGoHome)
                    local function callback2() self:clickGoHome() end
                    self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
                else
                    self:call("setButtonCount", 2)

                    self:call("setButtonName", 2, getLang("115331"))
                    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                    local function callback() self:clickInformation() end
                    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                    if state == KingdomMiracleState.Destroying then
                        self:call("setButtonName", 3, getLang("108728"))
                        self:call("setButtonState", 3, TileButtonState.ButtonSupport)
                        local function callback1() self:clickSupport() end
                        self:call("setButtonCallback", 3, cc.CallFunc:create(callback1))
                    else
                        if curDef >= maxDef then
                            self:call("setButtonName", 3, getLang("115333"))
                            self:call("setButtonState", 3, TileButtonState.ButtonStation)
                            local function callback1() self:clickStation() end
                            self:call("setButtonCallback", 3, cc.CallFunc:create(callback1))
                        else
                            self:call("setButtonName", 3, getLang("115334"))
                            self:call("setButtonState", 3, TileButtonState.ButtonRepair)
                            local function callback1() self:clickRepair() end
                            self:call("setButtonCallback", 3, cc.CallFunc:create(callback1))
                        end
                    end
                end
            end
        end
    end
end

function KingdomMiracleTile:setNewFightState(state, protectTime, endProtectTime)
    -- 矿脉优化，设置争夺期的开始时间。服务器在争夺期下发一个保护截止的时间戳，客户端加保护罩
    local now = LuaController:call("getTimeStamp")
    if protectTime >0 and (state == KingdomMiracleState.Defending or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying) and now < protectTime/1000 then
        state = KingdomMiracleState.Protecting
    elseif endProtectTime >0 and (state == KingdomMiracleState.Defending or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying) and now >= endProtectTime/1000 then
        state = KingdomMiracleState.Protecting
    end
    return state
end

function KingdomMiracleTile:clickInformation()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local state = KingdomMiracleState.Initing
    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap ~= nil and dataMap.state ~= nil then
        state = tonumber(dataMap.state)
    end

    if state == KingdomMiracleState.Initing then
        return
    elseif state == KingdomMiracleState.Creating then
        MyPrint("KingdomMiracleState: ",state)
        local lua_path = "game.KingdomMiracle.MiracleDetailViewUnlock"
        package.loaded[lua_path] = nil
        require(lua_path)
        local miracleDetailViewUnlock = require(lua_path):create(self.cityIndex)
        PopupViewController:addPopupView(miracleDetailViewUnlock)
    else
        MyPrint("KingdomMiracleState: ",state)
        local lua_path = "game.KingdomMiracle.MiracleDetailView"
        package.loaded[lua_path] = nil
        require(lua_path)
        local miracleDetailView = require(lua_path):create(self.cityIndex)
        PopupViewController:addPopupInView(miracleDetailView)        
    end
    self:closeTile()
end

function KingdomMiracleTile:clickStation()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.KingdomMiracle, 0)
    self:closeTile()
end

function KingdomMiracleTile:clickRepair()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.KingdomMiracle, 0)
    self:closeTile()
end

function KingdomMiracleTile:clickSupport()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.KingdomMiracle, 0)
    self:closeTile()
end

function KingdomMiracleTile:clickGoHome()
    local worldmap = WorldMapView:call("instance")
    if worldmap == nil then
        return nil
    end

    local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
    if marchUuid ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchUuid), "marchId")
        worldmap:call("afterMarchCancel", dict)
    end
    self:closeTile()
end

function KingdomMiracleTile:clickScout()   
    local function scout()
        WorldController:call("openScoutView", self.cityIndex)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(scout))
    else
        scout()
    end
    self:closeTile()
end

function KingdomMiracleTile:clickMarch()
    local function march()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(march))
    else
        march()
    end
    self:closeTile()
end

function KingdomMiracleTile:clickKingdomRally()
    local officer = 0
    if self.m_playerInfo ~= nil and self.m_playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(self.m_playerInfo:getProperty("officer"))
    end
    MyPrint("KingdomMiracleTile:refreshView officer is "..tostring(officer))
    if officer < 216000 or officer > 216008 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("165089"))
        return
    end

    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex,1)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_palace") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function KingdomMiracleTile:clickRally()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        MyPrint("KingdomMiracleTile:clickAllianceRally playerInfo is nil")
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_palace") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function KingdomMiracleTile:update()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local now = LuaController:call("getTimeStamp")
    local dataMap = self.cityInfo:call("getLuaMap")
    local state = KingdomMiracleState.Initing
    if dataMap ~= nil and dataMap.state ~= nil then
        state = tonumber(dataMap.state)
    end

    local maxDef = 1
    if dataMap.maxdef ~= nil then
        maxDef = tonumber(dataMap.maxdef)
    end

    local curDef = 1
    if dataMap.curdef ~= nil then
        curDef = tonumber(dataMap.curdef)
    end

    local updateTime = 0
    if dataMap.updatetime ~= nil then
        updateTime = tonumber(dataMap.updatetime) / 1000
    end

    local speed = 0
    if dataMap.speed ~= nil then
        speed = tonumber(dataMap.speed) * 1000
    end

    local startTime = 0
    if dataMap.starttime ~= nil then
        startTime = tonumber(dataMap.starttime) / 1000
    end

    local past = now - startTime
    past = math.max(past, 0)
    local total = updateTime - startTime
    total = math.max(total, 0)
    local percent = 0
    if total ~= 0 then
        percent = past / total
    end
    MyPrint("KingdomMiracleTile:updateTime is "..tostring(updateTime))
    MyPrint("KingdomMiracleTile:startTime is "..tostring(startTime))
    MyPrint("KingdomMiracleTile:now is "..tostring(now))
    MyPrint("KingdomMiracleTile:past is "..tostring(past))
    MyPrint("KingdomMiracleTile:total is "..tostring(total))
    MyPrint("KingdomMiracleTile:percent is "..tostring(percent))

    local protectTime = tonumber(dataMap.protectTime) or 0
    local endProtectTime = tonumber(dataMap.endProtectTime) or 0
    state = self:setNewFightState(state, protectTime, endProtectTime)

    if state == KingdomMiracleState.Creating or state == KingdomMiracleState.Defending or state == KingdomMiracleState.Protecting then
        self:call("setTitleString", tostring(curDef))
        if curDef >= maxDef then
            self:call("setTitleColor", cc.c3b(190, 0, 0))
        else
            self:call("setTitleColor", cc.c3b(0, 190, 13))
        end
    elseif state == KingdomMiracleState.Fixing then
        curDef = curDef + (maxDef - curDef) * percent
        curDef = math.max(curDef, 0)
        curDef = math.min(curDef, maxDef)
        self:call("setTitleString", string.format("%d",curDef))
        self:call("setTitleColor", cc.c3b(0, 190, 13))
    elseif state == KingdomMiracleState.Destroying then
        curDef  = curDef * (1 - percent)
        curDef = math.max(curDef, 0)
        curDef = math.min(curDef, maxDef)
        self:call("setTitleString", string.format("%d",curDef))
        self:call("setTitleColor", cc.c3b(220, 176, 0))
    end
end

function KingdomMiracleTile:onEnter()
    local function onRefresh( ref )
        self:refreshView(ref)
        MyPrint("KingdomMiracleTile:onRefresh GET_WORLD_DETAIL_CMD_BACK")
    end
    self = tolua.cast(self, "cc.Node")
    local handler = self:registerHandler(onRefresh)
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
    MyPrint("KingdomMiracleTile:onEnter registerScriptObserver")

    local function onEnterFrame( dt )
        self:update()
    end
    onEnterFrame(0)
    local scheduler = cc.Director:getInstance():getScheduler()
    self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
end

function KingdomMiracleTile:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
    end
end

function KingdomMiracleTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end