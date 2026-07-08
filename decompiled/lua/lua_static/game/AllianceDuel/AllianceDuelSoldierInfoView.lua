-- 联盟对决士兵驻守界面
local AllianceDuelSoldierInfoView = class("AllianceDuelSoldierInfoView",
	function()
		return PopupBaseView:create()
	end
)

function AllianceDuelSoldierInfoView:create(params)
	local view = AllianceDuelSoldierInfoView.new()
	Drequire("game.AllianceDuel.AllianceDuelSoldierInfoView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function AllianceDuelSoldierInfoView:initView(params)
	self.m_params = params
	self.m_state = 1
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	-- self.ui.m_titleLabel:setString(getLang("9200783"))
	self.m_isEnemy = params.isEnemy
	self.ui.m_btnBack:setVisible(self.m_isEnemy == 0)
	self:sendCmdGetData(params)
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

	return true
end

function AllianceDuelSoldierInfoView:sendCmdGetData(params)
	if self.m_isEnemy == 1 then
		self.adCtrl:requestData(self.adCtrl:getMsgStr("enemyPoint"), params)
	else
		self.adCtrl:requestData(self.adCtrl:getMsgStr("point"), params)
	end
end

-- 解析部队信息
function AllianceDuelSoldierInfoView:analysisData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDuelSoldierInfoView:analysisData", 10)

	if tbl.armyInfo then
		self.ui.m_desLabel1:setString(tbl.armyInfo.name)
		local totalSoldierNum = 0

		self.m_data = {}
		if tbl.armyInfo.generalId and tbl.armyInfo.generalLevel then
			local tempInfo = {
				itemId = tbl.armyInfo.generalId,
				itemNum = tonumber(tbl.armyInfo.generalLevel),
				itemType = 1,
			}
			table.insert(self.m_data, #self.m_data + 1, tempInfo)
		end
		if tbl.armyInfo.aormationId and  tbl.armyInfo.aormationLevel then
			local tempInfo = {
				itemId = tbl.aormationId,
				itemNum = tonumber(tbl.armyInfo.aormationLevel),
				itemType = 2,
			}
			table.insert(self.m_data, #self.m_data + 1, tempInfo)
		end
		if tbl.armyInfo.soldiers then
			for key,value in pairs (tbl.armyInfo.soldiers) do
				totalSoldierNum = totalSoldierNum + tonumber(value.count)
				local tempInfo = {
					itemId = value.armyId,
					itemNum = tonumber(value.count),
					itemType = 3,
				}
				table.insert(self.m_data, #self.m_data + 1, tempInfo)
			end
		end

		self.ui.m_desLabel2:setString(getLang("102100", totalSoldierNum))

		local dataNew = {}
		local oneArrData = {}
		for i=1, #self.m_data do
			if i%2 == 0 then
				table.insert( oneArrData, #oneArrData + 1, self.m_data[i] )
				table.insert( dataNew, #dataNew + 1, oneArrData )
				oneArrData = {}
			else
				table.insert( oneArrData, #oneArrData + 1, self.m_data[i] )
				if i == #self.m_data then
					table.insert( dataNew, #dataNew + 1, oneArrData )
					oneArrData = {}
				end
			end
		end

		self.ui:setTableViewDataSource("m_listTableView", dataNew)
	else
		self.ui.m_desLabel1:setString(getLang("110090"))
	end

	self:setButtonStatus(tbl)
end

function AllianceDuelSoldierInfoView:onEnter( )
	local function callback1(params)
		self:analysisData(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'MsgAllianceDuelPointCommand')

	-- registerScriptObserver(self, self.onCloseButtonClick, "MsgAllianceDuelDetectEnemyArrangeFinish")
end

function AllianceDuelSoldierInfoView:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgAllianceDuelPointCommand")
	-- unregisterScriptObserver(self, "MsgAllianceDuelDetectEnemyArrangeFinish")
end

function AllianceDuelSoldierInfoView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AllianceDuelSoldierInfoView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AllianceDuelSoldierInfoView:onCloseButtonClick()
	self:call("closeSelf")
end

-- 各个状态下按钮显示
function AllianceDuelSoldierInfoView:setButtonStatus(tbl )
	if tbl.empty and tbl.empty == "1" then -- 无人占领
		if self.adCtrl:getOccupyIndex() >= 0 then -- 移动
			self.m_state = 2
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, getLang("4515008"))
		else -- 占领
			self.m_state = 1
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, getLang("623932"))
		end
	else
		if self.m_params.pointIndex == self.adCtrl:getOccupyIndex() then -- 自己占领
			self.m_state = 3
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, getLang("623933"))
		else -- 他人占领
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, getLang("623934"))
			if self.adCtrl:isAllianceLeader() then -- 盟主遣返
				self.m_state = 4
				self.ui.m_btnBack:setEnabled(true)

				-- 盟主换防
				self.ui.m_btnBack:setPositionX(-120)
				self.ui.m_btnExchange:setVisible(true)
			else
				self.ui.m_btnBack:setEnabled(false)
			end
		end
	end
end

-- 按钮操作
function AllianceDuelSoldierInfoView:onClickBack()
	if self.m_state == 1 then -- 无人占领
		self:march()
	elseif self.m_state == 2 then -- 移动
		local function confirm()
			self.adCtrl:requestData(self.adCtrl:getMsgStr("move"), self.m_params)
			self:call("closeSelf")
		end
		YesNoDialog:show(_lang("623935"), confirm)
	elseif self.m_state == 3 then -- 自己占领-- 收兵
		self.adCtrl:requestData(self.adCtrl:getMsgStr("retreat"), self.m_params)
		self:call("closeSelf")
	elseif self.m_state == 4 then -- 他人占领
		if self.adCtrl:isAllianceLeader() then -- 盟主遣返
			self.adCtrl:requestData(self.adCtrl:getMsgStr("remove"), self.m_params)
		end
		self:call("closeSelf")
	end
end

function AllianceDuelSoldierInfoView:onClickExchange()
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("1"), "isBegin")
	dict:setObject(CCString:create(tostring(self.m_params.pointIndex)), "fromIndex")
	CCSafeNotificationCenter:postNotification("msgAllianceDuelExchangeTroops",dict)
	self:call("closeSelf")
end

-- 此处复用竞技场的派兵逻辑
function AllianceDuelSoldierInfoView:march()
	-- 先强制调lua出征界面解决世界地图不能出征bug
	local view = Drequire("game.CommonPopup.BattleView"):createViewForAllianceDuel(-69, self.m_params.pointIndex) 
	if view ~= nil then
		PopupViewController:call("addPopupInView", view)
	end
	self:call("closeSelf")
end

return AllianceDuelSoldierInfoView