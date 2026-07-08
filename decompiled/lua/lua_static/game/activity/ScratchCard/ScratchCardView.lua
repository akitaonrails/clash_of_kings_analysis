-- 刮刮乐57709
local ScratchCardView = class("ScratchCardView", PopupBaseView)

local ScratchType = {
	Single = 0,-- 单刮
	BatchManual = 1,-- 一键刮 倍数需要手动
	ScratchTc = 2,-- 手动刮涂层
	ScratchTcOneKey = 3,-- 一键后手动刮涂层
}

function ScratchCardView:create()
	local view = ScratchCardView.new()
	
	local size = cc.Director:getInstance():getVisibleSize()
	
	Drequire("game.activity.ScratchCard.ScratchCardView_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
	return view
end

function ScratchCardView:initView()
	self.isOpenScratchTc = CCCommonUtilsForLua:isFunOpenByKey("scrape_happy_tc")
	self.m_actId = self:getMgrIns():getActId()
	self.costOneNum = 0
	self.costMulNum = 0
	self.bigInfos = {}
	self.isMarquee = false
	self.m_isSkip = not self:getMgrIns():getHasAni() -- 跳过动画
	self.isOneScrapeType = -1 -- 一张刮完0;全未刮新的-1;正在刮1;刮涂层2
	self.oneKeyScrape = false -- 是否一键刮
	self.multiLabelOrgPosTbl = {}
	self.isScrapeTc = false -- 是否刮涂层
	self.freeNum = 0
	self.isPlayScrapeTen = false

	self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
	self:getMgrIns():getEvent('scratchBackOne'):add(self.scratchBackOne,self)
	self:getMgrIns():getEvent('scrapeTenBack'):add(self.scrapeTenBack,self)
	self:getMgrIns():getEvent('refreshMarquee'):add(self.refreshMarquee,self)
	self:getMgrIns():getEvent('onRecordBack'):add(self.onRecordBack,self)
	self:getMgrIns():getEvent('scrapeTcRewardBack'):add(self.scrapeTcRewardBack,self)

	self:initTouchLayer()

	self:initUI()
	self:getMgrIns():reqData()
	utils.attachBackFrom(self, self.m_actId)

	GlobalDataCtr.setViewCokPaymentLayerOffestY(self.ui.m_NodeTop, 66)
	GlobalDataCtr.setViewCokPaymentLayerOffestY(self.ui.m_pNotice, 66)
	return true
end

-- Scratch tc start---
function ScratchCardView:initTouchLayer()
	if not self.isOpenScratchTc then
		return
	end
	self:initAreaTcPoints()
	self:refreshTc()
	
	local pEarse = CCLoadSprite:createSprite("57709_BG_jinengkuang_bai.png")
	pEarse:setContentSize(cc.size(94,94))
	pEarse:setScale(0.7)
	pEarse:retain()
	self.pEarse = pEarse 

    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
			self:onTouchMoved(x, y)
        else
			self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function ScratchCardView:refreshTc()
	if not self.isOpenScratchTc then return end
	self.isScrapeTc = false
	self.tcScrapePoints = {}
	self.tArea = 0
	self.reqTcReward = false
	self.ui.m_tcNode:removeChildByTag(1001)
	--涂层
	-- local bgSize = cc.size(493,655)
	local pBg = CCLoadSprite:createSprite("57709_guaguale21.png")
	local bgSize = pBg:getContentSize()
	pBg:setPosition(ccp(bgSize.width/2,bgSize.height/2))
	--将图层遍历到texture,再将texture加入当前层
	local rSize = bgSize--pBg:getContentSize()

	local ptex = cc.RenderTexture:create(rSize.width, rSize.height)
	ptex:setPosition(ccp(bgSize.width/2,bgSize.height/2))
	ptex:retain()
	ptex:setTag(1001)
	self.ui.m_tcNode:addChild(ptex)
	-- self:addChild(ptex)
	ptex:begin()
	pBg:visit()
	ptex:endToLua()
	self.ptex = ptex

	self:updTcNode()
end

function ScratchCardView:onTouchBegan(x, y)
	if self.ui.m_tcNode:isVisible() == false or self.isPlayScrapeTen then 
		return 
	end
	local pos = self.ui.m_tcNode:convertToNodeSpace(cc.p(x, y))
	local rect = self.ui.m_touchNodetc:getBoundingBox()
	local a = cc.rectContainsPoint(rect, pos)
    -- Dprint("@@ ScratchCardView:onTouchBegan", self.oneKeyScrape, "touchInside:", a)
    -- if not self.oneKeyScrape and cc.rectContainsPoint(rect, pos) == true then 
	if  cc.rectContainsPoint(rect, pos) == true then 
		local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(self.costItemId)):call("getCNT") or 0
		if self.isOneScrapeType == -1 and self.freeNum == 0 and resCount < self.costOneNum then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("681579"))
			self:onAddResBtnClick()
			return false
		end

		self.touchPoint = ccp(x, y)
        return true    
    end
	return false
end

function ScratchCardView:onTouchMoved(x, y)
	if self.ui.m_tcNode:isVisible() == false then 
		return 
	end
	-- if self.haveResult then
	-- 	return
	-- end
	-- Dprint("@@ ScratchCardView:onTouchMoved")
	if ccpDistance(self.touchPoint, ccp(x ,y)) < 40 then return end
	if not self.isScrapeTc then
		self.isScrapeTc = true
		if not self.oneKeyScrape and self.isOneScrapeType ~= 3 then
			if self.freeNum > 0 then
				LogController:postEventLog("ScrapeHappy_Free_Clicked", {uid=PlayerInfoController:getUid()})   
			end
			LogController:postEventLog("ScrapeHappy_scrapeTc", {uid=PlayerInfoController:getUid()})   
			self:doScratch(ScratchType.ScratchTc)
		end
		self:updateBottomBtns()
	end
	
	local posX = math.floor(x)
	local posY = math.floor(y)
	local pos = self.ui.m_tcNode:convertToNodeSpace(cc.p(posX, posY))--cc.p(x, y)

	local function eraseTc(pos)
		self.pEarse:setPosition(pos.x,pos.y)
		self.pEarse:setBlendFunc(cc.blendFunc(0,gl.ONE_MINUS_SRC_ALPHA))
		self.ptex:begin()
		self.pEarse:visit()
		self.ptex:endToLua()
	end
	
	local posA = self.ui.m_tcNode:convertToNodeSpace(cc.p(posX, posY))
	if self.isOneScrapeType == 3 or (self.isOneScrapeType == 0 and self.oneKeyScrape) then
		local curTicketData = self:getMgrIns():getTicketData()
		if curTicketData and curTicketData.ticket and curTicketData.ticket.area and not table.isNilOrEmpty(self.cellAreas) then
			local area = curTicketData.ticket.area
			eraseTc(pos)
			for index = 1, 12 do
				local rect = self.cellAreas[index]:getBoundingBox()
				if area and area[index].isScrape == "0" and cc.rectContainsPoint(rect, posA) then
					local sWidthNum = 30
					local rNode = self.ui["m_node"..index]
					local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
					local startPosX = targetPos.x-90*0.5 
					local startPosY = targetPos.y+15--sWidthNum*0.5

					local ax = (posA.x-startPosX)/sWidthNum 
					local ay = (startPosY+sWidthNum/2 -posA.y)/sWidthNum 
					local rPosX = math.floor(ax)*sWidthNum + startPosX
					local rPosY = startPosY - math.floor(ay)*sWidthNum 
					local astr = tostring(rPosX)..";" .. tostring(rPosY)
					if self.areaTcPointsCells[astr]  and not self.tcScrapePoints[astr] then
						self.tcScrapePoints[astr] = true
						-- local a = self.ui.m_taNode:getChildByName(astr)
						-- if a then a:setOpacity(50) end
						self:checkCellTc(index, startPosX, startPosY, sWidthNum)
					end
				end
			end
		end
	else
		local rect = self.ui.m_tArea:getBoundingBox()
		if cc.rectContainsPoint(rect, posA) then
			eraseTc(pos)
			local sWidthNum = 60
			local ax = (posA.x-self.tcStartPos.x)/sWidthNum 
			local ay = (self.tcStartPos.y+sWidthNum/2 -posA.y)/sWidthNum 
			local rPosX = math.floor(ax)*sWidthNum + self.tcStartPos.x
			local rPosY = self.tcStartPos.y - math.floor(ay)*sWidthNum 
			local astr = tostring(rPosX)..";" .. tostring(rPosY)
			if self.areaTcPoints[astr]  and not self.tcScrapePoints[astr] then
				self.tcScrapePoints[astr] = true
				self.tArea = self.tArea + sWidthNum*sWidthNum
			end
			self:getNumberAllVisible(posA)
		end
	end
end

function ScratchCardView:onTouchEnded(x, y)
	if not self.isScrapeTc then return end
	if self.haveResult then
		local curTicketData = self:getMgrIns():getTicketData()
		self:scrapeTcRewardBack(curTicketData)
		return 
	end
	local per = (self.tArea / self.orgTArea)*100
	-- Dprint("@@ ScratchCardView:onTouchEnded", per, math.floor(per), self.orgTArea, self.tArea)
	if  self:isNumberAllVisible() and math.floor(per) > 83 and not self.reqTcReward  then
		self.reqTcReward = true
		self:getMgrIns():reqScratchTcReward()
	end
end
function ScratchCardView:isNumberAllVisible()
	
	local isNumberAllVisible = true
	if table.isNilOrEmpty(self.isNumberVisible)then
		return true
	end
	local is = true
	for i,v in ipairs(self.items) do
		if v.isNumber then
			local area = self.isNumberVisible[i]
			if not area then
				return false
			end
			if area and   area/(90*90) * 100 < 30 then
				is = false
				break
			end
		end
	end
    return is
end
function ScratchCardView:getNumberAllVisible(posA)
	for i,v in ipairs(self.items) do
		if v.isNumber then
			--检测刮得区域大小
			local sWidthNum = 30
			local rNode = self.ui["m_node"..i]
			local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
			local startPosX = targetPos.x-90*0.5 
			local startPosY = targetPos.y+15--sWidthNum*0.5

			local ax = (posA.x-startPosX)/sWidthNum 
			local ay = (startPosY+sWidthNum/2 -posA.y)/sWidthNum 
			local rPosX = math.floor(ax)*sWidthNum + startPosX
			local rPosY = startPosY - math.floor(ay)*sWidthNum 
			local astr = tostring(rPosX)..";" .. tostring(rPosY)
			if not table.isNilOrEmpty( self.areaTcPointsCellsNew) and self.areaTcPointsCellsNew[astr]  and not self.tcScrapePointsNew[astr] then
				self.isNumberVisible[i] = (self.isNumberVisible[i] or 0) +  sWidthNum*sWidthNum
				self.tcScrapePointsNew[astr] = true
			end
        end
	end
end
-- Scratch tc end---

function ScratchCardView:initUI()
	self:resetItems()
	self.ui.m_nodeBottom:setVisible(false)
    self.ui.m_wallBtn:setVisible(false)
	self:updateTotalReward(false)
end

function ScratchCardView:refreshView()
	local data = self:getMgrIns():getData()
	-- dump(data, "ScratchCardView:refreshView data-0")
	self.ui.m_nodeBottom:setVisible(true)

	local bigItemId = data.itemId
	self.itemId = data.itemId
	local bigmultiple = data.bigMultiple -- 超级大奖倍数
	self:getMgrIns():setBigMultiple(bigmultiple)
	local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", bigItemId, "icon") .. ".png"
	local frame = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 108, true)
	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(frame)

	local label = Drequire("game.components.SimpleBitmapLabel").new()
    label:setFontPrefix("57709_guagualexiaoshuzi")
    label:setSpace(0)
    label:setString(tostring(bigmultiple))
    label:setCascadeOpacityEnabled(true)
    self.ui.m_rewardNode:addChild(label)

	local costItemId = data.costItemId--"210446" -- 36003745
	self.costItemId = costItemId
	local costOne = data.costItemNum
	local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", costItemId, "icon") .. ".png"
	local picFrame = utils.getSafeSpriteFrame( picName, "ativity_icon_beiyong.png" )
	if picFrame then
		self.ui.m_costOneIconSpr:setSpriteFrame(picFrame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_costOneIconSpr, 90, true)
	end
	self.ui.m_oneCostLabel:setString("x".. costOne)
	self.costOneNum = tonumber(costOne)

	local costMulCount = data.scrapeTenCostNum
	local picName = CCCommonUtilsForLua:getPropByIdGroup("goods", costItemId, "icon") .. ".png"
	local picFrame = utils.getSafeSpriteFrame( picName, "ativity_icon_beiyong.png" )
	if picFrame then
		self.ui.m_costMulIconSpr:setSpriteFrame(picFrame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_costMulIconSpr, 90, true)
	end
	self.ui.m_mulCostLabel:setString("x".. costMulCount)
	self.costMulNum = tonumber(costMulCount)
	
	local mulCount = data.scrapeTenNum or "10"
	self.mulCount = tonumber(mulCount) 
	self.ui.m_scratchMulLabel:setString(getLang("52655204", mulCount)) 

	-- costRes
	local costResId = data.costItemId --"210446"
	local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",costResId, "icon") .. ".png"
	local frame = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 40, true)
	self.ui.m_ResNode:removeAllChildren()
	self.ui.m_ResNode:addChild(frame)

	self.freeNum = atoi(data.freeNum) -- 剩余免费次数
	self:refreshMarquee(data.bigInfo)
	self.isOneScrapeType = self:getOneScrapeType(data)
	-- Dprint("----- b self.isOneScrapeType:", self.isOneScrapeType)
	local updMulType = 0 
	if self.isOneScrapeType == ScratchType.ScratchTc then
		updMulType = 2
	elseif self.isOneScrapeType == ScratchType.ScratchTcOneKey then
		updMulType = 3
	end
	self:updateTicket(data.ticket, updMulType)
	self:refreshHasAni()
	self:updateOneKeyScrapeAndBottom(data) 

	self:updTcNode()
end

function ScratchCardView:updTcNode()
	local showTc = self.isOpenScratchTc and (self.isOneScrapeType ~= 1 ) 
	self.ui.m_tcNode:setVisible(showTc) -- 刮涂层开关开;新开;上次是刮
end

-- 打开详情
function ScratchCardView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") 
    params.info = getLang("52655202") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ScratchCardView:onAddResBtnClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.costItemId))
end

function ScratchCardView:refreshHasAni()
	self.ui.m_selectSpr:setVisible(not self:getMgrIns():getHasAni())
end

function ScratchCardView:onSwitchHasAniBtnClick()
	local state = self:getMgrIns():getHasAni()
    self.m_isSkip = state
	-- Dprint('onSwitchHasAniBtnClick: m_isSkip=' , self.m_isSkip)
	self:getMgrIns():setHasAni(not state)
	self:refreshHasAni()
end

-- 刮单格 
function ScratchCardView:select(pObj)
	if self.isOpenScratchTc then return end -- 刮图没有单点
	
	if self.isScrapeTc then
		return
	end
	if self.isOneScrapeType == -1 and self.freeNum == 0 then
		local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(self.costItemId)):call("getCNT") or 0
		if resCount < self.costOneNum then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("681579"))
			self:onAddResBtnClick()
			return
		end
	end
    if pObj then
        local cInt = tolua.cast(pObj, "CCInteger")
        if cInt then
			if self.freeNum > 0 then
				LogController:postEventLog("ScrapeHappy_Free_Clicked", {uid=PlayerInfoController:getUid()})   
			end
			self:doScratch(ScratchType.Single, cInt:getValue())
        end
    end
end

-- 一键刮开
function ScratchCardView:onClickScratchOneBtn()
	LogController:postEventLog("ScrapeHappy_OneKey_Clicked", {uid=PlayerInfoController:getUid()})   
	self:doScratch(ScratchType.BatchManual)
end

-- 免费刮卡
function ScratchCardView:onClickScratchFreeBtn()
	LogController:postEventLog("ScrapeHappy_Free_Clicked", {uid=PlayerInfoController:getUid()})   
	self:doScratch(ScratchType.BatchManual)
end

-- 刮卡 0单刮 1一键
function ScratchCardView:doScratch(scratchType, cardIndex)
	Dprint("ScratchCardView:doScratch type reqScratch:", scratchType, cardIndex)
	self:getMgrIns():reqScratch(scratchType, cardIndex) 
end

-- 连刮n张
function ScratchCardView:onClickScratchMulBtn()
	LogController:postEventLog("ScrapeHappy_Ten_Clicked", {uid=PlayerInfoController:getUid()})   
	self:getMgrIns():reqScratchTen()
end

--播放一键刮开动画
function ScratchCardView:PlayOneKeyScrape(callback)
	local atlasfile = "sk_guaguale_tx_2zhengzhanggk.atlas"
    local jsonfile = "guaguale_tx_2zhengzhanggk.json"
    local anim = utils.createSpineAnimation(atlasfile, jsonfile)
    local animtime = 0
    if anim then
        self.ui.m_oneKeyAniNode:addChild(anim)
        anim:setAnimation(0, "animation", false)
		if animtime == 0 then 
			animtime = anim:call("getAnimationDuration", "animation")
		end
		anim:runAction(utils.getDelayAction(animtime, function (  )
			anim:removeFromParent()
		end))
    end
    if callback then
        callback()
    end
end

function ScratchCardView:scratchBackOne(tbl)
	if table.isNilOrEmpty(tbl) then return end
	self.freeNum = atoi(tbl.freeNum)
	local scratchType = tonumber(tbl.type)
	self:updateOneKeyScrapeAndBottom(tbl)

	if scratchType == ScratchType.ScratchTc then -- 整刮
        self:updateTicket(tbl.ticket, 2)
        return
    end

	local judge =function( ) 
		for index=1,12 do
			if self.items[index]:getScrape() then
				return false
			end
		end  
		return true
	end
	local okFunc = function ()
		self:scrapeCompleteHandler(tbl)
	end
	if self.isOpenScratchTc then 
		if not table.isNilOrEmpty(tbl.goodsObj) then
			self.haveResult = true
		end
		if scratchType == ScratchType.BatchManual then -- 一键涂层
			local tcOneokFunc = function ()
				self:scrapeCompleteHandler(tbl)
			end
			if judge() then
				if self.haveResult then
					self.ui.m_tcNode:setVisible(false)
				end
				if self.m_isSkip then
					tcOneokFunc()
				else
					self:PlayOneKeyScrape(tcOneokFunc)
				end
			end
		elseif scratchType == ScratchType.Single then -- 一键涂层单刮
			-- if tbl.ticket then
			-- 	dump(tbl.ticket.area)
			-- end
			local curTicketData = self:getMgrIns():getTicketData()
			self:updateTicket(curTicketData.ticket, 3)
		end
		return 
	end
	
	self:updTcNode()
	if self.m_isSkip then
        self:scrapeCompleteHandler(tbl)
        return
    end
	
	if scratchType == ScratchType.Single then 
		-- single ani
		if not string.isNilOrEmpty(tbl.index) then
			local scrapeIndex = tonumber(tbl.index) + 1 
			self.items[scrapeIndex]:playScrape(okFunc)
		end
		Dprint('play single ani index:', tbl.index)
	elseif scratchType == ScratchType.BatchManual then 
		-- 一键前已有单刮的则全部单刮，否则播放一键的动画
		if judge() then
			self:PlayOneKeyScrape(okFunc)
		else
			for index = 1, 12 do
				if not self.items[index]:getScrape() then
					self.items[index]:playScrape()
				end
			end
			okFunc()
		end
	end
end

function ScratchCardView:scrapeTenBack(tbl)
	if table.isNilOrEmpty (tbl) then return end
	local tickets = tbl.tickets
	self.mulNum = #tbl.tickets
	self.mulIdx = 1
	self.mulScrapeData = tbl
	self:updateBottomBtns()
	self.ui.m_nodeBottom:setVisible(false)
	self.ui.m_wallBtn:setVisible(true)
	self.isPlayScrapeTen = true
	self:mulScrapeAutoPlay()
end

function ScratchCardView:mulScrapeAutoPlay()
    if self.mulIdx > self.mulNum or self.m_isSkip then
		local tbl = {goodsObj={}}
		local mulNum = tonumber(self.mulNum)
		local tickets = self.mulScrapeData.tickets
		tbl.goodsObj = tickets[mulNum].goodsObj
		local total = 0
		for i=1,mulNum do
			total = total + tonumber(tickets[i].goodsObj.addNum)
		end
		tbl.goodsObj.addNum = tostring(total)
		self.ui.m_nodeBottom:setVisible(true)
		self.ui.m_wallBtn:setVisible(false)
		self.isPlayScrapeTen = false
		local view = Drequire("game.activity.ScratchCard.ScratchCardSuccess").create(self, tbl)
		PopupViewController:call("addPopupView", view)
		
        return 
    end
	self.ui.m_tcNode:setVisible(false)
	local okFunc = function ()
		Dprint("ten isSkip =false", self.mulIdx , "/" , self.mulNum)
		self:scrapeTenCompleteHandler(self.mulScrapeData)
	end
	self:PlayOneKeyScrape(okFunc)
end

function ScratchCardView:scrapeCompleteHandler(tbl, event)
    -- 刮卡动画结束
	local updMulType = self.isOneScrapeType == ScratchType.ScratchTcOneKey and 3 or 1 -- 一键刮涂层
    self:updateTicket(tbl.ticket, updMulType)
	local okFunc = function ( )
		self:reset()
	end
	self:showScrapeResult(tbl, okFunc)
end

function ScratchCardView:scrapeTenCompleteHandler(tbl, event)
	Dprint("ten scrapeTenCompleteHandler ", self.mulIdx , "/" , self.mulNum)
    -- 连刮卡动画结束
	local ticketData = tbl.tickets[self.mulIdx]
	ticketData.oneKeyScrape = "1"
    self:updateTicket(ticketData, 1)
	self:updateTotalReward(true, ticketData.area)
	
	local tenOkFunc = function ( )
		self:reset()
		-- 屏蔽全不点
		self.mulIdx = self.mulIdx + 1
		local delayScrape = function ( )
			self:mulScrapeAutoPlay()
		end
		runTimeDelayFunc(self, delayScrape , 0.5)
	end
	
	runTimeDelayFunc(self, tenOkFunc , 2.6)
	--self:showScrapeResult(ticketData, tenOkFunc)
end

function ScratchCardView:showScrapeResult(tbl, okFunc)
	if table.isNilOrEmpty(tbl) or table.isNilOrEmpty(tbl.goodsObj) then return end
	local dTime = 2
	if self.isOpenScratchTc and (self.isOneScrapeType == ScratchType.ScratchTcOneKey or self.isOneScrapeType == ScratchType.ScratchTc or self.oneKeyScrape) then 
		dTime = 2
	end
    if okFunc then
		tbl.okFunc = okFunc
	end
	if not table.isNilOrEmpty(tbl.ticket) then 
		self:updateTotalReward(true, tbl.ticket.area)
	end
	local function showResult()
		local view = Drequire("game.activity.ScratchCard.ScratchCardSuccess").create(self, tbl)
		PopupViewController:call("addPopupView", view)
	end
	runTimeDelayFunc(self, showResult, dTime)
end

function ScratchCardView:updateOneKeyScrapeAndBottom(tbl)
	self.isOneScrapeType = self:getOneScrapeType(tbl)
	
	if not self.oneKeyScrape then
		if table.isNilOrEmpty(tbl.goodsObj) then
			local ticketData = tbl.ticket
			if not string.isNilOrEmpty(ticketData.oneKeyScrape) and ticketData.oneKeyScrape == "1" then
				self.oneKeyScrape = true
			end
		end

		if self.isOpenScratchTc and self.isOneScrapeType == 3 then
			self:refreshTcOneKey(false)
		end
	end
	
	self:updateBottomBtns()
end

--更新每列的总倍数及可能的大奖特效
function ScratchCardView:updateMulti(area, index, updMulType)
	local flag = 0
	local bigwinKey = "m_bigwinNode"..index
	local multiKey = "m_multiLabel"..index
	local rItemIdx = 4*index
	flag = self.items[4*index-3]:getScrape() and self.items[4*index-2]:getScrape() and self.items[4*index-1]:getScrape()
	if flag == true then
		if area[4*index-3].type == "2" and area[4*index-2].type == "2" and area[4*index-1].type == "2" then
			local atlasfile = "sk_guaguale_chaoji.atlas"
			local jsonfile = "guaguale_tx_chaoji.json"
			local anim = utils.createSpineAnimation(atlasfile, jsonfile)
			if anim then
				self.ui[bigwinKey]:removeAllChildren()
				self.ui[bigwinKey]:addChild(anim)
				anim:setAnimation(0, "animation", true)
			end
		end
		if self.items[4*index]:getScrape() then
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
			-- self.ui[multiKey]:setVisible(showMulLabel)
			if updMulType == 1 then
				if showMulLabel and not self.items[rItemIdx].showTotallb then
					-- self.ui[multiKey]:setPosition(self.multiLabelOrgPosTbl[index]) 
					self.ui[multiKey]:setVisible(showMulLabel)
					local rNode = self.ui["m_node"..rItemIdx]
					local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
					local move_to = cc.MoveTo:create(0.3,targetPos)
					local callFunc = cc.CallFunc:create(function ( ... )
						self.items[rItemIdx]:updatelbMul(multi, true)
						self.ui[multiKey]:setVisible(false)
					end)
					local dTime = (self.isOpenScratchTc or self.isPlayScrapeTen) and 1.2 or 0.4
					local sequence = cc.Sequence:create(cc.DelayTime:create(dTime),move_to,callFunc)
					self.ui[multiKey]:runAction(sequence)
				end
			elseif updMulType == 2 then
				self.ui[multiKey]:setVisible(false)
			elseif updMulType == 3 then
				self.ui[multiKey]:setVisible(true)
			else 
				self.items[rItemIdx]:updatelbMul(multi, false)
				self.ui[multiKey]:setVisible(false)
			end
		end
	else
		self.ui[multiKey]:setVisible(false)
	end
end

function ScratchCardView:playMultiMove(area)
	for index = 1, 3 do
		local rItemIdx = 4*index
		local multi = area[4*index-3].multiple * area[4*index-2].multiple * area[4*index-1].multiple
		local showMulLabel = multi and multi > 1
		if showMulLabel then
			local multiKey = "m_multiLabel"..index
			self.ui[multiKey]:setVisible(true)
			local rNode = self.ui["m_node"..rItemIdx]
			local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
			local move_to = cc.MoveTo:create(0.3,targetPos)
			local callFunc = cc.CallFunc:create(function ( ... )
				self.items[rItemIdx]:updatelbMul(multi, true)
				self.ui[multiKey]:setVisible(false)
			end)
			local sequence = cc.Sequence:create(cc.DelayTime:create(0.2),move_to,callFunc)
			self.ui[multiKey]:runAction(sequence)
		end
	end
end

function ScratchCardView:updateTicket(ticketData, updMulType)
	if table.isNilOrEmpty(ticketData) then return end
	local area = ticketData.area
	for index = 1, #self.items do
		local cell = self.items[index]
		cell:refreshCell(area[index], self.itemId, ticketData.oneKeyScrape)
	end

	--全部刮开时显示白色底板
	if ticketData.oneKeyScrape == "1" then
		self.ui.m_whiteBg:setVisible(true)
	else 
		local judge = function() 
			for index = 1,12 do
				if not self.items[index]:getScrape() then
					return false
				end
			end
			return true
		end
		if judge() then
			self.ui.m_whiteBg:setVisible(true)
		else
			self.ui.m_whiteBg:setVisible(false)
		end
	end
	for index = 1, 3 do
		self:updateMulti(area,index, updMulType)
	end
	self.isNumberVisible = {}
	self.areaTcPointsCellsNew = {}
	self.tcScrapePointsNew = {}
	for i,v in ipairs(self.items) do
		if v.isNumber then
			local rNode = self.ui["m_node"..i]
			local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
			local sWidthNum = 30
			local size = cc.size(90,90)
			local aWidth = size.width
			local aHeight = size.height
			local col = aWidth / sWidthNum
			local rol =  aHeight / sWidthNum
			local startPosX = targetPos.x-aWidth*0.5
			local startPosY = targetPos.y+15
			for index = 1, col do
				for j = 1, rol do
					local posX = startPosX + (index-1)*sWidthNum
					local posY = startPosY - (j-1)*sWidthNum
					local str = tostring(posX) .. ";" .. tostring(posY)
					self.areaTcPointsCellsNew[str] = {x=posX, y=posY}
				end
			end
		end
	end
end

function ScratchCardView:reset()
	
	self.isOneScrapeType = -1
	self.oneKeyScrape = false
	self:resetItems() 
	self:refreshTcOneKey(true)
	self.haveResult = false
	self:refreshTc()
	self:updateBottomBtns()
	self.ui.m_checkAni:setVisible(true)
	self:updateTotalReward(false)
	self:getMgrIns():setTicketData({})
end

function ScratchCardView:refreshMarquee(bigInfoData)
	-- utils.dump(self.bigInfos,"ScratchCardView:refreshMarquee")
	if not table.isNilOrEmpty(bigInfoData) then 
		self:updBigInfos(bigInfoData)
	end

	if table.isNilOrEmpty(self.bigInfos) or self.isMarquee then 
		return 
	end
	local info = table.remove(self.bigInfos,1)
	if string.isNilOrEmpty(info.serverId) == false and string.isNilOrEmpty(info.name) == false then
		self.ui.m_pNotice:setVisible(true)
		self.isMarquee = true
		self.ui.m_noticeLabel:setString(getLang('52655206',info.serverId, info.name)) 
		self:runAction(utils.getDelayAction(15, function (  )
			self.isMarquee = false
			self.ui.m_pNotice:setVisible(false)
			self:refreshMarquee()
		end)) 
	end	
end

function ScratchCardView:updBigInfos(bigInfoData)
	if not table.isNilOrEmpty(bigInfoData) then
		if bigInfoData.uid == PlayerInfoController:getUid() then
			table.insert(self.bigInfos,1,bigInfoData)
		else
			table.insert(self.bigInfos,bigInfoData)
		end
	end
	-- dump(self.bigInfos, "self.bigInfos")
end

-- 查看上一次记录
function ScratchCardView:onRecordClick()
	self:getMgrIns():reqRecordData() 
end

function ScratchCardView:onRecordBack()
	local tbl = self:getMgrIns():getRecordData()
	if table.isNilOrEmpty(tbl) or (tbl and table.isNilOrEmpty(tbl.tickets)) then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52655212"))
		return 
	end

	self.preCardTbl = tbl.tickets
	local view = Drequire("game.activity.ScratchCard.ScratchCardRecordView").create(self,tbl)
	PopupViewController:addPopupView(view)
end

function ScratchCardView:scrapeTcRewardBack(tbl)
	if table.isNilOrEmpty(tbl) then return end
	local okFunc = function ( )
		self:reset()
	end
	
	local curTicketData = self:getMgrIns():getTicketData()
	self:showScrapeResult(curTicketData, okFunc)
	if not table.isNilOrEmpty(tbl.goodsObj) then
		self:playMultiMove(curTicketData.ticket.area)
		self:getMgrIns():setTicketData({})
	end
end

function ScratchCardView:onCleanup()
	self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    self:getMgrIns():getEvent('scratchBackOne'):remove(self.scratchBackOne,self)
	self:getMgrIns():getEvent('scrapeTenBack'):remove(self.scrapeTenBack,self)
	self:getMgrIns():getEvent('refreshMarquee'):remove(self.refreshMarquee,self)
	self:getMgrIns():getEvent('onRecordBack'):remove(self.onRecordBack,self)
	self:getMgrIns():getEvent('scrapeTcRewardBack'):remove(self.scrapeTcRewardBack,self)
end

function ScratchCardView:onEnter( )
    registerScriptObserver(self, self.select, "ScratchCard.Select")
	registerScriptObserver(self,self.updateBottomBtns,PAYMENT_COMMAND_RETURN)
end

function ScratchCardView:onExit( )
    unregisterScriptObserver(self, "ScratchCard.Select")
	unregisterScriptObserver(self,PAYMENT_COMMAND_RETURN)
end

function ScratchCardView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ScratchCard.ScratchCardMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScratchCardView:resetItems()
	self.items = {}--刮区icon
	local count = 12
	for index = 1, count do
		local cell = Drequire("game.activity.ScratchCard.ScratchCardCell"):create(index, self.isScrapeTc)
		self.ui["m_node"..index]:removeAllChildren()
		self.ui["m_node"..index]:addChild(cell)
		self.items[index] = cell
	end
	self.ui.m_whiteBg:setVisible(false)
	for index = 1, 3 do
		self.ui["m_multiLabel"..index]:removeAllChildren()
		self.ui["m_bigwinNode"..index]:removeAllChildren()
		if not self.multiLabelOrgPosTbl[index] then
			local mNode = self.ui["m_multiLabel"..index]
			self.multiLabelOrgPosTbl[index] = ccp(mNode:getPositionX(), mNode:getPositionY())
		else
			self.ui["m_multiLabel"..index]:setPosition(self.multiLabelOrgPosTbl[index]) 
		end
	end
end

function ScratchCardView:updateBottomBtns()
	local costResId = self.costItemId
	local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(costResId)):call("getCNT") or 0
	self.ui.m_ResLabel:setString(CC_CMDITOA(resCount))
	--self.ui.m_PlusNode:setPositionX(self.ui.m_ResLabel:getContentSize().width+58)

	local canClickOne = true
	if resCount < self.costOneNum or self.oneKeyScrape then
		canClickOne = false
	end
	local tcState = self.isOpenScratchTc and (self.isOneScrapeType == 2 or self.isScrapeTc)
	if tcState then
		canClickOne = false
	end
	self.ui.m_scratchOneBtn:setEnabled(canClickOne) 
	CCCommonUtilsForLua:setSpriteGray(self.ui.m_costOneIconSpr, not canClickOne)

	local canClickMul = true
	if resCount < self.costMulNum or self.oneKeyScrape or  self.isOneScrapeType == 1 then
		canClickMul = false 
	end
	if tcState then
		canClickMul = false
	end
	self.ui.m_scratchMulBtn:setEnabled(canClickMul) 
	CCCommonUtilsForLua:setSpriteGray(self.ui.m_costMulIconSpr, not canClickMul)

	local showFree = self.freeNum > 0
	self.ui.m_pBtnFree:setVisible(showFree)
	self.ui.m_pBtnOne:setVisible(not showFree)
	self.ui.m_pBtnTen:setVisible(not showFree)

	self.ui.m_checkAni:setVisible(not tcState)
end

function ScratchCardView:onClickClose()
    self:call("closeSelf")
end

-- 获取一张刮的状态(一张刮完0;全未刮-1;正在刮1;手动刮涂层:全刮完且没奖2;刮涂层的一键3)
function ScratchCardView:getOneScrapeType(tbl)
	if not table.isNilOrEmpty(tbl.goodsObj) then
		return 0
	end
   
	local ticketData = tbl.ticket
	if table.isNilOrEmpty(ticketData) then
		return -1
	end
	if ticketData and ticketData.area then
		local isScrapeAll = true
		local area = ticketData.area
		for index = 1, #area do
			local areaData = area[index]
			if areaData.isScrape == "0" then
				isScrapeAll = false
				local _type = self.isOpenScratchTc and 3 or 1
				return _type
			end
		end

		if isScrapeAll and table.isNilOrEmpty(tbl.goodsObj) then
			return 2
		end
	end
	return 0
end

function ScratchCardView:updateTotalReward(isShow, area)
	self.ui.m_pTotalReward:setVisible(isShow)
	self.ui.m_pResNode:setVisible(not isShow)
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

-- 整刮
function ScratchCardView:initAreaTcPoints()
	local size = self.ui.m_tArea:getContentSize()
	local aWidth = size.width
	local aHeight = size.height
	self.orgTArea = aWidth * aHeight
	local sWidthNum = 60
	local col = aWidth / sWidthNum
	local rol =  aHeight / sWidthNum
	local startPosX = self.ui.m_tcStartNode:getPositionX()
	local startPosY =self.ui.m_tcStartNode:getPositionY()
	self.tcStartPos = ccp(startPosX, startPosY)
	self.areaTcPoints = {}
	for index = 1, col do
		for j = 1, rol do
			local posX = startPosX + (index-1)*sWidthNum
			local posY = startPosY - (j-1)*sWidthNum
			local str = tostring(posX) .. ";" .. tostring(posY)
			self.areaTcPoints[str] = {x=posX, y=posY}

			-- local aLayerColor = cc.LayerColor:create(cc.c4b(120+j*10,0, 120+index*10, 127))
			-- local aLayerColor = cc.LayerColor:create(cc.c4b(255,0, 0, 127))
			-- aLayerColor:setContentSize(cc.size(sWidthNum,sWidthNum))
			-- aLayerColor:setPosition(ccp(posX,posY))
			-- aLayerColor:setName(str)
			-- self.ui.m_taNode:addChild(aLayerColor)
		end
	end
	-- dump(self.areaTcPoints, "self.areaTcPoints")
end

-- 一键涂层n格
function ScratchCardView:refreshTcOneKey(isReset)
    if not self.isOpenScratchTc then return end

    self.isScrapeTc = false
	self.areaTcPointsCells = {}
    self.tcScrapePoints = {}
	self.tcScrapeArea = {}
    self.ui.m_tcNode:removeChildByTag(1001)
	if isReset then return end
    local curTicketData = self:getMgrIns():getTicketData()
	if table.isNilOrEmpty(curTicketData) then return end
    if table.isNilOrEmpty(curTicketData.ticket) or (table.isNilOrEmpty(curTicketData.ticket)==false and table.isNilOrEmpty(curTicketData.ticket.area) )then return end
	local area = curTicketData.ticket.area
	local rSize = cc.size(493,655)
	local ptex = cc.RenderTexture:create(rSize.width, rSize.height)
	ptex:setPosition(ccp(rSize.width/2,rSize.height/2))
	ptex:retain()
	ptex:setTag(1001)
	self.ui.m_tcNode:addChild(ptex)
	self.ptex = ptex
	self.cellAreas = {}
	self.reqAreas = {}
	--涂层
    for index = 1, 12 do
		local rNode = self.ui["m_node"..index]
		local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
		if area[index].isScrape == "0" then 
			local picName = index % 4 == 0 and "57709_guaguale10hui.png" or "57709_guaguale09hui.png"
			local pBg = CCLoadSprite:createSprite(picName)
			local bgSize = pBg:getContentSize()
			pBg:setPosition(targetPos)
			self.ptex:begin()
			pBg:visit()
			self.ptex:endToLua()
			self.reqAreas[index] = false
		end

		local sWidthNum = 30
		local aLayerColor = cc.LayerColor:create(cc.c4b(255,0, 0, 0))
		aLayerColor:setContentSize(cc.size(90,90))
		aLayerColor:setPosition(ccp(targetPos.x-90*0.5, targetPos.y-90*0.5))
		self.ui.m_taNode:addChild(aLayerColor)
		self.cellAreas[index] = aLayerColor
    end
	
	self:initAreaCellPoints(area)
    self:updTcNode()
end

-- 单刮
function ScratchCardView:initAreaCellPoints(area)
	local startPosX = self.ui.m_tcStartNode:getPositionX()
	local startPosY =self.ui.m_tcStartNode:getPositionY()
	self.tcStartPos = ccp(startPosX, startPosY)
	for index = 1, 12 do
		local rNode = self.ui["m_node"..index]
		local targetPos = ccp(rNode:getPositionX(), rNode:getPositionY())
		local sWidthNum = 30
		if area[index].isScrape == "0" then 
			local size = cc.size(90,90)
			local aWidth = size.width
			local aHeight = size.height
			local col = aWidth / sWidthNum
			local rol =  aHeight / sWidthNum
			local startPosX = targetPos.x-aWidth*0.5
			local startPosY = targetPos.y+15
			for index = 1, col do
				for j = 1, rol do
					local posX = startPosX + (index-1)*sWidthNum
					local posY = startPosY - (j-1)*sWidthNum
					local str = tostring(posX) .. ";" .. tostring(posY)
					self.areaTcPointsCells[str] = {x=posX, y=posY}

					-- local aLayerColor = cc.LayerColor:create(cc.c4b(120+j*10,0, 120+index*10, 255))
					-- -- local aLayerColor = cc.LayerColor:create(cc.c4b(255,0, 0, 127))
					-- aLayerColor:setContentSize(cc.size(sWidthNum,sWidthNum))
					-- aLayerColor:setPosition(ccp(posX,posY))
					-- aLayerColor:setName(str)
					-- aLayerColor:setTag(400+index*j)
					-- self.ui.m_taNode:addChild(aLayerColor)
				end
			end
		end
    end
	-- dump(self.areaTcPoints, "self.areaTcPoints")
end

function ScratchCardView:checkCellTc(index, startPosX, startPosY, sWidthNum)
	local curTicketData = self:getMgrIns():getTicketData()
	if table.isNilOrEmpty(curTicketData) or table.isNilOrEmpty(curTicketData.ticket)  then return end
	local area = curTicketData.ticket.area
	if area and area[index].isScrape == "0" then
		if not self.tcScrapeArea then
			self.tcScrapeArea = {}
		end
		self.tcScrapeArea[index] = (self.tcScrapeArea[index] or 0) + sWidthNum*sWidthNum

		-- local col = 90 / sWidthNum
		-- local rol =  90 / sWidthNum
		-- local isCellTcAll = true
		-- local tArea = 0
		-- for index = 1, col do
		-- 	for j = 1, rol do
		-- 		local posX = startPosX + (index-1)*sWidthNum
		-- 		local posY = startPosY - (j-1)*sWidthNum
		-- 		local str = tostring(posX) .. ";" .. tostring(posY)
		-- 		if not self.tcScrapePoints[str] then
		-- 			isCellTcAll = false
		-- 		else
		-- 			tArea = tArea + sWidthNum*sWidthNum
		-- 		end
		-- 	end
		-- end
		local per = self.tcScrapeArea[index] / (sWidthNum*sWidthNum*9)*100
		if math.floor(per) > 33 and not self.showResult and not self.reqAreas[index]  then
			self.reqAreas[index]  = true
			self:doScratch(ScratchType.Single, index-1)
		end
	end
end

return ScratchCardView
