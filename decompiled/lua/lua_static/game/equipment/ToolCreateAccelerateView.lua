local ToolCreateAccelerateView = class("ToolCreateAccelerateView", 
	function() 
		return PopupBaseView:create() 
	end
)
ToolCreateAccelerateView.__index = ToolCreateAccelerateView

function ToolCreateAccelerateView:create(dict)
	local view = ToolCreateAccelerateView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ToolCreateAccelerateView.ccbi",0,nil,true,{"onCloseButtonClick","onOkBtnClick"})
	if view:initView(dict) == false then
		return nil
	end
	return view
end

function ToolCreateAccelerateView:initView(dict)
	self.m_qid = QID_MAX
	self.m_buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_WORKSHOP)
	self.sumGold = 9999
	self.m_qTimeType = 0
	self.m_lastNum = 0
	self.ui.m_title:setString(getLang("52792108"))
	self.ui.m_lbldesc:setString(getLang("52792107"))
	self.ui.m_btnText:setString(getLang("104903"))
	self:updateCrtRet()
	registerTouchHandler(self)
	return true
end

function ToolCreateAccelerateView:onUpdateMainIcon()
	local maxCDMateNum = EquipmentController:call("getInstance"):getProperty("m_MaxCDMateNum")
	local curCDMateNum = EquipmentController:call("getInstance"):getProperty("m_curCDMateNum")
	local lastNum = maxCDMateNum - curCDMateNum
	self.m_lastNum = lastNum
	local desc = lastNum <= 0 and getLang("52792109") or getLang("52792107")
	self.ui.m_lbldesc:setString(desc)

	local tqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_MATE)
	if tqid ~= QID_MAX then
		local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
		local qInfo = qInfos[tqid]
		local key = qInfo:getProperty("key")
		local TmpItemId = QueueController:call("getItemId", key)
		self.m_itemId = TmpItemId
		self.m_qid = tqid

		self.ui.m_iconNode:removeAllChildren()
		local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_itemId)
		if toolInfo then
			self.sumGold = toolInfo:getProperty("crt_gold")
			local itemName = toolInfo:call("getName")
			self.ui.m_lblName:setString(itemName)
			self:refreshItemNode(self.m_itemId, self.ui.m_iconNode)
		end
		self.m_sumGold = toolInfo:getProperty("crt_gold")
		self.m_oldSumTime = toolInfo:getProperty("crt_cd")

		local nColor = lastNum <= 0 and "<c d52b2bff>" or "<c 12c326ff>"
		local desc = getLang("52792106") .. nColor .. tostring(lastNum)
		local txt =  "<s 18><c bdbdbdff>"..desc
		local richText = IFHyperlinkText:call("create", txt, cc.size(520, 0))
    	richText:setAnchorPoint(ccp(0.5, 0.5))
		richText:setPosition(ccp(410,15))
		self.ui.m_remainNode:removeAllChildren()
		self.ui.m_remainNode:addChild(richText)
	end
	self.ui.m_btnOk:setEnabled(self.m_qid ~= QID_MAX and lastNum > 0)
end

function ToolCreateAccelerateView:refreshItemNode(itemId, baseNode)
    local itemkuang = baseNode:getChildByTag(1)
    if not itemkuang then
        itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
        itemkuang:setTag(1)
        baseNode:addChild(itemkuang)
        CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 105, true)
    end
    baseNode:removeChildByTag(2)
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    local itemData = {itemId = self.m_itemId, type = 0, num=0}
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 90)
end

function ToolCreateAccelerateView:updateCrtRet(pObj)
	self.ui.m_lastTime:setString("")
	self:onUpdateMainIcon()
	self:onEnterFrame(0)
end

function ToolCreateAccelerateView:onEnter()
	registerScriptObserver(self, self.updateCrtRet, "mateTool.create.end")
	registerScriptObserver(self, self.onCloseButtonClick, "AccelerateViewClose")
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry =  nil 
    end
    self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)
end

function ToolCreateAccelerateView:onExit()
	unregisterScriptObserver(self, "mateTool.create.end")
	unregisterScriptObserver(self, "AccelerateViewClose")
	unscheduleLuaScriptFunc(self.entry)
	self.entry = nil
end

function ToolCreateAccelerateView:onEnterFrame(dt)
	if self.m_qid == QID_MAX then return end

	local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
	local qInfo = qInfos[self.m_qid]
	local tmpCurTime = GlobalData:call("getWorldTime")
	if (qInfo:getProperty("startTime") == 0) then qInfo:setProperty("startTime", tmpCurTime) end

	local startTime = qInfo:getProperty("startTime")
	local finishTime = qInfo:getProperty("finishTime")
	self.m_sumTime = finishTime - startTime
	self.m_curTime = finishTime - tmpCurTime
	self.m_curTime = math.max(0, self.m_curTime)
	self.m_sumTime = math.max(1, self.m_sumTime)
	if (self.m_curTime > 0) then
		if (finishTime <= 0) then
			self.m_curTime = 0
			self.m_sumTime = 1
		end
		self.ui.m_lastTime:setString(format_time(self.m_curTime))--_lang("108659")..
		self._tmpGold = self.m_sumGold * (self.m_curTime * 1.0 / self.m_oldSumTime) + 0.5
		self._tmpGold = math.floor(self._tmpGold)
		self._tmpGold = math.max(1, self._tmpGold)
	else
		CCSafeNotificationCenter:postNotification("havesttool")
		self.ui.m_lastTime:setString("")
		self.m_qid = QID_MAX
		self.ui.m_btnOk:setEnabled(self.m_qid ~= QID_MAX and self.m_lastNum  > 0)
	end

	local gold = 0
	if self.m_sumTime>0 and self.m_sumGold>0 then
		gold = self._tmpGold or 0
	end
	self.ui.m_goldNum:setString(CC_ITOA(gold))

	if CCCommonUtilsForLua:isFunOpenByKey("gold_less") then
		local showMGold = CCCommonUtilsForLua:call("getMGoldByTime",self.m_curTime)
		local params = {}
        params.lbl = self.ui.m_goldNum
		if gold<showMGold then
			local str = self.ui.m_goldNum:getString()
			self.ui.m_goldNum:setString(CC_ITOA(showMGold))
            params.showType = 1
            params.value = CC_ITOA(str)
            params.isEnough = true
			params.txtClr = cc.c3b(241,232,6)
            params.fontSize = 20
		else
			params.showType = 0
		end
		setLabelReduceX(params)
	end
end

function ToolCreateAccelerateView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchLayer, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end
	return false
end

function ToolCreateAccelerateView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function ToolCreateAccelerateView:onCloseButtonClick(pSender, event)
	self:call("closeSelf")
end 

function ToolCreateAccelerateView:onOkBtnClick(pSender, event)
	self.ui.m_btnOk:setEnabled(false)
	local pobj = CCDictionary:create()
	pobj:setObject(CCString:create(self.m_itemId), "itemId")
	CCSafeNotificationCenter:postNotification("accelerateCostGold",pobj)
end 

return ToolCreateAccelerateView
