local VoidBattlefieldMainView = class("VoidBattlefieldMainView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldMainView.__index = VoidBattlefieldMainView

function VoidBattlefieldMainView:create(param)
	CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")
	local view = VoidBattlefieldMainView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldMainView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldMainView:initView(param)
	self.ui.m_lblReportTitle:setString(_lang("4514068"))
	self.ui.m_lblSpeech:setString(_lang("4514100"))
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local serverName = playerInfo:getProperty("serverName")
	self.selfServerId = playerInfo:getProperty("selfServerId")

	-- 增加官职判断
    local gd = GlobalData:call("shared")
    local playerInfo = gd:getProperty("playerInfo")
    local officer = 0
    if playerInfo and playerInfo:getProperty("officer")~="" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end
    -- 216000国王 216004 财政官 
    if officer<216000 or officer>216004 then
		self.ui.m_btnSpeech:setVisible(false)
	else 
		self.ui.m_btnSpeech:setVisible(true)
    end

	local pic = "server_1.png"
	local tbl = VoidBattlefieldController.getInstance():getServerInfo(self.selfServerId)
	if tbl.cityIconIndex then 
		pic = string.format("server_%d.png",tbl.cityIconIndex)
	end
	local frame = CCLoadSprite:call("loadResource", pic)
	self.ui.m_icon:setSpriteFrame(frame)

	local frameSprPoster = CCLoadSprite:call("loadResource", "vacant_door_poster.png")
	local frameSprLeftArrow = CCLoadSprite:call("loadResource", "vacant_door_left_arrow.png")
	local frameSprSpeech = CCLoadSprite:call("loadResource", "vacant_speech_icon.png")
	self.ui.m_sprPoster:setSpriteFrame(frameSprPoster)
	self.ui.m_sprLeftArrow:setSpriteFrame(frameSprLeftArrow)
	self.ui.m_sprSpeech:setSpriteFrame(frameSprSpeech)

	-- 按钮tableview
	local dataTbl = {}
	for i=6,1,-1 do
		table.insert(dataTbl, i)
	end
	self.m_cellData = dataTbl
	self.ui:setTableViewDataSource("m_listTableView", self.m_cellData)
	local offset = nil
    if self.ui.m_listTableView then
        offset = self.ui.m_listTableView:getContentOffset()
    end
    if offset then
        self.ui.m_listTableView:setContentOffset(offset)
	end

	-- 附属国dependentScrollView
	local dependentScrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_layerDependentCountry:getContentSize()
    dependentScrollView:setViewSize(viewSize)
    dependentScrollView:setPosition(CCPoint(0,0))
    dependentScrollView:setScale(1.0)
    dependentScrollView:ignoreAnchorPointForPosition(true)
    dependentScrollView:setDirection(1)
    dependentScrollView:setClippingToBounds(true)
    dependentScrollView:setBounceable(true)
    dependentScrollView:setPosition(cc.p(0, 0))
    self.ui.m_layerDependentCountry:addChild(dependentScrollView)
    self.m_dependentScrollView = dependentScrollView

    local dependentContent = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    dependentContent:setColor(cc.c3b(184, 172, 132))
    dependentContent:setAnchorPoint(cc.p(0, 0))
    dependentContent:setDimensions(viewSize.width - 10, 0)
	dependentScrollView:addChild(dependentContent)
	self.m_dependentContent = dependentContent
	
	-- 请求信息
	self:sendCmdGetData()
	self:sendCmdGetLogData()
	
    return true
end

function VoidBattlefieldMainView:onTouchBegan(x, y)
	
end

function VoidBattlefieldMainView:onTouchMoved(x, y)

end

function VoidBattlefieldMainView:onTouchEnded(x, y)

end

function VoidBattlefieldMainView:sendCmdGetData() 
	-- 请求命令
	local VoidBattlefieldMainInfoCmd = Drequire("game.command.VoidBattlefieldMainInfoCmd")
	local cmd = VoidBattlefieldMainInfoCmd.create(self.selfServerId)
	cmd:send()
end

function VoidBattlefieldMainView:sendCmdGetLogData() 
	-- 请求命令
	local VoidBattlefieldMainLogCmd = Drequire("game.command.VoidBattlefieldMainLogCmd")
	local cmd = VoidBattlefieldMainLogCmd.create(self.selfServerId)
	cmd:send()
end

function VoidBattlefieldMainView:reloadData(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "VoidBattlefieldMainViewCMD", 10)

	if tbl.kingName and tbl.sid then
		self.ui.m_lblKingName:setString(tbl.kingName)
		self.ui.m_lblServerName:setString("#" .. tbl.sid)
	end
	
	self.ui.m_spr9DependentCountry:setVisible(false)
	self.ui.m_layerDependentCountry:setVisible(false)
	if tbl.belong and tbl.depends then 
	   if tbl.belong == "0" then
		  if #tbl.depends == 0 then
		    -- 独立
			self.ui.m_lblKingStatus:setString(getLang("4514037") .. ":" .. getLang("4514038"))
		  else
			-- 侵略
			self.ui.m_lblKingStatus:setString(getLang("4514037") .. ":" .. getLang("4514040"))
			self:setDependentContent(tbl.depends)
		  end
	   else
		    -- 附属
			self.ui.m_lblKingStatus:setString(getLang("4514037") .. ":" .. getLang("4514039"))
	   end
	end
end

function VoidBattlefieldMainView:setDependentContent(dependents)
	self.ui.m_spr9DependentCountry:setVisible(true)
	self.ui.m_layerDependentCountry:setVisible(true)
	local txt = ""
	local dependentsNum = #dependents
	txt = txt .. getLang("4514041") .. ":" .. dependentsNum .. "\n"
	txt = txt .. getLang("4514042") .. ":" .. "\n"

	for k,v in pairs(dependents) do
		txt = txt .. "#" .. v .. "\n"
	end

	self.m_dependentContent:setString(txt)
	local contentSize = self.m_dependentContent:getContentSize()
	self.m_dependentScrollView:setContentSize(contentSize)
	local viewSize = self.m_dependentScrollView:getViewSize()
	if contentSize.height < viewSize.height then
		self.m_dependentScrollView:setTouchEnabled(false)
	end
	self.m_dependentScrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
end

function VoidBattlefieldMainView:setLogView(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "VoidBattlefieldMainLogCMD", 10)
	self.m_logData = {}
	if tbl.logs then
		for k, v in pairs(tbl.logs) do
			table.insert(self.m_logData, 1, v)
		end
	end

	self.ui:setTableViewDataSource("m_reportTableView", self.m_logData)
	local offset = nil
    if self.ui.m_reportTableView then
        offset = self.ui.m_reportTableView:getContentOffset()
    end
    if offset then
        self.ui.m_reportTableView:setContentOffset(offset)
	end
end

function VoidBattlefieldMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(_lang("4514001"))
	local function callback1(params) self:reloadData(params) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "VoidBattlefieldMainView_INIT")

	local function callback2(params) self:setLogView(params) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "VoidBattlefieldMainViewLog_INIT")

	local function callback3() self:sendCmdGetLogData() end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "VoidBattlefieldMainView:refreshLogView")

	self.ui.m_listTableView:setTouchEnabled(true)
end

function VoidBattlefieldMainView:onExit()
	self.ui.m_listTableView:setTouchEnabled(false)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "VoidBattlefieldMainView_INIT")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "VoidBattlefieldMainViewLog_INIT")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "VoidBattlefieldMainView:refreshLogView")

	-- local index = WorldController:call("getIndexByPoint", ccp(VoidBattlefieldPoint.pointX,VoidBattlefieldPoint.pointY))
	-- if SceneController:call("getCurrentSceneId") == 11 then
	-- 	WorldMapView:call("gotoTilePoint", ccp(VoidBattlefieldPoint.pointX,VoidBattlefieldPoint.pointY), true)
	-- else
	-- 	SceneController:call("gotoScene", 11, false, true, index)
	-- end
end

function VoidBattlefieldMainView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldMainView:onTipBtnClick()
    LuaController:call("showFAQ","45300")
    -- YesNoDialog:show(getLang("9401150")) 
end

function VoidBattlefieldMainView:onControlButtonSpeech()
	local view = Drequire("game.VoidBattlefield.VoidBattlefieldPublishView"):create()
	PopupViewController:call("addPopupView", view)
end

return VoidBattlefieldMainView