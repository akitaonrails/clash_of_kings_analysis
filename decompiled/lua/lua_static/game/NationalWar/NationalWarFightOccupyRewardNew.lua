local NationalWarFightOccupyRewardNew = class("NationalWarFightOccupyRewardNew",
	function()
		return PopupBaseView:create()
	end
)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarFightOccupyRewardNew:create(rewardData, buffData, hasTowerNum, dayAward)
	local view = NationalWarFightOccupyRewardNew.new()
	Drequire("game.NationalWar.NationalWarFightOccupyRewardNew_ui"):create(view, 1)
	if view:initView(rewardData, buffData, hasTowerNum, dayAward) then
		return view
	end
end

function NationalWarFightOccupyRewardNew:initView(rewardData, buffData, hasTowerNum, dayAward)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local sourceData = {}
	
	local baseValue, addValue, limitTower = nwCtl:getTowerGoodsRewardValue()
	hasTowerNum = math.min(hasTowerNum, limitTower)
	for index = 1, #rewardData do
		local id = rewardData[index].value.id
		local des = CCCommonUtilsForLua:call("getPropById", id, "name")
		local num = 0
		if hasTowerNum > 0 then
			num = tonumber(rewardData[index].value.num) * (baseValue + hasTowerNum * addValue)/ 100
		end
		table.insert(sourceData, {itemId = rewardData[index].value.id, desc = des, num = num})
	end
	self.ui:setTableViewDataSource("m_listTableView", sourceData)

	local buffDataNew = {}
	local oneArrData = {}
	for i=1, #buffData do
		buffData[i].scale = 1
        if i % 2 == 0 then
			table.insert( oneArrData, #oneArrData+1, buffData[i])
			table.insert( buffDataNew, #buffDataNew+1, oneArrData)
            oneArrData = {}
        else
            table.insert( oneArrData, #oneArrData+1, buffData[i])
            if i == #buffData then
                table.insert( buffDataNew, #buffDataNew+1, oneArrData)
                oneArrData = {}
            end
		end
	end
	self.ui:setTableViewDataSource("m_buffTable", buffDataNew)

	self.ui.m_titleLabel1:setString(getLang("9200783"))
	self.ui.m_titleLabel2:setString(getLang("9200783"))
	self.ui.m_desLabel:setString(getLang("9200785"))
	self:createTitleAndContent(getLang("9200945"), self.ui.m_layerContent)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("105036"))

	if dayAward == "0" or hasTowerNum == 0 then
		self.ui.m_btnGetReward:setEnabled(false)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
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



	return true
end

function NationalWarFightOccupyRewardNew:createTitleAndContent(info, nodeInfo)
    local scrollView = cc.ScrollView:create()
    local viewSize = nodeInfo:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    nodeInfo:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
    
end

function NationalWarFightOccupyRewardNew:onEnter( )

end

function NationalWarFightOccupyRewardNew:onExit( )
	
end

function NationalWarFightOccupyRewardNew:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function NationalWarFightOccupyRewardNew:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function NationalWarFightOccupyRewardNew:onCloseButtonClick()
	self:call("closeSelf")
end

function NationalWarFightOccupyRewardNew:onClickGetReward()
	if nwCtl:isInNationalServerMap() then
		nwCtl:getTowerReward()
		self.ui.m_btnGetReward:setEnabled(false)
	else
		nwCtl:gotoNaitonalWarServerMap()
	end
end

function NationalWarFightOccupyRewardNew:onBtnInfo()
	local params = {}
	params.title = getLang("102271")
	params.info = getLang("9200950") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return NationalWarFightOccupyRewardNew