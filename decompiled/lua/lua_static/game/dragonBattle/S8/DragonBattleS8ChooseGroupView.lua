-- s8选择时间界面
local DragonBattleS8ChooseGroupView = class("DragonBattleS8ChooseGroupView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS8ChooseGroupView:create()
	local view = DragonBattleS8ChooseGroupView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChooseGroupView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function DragonBattleS8ChooseGroupView:initView()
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
	for k=1, 12 do
		local value = {}
		value.txt = string.format( "%d:00-%d:00", (k-1)*2, k*2)
		value.isChoose = 0
		value.fn = function ()
			self:updateData(k)
		end
		table.insert( self.sourceData, #self.sourceData+1,value)
	end

	self.ui:setTableViewDataSource("m_listTableView", self.sourceData)
	
	return true
end

function DragonBattleS8ChooseGroupView:updateData(index)
	if self.sourceData[index].isChoose == 1 then
		self.sourceData[index].isChoose = 0
		table.remove( self.chooseData, table.findVar(self.chooseData, index))
	else
		if #self.chooseData >= 3 then
			return
		else
			self.sourceData[index].isChoose = 1
			table.insert( self.chooseData, #self.chooseData+1, index )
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

function DragonBattleS8ChooseGroupView:onEnter( )
	
end

function DragonBattleS8ChooseGroupView:onExit( )
	
end

function DragonBattleS8ChooseGroupView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS8ChooseGroupView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS8ChooseGroupView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS8ChooseGroupView:onClickConfirm()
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
		YesNoDialog:show(getLang('10200505'), confirmFunc) 
		
	end
end

return DragonBattleS8ChooseGroupView