local VoidBattlefieldKingdomListView = class("VoidBattlefieldKingdomListView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldKingdomListView.__index = VoidBattlefieldKingdomListView

local VoidBattlefieldKingdomListView_INIT = "VoidBattlefieldKingdomListView_INIT"
local CELL_WIDTH = 614
local CELL_HEIGHT = 282

function VoidBattlefieldKingdomListView:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")
    CCLoadSprite:call("loadDynamicResourceByName", "bank_new")
    local view = VoidBattlefieldKingdomListView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldKingdomListView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldKingdomListView:initView(param)
    -- 虚空战场跨服后ID
    self.serverId = 1
    if param.serverId ~= nil then
        self.serverId = param.serverId
    end
    -- 自己已经派往该王国的队伍数量
    self.ownMarchNum = 0
    self.maxMarchCount = 3
    -- 城堡和玩家等级限制
    self.cityLvLimit = 0
    self.playerLvLimit = 0
    -- 自己已经派入的龙和英雄的信息
    self.ownInVoidBattleFieldHeroList = {}
    self.ownInVoidBattleFieldDragonList = {}
    self.ui.m_kingdomListTips:setString(getLang("4514083"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopList, getLang("4514016"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopDispatch, getLang("115154"))
    
    return true
end

function VoidBattlefieldKingdomListView:refresh(param)
    if param then
        local tbl = dictToLuaTable(param)
        self.m_leftTime = 5
        self:update(0)

        dump(tbl, "VoidBattlefieldKingdomListViewlog", 10)

        if tbl.marchCount then
            self.ownMarchNum = tonumber(tbl.marchCount)
        end
        if tbl.maxMarchCount then
            self.maxMarchCount = tonumber(tbl.maxMarchCount)
        end

        if tbl.cityLvLimit then
            self.cityLvLimit = tonumber(tbl.cityLvLimit)
        end

        if tbl.playerLvLimit then
            self.playerLvLimit = tonumber(tbl.playerLvLimit)
        end

        if tbl.dragonInfo then
            self.ownInVoidBattleFieldDragonList = {}
            for k,v in pairs(tbl.dragonInfo) do
                table.insert( self.ownInVoidBattleFieldDragonList, #self.ownInVoidBattleFieldDragonList + 1, v.dragonId)
            end
        end
        if tbl.generalInfo then
            self.ownInVoidBattleFieldHeroList = {}
            for k,v in pairs(tbl.generalInfo) do
                table.insert( self.ownInVoidBattleFieldHeroList, #self.ownInVoidBattleFieldHeroList + 1, v.generalId)
            end
        end
        local dataTbl = tbl.armyinfo
        function sortDataList(a,b)
            return tonumber(a.armyNum) > tonumber(b.armyNum) 
        end
        table.sort(dataTbl,sortDataList)
        local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
        local dataTbl2 = {}
        for k,v in pairs(dataTbl) do
            v["serverId"] = self.serverId
            if selfServerId == tonumber(v.kingdomId) then
                v["isSelfServer"] = true
            else
                v["isSelfServer"] = false
            end
            table.insert(dataTbl2, #dataTbl2 + 1, v)
        end 

        if dataTbl2 == {} then
            self.ui.m_tipsNode:setVisible(true)
        else
            self.ui.m_tipsNode:setVisible(false)
        end

        -- dump(dataTbl, "log", 10)
        self.ui:setTableViewDataSource("m_listTableView", dataTbl2)
        local offset = nil
        if self.ui.m_listTableView then
            offset = self.ui.m_listTableView:getContentOffset()
        end
        if offset then
            self.ui.m_listTableView:setContentOffset(offset)
        end
    end
end

function VoidBattlefieldKingdomListView:onTouchBegan(x, y)
	
end

function VoidBattlefieldKingdomListView:onTouchMoved(x, y)

end

function VoidBattlefieldKingdomListView:onTouchEnded(x, y)

end

function VoidBattlefieldKingdomListView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(_lang("132023"))
    self:sendCmdGetData()
    registerScriptObserver(self, self.refresh, VoidBattlefieldKingdomListView_INIT)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function VoidBattlefieldKingdomListView:onExit()
    unregisterScriptObserver(self, VoidBattlefieldKingdomListView_INIT)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function VoidBattlefieldKingdomListView:update()
    if self.m_leftTime <=0 then
        self:sendCmdGetData()
    else
        self.m_leftTime = self.m_leftTime - 1
	end
end

function VoidBattlefieldKingdomListView:sendCmdGetData() 
    -- 请求命令
    local VoidBattlefieldArmyInfoCmd = Drequire("game.command.VoidBattlefieldArmyInfoCmd")
    local cmd = VoidBattlefieldArmyInfoCmd.create(self.serverId)
    cmd:send()
end

function VoidBattlefieldKingdomListView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldKingdomListView:onTipBtnClick()
    LuaController:call("showFAQ","45300")
    -- YesNoDialog:show(getLang("9401150")) 
end

function VoidBattlefieldKingdomListView:onClickTroopList()
    local params = {}
    params.viewType = VoidBattlefieldTroopListType.inOtherCountryDispatch 
    params.serverId = self.serverId
    params.ownMarchNum = self.ownMarchNum
    params.maxMarchCount = self.maxMarchCount
    params.cityLvLimit = self.cityLvLimit
    params.playerLvLimit = self.playerLvLimit
    local view = Drequire("game.VoidBattlefield.VoidBattlefieldTroopListView"):create(params)
    PopupViewController:call("addPopupInView", view)
end

function VoidBattlefieldKingdomListView:onClickTroopDispatch()
    if self:showDialogTips() then
	   return
	end

    local function march()
        GlobalData:call("shared"):setProperty("voidBattlefieldDragonList", self.ownInVoidBattleFieldDragonList)
        GlobalData:call("shared"):setProperty("voidBattlefieldHeroList", self.ownInVoidBattleFieldHeroList)

		local index = WorldController:call("getIndexByPoint", ccp(VoidBattlefieldPoint.pointX,VoidBattlefieldPoint.pointY))
        WorldController:call("openMarchDeploy", index, 0, 0, 29, -1, "", 0, 1.0, 0, false, 0, 0, self.serverId)
    end
    march()
end

function VoidBattlefieldKingdomListView:showDialogTips() 
	-- 城堡等级
	local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
	mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
	if mainCityLv < self.cityLvLimit then
		LuaController:flyHint("", "", _lang_1("4514127", tostring(self.cityLvLimit)))
		return true
	end 

	--领主等级
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local level = playerInfo:getProperty("level")
	if level < self.playerLvLimit then
		LuaController:flyHint("", "", _lang_1("4514128", tostring(self.playerLvLimit)))
		return true
	end 

	-- 每个战场最多可派遣3支部队
    if self.ownMarchNum >= self.maxMarchCount then
		LuaController:flyHint("", "", _lang_1("4514118", tostring(self.maxMarchCount)))
        return true
    end

    return false
end

function VoidBattlefieldKingdomListView:cellSizeForTable(tab, idx)
	return CELL_WIDTH,CELL_HEIGHT
end

return VoidBattlefieldKingdomListView