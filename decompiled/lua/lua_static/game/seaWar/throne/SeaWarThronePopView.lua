-- 新海域王座弹窗
SeaWarThronePopView = class("SeaWarThronePopView",function()
    return NewBaseTileLuaInfo:call("create")
end)

function SeaWarThronePopView.create( index )
    local ret = SeaWarThronePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function SeaWarThronePopView:initView( index )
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
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self.canFight = false
    self:refreshView()
    return true
end

function SeaWarThronePopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function SeaWarThronePopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SeaWarThronePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SeaWarThronePopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end
    if data.canFight then
        self.canFight = atoi(data.canFight) == 1
    end
    -- self:refreshView()
end

function SeaWarThronePopView:refreshView()
    local now = GlobalData:call("getTimeStamp")
    self.ocState = -1
    if now < atoi(self.luaMap.st) then
        self.mainState = 0 -- 未开始
    elseif now >= atoi(self.luaMap.et) then
        self.mainState = 2 -- 已结束
    else
        self.mainState = 1 -- 可占领阶段
        if atoi(self.luaMap.saos) > 0 then
            self.ocState = 1
        end
    end

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if self.mainState == 0 or self.mainState == 2 then
        self:call("setButtonCount", 2)
        setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
        setCallBack(getLang("80000061"), 3, self.clickKing, TileButtonState.ButtonCrown)
    else
        if self.ocState == 1 then --  占领中
            local crossFightSrcServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("crossFightSrcServerId")

            if atoi(self.luaMap.saos) == crossFightSrcServerId then
                if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                    self:call("setButtonCount", 5)
                    setCallBack(getLang("80000061"), 1, self.clickKing, TileButtonState.ButtonCrown)
                    setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                    setCallBack(getLang("108728"), 3, self.clickSurpport, TileButtonState.ButtonSupport)
                    -- setCallBack(getLang("110067"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
                    setCallBack(getLang("108724"), 4, self.clickTroop, TileButtonState.ButtonViewTroop)
                    setCallBack(getLang("108725"), 5, self.clickGoHome, TileButtonState.ButtonGoHome)
                else
                    self:call("setButtonCount", 5)
                    setCallBack(getLang("80000061"), 1, self.clickKing, TileButtonState.ButtonCrown)
                    setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                    setCallBack(getLang("108728"), 3, self.clickSurpport, TileButtonState.ButtonSupport)
                    setCallBack(getLang("110067"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
                    setCallBack(getLang("108724"), 5, self.clickTroop, TileButtonState.ButtonViewTroop)
                end
            else
                self:call("setButtonCount", 5)
                setCallBack(getLang("80000061"), 1, self.clickKing, TileButtonState.ButtonCrown)
                setCallBack(getLang("150303"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                setCallBack(getLang("108722"), 3, self.clickScout, TileButtonState.ButtonScout)
                setCallBack(getLang("108723"), 4, self.clickAttack, TileButtonState.ButtonMarch)
                setCallBack(getLang("165056"), 5, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)  
            end
        else
            self:call("setButtonCount", 4)
            setCallBack(getLang("80000061"), 2, self.clickKing, TileButtonState.ButtonCrown)
            setCallBack(getLang("150303"), 3, self.clickInfo, TileButtonState.ButtonInformation)
            -- setCallBack(getLang("108722"), 3, self.clickScout, TileButtonState.ButtonScout)
            setCallBack(getLang("108723"), 4, self.clickAttack, TileButtonState.ButtonMarch)
            setCallBack(getLang("165056"), 5, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
        end

    end
end

function SeaWarThronePopView:clickKing()
    local detailsView = Drequire("game.NationalWar.NationalWarHonorView"):create()
    PopupViewController:addPopupInView(detailsView)
    self:closeTile()
end

function SeaWarThronePopView:clickSurpport()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.SA_THRONE, 0)
    self:closeTile()
end

function SeaWarThronePopView:clickTroop()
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

function SeaWarThronePopView:clickInfo()
    local params = {
        title = "9200786",
        desc = "80000141",
        st = self.luaMap.st,
        et = self.luaMap.et,
    }
    local view = Drequire("game.seaWar.throne.SeaWarThroneOccupyInfoView"):create(params)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function SeaWarThronePopView:clickGoHome()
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
function SeaWarThronePopView:clickScout()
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
function SeaWarThronePopView:clickAttack()
    if not self.canFight then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000154"))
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

function SeaWarThronePopView:clickKingdomRally()
    if not self.canFight then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("170073"))
        return 
    end
    local officer = 0
    if self.m_playerInfo ~= nil and self.m_playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(self.m_playerInfo:getProperty("officer"))
    end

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

function SeaWarThronePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function SeaWarThronePopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

