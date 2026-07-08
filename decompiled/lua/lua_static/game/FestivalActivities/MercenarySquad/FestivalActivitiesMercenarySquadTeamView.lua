
-- 佣兵小队成员列表界面
local FestivalActivitiesMercenarySquadTeamView = class("FestivalActivitiesMercenarySquadTeamView",
	function() 
		return PopupBaseView:create() 
	end
)
FestivalActivitiesMercenarySquadTeamView.__index = FestivalActivitiesMercenarySquadTeamView

function FestivalActivitiesMercenarySquadTeamView:create(params)
    local view = FestivalActivitiesMercenarySquadTeamView.new()
    Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function FestivalActivitiesMercenarySquadTeamView:initView(params)
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
	self.m_params = params
	self.m_data = {}
	self.tempData = {}
	if self.m_params.type == 1 then 
		self.ui.m_titleLabel:setString(getLang("42804513"))
		self.ui.m_btnDismissTeam:setVisible(true)
		for i=1, #self.msCtrl.myTeamInfo do
			local tempData = clone(self.msCtrl.myTeamInfo[i])
			tempData.cellType = 4 -- 管理组内成员
			table.insert(self.m_data, #self.m_data+1, tempData)
		end
		self:refreshData()
	else
		self.ui.m_titleLabel:setString(getLang("42804514"))
		self.msCtrl:requestData("allianceList", {})

		-- 搜索成员
		self.ui.m_nodeSearchMember:setVisible(true)
		self:initEditBox()
	end
	
	return true
end

function FestivalActivitiesMercenarySquadTeamView:initEditBox()
	--输入框
	local editSize = self.ui.m_editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
	self.m_editNameBox = CCEditBox:create(editSize, sprite9)
	self.m_editNameBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
	self.m_editNameBox:setText(getLang(""))
	self.m_editNameBox:setMaxLength(20)
	self.m_editNameBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
	self.m_editNameBox:setFontSize(20)
	self.m_editNameBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	self.ui.m_editNode:addChild(self.m_editNameBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
		elseif tostring(pSender) == "changed" then
			-- 输入内容改变时调用
			self:editBoxTextChanged(self.m_editNameBox:getText())     
		end
	end
	self.m_editNameBox:registerScriptEditBoxHandler(editCB) 
end

function FestivalActivitiesMercenarySquadTeamView:editBoxTextChanged(text)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
    local temp = ""
	temp = text
    self.m_editNameBox:setText(temp)
end

function FestivalActivitiesMercenarySquadTeamView:onClickSearch()
	local params = {name=self.m_editNameBox:getText(), page=0}
	if string.len(params.name) == 0 then
		self.m_data = self.tempData
		self:refreshData()
	else
		self.msCtrl:requestData("msSearch", params)
	end
end

function FestivalActivitiesMercenarySquadTeamView:onClickDismissTeam()
	self.ui.m_btnDismissTeam:setEnabled(false)
	self.msCtrl:requestData("dismiss", {tp="sworn", teamUUID=self.msCtrl.myTeamUUID})
	self:doCloseAction()
end

function FestivalActivitiesMercenarySquadTeamView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function FestivalActivitiesMercenarySquadTeamView:onEnter()
	registerScriptObserver(self, self.getMemberData, "MsgMercenarySquadAllianceListCommand")
	registerScriptObserver(self, self.getSearchMemberData, "MsgMercenarySquadSearchCommand")
end

function FestivalActivitiesMercenarySquadTeamView:onExit()
	unregisterScriptObserver(self, "MsgMercenarySquadAllianceListCommand")
	unregisterScriptObserver(self, "MsgMercenarySquadSearchCommand")
end

function FestivalActivitiesMercenarySquadTeamView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FestivalActivitiesMercenarySquadTeamView:onTouchMoved(x, y)

end

function FestivalActivitiesMercenarySquadTeamView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function FestivalActivitiesMercenarySquadTeamView:onCloseButtonClick()
	self:doCloseAction()
end

function FestivalActivitiesMercenarySquadTeamView:getSearchMemberData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "FestivalActivitiesMercenarySquadTeamView:getSearchMemberData", 10)
	self.m_data = {}
	if tbl.likeAry then 
		for i=1, #tbl.likeAry do 
			if tbl.likeAry[i].uid ~= utils.getSelfUid() then
				tbl.likeAry[i].isInvited = 0
				for j=1, #self.msCtrl.myTeamInfo do
					local myteam = self.msCtrl.myTeamInfo[j]
					if myteam.uid == tbl.likeAry[i].uid then
						tbl.likeAry[i].isInvited = 1
					end
				end
				tbl.likeAry[i].cellType = 3 -- 邀请联盟成员
				tbl.likeAry[i].sid = self.msCtrl:getOriginServer()
				tbl.likeAry[i].tuuid = self.msCtrl.myTeamUUID
				table.insert(self.m_data, #self.m_data+1, tbl.likeAry[i])
			end
		end
	end
	self:refreshData()
end

function FestivalActivitiesMercenarySquadTeamView:getMemberData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "FestivalActivitiesMercenarySquadTeamView:getMemberData", 10)
	self.m_data = {}
	if tbl.memberAry then 
		for i=1, #tbl.memberAry do 
			if tbl.memberAry[i].uid ~= utils.getSelfUid() then
				tbl.memberAry[i].isInvited = 0
				for j=1, #self.msCtrl.myTeamInfo do
					local myteam = self.msCtrl.myTeamInfo[j]
					if myteam.uid == tbl.memberAry[i].uid then
						tbl.memberAry[i].isInvited = 1
					end
				end
				tbl.memberAry[i].cellType = 3 -- 邀请联盟成员
				tbl.memberAry[i].sid = self.msCtrl:getOriginServer()
				tbl.memberAry[i].tuuid = self.msCtrl.myTeamUUID
				table.insert(self.m_data, #self.m_data+1, tbl.memberAry[i])
			end
		end
	end
	self.tempData = {}
	for k=1, #self.m_data do
		table.insert( self.tempData, #self.tempData+1, self.m_data[k])
	end
	
	self:refreshData()
end

function FestivalActivitiesMercenarySquadTeamView:refreshData()
    self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	local offset = nil
	if self.ui.m_listTableView then
		offset = self.ui.m_listTableView:getContentOffset()
	end
	if offset then
		self.ui.m_listTableView:setContentOffset(offset)
	end
end

return FestivalActivitiesMercenarySquadTeamView