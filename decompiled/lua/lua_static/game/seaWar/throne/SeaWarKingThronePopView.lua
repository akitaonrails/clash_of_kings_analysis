-- 新海域海王阶段王座弹窗
SeaWarKingThronePopView = class("SeaWarKingThronePopView",function()
    return NewBaseTileLuaInfo:call("create")
end)

function SeaWarKingThronePopView:create( index )
    local ret = SeaWarKingThronePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function SeaWarKingThronePopView:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo
    self.m_playerInfo = GlobalData:call("getPlayerInfo")

    self.luaMap = self.swCtrl:getPointLuaMap(index) or cityInfo:call("getLuaMap")
    self.name = CCCommonUtilsForLua:call("getPropByIdGroup", "sa_king_building", tostring(self.luaMap.sa_build_id), "building_dialog")
    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "sa_king_building", tostring(self.luaMap.sa_build_id), "building_desc")
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self.SWFightRelation = self.swCtrl:getFightRelationEnum()
    self:refreshView()
    return true
end

function SeaWarKingThronePopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function SeaWarKingThronePopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SeaWarKingThronePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SeaWarKingThronePopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end
    -- self:refreshView()
end

function SeaWarKingThronePopView:refreshView()
    local now = GlobalData:call("getTimeStamp")
    self.ocState = -1
    self.mainState = 0
    if now < atoi(self.luaMap.st) then
        self.mainState = 0 -- 未开始
    elseif now >= atoi(self.luaMap.et) then
        self.mainState = 2 -- 已结束
        if not string.isNilOrEmpty(self.luaMap.sa_camp_id) then
            self.ocState = 1
        end
    else
        self.mainState = 1 -- 可占领阶段
        if not string.isNilOrEmpty(self.luaMap.sa_camp_id) then
            self.ocState = 1
        end
    end

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    self.fightRelation = self.swCtrl:getFightRelation(self.luaMap.sa_camp_id, self.luaMap.sa_union_id)
    if self.mainState == 0 or self.mainState == 2 then
        self:call("setButtonCount", 2)
        setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
        setCallBack(getLang("9200813"), 3, self.clickKing, TileButtonState.ButtonCrown)
    else
        if self.ocState == 1 then --  占领中

            if self.fightRelation == self.SWFightRelation.SW_Fight_OWN_CAMP then --本阵营占领
                if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                    self:call("setButtonCount", 5)
                    setCallBack(getLang("9200813"), 1, self.clickKing, TileButtonState.ButtonCrown)
                    setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                    setCallBack(getLang("108728"), 3, self.clickSurpport, TileButtonState.ButtonSupport)
                    -- setCallBack(getLang("110067"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
                    setCallBack(getLang("108724"), 4, self.clickTroop, TileButtonState.ButtonViewTroop)
                    setCallBack(getLang("108725"), 5, self.clickGoHome, TileButtonState.ButtonGoHome)
                else
                    self:call("setButtonCount", 5)
                    setCallBack(getLang("9200813"), 1, self.clickKing, TileButtonState.ButtonCrown)
                    setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                    setCallBack(getLang("108728"), 3, self.clickSurpport, TileButtonState.ButtonSupport)
                    setCallBack(getLang("80000263"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
                    setCallBack(getLang("108724"), 5, self.clickTroop, TileButtonState.ButtonViewTroop)
                end
            else
                self:call("setButtonCount", 5)
                setCallBack(getLang("9200813"), 1, self.clickKing, TileButtonState.ButtonCrown)
                setCallBack(getLang("150303"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                setCallBack(getLang("108722"), 3, self.clickScout, TileButtonState.ButtonScout)
                setCallBack(getLang("108723"), 4, self.clickAttack, TileButtonState.ButtonMarch)
                setCallBack(getLang("80000263"), 5, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)  
            end
        else
            self:call("setButtonCount", 4)
            setCallBack(getLang("9200813"), 2, self.clickKing, TileButtonState.ButtonCrown)
            setCallBack(getLang("150303"), 3, self.clickInfo, TileButtonState.ButtonInformation)
            -- setCallBack(getLang("108722"), 3, self.clickScout, TileButtonState.ButtonScout)
            setCallBack(getLang("108723"), 4, self.clickAttack, TileButtonState.ButtonMarch)
            setCallBack(getLang("80000263"), 5, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
        end

    end
end

function SeaWarKingThronePopView:clickKing()
    local detailsView = Drequire("game.seaWar.king.SeaWarKingInfoView"):create()
    PopupViewController:addPopupInView(detailsView)
    self:closeTile()
end

function SeaWarKingThronePopView:clickSurpport()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.SA_KING_THRONE, 0)
    self:closeTile()
end

function SeaWarKingThronePopView:clickTroop()
    local uuid = ""
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
            uuid = v:getProperty("uuid")

            if v:getProperty("teamUid") ~= "" then
                uuid = v:getProperty("teamUid")
            end
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    dict:setObject(CCString:create(uuid), "uuid")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

function SeaWarKingThronePopView:clickInfo()
    local params = {
        title = self.name,
        desc = self.desc,
        st = self.luaMap.st,
        et = self.luaMap.et,
        campId = self.luaMap.sa_camp_id,
        unionId = self.luaMap.sa_union_id,
        pointId = self.cityIndex,
    }
    local view = Drequire("game.seaWar.throne.SeaWarThroneInfoView"):create(params)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function SeaWarKingThronePopView:clickGoHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end

-- 侦查
function SeaWarKingThronePopView:clickScout()
    if self.fightRelation == self.SWFightRelation.SW_Fight_OWN_UNION then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000282"))
        return
    end
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

-- 攻击
function SeaWarKingThronePopView:clickAttack()
    if self.fightRelation == self.SWFightRelation.SW_Fight_OWN_UNION then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000282"))
        return
    end
	local function doMarch()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
    self:closeTile()
end

function SeaWarKingThronePopView:clickKingdomRally()
    if self.fightRelation == self.SWFightRelation.SW_Fight_OWN_UNION then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000282"))
        return
    end
    local saCreateCamp = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("saCreateCamp")

    if not saCreateCamp then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000270"))
        return
    end

    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex,3)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_palace") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function SeaWarKingThronePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function SeaWarKingThronePopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

