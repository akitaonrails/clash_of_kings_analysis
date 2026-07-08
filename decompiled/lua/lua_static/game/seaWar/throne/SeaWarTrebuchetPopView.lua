-- 新海域王座周围建筑弹窗
SeaWarTrebuchetPopView = class("SeaWarTrebuchetPopView",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SeaWarTrebuchetPopView.create( index )
    local ret = SeaWarTrebuchetPopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function SeaWarTrebuchetPopView:initView( index )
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

    self.luaMap = self.swCtrl:getPointLuaMap(index) or  cityInfo:call("getLuaMap")
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

function SeaWarTrebuchetPopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function SeaWarTrebuchetPopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SeaWarTrebuchetPopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SeaWarTrebuchetPopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end
end

function SeaWarTrebuchetPopView:refreshView()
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
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.clickInfo, TileButtonState.ButtonInformation)
    else
        if self.ocState == 1 then --  占领中
            local crossFightSrcServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("crossFightSrcServerId")

            if atoi(self.luaMap.saos) == crossFightSrcServerId then -- 本国占领
                if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then -- 自己派兵
                    self:call("setButtonCount", 4)
                    setCallBack(getLang("108725"), 1, self.clickGoHome, TileButtonState.ButtonGoHome)
                    setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                    setCallBack(getLang("108728"), 3, self.clickSurpport, TileButtonState.ButtonSupport)
                    -- setCallBack(getLang("110067"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
                    setCallBack(getLang("108724"), 4, self.clickTroop, TileButtonState.ButtonViewTroop)
                else
                    self:call("setButtonCount", 4)
                    setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                    setCallBack(getLang("108728"), 3, self.clickSurpport, TileButtonState.ButtonSupport)
                    setCallBack(getLang("110067"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
                    setCallBack(getLang("108724"), 5, self.clickTroop, TileButtonState.ButtonViewTroop)
                end
                
            else -- 他国占领
                self:call("setButtonCount", 4)
                setCallBack(getLang("115331"), 2, self.clickInfo, TileButtonState.ButtonInformation)
                setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)
                setCallBack(getLang("165056"), 4, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)      
                setCallBack(getLang("108722"), 5, self.clickScout, TileButtonState.ButtonScout)          
            end
        else -- 无人占领
            self:call("setButtonCount", 3)
            setCallBack(getLang("150303"), 2, self.clickInfo, TileButtonState.ButtonInformation)
            -- setCallBack(getLang("108722"), 3, self.clickScout, TileButtonState.ButtonScout)
            setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)
            setCallBack(getLang("165056"), 1, self.clickKingdomRally, TileButtonState.ButtonKingdomRally)
        end

    end
end

function SeaWarTrebuchetPopView:clickSurpport()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.SA_TREBUCHET, 0)
    self:closeTile()
end

function SeaWarTrebuchetPopView:clickTroop()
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

function SeaWarTrebuchetPopView:clickInfo()
    local params = {
        title = "80000059",
        desc = "80000144",
        st = self.luaMap.st,
        et = self.luaMap.et,
    }
    local view = Drequire("game.seaWar.throne.SeaWarThroneInfoView"):create(params)
    PopupViewController:addPopupView(view)
    
    self:closeTile()
end

function SeaWarTrebuchetPopView:clickGoHome()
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
function SeaWarTrebuchetPopView:clickScout()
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
function SeaWarTrebuchetPopView:clickAttack()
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

function SeaWarTrebuchetPopView:clickKingdomRally()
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
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function SeaWarTrebuchetPopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function SeaWarTrebuchetPopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

