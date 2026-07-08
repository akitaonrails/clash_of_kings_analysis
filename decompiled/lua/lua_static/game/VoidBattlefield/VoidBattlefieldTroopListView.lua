local VoidBattlefieldTroopListView = class("VoidBattlefieldTroopListView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldTroopListView.__index = VoidBattlefieldTroopListView

local CELL_WIDTH = 640
local CELL_HEIGHT = 260

function VoidBattlefieldTroopListView:create(param)
    local view = VoidBattlefieldTroopListView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldTroopListView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldTroopListView:initView(param)
	self.isShow = true
	self.serverId = param.serverId
	self.attactId = param.attactId
	self.viewType = param.viewType
	self.ownMarchNum = param.ownMarchNum
	self.maxMarchCount = param.maxMarchCount
	self.cityLvLimit = param.cityLvLimit
	self.playerLvLimit = param.playerLvLimit
	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopDispatch, getLang("115154"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopAggregation, getLang("108582"))

	self.openType = 1
	if self.viewType == VoidBattlefieldTroopListType.inOtherCountryDispatch then
		self.ui.m_btnTroopDispatch:setVisible(true)
		self.ui.m_btnTroopAggregation:setVisible(true)
		self.openType = 2
	else 
		self.ui.m_btnTroopDispatch:setVisible(false)
		self.ui.m_btnTroopAggregation:setVisible(false)
		self.openType = 1
	end
	
	self:sendCmdGetData()
	
    return true
end

function VoidBattlefieldTroopListView:onTouchBegan(x, y)
	
end

function VoidBattlefieldTroopListView:onTouchMoved(x, y)

end

function VoidBattlefieldTroopListView:onTouchEnded(x, y)

end

function VoidBattlefieldTroopListView:sendCmdGetData() 
	-- 请求命令
	local VoidBattlefieldUserInfoCmd = Drequire("game.command.VoidBattlefieldUserInfoCmd")
	local cmd = VoidBattlefieldUserInfoCmd.create(self.openType, self.serverId)
	cmd:send()
end

function VoidBattlefieldTroopListView:reloadData(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "VoidBattlefieldTroopListView:reloadData", 10)
	self.m_data = {}
	if not tbl.armyinfo then 
		self.ui:setTableViewDataSource("m_listTableView", self.m_data)
		return 
	end 
	
	for k,v in pairs (tbl.armyinfo) do
		v["serverId"] = self.serverId
		v.viewType = self.viewType
		v.attactId = self.attactId
		table.insert( self.m_data, #self.m_data + 1, v )
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	local offset = nil
    if self.ui.m_listTableView then
        offset = self.ui.m_listTableView:getContentOffset()
    end
    if offset then
        self.ui.m_listTableView:setContentOffset(offset)
    end
end

function VoidBattlefieldTroopListView:refresh(params)
	local tbl = dictToLuaTable(params)
	LuaController:flyHint("", "", _lang("4514066"))
	dump(tbl, "VoidBattlefieldArmyBackCmd.refresh", 10)

	-- 刷新通用数据
	self.ownMarchNum = self.ownMarchNum - 1
	
	if tbl.dragonId then
		local temp1 = GlobalData:call("shared"):getProperty("voidBattlefieldDragonList")
		local temp2 = {} 
		for k,v in pairs(temp1) do
			if tbl.dragonId == v then
				
			else
			   table.insert( temp2, #temp2 + 1, v )
			end
		end
		GlobalData:call("shared"):setProperty("voidBattlefieldDragonList", temp2)
	end

	if tbl.generalId then
		local temp1 = GlobalData:call("shared"):getProperty("voidBattlefieldHeroList")
		local temp2 = {} 
		for k,v in pairs(temp1) do
			if tbl.generalId == v then
				
			else
				table.insert( temp2, #temp2 + 1, v )
			end
		end
		GlobalData:call("shared"):setProperty("voidBattlefieldHeroList", temp2)
	end

	-- 刷新VoidBattlefieldTroopListView数据
	self:sendCmdGetData()
end

function VoidBattlefieldTroopListView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(_lang("4514016"))
	local function callback1(params) self:reloadData(params) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "VoidBattlefieldTroopListView_INIT")

	local function callback2(params) self:refresh(params) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "VoidBattlefieldArmyBackCmd")
end

function VoidBattlefieldTroopListView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "VoidBattlefieldTroopListView_INIT")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "VoidBattlefieldArmyBackCmd")
end

function VoidBattlefieldTroopListView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldTroopListView:onTipBtnClick()
    LuaController:call("showFAQ","45300")
    -- YesNoDialog:show(getLang("9401150")) 
end

function VoidBattlefieldTroopListView:onClickTroopDispatch()
	if self:showDialogTips() then
	   return
	end
	local function march()
		local index = WorldController:call("getIndexByPoint", ccp(VoidBattlefieldPoint.pointX,VoidBattlefieldPoint.pointY))
        WorldController:call("openMarchDeploy", index, 0, 0, 29, -1, "", 0, 1.0, 0, false, 0, 0, self.serverId)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(march))
    else
        march()
    end
end

function VoidBattlefieldTroopListView:showDialogTips() 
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

function VoidBattlefieldTroopListView:onClickTroopAggregation()
	--功能尚未开放
	LuaController:flyHint("", "", getLang("114078")) 
end

function VoidBattlefieldTroopListView:cellSizeForTable(tab, idx)
	return CELL_WIDTH,CELL_HEIGHT
end

return VoidBattlefieldTroopListView