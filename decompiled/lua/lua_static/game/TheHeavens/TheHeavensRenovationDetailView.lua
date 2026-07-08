-- 天空之境-改造详情
local TheHeavensRenovationDetailView = class("TheHeavensRenovationDetailView",
	function()
		return PopupBaseView:create()
	end
)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function TheHeavensRenovationDetailView:create(params)
	local view = TheHeavensRenovationDetailView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensRenovationDetailView.ccbi",0,nil,true,{"onBtnItemGet","onClickBtn","onCloseButtonClick"})
	if view:initView(params) then
		return view
	end
end

function TheHeavensRenovationDetailView:initView(params)
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.ui.m_titleLabel:setString(getLang("52027190"))
	self.ui.m_lbTitle1:setString(getLang("52691128"))
	self.ui.m_lbTitle2:setString(getLang("102136"))
	self.params = params
	self.deviceId = self.params.id

	self:initTableView()
	self:updateView()
	registerTouchHandler(self)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Skill_Unlock", self.ui.m_btn)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Skill_Close", self.ui.m_closeButton)
	return true
end

function TheHeavensRenovationDetailView:updateView(dict)
	local data = self.params
	if dict then
		local tbl = dictToLuaTable(dict)
		if tbl.deviceId then
			self.deviceId = tbl.deviceId
			data = self.thCtrl:getSkyDeviceCfgById(self.deviceId)
		end
	end

	self.ui.m_lbName:setString(getLang(data.name))
	local sf = CCLoadSprite:call("getSF", data.icon..".png")
    if sf then
        self.ui.m_icon:setSpriteFrame(sf)
    end
	self.descLabel = self:initDesc(self.ui.m_descNode, getLang(data.desc))
	
	local curLevel = self.thCtrl:getDeviceLevelById(self.deviceId)
	local upConditionState = self.thCtrl:checkUpCondition(self.deviceId, curLevel)
	self.maxLv = self.thCtrl:getSkyDeviceMaxLevelById(self.deviceId)
	self.ui.m_lbName:setString(getLang(data.name))
	local curCfg = self.thCtrl:getSkyDeviceUpData(self.deviceId, curLevel)
	if not curCfg then 
		Dprint("SkyDeviceUp cfg nil")
		return 
	end
	local isMaxLv = curLevel>=self.maxLv
	local lvCurDesc = getLang("115803")..getLang("194002", curLevel)
	self.ui.m_lvCur:setString(lvCurDesc)
	if not self.curDescLabel then
		self.curDescLabel = self:initDesc(self.ui.m_infoListCur, getLang(curCfg.desc, curCfg.para1))
	else
		self.curDescLabel:setString(getLang(curCfg.desc, curCfg.para1))
	end
	local showUpcondition = not string.isNilOrEmpty(curCfg.up_condition)
	self.ui.m_upConditionNode:setVisible(showUpcondition)
	if showUpcondition then
		local upConditionData = self:getUpConditionData(curCfg.up_condition)
		self.ui:setTableViewDataSource("m_listTableView", upConditionData)
		self.ui.m_listTableView:setTouchEnabled(#upConditionData>=3)
	end
	local posy = showUpcondition and 40 or 190
	self.ui.m_upNode:setPositionY(posy)
	local nextLv = curLevel + 1 
	local nextCfg = self.thCtrl:getSkyDeviceUpData(self.deviceId, nextLv)
	self.ui.m_next:setVisible(not isMaxLv)

	local tempLb = cc.Label:createWithSystemFont(lvCurDesc, "Helvetica", 22)
	local tempLbWidth = tempLb:getContentSize().width + 10
	tempLbWidth = tempLbWidth>220 and 220 or tempLbWidth
	tempLbWidth = (isMaxLv and nextCfg) and 170 or tempLbWidth
	self.ui.m_lvCur:setContentSize(cc.size(tempLbWidth,30))
	self.ui.m_lvCurMax:setVisible(isMaxLv)
	self.ui.m_lvCurMax:setString("(Max)")
	local posx = self.ui.m_lvCur:getPositionX() + tempLbWidth
	self.ui.m_lvCurMax:setPositionX(posx)

	if nextCfg then
		self.ui.m_lvNext:setString(getLang("115804")..getLang("194002", nextLv))
		if not self.nextDescLabel then
			self.nextDescLabel = self:initDesc(self.ui.m_infoListNext, getLang(nextCfg.desc, nextCfg.para1))
		else
			self.nextDescLabel:setString(getLang(nextCfg.desc, nextCfg.para1))
		end
	end
	self.costItems = {}
	self.ui.m_costNode:setVisible(not isMaxLv and not string.isNilOrEmpty(curCfg.cost))
	if not string.isNilOrEmpty(curCfg.cost) then
		local costArr = string.split(curCfg.cost,"|")
		self.ui["m_costNode1"]:setVisible(false)
		self.ui["m_costNode2"]:setVisible(false)
		for index, value in ipairs(costArr) do
			local paramsTbl = string.split(value,";")
			self.costItems[index] = paramsTbl
			local costItemId = atoi(paramsTbl[1])
			local itemNeedNum = atoi(paramsTbl[2])
			if itemNeedNum > 0 then
				self.ui["m_costNode"..index]:setVisible(true)
				local toolInfo = ToolController:call("getToolInfoForLua", costItemId)
				local count = toolInfo and toolInfo:call("getCNT") or 0
				local iconNode = self.ui["m_item"..index]
				local itemData = {type = 0,itemId = costItemId}
				LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 60, nil, nil, nil, true)
				iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
				self:setCostlbNum(count,itemNeedNum,costItemId,self.ui["m_costlbNode"..index],"m_costLabel"..index,self.ui["m_btnItemGet"..index])
			end
		end
		local posX = #self.costItems == 1 and 0 or -125
		self.ui.m_costNode1:setPositionX(posX)
	end
	
	local lbTxt = curLevel == 0 and getLang("102113") or getLang("102104") -- 102113=解锁 102104=升级
	if isMaxLv then
		lbTxt = getLang("221094")
	end
	self.ui.m_lbBtn:setString(lbTxt)
	local lockState = self.thCtrl:checkUpCondition(self.deviceId, 0)
	self.ui.m_btn:setEnabled(lockState~=false and not isMaxLv)--and upConditionState~=false
end

function TheHeavensRenovationDetailView:setCostlbNum(count, itemNeedNum, costItemId, lbCostNode, lbName, pGetNode)
	local text1 = CC_ITOA_2K(count)
	self.ui[lbName.."_0"]:setString(text1)
	self.ui[lbName.."_0"]:setColor(count>= itemNeedNum and cc.GREEN or cc.RED)
	local str = string.format("/%s",CC_CMDITOA(atoi(itemNeedNum)))
	self.ui[lbName.."_1"]:setString(str)
	local tempLb1 = cc.Label:createWithSystemFont(text1, "Helvetica", 18)
	local tempLb2 = cc.Label:createWithSystemFont(str, "Helvetica", 18)
    local width = tempLb1:getContentSize().width - tempLb2:getContentSize().width
	local itemJump = self.thCtrl:checkItemIsJump(costItemId)
	local offSetX = itemJump and 5 or 13
	lbCostNode:setPositionX(width*0.5+offSetX)
	pGetNode:setVisible(itemJump)
end

function TheHeavensRenovationDetailView:initDesc(infoList, content, size)
	if not size then size = 18 end
	infoList:removeAllChildren()
    local ContentLabel = cc.Label:createWithSystemFont(content, "Helvetica", size, cc.size(0.0,0))
    ContentLabel:setPosition(cc.p(0,0))
    ContentLabel:setAnchorPoint(cc.p(0, 0))
    ContentLabel:setColor(cc.c3b(188,188,188))
    ContentLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    ContentLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    ContentLabel:setDimensions(infoList:getContentSize().width, 0)

	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(infoList:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		infoList:addChild(scrollView);
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(ContentLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = ContentLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, infoList:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end
	return ContentLabel
end

function TheHeavensRenovationDetailView:getUpConditionData(upCondition)
	local upConditionData = {}
	local tempTbl = string.split(upCondition, "|")
    for key,v in pairs(tempTbl) do
        local vTbl = string.split(v, ";")
        local level = self.thCtrl:getDeviceLevelById(vTbl[1])
		table.insert(upConditionData, {deviceId=vTbl[1], level=vTbl[2],okState=level>=atoi(vTbl[2])})
    end
	return upConditionData
end

function TheHeavensRenovationDetailView:initTableView()
	TableViewSmoker:createView(self.ui, "m_listTableView", "game.TheHeavens.TheHeavensRenovationConditionCell", 1, 3, "TheHeavensRenovationConditionCell")
end

function TheHeavensRenovationDetailView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function TheHeavensRenovationDetailView:onEnter( )
	registerScriptObserver(self, self.updateView, "MsgTheHeavensReformCommand")
	registerScriptObserver(self, self.updateView, "TheHeavensRenovationDetail_refresh")
end

function TheHeavensRenovationDetailView:onExit( )
	unregisterScriptObserver(self, "MsgTheHeavensReformCommand")
	unregisterScriptObserver(self, "TheHeavensRenovationDetail_refresh")
end

function TheHeavensRenovationDetailView:onBtnItemGet(pSender, event)
	local tag = pSender:getTag()
	local costData = self.costItems[tag]
	local costItemId = costData and costData[1] or ""
	if string.isNilOrEmpty(costItemId) then return end
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(costItemId)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function TheHeavensRenovationDetailView:onClickBtn()
	if self.thCtrl.exploreStatus ~= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027201"), 3, 0, true)
		return 
	end
	self.thCtrl:requestReform(self.deviceId)
end

function TheHeavensRenovationDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensRenovationDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensRenovationDetailView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensRenovationDetailView