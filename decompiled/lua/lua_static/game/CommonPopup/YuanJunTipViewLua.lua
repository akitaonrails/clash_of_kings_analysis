-- YuanJunTipViewLua
local YuanJunTipViewLua = class("YuanJunTipViewLua", function() return PopupBaseView:create() end)
YuanJunTipViewLua.__index = YuanJunTipViewLua

function YuanJunTipViewLua:create(param)
	local view = YuanJunTipViewLua.new()
	Drequire("game.CommonPopup.YuanJunTipViewLua_ui"):create(view, 1)
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function YuanJunTipViewLua:initView(param)
    self.m_index = param.pointId
    self.cityType = param.cityType or -1
    self.haveOwner = param.haveOwner or 0
    self.param = param

    if param.openYuanYunView then
        local state = self:openYuanYunView(param)
        return state
    end

    self.ui.m_titleText:setString(_lang("115151"))
    self.ui.m_tipTxt1:setString(_lang("115152"))
    self:setTipTxtShow()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, _lang("cancel_btn_label"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, _lang("115154"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_helpBtn, _lang("250085"))
    self.m_current = 0
    self.m_maxSoldier = 0
    self.ui.m_numNode:setVisible(false)
    self.ui.m_sendBtn:setEnabled(false)

    local cityInfo = WorldController:call("getCityInfoByIndex", param.pointId)
    if cityInfo then
        if cityInfo.luaType == WorldCityType.tile_civi_miracle then
            local buildId = info:getProperty("m_allianceMiracleInfo"):getProperty("buildConfigId")
            local buildLevel = CCCommonUtilsForLua:getPropByIdGroup("alliance_building", buildId, "level")
            buildLevel = atoi(buildLevel)
            --没完全建好显示求助按钮 顶部对应4级
            if buildLevel < 4 then
                self.ui.m_helpBtn:setVisible(true)
            end
        elseif cityInfo.luaType == WorldCityType.nationalwar_buff_building then
            local dataMap = cityInfo:call("getLuaMap")
            local buildId = dataMap.configId
            local buildName = CCCommonUtilsForLua:getPropByIdGroup("ek_building", buildId, "building_dialog")
            self.ui.m_tipTxt2:setString(_lang_1("140186", buildName))
        elseif cityInfo.luaType == WorldCityType.SA_CHANCEL 
            or cityInfo.luaType == WorldCityType.SA_TOWER_CURSE
            or cityInfo.luaType == WorldCityType.SA_SPRING then
            local dataMap = cityInfo:call("getLuaMap")
            local buildId = dataMap.sa_build_id
            local buildName = CCCommonUtilsForLua:getPropByIdGroup("sa_king_building", buildId, "building_dialog")
            self.ui.m_tipTxt2:setString(_lang_1("140186", buildName))
        elseif cityInfo.luaType == WorldCityType.WORLD_CUP_CLASH_CIVILIZATION then
            self.ui.m_tipTxt2:setString(_lang("52248031"))
        elseif cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_OUTER_GATE 
            or cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_INNER_GATE
            or cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_GATE_WAY
            or cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_GODDESS
            or cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_STRONGPOINT
            or cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_TAX_STATION
            or cityInfo.luaType == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE
            or cityInfo.luaType == WorldCityType.SKY_STRONGPOINT2
            or cityInfo.luaType == WorldCityType.SKY_RESOURCE
            or cityInfo.luaType == WorldCityType.SKY_SUPER_MONSTER then
            --获得天空战场建筑的名字 移动点用其他UI
            local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
		    local name,pic,scale,x,y= SkyBattlefieldController:getNameAndPic(tonumber(cityInfo.luaType) )
            self.ui.m_tipTxt2:setString(name)
        elseif (cityInfo.luaType>=WorldCityType.Crystal and cityInfo.luaType <= WorldCityType.TransferPoint)
            or cityInfo.luaType == WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY
            or cityInfo.luaType == WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER
            or cityInfo.luaType == WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION then
            local result = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():getBuildNameByType(self.cityType)
            self.ui.m_tipTxt2:setString(_lang_1("140186", result))
        end
    end

    self:getData()
	return true
end

function YuanJunTipViewLua:getData(callback)
    local reinforceType="al.ref.cnt"
    local params = {{"point",CCInteger:create(atoi(self.m_index))}}
    if self.cityType~=-1 and self.cityType ~= WorldCityType.Civilization_castle then
        reinforceType = "get.target.simple.troops"
        params = {{"pointId",CCInteger:create(atoi(self.m_index))}}
    end
    utils.requestServer(reinforceType,params,nil,function ( tbl )
       self:getDataBack(tbl)
    end)
end

function YuanJunTipViewLua:getDataBack(tbl)
    dump(tbl, "getDataBack")
    if self.cityType~=-1 and self.cityType ~= WorldCityType.Civilization_castle then
        m_current = tonumber(tbl.currSoldiers)
        m_maxSoldier = tonumber(tbl.maxSoldiers)
        if m_maxSoldier==0 then
            m_maxSoldier = TroopsController:call("getInstance"):call("getMaxSoilder")
        end
    else
        m_current = tonumber(tbl.forces)
        m_maxSoldier = tonumber(tbl.max)
    end
    self.m_current = m_current
    self.m_maxSoldier = m_maxSoldier
    
    local str = CC_CMDITOA(m_current)
    str = str .. "/" .. CC_CMDITOA(m_maxSoldier)
    self.ui.m_numTxt:setString(str)
    if m_maxSoldier<=0 then
        self.ui.m_numNode:setVisible(false)
        self.ui.m_sendBtn:setEnabled(false)
        self.ui.m_tipTxt1:setString(_lang("115174"))
        self.ui.m_tipTxt1:setColor(cc.RED)
    else
        self.ui.m_numNode:setVisible(true)
    end
    local gapNum = m_maxSoldier - m_current
    self.ui.m_sendBtn:setEnabled(gapNum>0)
end

function YuanJunTipViewLua:openYuanYunView(param)
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")
    if current >= max then
        WorldController:call("showMarchAlert", max)
        return false
    end
    local cityType = param.cityType
    local haveOwner = param.haveOwner
    if param.pointId<0 then
        return false
    end
    
    return true
end

function YuanJunTipViewLua:onEnter()
end

function YuanJunTipViewLua:onExit()
end

function YuanJunTipViewLua:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function YuanJunTipViewLua:onTouchMoved(x, y)
end

function YuanJunTipViewLua:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        PopupViewController:call("removePopupView", self)
    end
end

function YuanJunTipViewLua:setTipTxtShow()
    local tipTxtConfig = {
        {WorldCityType.Throne, _lang_1("140188", _lang("110172"))},  --Throne 王座
        {WorldCityType.Trebuchet, _lang_1("140188", _lang("110081"))},  --Trebuchet  投石机
        {WorldCityType.Tile_allianceArea, _lang_1("140186", _lang("115357"))},  --Tile_allianceArea  联盟堡垒
        {WorldCityType.tile_superMine, _lang_1("140186", _lang("115373"))},  --tile_superMine  超级矿
        {WorldCityType.tile_tower, _lang_1("140186", _lang("115582"))},  --tile_tower  联盟箭塔
        {WorldCityType.tile_wareHouse, _lang_1("140186", _lang("115364"))},  --tile_wareHouse     联盟仓库
        {WorldCityType.tile_hospital, _lang_1("140186", _lang("4501000"))},  --tile_hospital 联盟医院
        {WorldCityType.TERRITORY_RESOURECE_BUILD, _lang_1("140186", _lang("672219"))},--村庄
        {WorldCityType.TERRITORY_RESOURECE_STONE, _lang_1("140186", _lang("672243"))},--石料场
        {WorldCityType.TERRITORY_NEVERLAND_RANCH, _lang_1("140186", _lang("52660662"))},--石料场
        {WorldCityType.tile_flagsbuilding, _lang_1("140186", _lang("115534"))},  --tile_flagsbuilding 联盟国旗
        {WorldCityType.tile_Cannon, _lang_1("140186", _lang("164147"))},  --tile_Cannon 联盟大炮
        {WorldCityType.KingdomMiracle, _lang_1("140186", _lang("165009"))},  --KingdomMiracle
        {WorldCityType.KingdomAttBuilding, _lang_1("140186", _lang("190500"))},  --KingdomAttBuilding
        {WorldCityType.KingdomDefBuilding, _lang_1("140186", _lang("190501"))},  --KingdomDefBuilding
        {WorldCityType.NeutralLand_Tower, _lang_1("140186", _lang("165009"))},  --NeutralLand_Tower
        {WorldCityType.Civilization_castle, _lang_1("140188", _lang("310000"))},  --Civilization_castle
        {WorldCityType.tile_civi_miracle, _lang_1("140186", _lang("250000"))},  --tile_civi_miracle
        {WorldCityType.crossthrone_blessing_tower, _lang_1("140186", _lang("138617"))},  --crossthrone_blessing_tower
        {WorldCityType.crossthrone_curse_tower, _lang_1("140186", _lang("138621"))},  --crossthrone_curse_tower
        {WorldCityType.nationalwar_buff_building, _lang_1("140186", _lang("165009"))},  --nationalwar_buff_building
        {WorldCityType.tile_shelter, _lang_1("140186", _lang("624832"))},  --tile_shelter
        {WorldCityType.tile_statue, _lang_1("140186", _lang("624856"))},  --tile_statue
        {WorldCityType.CrossThroneBuff, _lang_1("140186", _lang("138617"))}, --霸主战buff建筑
        {WorldCityType.SA_THRONE, _lang_1("140188", _lang("80000150"))},  --SA_THRONE 海域王座
        {WorldCityType.SA_TREBUCHET, _lang_1("140188", _lang("80000059"))},  --SA_TREBUCHET  海域投石机
        {WorldCityType.SA_KING_THRONE, _lang_1("140188", _lang("110172"))},  --SA_KING_THRONE 新海域海王阶段王座
        {WorldCityType.SA_KING_TREBUCHET, _lang_1("140188", _lang("110081"))},  --SA_KING_TREBUCHET  新海域海王阶段投石机
    }
    self.ui.m_tipTxt2:setString(_lang("115153"))
    for key, value in pairs(tipTxtConfig) do
        if value[1] == self.cityType then
            self.ui.m_tipTxt2:setString(value[2])
            break
        end
    end
    if (self.cityType>=WorldCityType.Crystal and self.cityType <= WorldCityType.TransferPoint)
       or self.cityType == WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY
       or self.cityType == WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER
       or self._cityType == WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION then
        local result = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():getBuildNameByType(self.cityType)
        self.ui.m_tipTxt2:setString(_lang_1("140186", result))
    end
end

function YuanJunTipViewLua:onSendClick()
    local pointId = self.m_index
    local gapNum = self.m_maxSoldier - self.m_current
    local teamMode = GlobalData:call("shared"):getProperty("teamMode")

    if self.cityType == WorldCityType.Civilization_castle then
        WorldController:call("openMarchDeploy", pointId, 1, gapNum, MarchMethodType.CIVILIZATION_AID)
    elseif self.cityType == WorldCityType.tile_civi_miracle then
        WorldController:call("openMarchDeploy", pointId, 1, gapNum, -1)
    elseif self.cityType ==-1 then 
        local serverType = GlobalData:call("shared"):getProperty("serverType")
        local isSkyServer = (serverType ==  ServerType.SERVER_SKY_BATTLEFIELD or serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST)
        if isSkyServer then
            WorldController:call("openMarchDeploy", pointId, 1, gapNum, MarchMethodType.SKY_CAMP_REINFORCE)
        else
            WorldController:call("openMarchDeploy", pointId, 1, gapNum, MarchMethodType.MethodYuanSolider)
        end
    elseif self.cityType == WorldCityType.craft_building then
        WorldController:call("openMarchDeploy", pointId, 1, gapNum, MarchMethodType.MethodTeamRally, -1)
    elseif teamMode and self.cityType == WorldCityType.Throne then
        WorldController:call("openMarchDeploy", pointId, 1, gapNum, MarchMethodType.MethodTeamRally, -1)
    elseif self.cityType == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
        local carriageInfo = self.param.carriageInfo
        local param = {
            uuid = carriageInfo.uuid,
            type = -179,
            msgKey = "DBTW_CARRIAGE_ATTACK",
            targetIndex = atoi(carriageInfo.realIndex),
        }
        DBTerritorialWarController.getInstance().carrCtl:openBattleView(param)
    else
        WorldController:call("openMarchDeploy", pointId, self.haveOwner, gapNum)
    end
    
    PopupViewController:call("removePopupView", self)
end

function YuanJunTipViewLua:onCancelClick()
   PopupViewController:call("removePopupView", self)
end

function YuanJunTipViewLua:onHelpClick()
    local t = {}
    t.helpType = 2
    onFireEvent("shareCiviMiracleHelp", t)
end

function YuanJunTipViewLua:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return YuanJunTipViewLua