local OLegendReportTJDetailView = class("OLegendReportTJDetailView",
	function()
		return PopupBaseView:create()
	end
)
local OLegendReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendReportTJDetailView:create(data)
	local view = OLegendReportTJDetailView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendReportTJDetailView.ccbi",0,nil,true,{"onButtonClose"})
	if view:initView(data) then
		return view
	end
end

function OLegendReportTJDetailView:initView(data)
	OL_Controller:loadEnemyRes()

	local cfg = data.cfg
	local monsterId = table.isNilOrEmpty(cfg) and data.monsterId or cfg.id
	if not string.isNilOrEmpty(data.monsterId) and table.isNilOrEmpty(cfg) then
		cfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(data.monsterId)
	end
	local showPosType = data.showPosType or 1
	if showPosType == 2 then
		local bottomPosX,bottomPosY = self.ui.m_bottomRefNode:getPosition()
		self.ui.m_rootNode:setAnchorPoint(ccp(0.5,0))
		self.ui.m_rootNode:setPosition(ccp(bottomPosX,bottomPosY))
	end
	local monsterData = OL_Controller:getMonsterDataById(monsterId)
	local winNum = monsterData and atoi(monsterData.victoryCount) or 0
	self.ui.m_lblName:setString(getLang(cfg.name))
	self.ui.m_lblGroupName:setString(getLang(cfg.influence))
	self.ui.m_lblWinNum:setString(getLang('52902758', tostring(winNum)))
	local imageName = winNum > 0 and cfg.image or "card_oLegend_enemy_default"
	local sf = CCLoadSprite:call("getSF", imageName..".png")
    if sf then
        self.ui.m_icon:setSpriteFrame(sf)
    end
	local showPowerType = not string.isNilOrEmpty(cfg.monster_power_type)
	self.ui.m_mPowerTypeSpr:setVisible(showPowerType)
	if showPowerType then
		local cData = OLegendReportController:getMonsterEffCfgByType(cfg.monster_power_type)
		local powerTypeSp = CCLoadSprite:call("getSF", cData.mini_icon..".png")
		if powerTypeSp then
			self.ui.m_mPowerTypeSpr:setSpriteFrame(powerTypeSp)
		end
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_mPowerTypeSpr, 30, true)
	end
	local namePosX = showPowerType and 285 or 255
	self.ui.m_lblName:setPositionX(namePosX)
	local effsList = string.splitNSep(cfg.effect_type, "|;" )
	local effsTxtArr = {'52902716', '52902717', '52902718'}
	for index = 1, 3 do
		local effNode = self.ui["m_effNode"..index]
		effNode:setVisible(true)
		self.ui["m_effTxt"..index]:setString(getLang(effsTxtArr[index]))
		local list = effsList[index] or {}
		local isEff = #list > 0 and not string.isNilOrEmpty(list[1])
		local m_lbNoEffNode = self.ui["m_lbNoEff"..index]
		m_lbNoEffNode:setVisible(not isEff)
		m_lbNoEffNode:setString(getLang('52903581'))
		if isEff then
			self:createPicScrollView(effNode,list) 
		end
	end
	self:setLogDesc(cfg)

	registerTouchHandler(self)
	LuaScriptGuideController:getInstance():addUI("OldKing_Monster_Details_Close_Btn", self.ui.m_pControlButton54)
	return true
end

function OLegendReportTJDetailView:setLogDesc(data)
	local text = getLang(data.desc)
	self.ui.m_infoList:removeAllChildren()
	local width = self.ui.m_infoList:getContentSize().width
	text = "<s 18><c bdbdbdff>"..text
	local ContentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
    ContentLabel:setAnchorPoint(cc.p(0, 0))

	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(self.ui.m_infoList:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.ui.m_infoList:addChild(scrollView);
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(ContentLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = ContentLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, self.ui.m_infoList:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end

	return ContentLabel
end

function OLegendReportTJDetailView:createPicScrollView(parentNode, list)
	local width,height = 40,50
    local scrollView = cc.ScrollView:create()
	local viewSize = CCSize(260, height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(135,-width*0.5))
	scrollView:setScale(1)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setTouchEnabled(#list > 5)
	parentNode:addChild(scrollView)
	
	local layer = cc.Layer:create()
	layer:setAnchorPoint(cc.p(0,0))
	layer:setContentSize(cc.size(width * #list, height))
	for i=1,#list do
		local cData = OLegendReportController:getMonsterEffCfgByType(list[i])
		local iconName = cData and cData.icon or ""
		local pngname = iconName .. ".png"
		local iconSpr = CCLoadSprite:call("createSprite", pngname)
		if not string.isNilOrEmpty(iconName) and iconSpr then
			iconSpr:setAnchorPoint(0, 0)
			CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 40, true)
			iconSpr:setPosition(width * (i-1), 0) 
			layer:addChild(iconSpr)
		end
	end
	local wid = #list*width
	scrollView:setContentSize(cc.size(wid, height))
	scrollView:addChild(layer)
end

function OLegendReportTJDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchBg, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function OLegendReportTJDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end
function OLegendReportTJDetailView:onButtonClose()
	self:call("closeSelf")
end 
return OLegendReportTJDetailView