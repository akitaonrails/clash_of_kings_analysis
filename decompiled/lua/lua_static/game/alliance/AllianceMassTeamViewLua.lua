-- 集结
local AllianceMassTeamViewLua = class("AllianceMassTeamViewLua", function()
    return PopupBaseView:create()
end)

-- pointId,specialMass
function AllianceMassTeamViewLua:create(params)
    local view = AllianceMassTeamViewLua.new()
    Drequire("game.alliance.AllianceMassTeamViewLua_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function AllianceMassTeamViewLua:initView(params)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "diy_mass_face")

    self.m_params = params
    self.m_pointId = params.pointId
    self.m_specialMass = params.specialMass
    self.m_carriageInfo = params.carriageInfo or nil

    self:setHDPanelFlag(true)
    self:initUI()
    registerNodeEventHandler(self)
	registerTouchHandler(self)

    return true
end

function AllianceMassTeamViewLua:initUI()
    self.m_isSuperRally = cc.UserDefault:getInstance():getIntegerForKey("isSuperRally", 0)-- 超级集结
    self.m_isDiyRally = cc.UserDefault:getInstance():getIntegerForKey("isDiyRally", 0)-- 自定义集结
    self.m_superRallyItemId = -1
    self.m_superRallyItemCount = 0

    local rallyMap = WorldController:call("getInstance"):getProperty("superRallyMap")
    for k, v in ipairs4ScatteredT(rallyMap) do
        self.m_superRallyItemId = k
        self.m_superRallyItemCount = v
    end
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local bHasJiJieFun = false
    -- 跨服王座战超级集结开关, 开启为禁止状态，关闭为允许状态
    if serverType == ServerType.SERVER_WORLD_CRAFT and not CCCommonUtilsForLua:isFunOpenByKey("wcb_mass") then
        -- nothing to do
    elseif serverType == ServerType.SERVER_DESPOT and self:isSvipActive() then
        bHasJiJieFun = true
        local crossThroneManager = require("game.crossThrone.CrossThroneManager")
        local str = crossThroneManager:getSupplyRallyItem()
        local tbl = splitString(str, ";")
        if tbl and #tbl >= 2 then
            self.m_superRallyItemId = atoi(tbl[1])
            self.m_superRallyItemCount = atoi(tbl[2])
        end
        if CCCommonUtilsForLua:call("isFunOpenByKey", "overlord_superarmy_off") then
            self.ui.m_rallyBgNode:setVisible(false)
            self.ui.m_nomalBgNode:setVisible(true)
            self.m_isSuperRally = 0
        else
            self.ui.m_rallyBgNode:setVisible(true)
            self.ui.m_nomalBgNode:setVisible(false)
            self.m_isSuperRally = 1
            self:initSuperRallyInfo()
        end
    elseif CCCommonUtilsForLua:call("isFunOpenByKey", "superarmy") and self:isSvipActive()
        and self.m_superRallyItemId ~= -1 and (self.m_specialMass == 0 or self.m_specialMass == 3)
        and serverType ~= ServerType.SERVER_NIGHT_ARENA 
        and serverType ~= ServerType.SERVER_NIGHT_ARENA_TEST then
        bHasJiJieFun = true
        self.ui.m_rallyBgNode:setVisible(true)
        self.ui.m_nomalBgNode:setVisible(false)
        -- 集结按钮的状态，开启这个开关则默认为关闭状态
        if CCCommonUtilsForLua:call("isFunOpenByKey", "default_close_super_rally") then
            self.m_isSuperRally = 0
        else
            self.m_isSuperRally = 1
        end
        -- 世界杯S4关闭超级集结
        -- 世界BOSS莫奈特不让超级集结
        local cityInfo = WorldController:call("getCityInfoByIndex", self.m_pointId)
        if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL 
            or serverType == ServerType.SERVER_SEA_WAR 
            or serverType == ServerType.SERVER_SEA_WAR_KING
            or (cityInfo and cityInfo:getProperty("cityType") == WorldCityType.tile_HpWorldBoss) then
            self.ui.m_rallyBgNode:setVisible(false)
            self.ui.m_nomalBgNode:setVisible(true)
            self.ui.m_nodeAddbtn:setVisible(false)
            self.m_isSuperRally = 0
        else
            self:initSuperRallyInfo()
        end
    else
        self.ui.m_rallyBgNode:setVisible(false)
        self.ui.m_nomalBgNode:setVisible(true)
        self.m_isSuperRally = 0
    end
    
    -- 自定义集结
    if CCCommonUtilsForLua:call("isFunOpenByKey", "arrange_arms") then
        -- 巨龙s8 战场内三大建筑 todo
        local cityInfo = WorldController:call("getCityInfoByIndex", self.m_pointId)
        if cityInfo then
            local cityType = cityInfo:getProperty("luaType")
            if cityInfo:getProperty("cityType") ~= WorldCityType.LuaNewTile then
                cityType = cityInfo:getProperty("cityType")
            end
            if cityType == WorldCityType.Crystal 
                or cityType == WorldCityType.Armory
                or cityType == WorldCityType.TrainingField 
                or cityType == WorldCityType.world_cup_crystal 
                or cityType == WorldCityType.world_cup_armory
                or cityType == WorldCityType.world_cup_training_field then
                local dataMap = cityInfo:call("getLuaMap")
                bHasJiJieFun = dataMap and dataMap.hasNpc == "1"
            end
        end
        
        if not bHasJiJieFun then
            self.ui.m_rallyBgNode:setVisible(true)
            self.ui.m_nomalBgNode:setVisible(false)
            self.ui.m_superRallyNode:setVisible(false)
            local posX = self.ui.m_superRallyNode:getPositionX()
            self.ui.m_diyRallyNode:setPositionX(posX)
        else
            local posX = self.ui.m_diyRallyNode:getPositionX()
            self.ui.m_superRallyNode:setPositionX(-posX)
        end
        self.ui.m_diyHelp:setVisible(true)
        self.ui.m_diyRallyNode:setVisible(true)

        if CCCommonUtilsForLua:isFunOpenByKey("superrally_item") and serverType ~= ServerType.SERVER_DESPOT and serverType ~= ServerType.SERVER_DESPOT_TEST then
            self.ui.m_nodeAddbtn:setVisible(true)
        end

        if self:isDragonBattleServer() then
            if self.ui.m_nodeAddbtn:isVisible() and self.ui.m_superRallyNode:isVisible() == false then
                local x,y = self.ui.m_diyRallyNode:getPosition()
                self.ui.m_nodeAddbtn:setPosition(x + 90, y - 20)
            end
        end

        self:initDiyRallyInfo()
    else
        self.ui.m_diyHelp:setVisible(false)
        self.ui.m_diyRallyNode:setVisible(false)
    end

    if self.m_specialMass == 1 then
        self.ui.m_infoTxt:setString(_lang("165061"))--165061=王国集结时间
        --165060=王国集结是神迹专属的集结方式，同一王国不同联盟的玩家可以加入同一个王国集结，以王国的名义向神迹进军。
        self.ui.m_descTxt:setString(_lang("165060"))
        if serverType == ServerType.SERVER_SEA_WAR then
            self.ui.m_descTxt:setString(_lang("80000153"))
        end
    elseif self.m_specialMass == 3 then
        self.ui.m_infoTxt:setString(_lang("115132"))--115132=集结时间
        self.ui.m_descTxt:setString(_lang("80000264"))
    else
        self.ui.m_infoTxt:setString(_lang("115132"))--115132=集结时间
        if serverType == ServerType.SERVER_DESPOT and self.m_isSuperRally == 1 then
            local info = ToolController:call("getToolInfoByIdForLua", self.m_superRallyItemId)
            local name = info and info:call("getName") or ""
            self.ui.m_descTxt:setString(_lang_1("138489", CC_ITOA(self.m_superRallyItemCount), name))
        else
            --115134=集结是联盟成员多人组队进攻方式！选择一个集结时间，让盟友在时间结束前将军队派到您的城市，一起对宣战城市进攻。
            self.ui.m_descTxt:setString(_lang("115134"))
            LuaScriptGuideController:getInstance():addUI("MonsterAttack_INF_3", self.ui.m_btn1)
        end
    end

    if serverType == ServerType.SERVER_WORLD_CRAFT then
        if CCCommonUtilsForLua:isFunOpenByKey("wcb_mass") == false then
            self.ui.m_nodeAddbtn:setVisible(false)
        end
        self.ui.m_descTxt:setString(_lang("45000783"))
    end

    self:setTimeList()
end

local JIJIE_TIME = 240 -- 集结时间
local JIJIE_SUBT = 416 -- 集结时间减少
function AllianceMassTeamViewLua:setTimeList()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local useFlag = (serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL)
                    or (serverType == ServerType.SERVER_BATTLE_FIELD and ActivityController:call("checkUseCKFMassTime"))
                    or serverType == ServerType.SERVER_WORLD_CRAFT
    local pro = 1-CCCommonUtilsForLua:call("getEffectValueByNum",JIJIE_TIME)/100
    local subT = CCCommonUtilsForLua:call("getEffectValueByNum",JIJIE_SUBT)
    -- 决战暗影岛用特殊配制，并且不受相关作用号影响
    local isNightArean = (serverType == ServerType.SERVER_NIGHT_ARENA or serverType == ServerType.SERVER_NIGHT_ARENA_TEST) 
                        and CCCommonUtilsForLua:isFunOpenByKey("nfight_assemble")
    local isInSeaWar = (serverType == ServerType.SERVER_SEA_WAR_KING or serverType == ServerType.SERVER_SEA_WAR)
    -- 领土战
    local isInDBTW = (serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
		or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR) 
        and CCCommonUtilsForLua:call("isFunOpenByKey", "s12_dragon_war_assemble")

    local rallyTargetCity = WorldController:call("getCityInfoByIndex", self.m_pointId)
    local rallyTargetIsNeutralOp = false
    if rallyTargetCity then
        local ct = rallyTargetCity:getProperty("cityType")
        if ct == WorldCityType.LuaNewTile then
            rallyTargetIsNeutralOp = rallyTargetCity:getProperty("luaType") == WorldCityType.NEUTRAL_OP
        else
            rallyTargetIsNeutralOp = ct == WorldCityType.NEUTRAL_OP
        end
    end

    local time1 = GlobalData:call("shared"):getProperty("world_rally_k1")
    local time2 = GlobalData:call("shared"):getProperty("world_rally_k2")
    local time3 = GlobalData:call("shared"):getProperty("world_rally_k3")
    local time4 = GlobalData:call("shared"):getProperty("world_rally_k4")
    -- 世界争霸不受集结相关作用号影响
    if serverType == ServerType.SERVER_WORLD_CRAFT or isNightArean or isInSeaWar or isInDBTW then
        pro = 1
        subT = 0
    end
    if self.m_specialMass == 1 then
        time1,time2,time3,time4 = 10,30,60,120
        local timeData = ActivityController:call("getInstance"):getProperty("m_kingdomFightMiracleTimVec")
        if not string.isNilOrEmpty(timeData) then
            local paramsTbl = string.split(timeData,";")
            if #paramsTbl >= 4 then
                time1,time2,time3,time4 = tonumber(paramsTbl[1]),tonumber(paramsTbl[2]),tonumber(paramsTbl[3]),tonumber(paramsTbl[4])
            end 
        end
    elseif self.m_specialMass == 3 then
        time1,time2,time3,time4 = 10,30,60,120
        local timeData = ActivityController:call("getInstance"):getProperty("m_saFightTimeVec")
        if not string.isNilOrEmpty(timeData) then
            local paramsTbl = string.split(timeData,";")
            if #paramsTbl >= 4 then
                time1,time2,time3,time4 = tonumber(paramsTbl[1]),tonumber(paramsTbl[2]),tonumber(paramsTbl[3]),tonumber(paramsTbl[4])
            end 
        end
    elseif rallyTargetIsNeutralOp then
        time1 = GlobalData:call("shared"):getProperty("world_rally_k21")
        time2 = GlobalData:call("shared"):getProperty("world_rally_k22")
        time3 = GlobalData:call("shared"):getProperty("world_rally_k23")
        time4 = GlobalData:call("shared"):getProperty("world_rally_k24")
    elseif isNightArean then
        time1 = GlobalData:call("shared"):getProperty("world_rally_k13")
        time2 = GlobalData:call("shared"):getProperty("world_rally_k14")
        time3 = GlobalData:call("shared"):getProperty("world_rally_k15")
        time4 = GlobalData:call("shared"):getProperty("world_rally_k16")
    elseif useFlag then
        time1 = GlobalData:call("shared"):getProperty("world_rally_k5")
        time2 = GlobalData:call("shared"):getProperty("world_rally_k6")
        time3 = GlobalData:call("shared"):getProperty("world_rally_k7")
        time4 = GlobalData:call("shared"):getProperty("world_rally_k8")
    elseif isInDBTW then
        time1 = GlobalData:call("shared"):getProperty("world_rally_k17")
        time2 = GlobalData:call("shared"):getProperty("world_rally_k18")
        time3 = GlobalData:call("shared"):getProperty("world_rally_k19")
        time4 = GlobalData:call("shared"):getProperty("world_rally_k20")
	end

    local timeList = {time1, time2, time3, time4}
    for k, v in pairs(timeList) do
        local str = CC_ITOA_1(v*pro-subT)
        if isInDBTW then
            str = CC_ITOA_1(v/60*pro-subT)
        end
        str = str..getLang("115133")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn"..k], str)
    end
end

local MSG_RALLYVIEW_CLOSE = "msg.rally.close"
local MSG_REFREASH_TOOL_DATA = "msg_refreash_tool_data"
local MSG_ALERT_ALLIANCE_VIEW_CLOSE = "msg_alert_alliance_view_close"

function AllianceMassTeamViewLua:onEnter()
    registerScriptObserver(self, self.onMegClose, MSG_RALLYVIEW_CLOSE)
    registerScriptObserver(self, self.onEventRefreshSuperRallyInfo, MSG_REFREASH_TOOL_DATA)
end

function AllianceMassTeamViewLua:onExit()
    unregisterScriptObserver(self, MSG_RALLYVIEW_CLOSE)
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    CCSafeNotificationCenter:postNotification(MSG_ALERT_ALLIANCE_VIEW_CLOSE)
    CCSafeNotificationCenter:postNotification(MSG_REFREASH_TOOL_DATA)
end

function AllianceMassTeamViewLua:onMegClose()
    PopupViewController:call("removePopupView", self)
end

function AllianceMassTeamViewLua:onEventRefreshSuperRallyInfo()
    self:initSuperRallyInfo()
end

function AllianceMassTeamViewLua:getToolEnough()
    local info = ToolController:call("getToolInfoByIdForLua", self.m_superRallyItemId)
    local count = info and info:call("getCNT") or 0
    local state = count >= self.m_superRallyItemCount
    return state
end

function AllianceMassTeamViewLua:onAddItem()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create("215222")
	PopupViewController:call("addPopupView", view)
end

function AllianceMassTeamViewLua:onBtnEnable(able)
    for i = 1, 4 do
        self.ui["m_btn"..i]:setEnabled(able)
        CCCommonUtilsForLua:call("setButtonSprite",  self.ui["m_btn"..i], able and "but_blue.png" or "Btn_grey.png")
    end
end

function AllianceMassTeamViewLua:onChangeBtnClick()
    if self.m_isSuperRally == 1 then
        self.m_isSuperRally = 0
        self.ui.m_descTxt:setString(getLang("115134"))
    else
        self.m_isSuperRally = 1
        local serverType = GlobalData:call("shared"):getProperty("serverType")
        if serverType == ServerType.SERVER_DESPOT then
            local info = ToolController:call("getToolInfoByIdForLua", self.m_superRallyItemId)
            local name = info and info:call("getName") or ""
            self.ui.m_descTxt:setString(_lang_1("138489", CC_ITOA(self.m_superRallyItemCount), name))
        else
            self.ui.m_descTxt:setString(_lang_1("163005", CC_ITOA(self.m_superRallyItemCount)))
        end
    end
    self:initSuperRallyInfo()
end

function AllianceMassTeamViewLua:initSuperRallyInfo()
    self.ui.m_resNode:removeAllChildren()
    local pic = self.m_isSuperRally and "common1_superRally.png" or "tile_pop_icon7.png"
    local frame = CCLoadSprite:call("getSF", pic)
    if frame then
        self.ui.m_superRallySp:setSpriteFrame(frame)
    end
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if self.m_isSuperRally == 1 then
        local _total = WorldController:call("getInstance"):getProperty("superTotalCnt")
        if serverType ~= ServerType.SERVER_DESPOT and serverType ~= ServerType.SERVER_DESPOT_TEST then
            _total = _total + CCCommonUtilsForLua:call("getEffectValueByNum", 5350)
        end
        local superRallyCnt = WorldController:call("getInstance"):getProperty("superRallyCnt")
        local last = _total - superRallyCnt
        if last < 0 then
            last = 0
        end
        local strTail = " (" .. CC_ITOA(last) .. "/" .. CC_ITOA(_total) .. ")"
        self.ui.m_superRallyLb:setString(_lang_1("163004")..strTail)--163004=关闭超级集结
        local getByGift = false
        if serverType == ServerType.SERVER_DESPOT then
            getByGift = self.m_superRallyItemId ~= 200020
        end
        local IFSpeCell = require("game.alliance.AllianceMassTeamIFSpeCell"):create(1, self.m_superRallyItemId,self.m_superRallyItemCount,true, getByGift)
        IFSpeCell:setTouchNode(self.ui.m_viewBg)
        self.ui.m_resNode:addChild(IFSpeCell)
        if self:getToolEnough() and superRallyCnt ~= _total then
            self:onBtnEnable(true)
        else
            self:onBtnEnable(false)
        end
        self:initBtnPos(1)
    else
        self.ui.m_superRallyLb:setString(_lang("163003"))--163003=开启超级集结
        self:initBtnPos(2)
        self:onBtnEnable(true)
    end
end

-- 自定义集结设置按钮状态
function AllianceMassTeamViewLua:initDiyRallyInfo()
    local pic = self.m_isDiyRally > 0 and "diy_mass_off.png" or "diy_mass_on.png"
    local frame = CCLoadSprite:call("getSF", pic)
    if frame then
        self.ui.m_diyRallySp:setSpriteFrame(frame)
    end
    local str = self.m_isDiyRally > 0 and getLang("9441275") or getLang("9441274") --9441275=关闭排兵布阵 9441274=开启排兵布阵
   
    self.ui.m_diyRallyLb:setString(str)
end

-- 自定义集结切换按钮状态
function AllianceMassTeamViewLua:changeDiyRallyInfo()
    self.m_isDiyRally = self.m_isDiyRally > 0 and 0 or 1
    self:initDiyRallyInfo()
end

function AllianceMassTeamViewLua:initBtnPos(_type)
    local deletePosY = 30
    if _type == 1 then
        self.ui.m_btn1:setPositionY(-46)
        self.ui.m_btn2:setPositionY(-46)
        self.ui.m_btn3:setPositionY(-116)
        self.ui.m_btn4:setPositionY(-116)
    elseif _type == 2 then
        self.ui.m_btn1:setPositionY(-46 - deletePosY)
        self.ui.m_btn2:setPositionY(-46 - deletePosY)
        self.ui.m_btn3:setPositionY(-116 - deletePosY)
        self.ui.m_btn4:setPositionY(-116 - deletePosY)
    end
end

function AllianceMassTeamViewLua:onTouchBegan(x, y)
    self.touchToRemove = nil
    if not touchInside(self.ui.m_viewBg, x, y) then
        self.touchToRemove = 1
        return true
    elseif touchInside(self.ui.m_superRallySp, x, y) then
        return true
    end
    if  touchInside(self.ui.m_diyRallySp, x, y) then
        return true
    end
end

function AllianceMassTeamViewLua:onTouchEnded(x, y)
    if self.touchToRemove == 1 and not touchInside(self.ui.m_viewBg, x, y) then
		PopupViewController:call("removePopupView", self)
    end
    if self.ui.m_superRallyNode:isVisible() and touchInside(self.ui.m_superRallySp, x, y) then--and self.ui.m_rallyBgNode:isVisible()
        self:onChangeBtnClick()
    end
    if self.ui.m_diyRallyNode:isVisible() and  touchInside(self.ui.m_diyRallySp, x, y) then--and self.ui.m_rallyBgNode:isVisible()
        self:changeDiyRallyInfo()
    end
end

function AllianceMassTeamViewLua:onClickBtn(pSender, event)
    local tag = pSender:getTag()
    if self.m_carriageInfo then -- 马车集结
        local current = WorldController:call("getCurrentMarchCount")
        local max = WorldController:call("getMaxMarchCount")
        if current >= max then
            WorldController:call("showMarchAlert", max)
            return
        end
        
        self.carrCtl = DBTerritorialWarController.getInstance().carrCtl
        local marchInfo = self.carrCtl:getMarchInfo(self.m_carriageInfo.uuid)
        if not marchInfo then
            return
        end
        local param = {
            uuid = self.m_carriageInfo.uuid,
            type = -180,-- 发起集结
            msgKey = "DBTW_CARRIAGE_RALLY",
            targetIndex = atoi(marchInfo.m_data.realIndex),
            wtIndex = atoi(tag),
            haveOwner = 1,
            bType = MarchMethodType.MethodRally,
            other = "",
            rallyEndTime = 0,
            isSuperRally = self.m_isSuperRally,
            specialMass = self.m_specialMass,
            diyRally = self.m_isDiyRally,
        }
        self.carrCtl:openBattleView(param)
        PopupViewController:call("removePopupView", self)
        return
    end

    local bType = MarchMethodType.MethodRally
    if GlobalData:call("shared"):getProperty("teamMode") then
        bType = MarchMethodType.MethodTeamRally
    end

    WorldController:call("openMarchDeploy", self.m_pointId, 1, 0, bType, tag, "", 0, 1.0, self.m_isSuperRally, false, self.m_specialMass, self.m_isDiyRally)
    PopupViewController:call("removePopupView", self)
end

-- 自定义集结帮助
function AllianceMassTeamViewLua:onClickBtnDiyHelp()
    local str = getLang("9441279")
    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_WORLD_CRAFT then
        str = getLang("45000782")
    end
    local view = TipsView:call("create", str, 0)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function AllianceMassTeamViewLua:isSvipActive()
    local flag = false
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local SVIPLevel = playerInfo:getProperty("SVIPLevel")
    local m_smLimitLv = WorldController:call("getsmLimitLv")
    if SVIPLevel >= m_smLimitLv and playerInfo:getProperty("vipEndTime") > GlobalData:call("shared"):call("getWorldTime") then
        flag = true
    end
    return flag
end

function AllianceMassTeamViewLua:isDragonBattleServer()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR
        or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR_TEST
        or serverType == ServerType.SERVER_DRAGON_BATTLE
        or serverType == ServerType.SERVER_DRAGON_BATTLE_TEST
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TEST then
        return true
    end
    return false
end

return AllianceMassTeamViewLua