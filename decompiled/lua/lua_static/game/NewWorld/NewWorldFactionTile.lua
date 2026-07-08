local NewWorldFactionTile = class('NewWorldFactionTile', function()
    return NewBaseTileLuaInfo:call("create")
end)

function NewWorldFactionTile:create( index )
    CCLoadSprite:doResourceByCommonIndex(3, true)
    local tile = NewWorldFactionTile.new(index)
    if tile:initView(index) then
        return tile
    end
    return nil
end

function NewWorldFactionTile:ctor(index)
end

function NewWorldFactionTile:initView( index )
    registerNodeEventHandler(self)
	self:call("setCityIndex", index)
    self.cityIndex = index
    if self:call("initTile", true) == false then return false  end

    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    local tileServerId = cityInfo:getProperty("tileServerId")
    local crossFightSrcServerId = PlayerInfoController:getCrossFightSrcServerId()
    if (crossFightSrcServerId ~= tileServerId and tileServerId ~= PlayerInfoController:getSelfServerId())
    or not WorldController:call("isInSelfServer", tileServerId) then
        return
    end

    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    local curFactionState = self.m_ctrl:getFactionState()
    if curFactionState == FACTION_STATE.CLOSE_STATE 
    or curFactionState == FACTION_STATE.FINAL_AWARD_STATE then
        return
    end

    self.m_cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    self:call("addToParent")

    self:refreshView()
	return true
end

function NewWorldFactionTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)--名字
        self:call("setButtonState", index, state)--图片
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))--回调 
    end
    -- 日常状态
    if self.luaMap.state == "0" then
        self:call("setButtonCount", 1)
        setCallBack(getLang("110076"), 1, self.clickDetail, TileButtonState.ButtonInformation)-- 状态
    elseif self.luaMap.state == "1" then
        local factionOreOpen = CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_artillery_show")
        -- local factionOreOpen = true
        local btnCnt = factionOreOpen and 5 or 4
        if tonumber(self.luaMap.occupyFaction) == self.m_ctrl.factionNum then
            -- 自己方
            self:call("setButtonCount", btnCnt)
            setCallBack(getLang("9711735"), 2, self.clickTroopDetail, TileButtonState.ButtonCOSSoldireInfo)--部队详情
            setCallBack(getLang("110076"), 5, self.clickDetail, TileButtonState.ButtonInformation) -- 状态
            setCallBack(getLang("108728"), 4, self.onClickSurpport, TileButtonState.ButtonSupport) -- 士兵援助
            setCallBack(getLang("110067"), 3, self.clickTeamHelp, TileButtonState.ButtonRally)--组队援助
        else
            self:call("setButtonCount", btnCnt)
            setCallBack(getLang("110076"), 5, self.clickDetail, TileButtonState.ButtonInformation)--状态
            setCallBack(getLang("108722"), 2, self.clickDetect, TileButtonState.ButtonScout)--侦查
            setCallBack(getLang("108726"), 4, self.clickDeclareWar, TileButtonState.ButtonRally)--宣战
            setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
        end
        if factionOreOpen then
            setCallBack(getLang("9490011"), 1, self.clickArtilleryAttack, TileButtonState.ButtonArtilleryAttack)  --轰炸
        end
    elseif self.luaMap.state == "2" then
        -- 争夺结束
        self:call("setButtonCount", 1)
        setCallBack(getLang("110076"), 1, self.clickDetail, TileButtonState.ButtonInformation)-- 状态
    end
end

function NewWorldFactionTile:clickDetail()
	-- 详情
    self.m_ctrl:showDetailView()
    self:closeTile()
end

function NewWorldFactionTile:onEnter()
end

function NewWorldFactionTile:onExit()
end

function NewWorldFactionTile:clickDetect( ... )
    -- 侦查
    -- 破罩
    local detect = function ()
        WorldController:call("openScoutView", self.cityIndex)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        local protectCoverEft = self.m_ctrl:checkCurHasEffect("6957")-- 本轮古迹战斗不破罩
        if self:checkFenZhenRet() or protectCoverEft then
            detect()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(detect))
        end
    else
        detect()
    end
    self:closeTile()
end

function NewWorldFactionTile:closeTile()
	--关闭
    self = tolua.cast(self, "NewBaseTileLuaInfo")  
    self:call("closeThis")
end

function NewWorldFactionTile:clickDeclareWar( ... )
    self:clickTeamHelp()
end

function NewWorldFactionTile:clickAttack( ... )
    local warningTips = ToolController:call("getBeforeBattleWarning")
    local function doMarch()
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
        self:closeTile()
    end
    if warningTips ~= "" then
        local protectCoverEft = self.m_ctrl:checkCurHasEffect("6957")-- 本轮古迹战斗不破罩
        if self:checkFenZhenRet() or protectCoverEft then
            doMarch()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
        end
    else
        doMarch()
    end
end

function NewWorldFactionTile:clickTroopDetail( ... )
    -- 部队详情
    -- SoundController:call("playEffects", Music_Sfx_click_button)
    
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
    dict:setObject(CCString:create(uuid), "uuid")--marchId
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end

function NewWorldFactionTile:onClickSurpport( ... )
    local function doMarch()
        SoundController:call("playEffects", Music_Sfx_click_button)
        YuanJunTipView:call("openYuanYunView", self.cityIndex, self.m_cityInfo:getProperty("luaType"), 0)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    local isOpen = self.m_ctrl:isViewOpen()

    if warningTips ~= "" then
        local protectCoverEft = self.m_ctrl:checkCurHasEffect("6957")-- 本轮古迹战斗不破罩
        if self:checkFenZhenRet() or protectCoverEft then
            doMarch()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
        end
    else
        doMarch()
    end
end

function NewWorldFactionTile:goHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        dump("occur error")
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end

function NewWorldFactionTile:clickTeamHelp( ... )
    local function doTeamWar(  )
        local FactionRallyView = Drequire('game.NewWorld.FactionRallyView')
        local view = FactionRallyView:create(self.cityIndex, MarchMethodType.METHOD_CLASH_CIV_ATTACK)
        PopupViewController:addPopupView(view)
        self:closeTile()
    end

    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    local isOpen = self.m_ctrl:isViewOpen()

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        local protectCoverEft = self.m_ctrl:checkCurHasEffect("6957")-- 本轮古迹战斗不破罩
        if self:checkFenZhenRet() or protectCoverEft then
            doTeamWar()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doTeamWar))
        end
    else
        doTeamWar()
    end
end

function NewWorldFactionTile:clickArtilleryAttack()
    local function doArtilleryAttack(  )
        local param = {
            index = self.cityIndex,
            pointType = self.m_cityInfo:getProperty("luaType"),
        }
        local view = Drequire("game.artillery.ArtillerySelectView"):create(param)
        PopupViewController:addPopupView(view)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        local protectCoverEft = self.m_ctrl:checkCurHasEffect("6957")-- 本轮古迹战斗不破罩
        if self:checkFenZhenRet() or protectCoverEft then
            doArtilleryAttack()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doArtilleryAttack))
        end
    else
        doArtilleryAttack()
    end
end

function NewWorldFactionTile:checkFenZhenRet()
    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    local isS3Open = self.m_ctrl:isS3Open()
    local fightRebel = self.m_ctrl:getFactionFightRebel()
    if isS3Open and cityInfo:getProperty("luaType") == WorldCityType.WORLD_CUP_CLASH_CIVILIZATION then
        if isCrossServerNow() then
            return false
        else
            if fightRebel and fightRebel == "1" then
                return false
            else
                return true
            end
        end
    end
    return false
end

return NewWorldFactionTile
