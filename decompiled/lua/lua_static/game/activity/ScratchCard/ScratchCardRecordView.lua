-- 刮刮乐查看上一次
local ScratchCardRecordView = class("ScratchCardRecordView", PopupBaseView)

function ScratchCardRecordView:create(data)
	local view = ScratchCardRecordView.new()
	Drequire("game.activity.ScratchCard.ScratchCardRecordView_ui"):create(view,1)
	if view:initView(data) == false then
		return nil
	end
	return view
end

function ScratchCardRecordView:initView(data)
	self.m_mgrIns = require("game.activity.ScratchCard.ScratchCardMgr").getInstance()
	self.data = data
	self.items = {}
	self.curPageIdx = 1
	self.prePageIdx = self.curPageIdx
	self.preCardTbl = data.tickets
	self.itemId = data.itemId
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
	
	self:initUI()
	self.m_mgrIns:reqData()
	utils.attachBackFrom(self, self.m_mgrIns:getActId())
	return true
end

function ScratchCardRecordView:initUI()
	local count = 12
	for index = 1, count do
		local cell = Drequire("game.activity.ScratchCard.ScratchCardCell"):create(index)
		self.ui["m_node"..index]:removeAllChildren()
		self.ui["m_node"..index]:addChild(cell)
		self.items[index] = cell
	end
	self:refreshRecord(self.curPageIdx)
end

function ScratchCardRecordView:updateMulti(area, index)
	local bigwinKey = "m_bigwinNode"..index
	local multiKey = "m_multiLabel"..index
	if area[4*index-3].type == "2" and area[4*index-2].type == "2" and area[4*index-1].type == "2" then
		local atlasfile = "sk_guaguale_chaoji.atlas"
		local jsonfile = "guaguale_tx_chaoji.json"
		local anim = utils.createSpineAnimation(atlasfile, jsonfile)
		if anim then
			self.ui[bigwinKey]:removeAllChildren()
			self.ui[bigwinKey]:addChild(anim)
			anim:setAnimation(0, "animation", true)
			anim:call("getAnimationDuration", "animation")
		end
	end

	self.ui[multiKey]:removeAllChildren()
	local multi = area[4*index-3].multiple * area[4*index-2].multiple * area[4*index-1].multiple
	local showMulLabel = multi and multi > 1
	if showMulLabel then
		local label = Drequire("game.components.SimpleBitmapLabel").new()
		label:setFontPrefix("57709_guagualeshuzi")
		label:setSpace(-30)
		label:setString("X"..tostring(multi))
		label:setCascadeOpacityEnabled(true)
		label:setScale(0.3, 0.3)
		label:setPositionX(-0.5 * 0.3 * label:getWidth())
		self.ui[multiKey]:addChild(label)
	end
	self.ui[multiKey]:setVisible(showMulLabel)
end

function ScratchCardRecordView:refreshRecord(pageIdx)
	-- dump(self.preCardTbl, "refreshRecord .preCardTbl")
	self.ui.m_pageNode:setVisible(#self.preCardTbl > 0)
	self:updateArrow()
	self:reset()
	local ticketData = self.preCardTbl[self.curPageIdx]
	if table.isNilOrEmpty(ticketData) then
		return
	end

	local area = ticketData.area
	for index = 1, #self.items do
		local cell = self.items[index]
		cell:refreshCell(area[index], self.itemId)
	end
	for index = 1, 3 do
		self:updateMulti(area,index)
	end

	local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", self.itemId, "icon") .. ".png"
	local frame = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 108, true)
	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(frame)

	local bigmultiple = self.m_mgrIns:getBigMultiple()
	local label = Drequire("game.components.SimpleBitmapLabel").new()
    label:setFontPrefix("57709_guagualexiaoshuzi")
    label:setSpace(0)
    label:setString(bigmultiple)
    label:setCascadeOpacityEnabled(true)
    self.ui.m_rewardNode:addChild(label)

	self:updateTotalReward(true, area)
end

function ScratchCardRecordView:onEnter( )
	self.touchLayer:setTouchEnabled(true)
end

function ScratchCardRecordView:onExit( )
	self.touchLayer:setTouchEnabled(false)
end

-- 打开详情
function ScratchCardRecordView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") 
    params.info = getLang("52655202") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ScratchCardRecordView:onTouchBegan( x, y )
	if #self.preCardTbl == 0 then 
		return false
	end
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()
	if isTouchInside(self.ui.m_listNode, x, y) == false then
		return false
	end
	return true
end

function ScratchCardRecordView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_listNode, x, y) == false then
		return 
	end
	local angle = math.atan2(y - self.startTouchPt.y, x - self.startTouchPt.x) / math.pi * 180
	if angle > -150 and angle < -30 then
		return
	end
	if angle > 30 and angle < 150 then
		return
	end
	if os.time() - self.startTime > 1 then
		return
	end
	local winsize = getWinSize()
	if math.abs(x - self.startTouchPt.x) < winsize.width * 0.2 then
		return
	end
	if x - self.startTouchPt.x > 0 then
		self:changePage(false)
	else
		self:changePage(true)
	end
end
-- 翻页
function ScratchCardRecordView:changePage( be_plus )
	if be_plus == true then
		if self.curPageIdx >= #self.preCardTbl then 
			return
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx + 1
	else
		if self.curPageIdx <= 1 then
		 	return 
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx - 1
	end
	self:refreshViewRecord()
end

function ScratchCardRecordView:refreshViewRecord()
	self:refreshPageView()
	self:updateArrow()
end

function ScratchCardRecordView:refreshPageView(  )
	if self.prePageIdx ~= self.curPageIdx then
		local dis = -640
		if self.curPageIdx < self.prePageIdx then
			dis = 640
		end
		local posy = self.ui.m_listNode:getPositionY()
		local move1 = cc.MoveTo:create(0.1, cc.p(dis, posy))

		local fun1 = function (  )
			self.ui.m_listNode:setPositionX(-dis)
			self:refreshScrollView()
		end
		local callFun1 = cc.CallFunc:create(fun1)
		local move2 = cc.MoveTo:create(0.1, cc.p(0, posy))

		local fun2 = function (  )
			self.ui.m_listNode:setPositionX(0)
			self.prePageIdx = self.curPageIdx
		end
		local callFun2 = cc.CallFunc:create(fun2)

		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:runAction(cc.Sequence:create(move1, callFun1, move2, callFun2))
	else
		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:setPositionX(0)
		self:refreshScrollView()
	end
end

function ScratchCardRecordView:refreshScrollView()
	self:refreshRecord(self.curPageIdx)
end

function ScratchCardRecordView:updateArrow()
    self.ui.m_leftArrow:setVisible(self.curPageIdx > 1)
	self.ui.m_rightArrow:setVisible(self.curPageIdx < #self.preCardTbl)
end

function ScratchCardRecordView:onLeftBtnClick()
    if self.curPageIdx > 1 then 
		self.prePageIdx = self.curPageIdx
        self.curPageIdx = self.curPageIdx - 1
        self:refreshViewRecord()
    end
end

function ScratchCardRecordView:onRightBtnClick()
	if self.curPageIdx < #self.preCardTbl then 
		self.prePageIdx = self.curPageIdx
        self.curPageIdx = self.curPageIdx + 1
        self:refreshViewRecord()
    end
end

function ScratchCardRecordView:onCloseClick()
	PopupViewController:call("removePopupView", self)
end

function ScratchCardRecordView:reset()
	self.items = {}--刮区icon
	local count = 12
	for index = 1, count do
		local cell = Drequire("game.activity.ScratchCard.ScratchCardCell"):create(index)
		self.ui["m_node"..index]:removeAllChildren()
		self.ui["m_node"..index]:addChild(cell)
		self.items[index] = cell
	end
	for index = 1, 3 do
		self.ui["m_multiLabel"..index]:removeAllChildren()
		self.ui["m_bigwinNode"..index]:removeAllChildren()
	end
end

function ScratchCardRecordView:updateTotalReward(isShow, area)
	self.ui.m_pTotalReward:setVisible(isShow)
	if not isShow then return end

	local totalCount = self.m_mgrIns:getTotalCount(area)
	local cnode = self.ui.m_tRewardNode:getChildByTag(GOODS_BG_TAG)
	if not cnode then
		local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", self.itemId, "icon") .. ".png"
		local frame = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 54, true)
		frame:setTag(GOODS_BG_TAG)
		self.ui.m_tRewardNode:addChild(frame)
	end
	self.ui.m_tRewardLabel:setString("x".. totalCount)
end

return ScratchCardRecordView
