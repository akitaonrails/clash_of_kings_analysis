local PlayerSearchListView = class("PlayerSearchListView", function() return PopupBaseView:call("create") end)
PlayerSearchListView.__index = PlayerSearchListView

function PlayerSearchListView:create(dataTbl, specified)
	return PlayerSearchListView.new(dataTbl, specified)
end

function PlayerSearchListView:ctor(dataTbl, specified)
	Drequire("game.Spy.PlayerSearchListView_ui"):create(self, 1)
	self.m_info = dataTbl
	self.m_item = self.m_info.item
	self.m_data = self.m_info.data
	self.specified = specified or false
	self.listData = {}
	self:initView()
end

function PlayerSearchListView:initView()
	if nil == self.m_info then return end
	if nil == self.m_info.data then return end
	
	self.ui.m_titleLabel:setString(getLang("9440151"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("108539"))
	
	self:initText()

	local function selectCallback(uid)
		return self.select_uid == uid
	end

	for k ,v in pairs(self.m_data) do
        self.listData[#self.listData + 1] = {
           name = v.name,
           uid = v.uid,
		   item = self.m_item,
		   sCb = selectCallback,
        }
	end
	
	if self.specified then
		self.selectUserData = self.listData[1]
		self.select_uid = self.selectUserData.uid
		self.select_name = self.selectUserData.name
		LogController:call("postEventLog", "search_by_roleView")
	end

	self.ui:setTableViewDataSource("m_listTableView", self.listData)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function PlayerSearchListView:initText()

end

function PlayerSearchListView:getSelectDataCallBack(ref)
	if nil == ref then  return end
	self.selectUserData = {}
	self.selectUserData = dictToLuaTable(ref)
	self.select_uid = self.selectUserData.uid
	self.select_name = self.selectUserData.name

	CCSafeNotificationCenter:postNotification("playersearchlist.refresh2")
end

function PlayerSearchListView:onClickCloseBtn()
	 PopupViewController:call("removePopupView",self)
end

function PlayerSearchListView:getDataCallBack(dict)
	
	local info = {}
	local info = dictToLuaTable(dict)
	dump(info,"PlayerSearchListView:getDataCallBack info~~~~")
	local dataTbl = {}
	dataTbl.time = info.time
	dataTbl.location = info.location
	dataTbl.name = self.select_name
	-- dump(dataTbl , "PlayerSearchListView:getDataCallBack dataTbl")
	-- MyPrint("PlayerSearchListView:getDataCallBack self.m_item", self.m_item)
	if tonumber(self.m_item) == 212054 then -- 位置侦查
		if dataTbl.location then
			local view = Drequire("game.Spy.LocationSpyView"):create(dataTbl)
			PopupViewController:addPopupView(view)
		else 
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440162"))--9440162=您查找的领主暂无坐标
		end
	elseif tonumber(self.m_item) == 212055 then -- 保护罩侦查
		-- dump(dataTbl,"game.Spy.ProtectionSpyView dataTbl")
		local view = Drequire("game.Spy.ProtectionSpyView"):create(dataTbl)
		PopupViewController:addPopupView(view)
	end

	-- [awen] 如果是英雄使用的技能，则刷新英雄
	if info.generallist then
		HeroManager.initHeroInfo(dict)
		CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
		if self.needNotify then
			CCSafeNotificationCenter:call("postNotification", "msg_post_use_skill_result")
		end
	end
end

function PlayerSearchListView:onOkBtnClick(  )
	local function laFunc(dict)
		self:getDataCallBack(dict)
	end
	if nil == self.selectUserData then
		return
	else
		-- [awen]如果有英雄信息，则认为是英雄使用的技能
		if self.m_info.generalId and self.m_info.skillId then
			local cmd = Drequire("game.command.SpyCmd").create("player.spy", tostring(self.select_name), tostring(self.select_uid), tostring(self.m_item), laFunc, self.m_info.generalId, self.m_info.skillId)
			cmd:sendAndRelease()
		else
			-- MyPrint("PlayerSearchListView:onOkBtnClick",tostring(self.select_name),tostring(self.select_uid),tostring(self.m_item))
			if tonumber(self.m_item) == 212054 or tonumber(self.m_item) == 212055 then
				local toolInfo = ToolController:call("getToolInfoForLua", atoi(self.m_item))
				if toolInfo then
					local cnt = toolInfo:call("getCNT")
					if cnt <= 0 then
						local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
						local view = ItemGetMethodView:create(tonumber(self.m_item))
						PopupViewController:call("addPopupView", view)
						return 
					end
				end

				local cmd = Drequire("game.command.SpyCmd").create("player.spy", tostring(self.select_name), tostring(self.select_uid), tostring(self.m_item), laFunc)
				cmd:sendAndRelease()
			end
		end
	end
end

function PlayerSearchListView:onEnter()
	registerScriptObserver(self, self.getSelectDataCallBack, "playersearchlist.refresh")
end
function PlayerSearchListView:onExit(  )
	-- body
	unregisterScriptObserver(self, "playersearchlist.refresh")
end

function PlayerSearchListView:onTouchBegan(x, y)
	return true
end
return PlayerSearchListView