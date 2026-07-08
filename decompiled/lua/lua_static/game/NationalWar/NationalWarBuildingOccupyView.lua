local NationalWarBuildingOccupyView = class("NationalWarBuildingOccupyView",
	function() 
		return PopupBaseView:create()
	end
)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarBuildingOccupyView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	local view = NationalWarBuildingOccupyView.new()
	Drequire("game.NationalWar.NationalWarBuildingOccupyView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function NationalWarBuildingOccupyView:initView(params)
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGotoVisit, _lang("3200041"))

	if nwCtl:isInNationalServerMap() == true then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, _lang("9200802"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBack, _lang("3200041"))
	end

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.m_params = params
	self.timeConfig = tonumber(params.data.timeConfig) / 60000
	self.m_extInfo = {}
	self.towersInfo = {}
	if self.m_params.data.towers then
		self.towersInfo = self.m_params.data.towers
		self:sortTable()
	end
	self:setTitleName(getLang(self.m_params.data.name))
	if self.m_params.type == 1 then  -- 圣坛占领
		self:setAlterOccupyView()
	elseif self.m_params.type == 2 then --祝福塔占领
		self:setAlterOccupyView()
	elseif self.m_params.type == 3 then --王座占领
		self:setThroneOccupyView()
	else -- 王座已占领
		self:setThroneView()
	end

	return true
end

function NationalWarBuildingOccupyView:sortTable()
	table.sort(self.towersInfo, 
		function(a, b) 
			return tonumber(a.bId) < tonumber(b.bId)
		end)
end

function NationalWarBuildingOccupyView:setAlterOccupyView()
	self.ui.m_nodeAlter:setVisible(true)
	self.ui.m_listNode:setVisible(true)
	self:setAtlerInfo()
	self:chooseAtlerIndex(1)
	self:updateUI()
end

function NationalWarBuildingOccupyView:setThroneOccupyView()
	self.ui.m_nodeBg:setVisible(true)
	self.ui.m_nodeThrone1:setVisible(true)
	self.ui.m_listNode:setVisible(true)
	self.m_occupyInfo = self.m_params.data.throne
	self.m_extInfo = self.towersInfo
	self:updateUI()
end

function NationalWarBuildingOccupyView:setThroneView()
	self.ui.m_nodeBg:setVisible(true)
	self.ui.m_nodeThrone2:setVisible(true)
	self.ui.m_lblKingDes1:setString(getLang(""))
	self.ui.m_lblKingDes2:setString(getLang(""))
	self.ui.m_lblKingDes3:setString(getLang(""))
end

function NationalWarBuildingOccupyView:onEnter()
	
end

function NationalWarBuildingOccupyView:onExit()
	
end

function NationalWarBuildingOccupyView:closeSelfView()
	PopupViewController:call("removePopupView", self)
end

function NationalWarBuildingOccupyView:onTouchBegan(x, y)
	for i=1, 4 do
		if isTouchInside(self.ui["m_beSelectSpr" .. i], x, y) then
			self.m_tp = ccp(x, y)
			return true
		end
	end
	return false
end

function NationalWarBuildingOccupyView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	for i=1, 4 do
		if isTouchInside(self.ui["m_beSelectSpr" .. i], x, y) then
			self:chooseAtlerIndex(i)
		else
			self.ui["m_beSelectSpr" .. i]:setVisible(false)
		end
	end
end

function NationalWarBuildingOccupyView:updateUI()
	self.ui.m_listNode:removeAllChildren()
	local scrollViewSize = self.ui.m_listNode:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_listNode:addChild(scrollView)

	local node = Drequire("game.NationalWar.NationalWarBuildingOccupyInfoNode"):create(self.m_occupyInfo, self.timeConfig, self.m_extInfo, self.m_params.state)
	local scrollContentHeight = node:getContentSize().height
	scrollView:addChild(node)
	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end
end

function NationalWarBuildingOccupyView:setAtlerInfo()
	local lableText = {}
	if self.towersInfo then
		for _, v in pairs(self.towersInfo) do
			local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(v.bId), "building_dialog"))
			table.insert( lableText, #lableText+1, name)
		end
	else
		lableText = {"1", "2", "3", "4"}
	end
	for i=1, 4 do
		self.ui["m_objName" .. i]:setString(lableText[i])
		local sprite = CCLoadSprite:call("createSprite","ek_chancel.png")
		sprite:setScale(0.4)
		self.ui["m_iconNode" .. i]:addChild(sprite)
	end
end

function NationalWarBuildingOccupyView:chooseAtlerIndex(tab)
	local towers = self.towersInfo
	self.m_occupyInfo = towers[tab]
	self.ui["m_beSelectSpr" .. tab]:setVisible(true)
	self:updateUI()
end

function NationalWarBuildingOccupyView:onPopupReturnClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function NationalWarBuildingOccupyView:onTipBtnClick(pSender, event)
	
end

function NationalWarBuildingOccupyView:onClickGotoVisit(pSender, event)
	local view = Drequire("game.NationalWar.NationalWarHonorView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

function NationalWarBuildingOccupyView:onClickBack(pSender, event)
	if nwCtl:isInNationalServerMap() == true then
		nwCtl:outNationalWarServerMap()
	else
		nwCtl:gotoNaitonalWarServerMap()
	end
end

return NationalWarBuildingOccupyView