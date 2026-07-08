local FestivalActivitiesLotteryNode = class("FestivalActivitiesLotteryNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesLotteryNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesLotteryNode_v2_ui"
end

local cardNum = 5
local cardScale = 0.9

function FestivalActivitiesLotteryNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function FestivalActivitiesLotteryNode:create(actId, ccb_ui)
	local node = FestivalActivitiesLotteryNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesLotteryNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesLotteryNode:initBase()
	self.lotteryCtl = Drequire("game.FestivalActivities.FestivalActivitiesLotteryController").getInstance()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("101313"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_resetBtn, getLang("250056"))
	self.ui.m_listTableView:setTouchEnabled(false)

	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self:changeBg()

	self.itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	--para2 = "lottery_card;1"
	self.cardPic = string.split(para2,";")

	self.confirmDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
	self.rewardPoolDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
	self.desc_info = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")

	self.ui.m_picLabel:setString(getLang(self.desc))
	
	cardScale = self.cardPic[2] and tonumber(self.cardPic[2]) or cardScale
	local xspace = (self.actId=="57349" or self.actId=="57378" or self.actId=="57450") and 100 or 50
	local cardPosY = self.ui.m_listTableView:getPositionY() + 45
	self:initCards(xspace, cardPosY, cardScale)

	local isPad = CCCommonUtilsForLua:isIosAndroidPad()
	LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = atoi(self.itemId),
                            desScale = isPad and 1.8 or 1,
                        },
            iconNode = self.ui.m_picNode,
            iconSize = 56,
            beTouch = true,
        }
    )
	self.ui.m_picNode:removeChildByTag(GOODS_BG_TAG)
end

function FestivalActivitiesLotteryNode:initCards(xspace, cardPosY, cardScale)
	for index = 1, cardNum do
		self["m_card" .. index] = CCLoadSprite:createSprite(self.cardPic[1] .. ".png")
		self["m_card" .. index]:setPosition(xspace + (index - 1) * 90, cardPosY)
		self["m_card" .. index]:setScale(cardScale)
		self:addChild(self["m_card" .. index])
	end
end

function FestivalActivitiesLotteryNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local sf = CCLoadSprite:call("getSF", self.bgPic .. ".png")
		if sf then
			local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
			self.ui.m_bgNode:addChild(bg)
		else
			CCLoadSprite:call("doResourceByCommonIndex", 506, true)
			local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")		
			bg:setScaleX(310/357)
			bg:setScaleY(454/640)
			self.ui.m_bgNode:addChild(bg)
		end
	end
end

function FestivalActivitiesLotteryNode:showFunc()
	dump("override me")
end

function FestivalActivitiesLotteryNode:onEnter2( )
	dump("override me")
end

function FestivalActivitiesLotteryNode:onEnter( )
	self:updateUI()

	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
			if self.onFestivalActivityData then
				self:onFestivalActivityData()
			end
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:refreshUI()
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA")
	self:onEnter2()
end

function FestivalActivitiesLotteryNode:onExit2( )
	dump("override me")
end

function FestivalActivitiesLotteryNode:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA")
	self:onExit2()
end

function FestivalActivitiesLotteryNode:showAllCards()
	for index = 1, cardNum do
		self["m_card" .. index]:setVisible(true)
		self["m_card" .. index]:setScale(cardScale)
	end
end

function FestivalActivitiesLotteryNode:updateUI2()
end

function FestivalActivitiesLotteryNode:updateUI()
	self.playAni = false
	self:showAllCards()

	local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.itemId))
	if tInfo then
		local cnt = tInfo:call("getCNT")
		self.ui.m_itemNumLabel:setString(CC_CMDITOA(cnt))
	end

	local data = self.lotteryCtl:getData(self.actId)
	if data then
		self.ui.m_introLabel:setString(getLang("4249772", data.canRewardCount))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_resetBtn, getLang("4249773", data.canResetRewardCount))
		self.ui:setTableViewDataSource("m_listTableView", data.randomReward)
		self.ui.m_randomBtn:setEnabled(true) -- TODO 这里还要判断拥有的道具数量 
		self.ui.m_getBtn:setEnabled(data.canRewardCount > 0 and #data.randomReward >= 5)
		self.ui.m_resetBtn:setEnabled(data.canResetRewardCount > 0 and #data.randomReward > 0)
		self.ui.m_listTableView:setVisible(true)

		--卡片逻辑
		for index = 1, #data.randomReward do
			self["m_card" .. index]:setVisible(false)
		end
	else
		self.ui.m_randomBtn:setEnabled(false)
		self.ui.m_getBtn:setEnabled(false)
		self.ui.m_resetBtn:setEnabled(false)
		self.ui:setTableViewDataSource("m_listTableView", {})
		self.ui.m_listTableView:setVisible(false)
	end
	self:updateUI2()
end

function FestivalActivitiesLotteryNode:refreshUI()
	-- TODO
	-- 播放翻牌动画，然后更新 UI
	self.clickedRandom = 2
	local data = self.lotteryCtl:getData(self.actId)
	local cardNum = table.getn(data.randomReward or { })
	if cardNum > 0 then
		local function doPlayAni()
			self.playAni = true
			self:addBtnPaticle()
			self:playAniBegan()
			if self.playcardAction then
				self:playcardAction()
				return
			end
	
			local flyNode = self:getFlyNode()
			self:addChild(flyNode)
	
			local src_x, src_y = self.ui.m_btnParticleNode:getPosition()
			local dst_x, dst_y = self["m_card" .. cardNum]:getPosition()
			
			local beziercofig = {}
			beziercofig[1] = ccp(src_x, src_y)
			beziercofig[2] = ccp(dst_x, src_y)
			beziercofig[3] = ccp(dst_x, dst_y)
			local bezier = cc.BezierTo:create(1, beziercofig)
			bezier = tolua.cast(bezier, "cc.ActionInterval")
			local ease = cc.EaseSineIn:create(bezier) 
			local function callback()
				flyNode:removeFromParent()
				local flip = cc.ScaleTo:create(0.3, 0, cardScale)
				local upfunc = cc.CallFunc:create(
					function() 
						self:updateUI()
						self:playAniEnd()
						self.clickedRandom = 0
					end)
				local cSeq = cc.Sequence:create(flip, upfunc)
				self["m_card" .. cardNum]:stopAllActions()
				self["m_card" .. cardNum]:runAction(cSeq)
			end
			local func = cc.CallFunc:create(callback)
			local seq = cc.Sequence:create(ease, func)
			flyNode:setPosition(src_x, src_y)
			flyNode:runAction(seq)
		end
		if self.beforePlayAni then
			self.playAni = true
			self:beforePlayAni(doPlayAni)
		else
			doPlayAni()
		end
	end
end

function FestivalActivitiesLotteryNode:addBtnPaticle()
	self.ui.m_btnParticleNode:removeAllChildren()
	for index = 1, 5 do
		local particle = ParticleController:call("createParticle", string.format("choukaExplosion_%d", index))
		self.ui.m_btnParticleNode:addChild(particle)
	end 
end

--开始播放抽奖动画
--继承类抽奖表现重载此接口
function FestivalActivitiesLotteryNode:playAniBegan( ... )
	dump("override me")
end

--结束播放抽奖动画
--继承类抽奖表现重载此接口
function FestivalActivitiesLotteryNode:playAniEnd( ... )
	dump("override me")
end

function FestivalActivitiesLotteryNode:getFlyNode()
	local pNode = cc.Node:create()
	for index = 14, 16 do
		local particle = ParticleController:call("createParticle", string.format("xj_fx_%d", index))
		pNode:addChild(particle)
	end
	return pNode
end

function FestivalActivitiesLotteryNode:reqData()
	self.lotteryCtl:reqData(self.actId)
end

--奖池预览
function FestivalActivitiesLotteryNode:onClickRewardPool()
	local data = self.lotteryCtl:getData(self.actId)
	if data then
		local rewardId = data.rewardId
		if rewardId ~= "" then
			local rwd = GlobalData:call("getCachedRewardData", rewardId)
			local rwdData = arrayToLuaTable(rwd)
			if rwdData then
				local tblData = {}
				local tmpRow = {}
				for index, item in ipairs(rwdData) do
					table.insert(tmpRow, { goods_id = item.value.id, num = item.value.num })

					if #tmpRow == 4 then 
			            table.insert(tblData, tmpRow)
			            tmpRow = {}          
			        end
				end
				if #tmpRow > 0 then 
			    	table.insert(tblData, tmpRow)
			    end
				local view = Drequire("game.activity.DiamonDiscount.DiamondDiscountRewardView"):create(tblData, "169941", self.rewardPoolDialog)
				PopupViewController:addPopupView(view)
			end
		end
	end
end

--随机奖励
function FestivalActivitiesLotteryNode:onClickRandom( )
	if self.clickAction then
		self:clickAction()
	end
	local data = self.lotteryCtl:getData(self.actId)
	if #data.randomReward >= 5 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249770"))
		return
	end

	-- 抽奖按钮 和 获取道具按钮 需要分开处理
	local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.itemId))
	if tInfo then
		local cnt = tInfo:call("getCNT")
		if cnt <= 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
			return
		end
	end
	if self.clickedRandom and self.clickedRandom ~= 0 then
		return
	end
	local tick = ""..getTimeStamp().."-"..math.random(1, 1000)
	self.clickedRandom = tick
	performWithDelay(self, function()
		if self.clickedRandom == tick then
			self.clickedRandom = 0
		end
	end, 5)
	
	self.lotteryCtl:reqRandom(self.actId)
end

--领取奖励
function FestivalActivitiesLotteryNode:onClickGet()
	self.clickedRandom = 0
	self.lotteryCtl:reqReward(self.actId)
end

--重置
function FestivalActivitiesLotteryNode:onClickReset()
	local function reset()
		self.clickedRandom = 0
		self.lotteryCtl:reqReset(self.actId)
	end
	YesNoDialog:show(getLang(self.confirmDialog), reset)
end

--获取更多
function FestivalActivitiesLotteryNode:onClickGetMore()
	if self.itemId then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
		PopupViewController:call("addPopupView", view)
	end
end

return FestivalActivitiesLotteryNode