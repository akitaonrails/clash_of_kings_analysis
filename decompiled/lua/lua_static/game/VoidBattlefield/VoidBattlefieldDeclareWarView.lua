local VoidBattlefieldDeclareWarView_INIT = "VoidBattlefieldDeclareWarView_INIT"

local VoidBattlefieldDeclareWarView = class("VoidBattlefieldDeclareWarView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldDeclareWarView.__index = VoidBattlefieldDeclareWarView

local VoidBattlefieldDeclareWarCell = class("VoidBattlefieldDeclareWarCell",
	function() 
		return cc.Layer:create() 
	end
)
VoidBattlefieldDeclareWarCell.__index = VoidBattlefieldDeclareWarCell

-- 虚空战场整个战场状态（四个）
local VoidBattleWarState = {
    stateRest = 1,
    stateDeclare = 2,
	stateInCombat = 3,
	stateSettlement = 4,
}

-- 虚空战场各个国家状态（六个）
local VoidBattleCountryState = {
    stateRest = 1,
    stateDeclare = 2,
    stateReadiness = 3,
	stateInCombat = 4,
	stateCombatEnd = 5,
	stateSettlement = 6,
}

function VoidBattlefieldDeclareWarView:create()
    local view = VoidBattlefieldDeclareWarView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldDeclareWarView_ui"):create(view, 0)
    if view:initView() then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldDeclareWarView:initView()
    
	CCLoadSprite:call("doResourceByCommonIndex", 10, true)
	CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")

	local frameBg = CCLoadSprite:call("loadResource", "void_battle_door_bg.png")
	if frameBg then
		self.ui.m_sprBg:setSpriteFrame(frameBg)
	end

	self.m_tab = 0
	self.m_cmdTime = 0
	self.m_state = 0
	self.haveAuthority = self:haveAuthority()
	
	self.ui.m_lblAttKing:setString(_lang("4514003"))
	self.ui.m_lblDefKing:setString(_lang("4514004"))
	self.ui.m_declareTips:setString(_lang("4514007")..":00:00:00")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTroopList, _lang("4514016"))
	
	local listSize = self.ui.m_listNode:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_listNode:addChild(self.m_tableView)

    self:onBtnAttKing()
	self:sendCmdGetData()
    
    return true
end

function VoidBattlefieldDeclareWarView:onBtnAttKing()
	self.m_tab = 0
	self.ui.m_declareTips:setVisible(true)
	self.ui.m_btnTroopList:setVisible(false)
	self.ui.m_BtnAttKing:setEnabled(false)
	self.ui.m_BtnDefKing:setEnabled(true)
	self.ui.m_layerTips:setVisible(false)
	self:setWarTips()
	self.m_data = self.m_dataAtt
	self.m_tableView:reloadData()
end

function VoidBattlefieldDeclareWarView:onBtnDefKing()
	self.m_tab = 1
	self.ui.m_declareTips:setVisible(true)
	self.ui.m_btnTroopList:setVisible(false)
	self.ui.m_BtnAttKing:setEnabled(true)
	self.ui.m_BtnDefKing:setEnabled(false)
	self:setWarTips()
	self.m_data = self.m_dataDef
	self.m_tableView:reloadData()
end

function VoidBattlefieldDeclareWarView:setWarTips()
	-- 没有宣战和被宣战时文本提示
	if self.m_tab == 0 then
		if self.m_dataAtt~=nil then
			if #self.m_dataAtt == 0 or (#self.m_dataAtt == 1 and type(self.m_dataAtt[1]) == "number") then
				self.ui.m_layerTips:setVisible(true)
				self.ui.m_noWarTips:setString(getLang("4514135"))
			else 
				self.ui.m_layerTips:setVisible(false)
			end
		else
			self.ui.m_layerTips:setVisible(false)
		end
	else
		if self.m_dataDef~=nil and #self.m_dataDef == 0 then
			self.ui.m_layerTips:setVisible(true)
			self.ui.m_noWarTips:setString(getLang("4514136"))
		else
			self.ui.m_layerTips:setVisible(false)
		end

		-- 防守国只在宣战结束后可见
		if self.m_state < VoidBattleWarState.stateInCombat then
			self.ui.m_layerTips:setVisible(true)
			self.ui.m_noWarTips:setString(getLang("4514009"))
		end
	end
end

function VoidBattlefieldDeclareWarView:onTouchBegan(x, y)
	
end

function VoidBattlefieldDeclareWarView:onTouchMoved(x, y)

end

function VoidBattlefieldDeclareWarView:onTouchEnded(x, y)

end

function VoidBattlefieldDeclareWarView:reloadData(params)
	-- 防止服务器卡住了，客户端一直发命令
	if self.m_cmdTime >=15 then
		PopupViewController:call("removePopupView", self)
		return
	end
	self.m_cmdTime = self.m_cmdTime + 1

	local tbl = dictToLuaTable(params)
	dump(tbl, "VoidBattlefieldDeclareWarView.reloadData", 10)
	if not tbl.fieldinfo then return end
	self.m_data = {}
	self.m_dataAtt = {}
	self.m_dataDef = {}
	self.m_warCount = 0
	if tbl.warcount then
		self.m_warCount = tonumber(tbl.warcount)
	end
	if tbl.k_state and tbl.k_state.state and tbl.k_state.endTime then
		self.m_state = tonumber(tbl.k_state.state)
		self.m_endTime = tonumber(tbl.k_state.endTime)
		self:update(0)
	end
	for k, v in pairs(tbl.fieldinfo) do
		if v.type == "1" then
			table.insert(self.m_dataAtt,v)
		elseif v.type == "2"  and tonumber(tbl.state) >= VoidBattleWarState.stateInCombat then
			-- 防守国只在宣战结束后可见
			table.insert(self.m_dataDef,v)
		end
	end

	-- 有权限且在宣战阶段可以看到宣战cell
	if self.haveAuthority and self.m_state == VoidBattleWarState.stateDeclare then
		table.insert(self.m_dataAtt,1,self.m_warCount)
	end

	self:setWarTips()
	
	if self.m_tab == 0 then
		self.m_data = self.m_dataAtt
	else
		self.m_data = self.m_dataDef
	end
	
	if (self.m_tableView ~= nil) then
		self.m_tableView:setTouchEnabled(true)
		self.m_tableView:reloadData()
	end
end

function VoidBattlefieldDeclareWarView:haveAuthority() 
	local haveAuthority = false
	-- 官职 216004 财政官  以上显示宣战按钮
	local gd = GlobalData:call("shared")
	local playerInfo = gd:getProperty("playerInfo")
	local officer = 0
	if playerInfo and playerInfo:getProperty("officer")~="" then
		officer = tonumber(playerInfo:getProperty("officer"))
	end
	if officer>=216000 and officer<=216004 then
		haveAuthority = true
	end
	return haveAuthority
end

function VoidBattlefieldDeclareWarView:onEnter()
	UIComponent:call("showPopupView", 5)
	self.ui.m_titleTxt:setString(_lang("4514000"))
	local function callback1(params) self:reloadData(params) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, VoidBattlefieldDeclareWarView_INIT)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function VoidBattlefieldDeclareWarView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, VoidBattlefieldDeclareWarView_INIT)
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function VoidBattlefieldDeclareWarView:update(dt)
	if self.m_endTime then
		local now = getTimeStamp() * 1000
		local delayTime = 3000 -- 延迟3s发送命令
		if now > self.m_endTime + delayTime then
			self.m_endTime = now
		end
		
		local leftTime = self.m_endTime - now
		if leftTime <= 0 then
			self:sendCmdGetData()
		end
		self.ui.m_declareTips:setString(_lang_2("4514072", self:getStateText(), format_time((leftTime)/1000)))
	end
end

function VoidBattlefieldDeclareWarView:getStateText() 
	local str = ""
    if self.m_state == VoidBattleWarState.stateRest then
        str = _lang("4514073") 
    elseif self.m_state == VoidBattleWarState.stateDeclare then
        str = _lang("4514074") 
    elseif self.m_state == VoidBattleWarState.stateInCombat then  
        str = _lang("4514076") 
	elseif self.m_state == VoidBattleWarState.stateSettlement then  
        str = _lang("4514078") 
    else
        str = _lang("4514073") 
    end 
	return str
end

function VoidBattlefieldDeclareWarView:sendCmdGetData() 
	-- 请求命令
	local VoidBattlefieldInfoCmd = Drequire("game.command.VoidBattlefieldInfoCmd")
	local cmd = VoidBattlefieldInfoCmd.create()
	cmd:send()
end

function VoidBattlefieldDeclareWarView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
	local index = WorldController:call("getIndexByPoint", ccp(VoidBattlefieldPoint.pointX,VoidBattlefieldPoint.pointY))
	if SceneController:call("getCurrentSceneId") == 11 then
		WorldMapView:call("gotoTilePoint", ccp(VoidBattlefieldPoint.pointX,VoidBattlefieldPoint.pointY), true)
	else
		SceneController:call("gotoScene", 11, false, true, index)
	end
end

function VoidBattlefieldDeclareWarView:onTipBtnClick()
    LuaController:call("showFAQ","45300")
    -- YesNoDialog:show(getLang("9401150")) 
end

function VoidBattlefieldDeclareWarView:onClickTroopList()
	LuaController:flyHint("", "", getLang("114078")) 
end

function VoidBattlefieldDeclareWarView:gridAtIndex(tab, idx)
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(idx, data) end
	else
	 	local node = VoidBattlefieldDeclareWarCell:create(idx, data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_listNode
		cell:addChild(node)
	end

	return cell
end

function VoidBattlefieldDeclareWarView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /2 + (cellNum % 2 == 0 and 0 or 1))
end

function VoidBattlefieldDeclareWarView:numberOfGridsInCell(tab)
	return 2
end

function VoidBattlefieldDeclareWarView:gridSizeForTable(tab)
	return 320, 280
end

--CLASS VoidBattlefieldDeclareWarCell 宣战列表cell
function VoidBattlefieldDeclareWarCell:create(idx, data)
	local node = VoidBattlefieldDeclareWarCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function VoidBattlefieldDeclareWarCell:initNode(idx, data)
	local ccbUri = "VoidBattlefieldDeclareWarCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")
	
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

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

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	return true
end

function VoidBattlefieldDeclareWarCell:setData(idx, data)
	self.index = idx
	self.m_cellData = data

	local frameBgIcon = CCLoadSprite:call("loadResource", "cell_bg_1.png")
	if frameBgIcon then
		self.m_bgIcon:setSpriteFrame(frameBgIcon)
	end
	
	if self.index == 0 and type(self.m_cellData) == "number" then
		self.m_layerLeftTime:setVisible(false)
		self.m_nodeInfo:setVisible(false)
		self.m_nodeAdd:setVisible(true)
		self.m_lblDeclareCount:setString(_lang("4514005")..":"..self.m_cellData)
	else 
		self.m_layerLeftTime:setVisible(true)
		self.m_nodeInfo:setVisible(true)
		self.m_nodeAdd:setVisible(false)
		local pic = "server_1.png"
		local tbl = VoidBattlefieldController.getInstance():getServerInfo(tonumber(self.m_cellData.id))
		if tbl.cityIconIndex then 
			pic = string.format("server_%d.png",tbl.cityIconIndex)
		end
		local frame = CCLoadSprite:call("loadResource", pic)
		self.m_icon:setSpriteFrame(frame)
		self.m_lblServerName:setString("#"..self.m_cellData.id)
		self.m_lblKingName:setString(self.m_cellData.kingdomName)
		-- TODO:各个状态
		self.m_sprStatus:setVisible(false)
		-- self.warStaus = 1
		-- self.m_sprStatus:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_flag_advantage.png"))
		-- self.m_sprStatus:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_flag_disadvantage.png"))
		-- self.m_sprStatus:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_win.png"))

		-- 粒子动画
		local isShow = false
		self:setWinParticleAni(isShow)

		if self.m_cellData.state then
			self.m_state = tonumber(self.m_cellData.state)
		end
		if self.m_cellData.endtime then
			self.m_endTime = tonumber(self.m_cellData.endtime)
			self:update(0)
		end
		
	end
end

function VoidBattlefieldDeclareWarCell:setWinParticleAni(isWin)
	if isWin  then
		if self.m_icon:getChildrenCount() == 0  and self.m_layerAni:getChildrenCount() == 0 then
			local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
			local xkzc_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_1.plist")
			local xkzc_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_2.plist")
			local xkzc_0 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_0.plist")
			local xkzc_01 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_01.plist")
			local xkzc_02 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_02.plist")
			local xkzc_03 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_03.plist")
			xkzc_1:setPosition(cc.p(40,130))
			xkzc_2:setPosition(cc.p(180,130))
			xkzc_0:setPosition(cc.p(110,80))
			xkzc_01:setPosition(cc.p(90,60))
			xkzc_02:setPosition(cc.p(105,50))
			xkzc_03:setPosition(cc.p(130,50))
			xkzc_1:setScale(1)
			xkzc_2:setScale(1)
			xkzc_0:setScale(1)
			xkzc_01:setScale(1)
			xkzc_02:setScale(1)
			xkzc_03:setScale(1)
			self.m_layerAni:addChild(xkzc_1)
			self.m_layerAni:addChild(xkzc_2)
			self.m_layerAni:addChild(xkzc_0)
			self.m_icon:addChild(xkzc_01)
			self.m_icon:addChild(xkzc_02)
			self.m_icon:addChild(xkzc_03)
		end
	else
		self.m_icon:removeAllChildren()
		self.m_layerAni:removeAllChildren()
	end
end
	
function VoidBattlefieldDeclareWarCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function VoidBattlefieldDeclareWarCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function VoidBattlefieldDeclareWarCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function VoidBattlefieldDeclareWarCell:update(dt)
	if self.m_endTime then
		local now = getTimeStamp() * 1000
		local delayTime = 3000 -- 延迟3s发送命令
		if now > self.m_endTime + delayTime then
			self.m_endTime = now
		end
	
		local leftTime = self.m_endTime - now 
		if leftTime <= 0 then
			self:sendCmdGetData()
		end
		self:getStateText(leftTime)
	end
end



function VoidBattlefieldDeclareWarCell:getStateText(leftTime) 
	local str = ""
    if self.m_state == VoidBattleCountryState.stateRest then
        str = _lang_1("4514134", _lang("4514073"))
	elseif self.m_state == VoidBattleCountryState.stateDeclare then
		str = _lang_1("4514134", _lang("4514074"))
	elseif self.m_state == VoidBattleCountryState.stateReadiness then 
		str = _lang_1("4514133", format_time((leftTime)/1000)) 
	elseif self.m_state == VoidBattleCountryState.stateInCombat then 
		str = _lang_1("4514134", _lang("4514076"))  
	elseif self.m_state == VoidBattleCountryState.stateCombatEnd then 
		str = _lang_1("4514134", _lang("4514077"))   
	elseif self.m_state == VoidBattleCountryState.stateSettlement then 
		str = _lang_1("4514134", _lang("4514078"))    
    else
        str = _lang_1("4514134", _lang("4514073"))
	end 
	self.m_lblTips:setString(str)
end

function VoidBattlefieldDeclareWarCell:sendCmdGetData() 
	-- 请求命令
	local VoidBattlefieldInfoCmd = Drequire("game.command.VoidBattlefieldInfoCmd")
	local cmd = VoidBattlefieldInfoCmd.create()
	cmd:send()
end

function VoidBattlefieldDeclareWarCell:onTouchBegan(x, y)
	local node = self:getParentNode()
	if (not node) then dump("no parent???????") return false end

	if (isTouchInside(node, x, y) and isTouchInside(self.m_bgIcon, x, y)) then
		self.m_touchPoint = ccp(x, y)
		self.m_ownNode:setScale(0.95)
		return true
	end
	return false
end

function VoidBattlefieldDeclareWarCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end
	self.m_ownNode:setScale(1.0)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_bgIcon, x, y)) then
		if self.index == 0 and type(self.m_cellData) == "number" then
			if self.m_cellData > 0 then
				PopupViewController:call("removeAllPopupView")
				local view = Drequire("game.VoidBattlefield.VoidBattlefieldWorldMapView"):create(2)
				PopupViewController:call("addPopupInView", view)
		    else
		    	LuaController:flyHint("", "", _lang("4514069")) 
			end
		else 
			if self.m_state ~= VoidBattleCountryState.stateInCombat then
				LuaController:flyHint("", "", _lang("4514062")) 
			else 
				local serverId = tonumber(self.m_cellData.id)
				if SceneController:call("getCurrentSceneId") == 11 then
					WorldMapView:call("gotoTilePoint1", ccp(600, 600), serverId, true, 3)
				else
					WorldController:call("getInstance"):setProperty("m_crossVacantFightId", serverId)
					SceneController:call("gotoScene", 11)
				end
				PopupViewController:call("forceClearAll", true)
			end
		end
	end
end

return VoidBattlefieldDeclareWarView