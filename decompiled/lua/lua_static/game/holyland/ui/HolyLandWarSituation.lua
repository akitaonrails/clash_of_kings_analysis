
local HolyLandWarSituation = class("HolyLandWarSituation", PopupBaseView)
local HolyLandWarSituationCell = class("HolyLandWarSituationCell", cc.Layer)

function HolyLandWarSituationCell:create(index, data, callback)
	local node = HolyLandWarSituationCell.new()
	Drequire("game.holyland.ui.HolyLandWarSituationCell_ui"):create(node, 1)
	node:refreshCell(index, data, callback)
	return node
end

function HolyLandWarSituationCell:refreshCell(index, data, callback)
	self.index = index
	self.dataType = data.dataType
	self.data = data
	self.callback = callback
	local image = HolyLandController:getInstance():getCitySpriteById(data.nodeId)
	self.ui.m_icon:setSpriteFrame(image)
	local iconSize = self.ui.m_icon:getContentSize()
	local scaleX = 100 / iconSize.width
	local scaleY = 100 / iconSize.height
	self.ui.m_icon:setScaleX(scaleX)
	self.ui.m_icon:setScaleY(scaleY)

	-- local desc = string.format("%s, %d, nodeId:%d", dataType, data.camp, data.nodeId)
	local textFomat1 = "<s 18><c 808ba5ff>"
	local textFomat2 = "<c 84E9AAff>"
	local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(data.nodeId)
	local name = getLang(nodeCfg.name)
	local desc = nil
	if data.dataType == "own" then
		desc = getLang("53107809", textFomat2..name..textFomat1)
	else
		desc = getLang("53107810", textFomat2..name..textFomat1)
	end
	--self.ui.m_desLab:setString(desc)

	self.hasInit = false
	--我方正在向城市{0}发起进攻
	local text = textFomat1..desc
	local label = IFHyperlinkText:call("create", text,cc.size(270, 80), true, false)
	label:setAnchorPoint(ccp(0.5,0))
	label:setPosition(cc.p(100,0))
	self.ui.m_desLab:removeAllChildren()
	self.ui.m_desLab:addChild(label)
	
	local function onRegisterBack() 
         HolyLandMapView:call("instance"):locateToCityWithWarSituation(self.data.nodeId)
    end

	local handlerlink = self:registerHandler(onRegisterBack)
	label:call("SetHyperlinkTextClickLuaCallback", handlerlink)

	local lord = HolyLandController:getInstance():getLordData()
	local user = lord.user
	
	local isConnected = HolyLandController.getInstance():checkConnection(user.nodeId, data.nodeId)
	local isSameCamp = data.dataType == "enemy"

	self.ui.m_supportBtn:setVisible(false)
	self.ui.m_attackBtn:setVisible(false)
	self.ui.m_assembleBtn:setVisible(false)
	self.ui.m_lookOverBtn:setVisible(false)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_supportBtn, getLang("102530"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_lookOverBtn, getLang("115018"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("105150"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_assembleBtn, getLang("108582"))

	local subState =  HolyLandController:getInstance():getCurSubStage()
	-- if subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
		
	-- elseif subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR or subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD then
		
	-- else
	-- 	self.ui.m_attackBtn:setVisible(false)
	-- 	self.ui.m_supportBtn:setVisible(false)
	-- end

	local curTime = getTimeStamp() 
	
	local endTime = tonumber(data.time/1000) + HolyLandController:getInstance():getAssembleTime()
	self.m_endTime = endTime
	if curTime < endTime then
		
		if isConnected and isSameCamp then--敌方宣战的我方 且跟我相连
			self.ui.m_supportBtn:setVisible(true)
		elseif not isConnected and isSameCamp then--敌方宣战的我方 且跟我不相连
			-- self.ui.m_lookOverBtn:setVisible(true)
		elseif isConnected and not isSameCamp then--我方宣战的敌方 且跟我相连
			self.ui.m_assembleBtn:setVisible(true)	
		elseif not isConnected and not isSameCamp then -- 我方宣战的敌方 且不跟我相连
		end
	else
		local battleTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k8")) * 60
		self.m_endTime = self.m_endTime+ battleTime
		if isConnected and isSameCamp then --敌方宣战的我方 且跟我相连
			self.ui.m_supportBtn:setVisible(true)
		elseif not isConnected and isSameCamp then--敌方宣战的我方 且跟我不相连
		elseif isConnected and not isSameCamp then--我方宣战的敌方 且跟我相连
			self.ui.m_attackBtn:setVisible(true)	
		elseif not isConnected and not isSameCamp then -- 我方宣战的敌方 且不跟我相连
		end
	end

	if isSameCamp and user.nodeId == data.nodeId then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_lookOverBtn, getLang("682472"))
		self.ui.m_lookOverBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_cheng_xiao2.png"), CCControlStateNormal);
		self.ui.m_lookOverBtn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_cheng_xiao2.png"), CCControlStateHighlighted)
	end
	self.ui.m_timeNode:setVisible(false)
	self.ui.m_lookOverBtn:setVisible(not (self.ui.m_supportBtn:isVisible() or self.ui.m_attackBtn:isVisible() or self.ui.m_assembleBtn:isVisible()))
	if self.ui.m_lookOverBtn:isVisible() == false then
		 self.hasInit = true
		 self.ui.m_timeNode:setVisible(true)
		 self:update()
	end
	self.ui.m_timeSpr:setPositionX(self.ui.m_timeLab:getPositionX() - self.ui.m_timeLab:getContentSize().width/2 - 5)
end

function HolyLandWarSituationCell:onGoTo()
	HolyLandMapView:call("instance"):locateToCityWithWarSituation(self.data.nodeId)
end

function HolyLandWarSituationCell:onClickGoTo()
	 HolyLandMapView:call("instance"):locateToCityWithWarSituation(self.data.nodeId)
	CCSafeNotificationCenter:postNotification("closeSelf", nil)
end

function HolyLandWarSituationCell:onAssemblleClick()
	 print("onAssemblleClick")
	if self.callback then
		self.callback(self.index, self.dataType, self.data, "assemblle")
	end
end

function HolyLandWarSituationCell:onSupportClick()
    print("onSupportClick")
	if self.callback then
		self.callback(self.index, self.dataType, self.data, "support")
	end
end

function HolyLandWarSituationCell:onAttackClick()
	print("onAttackClick")
	if self.callback then
		self.callback(self.index, self.dataType, self.data, "attack")
	end
end

function HolyLandWarSituationCell:onLookOverClick()
	print("onLookOverClick")
	if self.callback then
		self.callback(self.index, self.dataType, self.data, "look_over")
	end
end

function HolyLandWarSituationCell:onEnter()
	
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)

end
function HolyLandWarSituationCell:onExit()
	 self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function HolyLandWarSituationCell:update()
    if not self.hasInit then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        return
    end
    local curTime = getTimeStamp()    
    if curTime >= self.m_endTime then
        -- 结束
        self.hasInit = false
        --
		HolyLandController:getInstance():getCmdManager():requsetSanctuaryArmy()
        --self:call("closeSelf")
        self.ui.m_timeLab:setString("00:00:00")
		self.ui.m_timeNode:setVisible(false)
        return
    elseif curTime < self.m_endTime then
        -- 剩余时间
		self.ui.m_timeNode:setVisible(true)
        self.ui.m_timeLab:setString(format_time(self.m_endTime - curTime))
    end
end


function HolyLandWarSituation:create(callback)
    local view = HolyLandWarSituation.new()
    Drequire("game.holyland.ui.HolyLandWarSituation_ui"):create(view, 1)
    view:initView(callback)
	return view
end

function HolyLandWarSituation:ctor()
  
end

function HolyLandWarSituation:initView(callback)
    self.ui.m_titleLabel:setString(getLang("102278"))
	HolyLandController.getInstance():getCmdManager():reqWarSituation()
	self.callback = callback
	gNotifierCenter:trigger("push.sanctuary.declare.war.red", 0)
    return true
end

function HolyLandWarSituation:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function HolyLandWarSituation:onWarSituation(params)
	
	self.warSituationData = dictToLuaTable(params)
	self:sort()
	table.sort(self.m_situationData, function(d1, d2)
        local endTime1 = atoi(d1.endTime)
        local endTime2 = atoi(d2.endTime)
        if d1.sort ~= d2.sort then
            return d1.sort < d2.sort
        elseif endTime1 ~= endTime2 then
            return endTime1 < endTime2
        end
    end)
	self:createTableView()
end

function HolyLandWarSituation:cellSizeForTable(table, idx)
    return 533, 120
end

function HolyLandWarSituation:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)

	local function onCellClicked(index, _dataType, _data, actionType)
		self:closeSelf()
		if self.callback then
			self.callback(_data.nodeId, actionType)
		end
	end
	local data = self.m_situationData[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx,data, onCellClicked)
	else
		cell = HolyLandWarSituationCell:create(idx,data, onCellClicked)
	end
	return cell
end

function HolyLandWarSituation:getWarSituationDataAtIndex(index)
	if index < #self.warSituationData.own then
		return "own", self.warSituationData.own[index + 1]
	else
		index = index - #self.warSituationData.own
		return "enemy", self.warSituationData.enemy[index + 1]
	end
end

function HolyLandWarSituation:numberOfCellsInTableView(table)
	return #self.warSituationData.own + #self.warSituationData.enemy
end


function HolyLandWarSituation:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function HolyLandWarSituation:onCloseButtonClick()
    self:closeSelf()
end

function HolyLandWarSituation:onEnter()
	gNotifierCenter:listen("sanctuaryCross.warSituation", self.onWarSituation, self)
	
	registerScriptObserver(self, self.closeSelf, "closeSelf")
end

function HolyLandWarSituation:onExit()
	 gNotifierCenter:ignore("sanctuaryCross.warSituation", self.onWarSituation, self)
	unregisterScriptObserver(self, "closeSelf")
end

function HolyLandWarSituation:sort()
	self.m_situationData = {}
	for i = 1, #self.warSituationData.own, 1 do
		self:setSortData(self.warSituationData.own[i],"own")
	end
	for i = 1, #self.warSituationData.enemy, 1 do
		self:setSortData(self.warSituationData.enemy[i],"enemy")
	end

end

function HolyLandWarSituation:setSortData(data,dataType)
	local lord = HolyLandController:getInstance():getLordData()
	local user = lord.user
	
	local isConnected = HolyLandController.getInstance():checkConnection(user.nodeId, data.nodeId)
	local isSameCamp = dataType == "enemy"

	local curTime = getTimeStamp() 
	local endTime = tonumber(data.time/1000) + HolyLandController:getInstance():getAssembleTime()
	local sort = 1
	if curTime < endTime then
		if isConnected and isSameCamp then--敌方宣战的我方 且跟我相连
			sort = 0
		elseif not isConnected and isSameCamp then--敌方宣战的我方 且跟我不相连
			-- self.ui.m_lookOverBtn:setVisible(true)
		elseif isConnected and not isSameCamp then--我方宣战的敌方 且跟我相连
			sort = 0
		elseif not isConnected and not isSameCamp then -- 我方宣战的敌方 且不跟我相连
		end
	else
		if isConnected and isSameCamp then --敌方宣战的我方 且跟我相连
			sort = 0
		elseif not isConnected and isSameCamp then--敌方宣战的我方 且跟我不相连
		elseif isConnected and not isSameCamp then--我方宣战的敌方 且跟我相连
			sort = 0
		elseif not isConnected and not isSameCamp then -- 我方宣战的敌方 且不跟我相连
		end
	end
	data.sort = sort
	data.dataType = dataType
	table.insert(self.m_situationData,data)
end

return HolyLandWarSituation