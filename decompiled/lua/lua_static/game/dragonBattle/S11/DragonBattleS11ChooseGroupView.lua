-- 巨龙榜报名选择时段（s11选择时间界面）
local DragonBattleS11ChooseGroupView = class("DragonBattleS11ChooseGroupView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS11ChooseGroupView:create()
	local view = DragonBattleS11ChooseGroupView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ChooseGroupView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function DragonBattleS11ChooseGroupView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.sourceData = {}
	self.chooseData = {}
	
	for k=1, 4 do
		local value = {}
		value.rowIdx = k
		value.isChooseArr = {0,0,0}
		value.fn = function (btnIdx)
			self:updateData(k,btnIdx)
		end
		table.insert( self.sourceData, #self.sourceData+1,value)
	end

	self.ui:setTableViewDataSource("m_listTableView", self.sourceData)

	return true
end

function DragonBattleS11ChooseGroupView:updateData(index, btnIdx)
	local value = self.sourceData[index]
	local isChoose = value.isChooseArr[btnIdx] or 0
	local tempChooseArr = value.isChooseArr
	local k = (index-1)*3+btnIdx
	if isChoose == 1 then
		tempChooseArr[btnIdx] = 0
		self.sourceData[index].isChooseArr = tempChooseArr
		
		table.remove( self.chooseData, table.findVar(self.chooseData, k))
	else
		if #self.chooseData >= 3 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525633"))
			return
		else
			tempChooseArr[btnIdx] = 1
			self.sourceData[index].isChooseArr = tempChooseArr
			table.insert( self.chooseData, #self.chooseData+1, k )
		end
	end

	local offset = nil
	if self.ui.m_listTableView then
		offset = self.ui.m_listTableView:getContentOffset()
	end
	self.ui:setTableViewDataSource("m_listTableView", self.sourceData)
	if offset then
		self.ui.m_listTableView:setContentOffset(offset)
	end
end

function DragonBattleS11ChooseGroupView:onEnter( )
	
end

function DragonBattleS11ChooseGroupView:onExit( )
	
end

function DragonBattleS11ChooseGroupView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS11ChooseGroupView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS11ChooseGroupView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS11ChooseGroupView:onClickConfirm()
	if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return 
	end

	if not self.dbs8Ctrl:operationAuthority() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200383"))
        return 
	end
	
	if #self.chooseData > 0 then
		local index = ""
		for k, v in ipairs(self.chooseData) do
			if index ~= "" then
				index = string.format( "%s;%s",index, v)
			else
				index = v
			end
		end

		local function confirmFunc ()
			utils.requestServer( 'dragonBattle8.apply', {{"index",CCString:create(index)}}, nil, function ( tbl )
				-- utils.dump( tbl, 'dragonBattle8.apply,,,' , 10)
				postNotification("MsgDragonBattle8Apply")
			end )
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200425"))
			self:call("closeSelf") 
		end
		YesNoDialogExp(nil, getLang('10200505'), confirmFunc, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
	end
end

return DragonBattleS11ChooseGroupView