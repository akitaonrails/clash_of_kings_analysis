-- 盟主封赏记录
local AllianceDuelGiveRewardRecordView = class("AllianceDuelGiveRewardRecordView",
	function()
		return PopupBaseView:create()
	end
)

function AllianceDuelGiveRewardRecordView:create()
	local view = AllianceDuelGiveRewardRecordView.new()
	Drequire("game.AllianceDuel.AllianceDuelGiveRewardRecordView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function AllianceDuelGiveRewardRecordView:initView()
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

	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("awardRecord"))

	return true
end

function AllianceDuelGiveRewardRecordView:refreshView(dict)
    if dict then
		local tbl = dictToLuaTable(dict)
		-- dump(tbl, "AllianceDuelGiveRewardRecordView:refreshView", 10)
		if tbl.awardRecord then
			local sourceData = {}
			for i=1, #tbl.awardRecord do 
				local oneData = tbl.awardRecord[i]
				if oneData.award ~= "" then
					table.insert( sourceData, #sourceData + 1,  oneData)
				end
			end
			self.ui:setTableViewDataSource("m_listTableView", sourceData)
		end
	end
end

function AllianceDuelGiveRewardRecordView:onEnter( )
	local function callback1(pObj) self:refreshView(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgAllianceDuelAwardRecordCommand")
end

function AllianceDuelGiveRewardRecordView:onExit( )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MsgAllianceDuelAwardRecordCommand")
end

function AllianceDuelGiveRewardRecordView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AllianceDuelGiveRewardRecordView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AllianceDuelGiveRewardRecordView:onCloseButtonClick()
	self:call("closeSelf")
end

return AllianceDuelGiveRewardRecordView