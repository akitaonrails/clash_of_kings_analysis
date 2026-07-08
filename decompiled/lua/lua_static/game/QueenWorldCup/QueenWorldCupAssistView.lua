local QueenWorldCupAssistView = class("QueenWorldCupAssistView",
	function() 
		return cc.Layer:create()
	end
)

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupAssistView:create()
	local view = QueenWorldCupAssistView.new()
	Drequire("game.QueenWorldCup.QueenWorldCupAssistView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function QueenWorldCupAssistView:initView()
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self:addSearchEdit()
	qwcCtl:requestData(QUEENWORLDCUPCMD.INFO)
	return true
end

-- 搜索框
function QueenWorldCupAssistView:addSearchEdit()
	local editSize = self.ui.m_nodeSearchEdit:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    self.m_editNameBox = CCEditBox:create(editSize, sprite9)
    self.m_editNameBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    self.m_editNameBox:setText(getLang(""))
    self.m_editNameBox:setMaxLength(20)
	self.m_editNameBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
	self.m_editNameBox:setFontSize(20)
    self.m_editNameBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	self.ui.m_nodeSearchEdit:addChild(self.m_editNameBox)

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

function QueenWorldCupAssistView:editBoxTextChanged(text)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
    local temp = ""
	temp = text
    self.m_editNameBox:setText(temp)
end

function QueenWorldCupAssistView:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "QUEENWORLDCUP_INFO_COMMAND")

	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function QueenWorldCupAssistView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "QUEENWORLDCUP_INFO_COMMAND")

	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end

	if self.m_editNameBox then
		self.m_editNameBox:unregisterScriptEditBoxHandler() 
	end
end

function QueenWorldCupAssistView:updateUI()
	if qwcCtl.m_nowTeamStatus == QUEENWORLDCUPTEAMSTATUS.NOTEAM then
		self.ui.m_layerSearchTeam:setVisible(true)
		self.ui.m_layerTeamInfo:setVisible(false)
		self.ui.m_lblNoContentDes:setVisible(#qwcCtl.m_allTeamList == 0)
		self.ui:setTableViewDataSource("m_contentTableView", qwcCtl.m_allTeamList)
		self.ui.m_contentTableView:reloadData()
	else
		self.ui.m_layerSearchTeam:setVisible(false)
		self.ui.m_layerTeamInfo:setVisible(true)
		self.ui.m_lblTeamName:setString(qwcCtl.m_ownTeamData.tname)
		self.ui.m_lblTeamNum:setString(#qwcCtl.m_ownTeamData.member .. "/" .. qwcCtl.maxNum)
		self.ui.m_lblNoContentDes:setVisible(#qwcCtl.m_ownTeamData == 0)
		self.ui:setTableViewDataSource("m_contentTableView", qwcCtl.m_ownTeamData)
		self.ui.m_contentTableView:reloadData()
	end
end

function QueenWorldCupAssistView:update(t)
	
end

-- 搜索
function QueenWorldCupAssistView:onClickSearchTeam()
	-- local params = {name = self.m_editNameBox:getText()}
	-- qwcCtl:requestData(QUEENWORLDCUPCMD.SEARCH, params)

	-- test begin--
	-- local view = Drequire("game.QueenWorldCup.QueenWorldCupMyApplyListView"):create()
	-- PopupViewController:call("addPopupView", view)
	local view = Drequire("game.QueenWorldCup.QueenWorldCupTeamDetailView"):create({opType = QUEENWORLDCUPTEAMMEMBEROP.REMOVE})
	PopupViewController:call("addPopupView", view)
	
	-- test end--
end

-- 操作：创建、退出、解散
function QueenWorldCupAssistView:onClickOperation()
	if qwcCtl.m_nowTeamStatus == QUEENWORLDCUPTEAMSTATUS.NOTEAM then
		local view = Drequire("game.QueenWorldCup.QueenWorldCupCreateTeamView"):create()
		PopupViewController:call("addPopupView", view)
	else
		local params = {name = self.m_editNameBox:getText()}
		qwcCtl:requestData(QUEENWORLDCUPCMD.QUIT, params)
	end
end

return QueenWorldCupAssistView