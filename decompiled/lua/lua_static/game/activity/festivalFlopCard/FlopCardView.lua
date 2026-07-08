local FlopCardView = class("FlopCardView", function()
    return PopupBaseView:create()
end
)
FlopCardView.__index = FlopCardView

local FestivalFlopCardController = require("game.activity.festivalFlopCard.FestivalFlopCardController")
local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")

ccb["FlopCardView"] = ccb["FlopCardView"] or {}

local Music_Sfx_UI_shuffle = "ui_shuffle"
local Music_Sfx_UI_drafting = "ui_drafting"
local Music_Sfx_UI_putdown = "ui_putdown"
local callFromRefresh = "REFRESH"
local callFromDraw = "DRAW"
local callFromDrawAll = "DRAW_ALL"
local FLOP_CARD_REFRESH_TOUCHED = "flopcard_refresh_touched"
------------------------------------------ FlopCardView Start --------------------------------------------
function FlopCardView.create()
	local view = FlopCardView.new()
    Drequire("game.activity.festivalFlopCard.FlopCardView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

-- 9200697=开始翻牌
-- 9200698=一键翻牌
function FlopCardView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_nowCellIdx = 0

	self:setTitleName(getLang("9200640"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("104932"))	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_startBtn, getLang("9200697"))	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_flopAllBtn, getLang("9200698"))	

	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_superNode:setPositionY(self.ui.m_superNode:getPositionY() + 40)
	end
    CCLoadSprite:call("loadDynamicResourceByName", "flopcards_face")

    --是否显示奖池提示
    local tipsShowTime = cc.UserDefault:getInstance():getStringForKey("FLOPCARD_TIPS_SHOW_TIME", "")
    local now = getTimeStamp()
    Dprint("tipsShowTime ", tipsShowTime, now)
    self.ui.node_particle:setVisible(false)
    if tipsShowTime == "" then -- 未点击过
		self.ui.node_particle:setVisible(true)
    elseif tipsShowTime ~= "" and tonumber(tipsShowTime) and tonumber(tipsShowTime) < now then
    	self.ui.node_particle:setVisible(true)
    else
    	self.ui.node_particle:setVisible(false)
    end
    if self.ui.node_particle:isVisible() then
        self.ui.node_particle:removeAllChildren()
        for j=0,2 do
            local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
            particle:setScale(1.1)
            self.ui.node_particle:addChild(particle)
        end
    end

    self:initWhenOptimizationV1()

    if CCCommonUtilsForLua:isIosAndroidPad() then
    	local ts = 0.8
    	local t_arr = {self.ui.m_aniList,self.ui.m_listNode,self.ui.m_listAniNode}
    	for _,v in ipairs(t_arr) do
	    	v:setScale(ts)
	    	v:setPositionY(v:getPositionY() + 36)
    	end

    	self.ui.m_finishShareNode:setPositionY(self.ui.m_finishShareNode:getPositionY() - 5)
    end

	utils.attachBackFrom(self,"57268")
    return true
end

function FlopCardView:createCell( i )
	local view = Drequire("game.activity.festivalFlopCard.FlopCardCell"):create(self.m_flopCardInfo, i)
	self.ui.m_listNode:addChild(view)
	view:setTag(i)

	local cardNode1 = self.ui.m_aniList:getChildByTag(i - 1)
	view:setPosition(cardNode1:getPosition())
end

function FlopCardView:animCallBack(  )
	-- dump(self.m_flopCardInfo, "FlopCardView:animCallBack+++", 10)
	self.ui.m_aniList:setVisible(false)
	self.ui.m_listNode:setVisible(true)
	self.ui.m_listNode:removeAllChildren()
	for i=1,9 do
		self:createCell(i)
	end
    self:removeWaitInterface()

    if FestivalFlopCardController:isOptimizationV1() then
	    local isNoOneFloped = FestivalFlopCardController:isNoOneFloped()
		local isFlopStared = FestivalFlopCardController:getFlopStared()
		if isNoOneFloped and not isFlopStared then 
		else
			self:showCheck(not self.ui.m_playBtn.m_freeFlag)	

			local is_check = FestivalFlopCardController:accessFlopV1() == '1'
			self:setAutoFlopChecked(is_check)
		end

		if self.m_inQueringRefresh then
			self.m_inQueringRefresh = nil

			if self.m_keepAutoFlop then
				self:runAction(utils.getDelayAction(0.5,function (  )
					self:onPlayClick(self.ui.m_playBtn,nil,true)	
				end))
			end
		end

		if self.m_inQueringFlopAll then
			self.m_inQueringFlopAll = nil
			if self.m_keepAutoFlop then
				self.m_nowQueringCount = (self.m_nowQueringCount or 0) + 1
				if self.m_nowQueringCount < self:getMaxFlopV1Count() then
					self:runAction(utils.getDelayAction(1,function (  )
						self:_onPlayClick(true)
					end))
				end
			end
		end
	end
end

function FlopCardView:touchCell( ref )
	self:addWaitInterface()
	local tbl = dictToLuaTable(ref)
	if tbl.idx then
		self.m_nowCellIdx = tonumber(tbl.idx)
		FestivalFlopCardController:drawFlopCard(tbl.idx)
	end
end

function FlopCardView:onEnter()
	registerScriptObserver(self, self.refreshInfoData, "flopcard.info")
	registerScriptObserver(self, self.onRefreshAnimData, "flopcard.refresh")
	registerScriptObserver(self, self.refreshDrawData, "flopcard.draw") 
	registerScriptObserver(self, self.onFlopcardsDrawAll, "flopcard.autodraw")
	registerScriptObserver(self, self.touchCell, "flopcard_cell_touched")
	registerScriptObserver(self, self.getReward, "cell_flop_finish")
	registerScriptObserver(self, self.onFlopAllCardsAck, "flopcard_all_cards_ack")
	registerScriptObserver(self, self.afterAskAutoFlop, "callFromTodayAuto")
	registerScriptObserver(self, self.callBackToRefresh, FLOP_CARD_REFRESH_TOUCHED) 

	UIComponent:call("getInstance"):call("showPopupView", 4)

	self.am = ccb["FlopCardView"]["mAnimationManager"]
    FestivalFlopCardController.getFlopCardInfo()
end

function FlopCardView:onExit()
	unregisterScriptObserver(self, "flopcard.info")
	unregisterScriptObserver(self, "flopcard.refresh")
	unregisterScriptObserver(self, "flopcard.draw")
	unregisterScriptObserver(self, "flopcard.autodraw")
	unregisterScriptObserver(self, "flopcard_cell_touched")
	unregisterScriptObserver(self, "cell_flop_finish")
	unregisterScriptObserver(self, "flopcard_all_cards_ack")
	unregisterScriptObserver(self, "callFromTodayAuto")
	unregisterScriptObserver(self, FLOP_CARD_REFRESH_TOUCHED)
	FestivalFlopCardController:setFlopStared(false)
end

function FlopCardView:getReward(  )
    self:removeWaitInterface()
    -- dump(self.m_flopCardInfo, "FlopCardView:getReward+++", 10)
	local nowInfo = self.m_flopCardInfo.lotteryInfo[self.m_nowCellIdx]
	if tonumber(nowInfo.goodsId) > 0 and tonumber(nowInfo.goodsId) <= 100 then
		return
	end

	local addObj = self.m_flopCardInfo.addObj

	local nowGoodsId = nowInfo.goodsId
	local nowGoodsNum = tonumber(nowInfo.goodsNum)

	local isEquip = not table.isNilOrEmpty(self.m_flopCardInfo.equip_array)

	if isEquip then
		local eInfo = self.m_flopCardInfo.equip_array[1]
		nowGoodsId = eInfo.value.itemId
		nowGoodsNum = eInfo.value.count
	end

	local multy = tonumber(self.m_flopCardInfo.rewardMulty)
	local array = CCArray:create()
	for i=1,multy do
		local arrdic = CCDictionary:create()
    	local value = CCDictionary:create()
        value:setObject(CCString:create(tostring(nowGoodsId)), "id")
        value:setObject(CCString:create(tostring(nowGoodsNum)), "num")
	    arrdic:setObject(CCString:create(isEquip and tostring(RewardTypeConfig.R_EQUIP) or "7"), "type")
	    value = tolua.cast(value, "cc.Ref")
	    arrdic:setObject(value, "value")
	    arrdic = tolua.cast(arrdic, "cc.Ref")
	    array:addObject(arrdic)
	end
	local dic1 = CCDictionary:create()
    dic1:setObject(array, "1")
    dic1:setObject(CCBool:create(true), "2")
    PortActController:comFunc("flyReward",dic1)

    if isEquip then
		local dic1 = CCDictionary:create()
		local arrayRet = CCArray:create()

		for i,eInfo in ipairs(self.m_flopCardInfo.equip_array) do
			local nowGoodsId = eInfo.value.itemId
			local nowGoodsNum = eInfo.value.count
			local equip_uuid = eInfo.value.uuid

	    	local valueRet = CCDictionary:create()
		    valueRet:setObject(CCString:create(tostring(nowGoodsId)), "itemId")
		    valueRet:setObject(CCString:create(tostring(nowGoodsNum)), "count")
		    valueRet:setObject(CCString:create(tostring(equip_uuid)), "uuid")
		    arrayRet:addObject(valueRet)
	    end
	    dic1:setObject(arrayRet,"equip")
	    GCMRewardController:call("retReward", dic1)
    else
	    --ret
	    local valueRet = CCDictionary:create()
	    valueRet:setObject(CCString:create(tostring(nowGoodsId)), "itemId")
	    local nowUUID = addObj.uuid
		local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(nowGoodsId))
		if tinfo then
			local uuid = tinfo:getProperty("uuid")
			if (uuid == nil or uuid=="") then
				uuid = nowUUID
				tinfo:setProperty("uuid",uuid)
			end
			valueRet:setObject(CCString:create(tostring(uuid)), "uuid")
			local cnt = tinfo:call("getCNT") + tonumber(nowGoodsNum) * multy
			valueRet:setObject(CCString:create(tostring(cnt)), "count")
		end
		local arrayRet = CCArray:create()
	    arrayRet:addObject(valueRet)
	    local dic1 = CCDictionary:create()
	    dic1:setObject(arrayRet,"goods")
	    GCMRewardController:call("retReward", dic1)
    end
end

function FlopCardView:refreshDrawData(  )
	if self.m_nowCellIdx > 0 then
		self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
		self.ui.m_infoTTF1:setString(self.m_flopCardInfo.coinNum)
	    self.ui.m_pLabelBMFont3:setString("x" .. self.m_flopCardInfo.multy)
	    self.ui.m_infoTTF2:setString(getLang("9200650"))
	    self.ui.m_infoTTF2_1:setString(self.m_flopCardInfo.drawCost)

		local nowCell = self.ui.m_listNode:getChildByTag(self.m_nowCellIdx)
		nowCell:runFlopAnim(self.m_nowCellIdx, self.m_flopCardInfo)
		SoundController:call("playEffects", Music_Sfx_UI_drafting) 

	    self.ui.m_infoTTF4:setString(getLang("9200659", self.m_flopCardInfo.refreshCost))
	    self.ui.m_infoTTF4:setPositionX(self.ui.pic_icon3:getPositionX())
	 --    if tonumber(self.m_flopCardInfo.refreshCost) == 0 then
		-- 	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("9200655"))
		-- else
		-- 	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("104932"))
		-- end
		self:_setPlayBtn()
		self:refreshCoin()
	end
end

function FlopCardView:onFlopInfo(  )
	self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
	self:changeCardsPatterns()
	self:refreshInfoData()
end

function FlopCardView:refreshInfoData(  )
	self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
	self:changeCardsPatterns()
	self:refreshButtons()
	local isNoOneFloped = FestivalFlopCardController:isNoOneFloped()
	local isFlopStared = FestivalFlopCardController:getFlopStared()
	if not CCCommonUtilsForLua:isFunOpenByKey("flop_card_new") then 
		if isNoOneFloped and not isFlopStared then 
			self.ui.m_aniList:setVisible(false)
			self.ui.m_listNode:setVisible(true)
			self:animCallBack()
		    self:refreshFlop()		   
	    else
			self.ui.m_aniList:setVisible(true)
			self.ui.m_listNode:setVisible(false)
			self.am:runAnimationsForSequenceNamed("FadeIn")
		    local function callback()
				self:animCallBack()
			end
		    self.am:setAnimationCompletedCallback(callback)
		    self:refreshFlop()	      
	     end
	else

	    self.ui.m_aniList:setVisible(true)
		self.ui.m_listNode:setVisible(false)
		self.am:runAnimationsForSequenceNamed("FadeIn")
	    local function callback()
			self:animCallBack()
		end
	    self.am:setAnimationCompletedCallback(callback)
	    self:refreshFlop()

	end
	

end

function FlopCardView:onRefreshAnimData(  )
	self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
	FestivalFlopCardController:setFlopStared(true)
	self:refreshInfoData()
end

function FlopCardView:refreshAnimData(  )
	self.ui.m_aniList:setVisible(true)
	self.ui.m_listNode:setVisible(false)
	SoundController:call("playEffects", Music_Sfx_UI_shuffle) 
    self.am:runAnimationsForSequenceNamed("Shuffle")
    local function callback()
		self:animCallBack()
	end
    self.am:setAnimationCompletedCallback(callback)
    self:refreshFlop()
end

function FlopCardView:refreshCoin(  )
    -- coin refresh
    local coinValueRet = CCDictionary:create()
    coinValueRet:setObject(CCString:create(tostring(self.m_flopCardInfo.goodsId)), "itemId")
    local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_flopCardInfo.goodsId))
    if tinfo then
        local uuid = tinfo:getProperty("uuid")
        if (uuid == nil or uuid=="") then
            -- LuaController:flyHint("", "", getLang("132371"))   --132371=数据异常，请稍后重试
            return
        end
        coinValueRet:setObject(CCString:create(tostring(uuid)), "uuid")
        local cnt = tonumber(self.m_flopCardInfo.coinNum)
        coinValueRet:setObject(CCString:create(tostring(cnt)), "count")
    end
    ToolController:call("getInstance"):call("pushAddTool", coinValueRet)
end

function FlopCardView:refreshFlop(  )
	self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
    if tonumber(self.ui.m_infoTTF1:getString()) ~= tonumber(self.m_flopCardInfo.coinNum) then
        self:refreshCoin()
    end
	self.ui.m_infoTTF1:setString(self.m_flopCardInfo.coinNum)
    self.ui.m_pLabelBMFont3:setString("x" .. self.m_flopCardInfo.multy)
    self.ui.m_infoTTF2:setString(getLang("9200650"))
    self.ui.m_infoTTF2_1:setString(self.m_flopCardInfo.drawCost)
    self.ui.m_infoTTF3:setString(getLang("9200653"))
    local pic = CCCommonUtilsForLua:call("getIcon", self.m_flopCardInfo.goodsId)
    self.ui.pic_icon:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
    self.ui.pic_icon2:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
    self.ui.pic_icon2:setPositionX(self.ui.m_infoTTF2_1:getPositionX() + self.ui.m_infoTTF2_1:getContentSize().width + 5)

    self.ui.pic_icon3:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
    self.ui.m_infoTTF4:setString(getLang("9200659", self.m_flopCardInfo.refreshCost))
 --    if tonumber(self.m_flopCardInfo.refreshCost) == 0 then
	-- 	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("9200655"))
	-- else
	-- 	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("104932"))
	-- end
	self:_setPlayBtn()
    self.ui.m_infoTTF4:setPositionX(self.ui.pic_icon3:getPositionX())
	self:changeCardsPatterns()
end

function FlopCardView:changeCardsPatterns(  )
    -- dump("FlopCardView:changeCardsPatterns+++")
	-- self.m_flopCardInfo.cardType = 3
	for i=1,9 do
	    local cardNode1 = self.ui.m_aniList:getChildByTag(i - 1)
		local goodsNode1 = cardNode1:getChildByTag(1)
		goodsNode1:setVisible(false)
		local cardBg = cardNode1:getChildByTag(3)
		
		local diamenNode = cardNode1:getChildByTag(2)
		local diamenIcon = diamenNode:getChildByTag(0)
	    local lotteryCard = "Lottery_Card_" .. self.m_flopCardInfo.cardType .. ".png"
	    local spr = CCLoadSprite:call("getSF", lotteryCard)
	    if spr then 
	    	diamenIcon:setVisible(false)
			cardBg:setSpriteFrame(CCLoadSprite:call("loadResource", lotteryCard))
	    else
			cardBg:setSpriteFrame(CCLoadSprite:call("loadResource", "Lottery_Card2.png"))
			local picName = "Lottery_rating" .. self.m_flopCardInfo.cardType .. ".png"
			diamenIcon:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
	    end
 	end
end


--点击充值按钮
function FlopCardView:goToLibao()
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function FlopCardView:onTouchBegan(x, y)
    return true
end

function FlopCardView:onTouchMoved(x, y)
end

function FlopCardView:onTouchEnded(x, y)
end

function FlopCardView:callBackToRefresh(  )
	self:addWaitInterface()
	FestivalFlopCardController.refreshFlopCardInfo()
end

function FlopCardView:refreshButtons(  )
	local isNoOneFloped = FestivalFlopCardController:isNoOneFloped()
	local isFlopStared = FestivalFlopCardController:getFlopStared()
	if isNoOneFloped and not isFlopStared then 
		self.ui.m_flopAllBtn:setVisible(false)
		self.ui.m_playBtn:setVisible(false)
		self.ui.m_startBtn:setVisible(true) 
	else
		self.ui.m_playBtn:setVisible(true)
		self.ui.m_startBtn:setVisible(false)
		local isFlopFinish = FestivalFlopCardController:isFlopFinish()
		self.ui.m_flopAllBtn:setVisible(not isFlopFinish)
	end

	if FestivalFlopCardController:isOptimizationV1() then
		local is_check = FestivalFlopCardController:accessFlopV1() == '1'
		if is_check then
			self.ui.m_flopAllBtn:setVisible(false)	
		end
	end
end

--一键翻牌消息回来
function FlopCardView:onFlopcardsDrawAll(  )
	self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
    --dump(self.m_flopCardInfo, "FlopCardView:onFlopcardsDrawAll+++", 10)
	self:removeWaitInterface()
	self.ui.m_flopAllBtn:setVisible(false)
	self.ui.m_startBtn:setVisible(false)
	self.ui.m_playBtn:setVisible(true)
	self:_setPlayBtn()
	self:animCallBack()
	self:refreshCoin()

	self.ui.m_infoTTF1:setString(self.m_flopCardInfo.coinNum)
    self.ui.m_pLabelBMFont3:setString("x" .. self.m_flopCardInfo.multy)
    self.ui.m_infoTTF2:setString(getLang("9200650", self.m_flopCardInfo.drawCost))

    self.ui.m_infoTTF4:setString(getLang("9200659", self.m_flopCardInfo.refreshCost))
    self.ui.m_infoTTF4:setPositionX(self.ui.pic_icon3:getPositionX())
 --    if tonumber(self.m_flopCardInfo.refreshCost) == 0 then
	-- 	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("9200655"))
	-- else
	-- 	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang("104932"))
	-- end
	

	if not self.m_flopCardInfo.addObj or not self.m_flopCardInfo.addObj.add_array then 
		return
	end
	local addObjArray = self.m_flopCardInfo.addObj.add_array
	-- dump(addObjArray, "addObjArray+++", 10)
	
	local nowGoodsId = 0
	local nowGoodsNum = 0
	local array = CCArray:create()
    for k,v in pairs(addObjArray) do 
    	-- dump(v,"v++")
    	nowGoodsId = v.itemId
    	nowGoodsNum = v.add_count  
		local arrdic = CCDictionary:create()
		local value = CCDictionary:create()
	    value:setObject(CCString:create(tostring(nowGoodsId)), "id")
	    value:setObject(CCString:create(tostring(nowGoodsNum)), "num")
	    arrdic:setObject(CCString:create("7"), "type")
	    value = tolua.cast(value, "cc.Ref")
	    arrdic:setObject(value, "value")
	    arrdic = tolua.cast(arrdic, "cc.Ref")
	    array:addObject(arrdic)
	end

	if not table.isNilOrEmpty(self.m_flopCardInfo.equip_array) then
		utils.dump(self.m_flopCardInfo.equip_array,"self.m_flopCardInfo.equip_array is ,,,")

		local arrayRet = CCArray:create()
		for i,v in ipairs(self.m_flopCardInfo.equip_array) do
			nowGoodsId = v.value.itemId
	    	nowGoodsNum = v.value.count
	    	local equip_uuid = v.value.uuid

			local arrdic = CCDictionary:create()
			local value = CCDictionary:create()
		    value:setObject(CCString:create(tostring(nowGoodsId)), "id")
		    value:setObject(CCString:create(tostring(nowGoodsNum)), "num")
		    arrdic:setObject(CCString:create(tostring(RewardTypeConfig.R_EQUIP)), "type")
		    value = tolua.cast(value, "cc.Ref")
		    arrdic:setObject(value, "value")
		    arrdic = tolua.cast(arrdic, "cc.Ref")
		    array:addObject(arrdic)

		    local valueRet = CCDictionary:create()
		    valueRet:setObject(CCString:create(tostring(nowGoodsId)), "itemId")
		    valueRet:setObject(CCString:create(tostring(equip_uuid)), "uuid")
		    valueRet:setObject(CCString:create(tostring(nowGoodsNum)), "count")
			
		    arrayRet:addObject(valueRet)
		end
		local dict = CCDictionary:create()
	    dict:setObject(arrayRet,"equip")
	    GCMRewardController:call("retReward", dict)
	end

	local dic1 = CCDictionary:create()
	dic1:setObject(array, "1")
	dic1:setObject(CCBool:create(true), "2")
    PortActController:comFunc("flyReward",dic1)

	local arrayRet = CCArray:create()
    for k,v in pairs(addObjArray) do 
    	nowGoodsId = v.itemId
    	nowGoodsNum = v.add_count
	    local valueRet = CCDictionary:create()
	    valueRet:setObject(CCString:create(nowGoodsId), "itemId")
	    local nowUUID = v.uuid
		local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(nowGoodsId))
		if tinfo then
			local uuid = tinfo:getProperty("uuid")
			if (uuid == nil or uuid=="") then
				uuid = nowUUID
				tinfo:setProperty("uuid",uuid)
			end
			valueRet:setObject(CCString:create(tostring(uuid)), "uuid")
			local cnt = tinfo:call("getCNT") + tonumber(nowGoodsNum) 
			valueRet:setObject(CCString:create(tostring(cnt)), "count")
		end
    	arrayRet:addObject(valueRet)
	end
    local dic1 = CCDictionary:create()
    dic1:setObject(arrayRet,"goods")
    GCMRewardController:call("retReward", dic1)
end

function FlopCardView:onFlopAllCardsAck(  )
    FestivalFlopCardController:reqOpenAllCards()
end

--开始翻牌
function FlopCardView:onStartClick( pSender, event )
	FestivalFlopCardController:setFlopStared(true)
	self:refreshAnimData()
	self:refreshButtons()
end

--一键翻牌
function FlopCardView:onFlopAllClick( pSender, event, skipDailyNotice )
	self.m_flopCardInfo = FestivalFlopCardController.m_flopCardInfo
	-- self.m_flopCardInfo.drawAllCost = "99999"  
    if tonumber(self.m_flopCardInfo.drawAllCost) > tonumber(self.m_flopCardInfo.coinNum) then
        local function fun(  )
            if FestivalFlopCardController:isActOver() then 
                return
            end
            self:goToLibao()
        end
        local tip = getLang("9200649")  --9200649=您的幸运币不足，购买礼包可额外获赠幸运币
        if FestivalFlopCardController:isActOver() then 
           tip = getLang("9200699") 		--9200699=您的幸运币不足
		   YesNoDialog:call("show", tip)
		   return
        end
        YesNoDialog:call("show", tip, cc.CallFunc:create(fun))
        return
    end

    if skipDailyNotice then
    	self.m_inQueringFlopAll = self:canAutoFlop()
    	self:onFlopAllCardsAck()
    	return
    end

    local saveTime = utils.accessLocal(FestivalFlopCardController:getTodayNotShowKey(),nil,"")
    if not string.isNilOrEmpty(saveTime) then
    	local timeArr = string.split(saveTime,";")
    	local f1 = timeArr[1] == "1"
    	local f2 = tonumber(timeArr[2])

    	if f1 and f2 and utils.timeNow() < f2 then
    		self:onFlopAllCardsAck()
    		return
    	end
    end

    local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self.m_flopCardInfo.drawAllCost, 0, callFromDrawAll)
    PopupViewController:addPopupView(view)
end

function FlopCardView:_onPlayClick( skipDailyNotice )
	if tonumber(self.m_flopCardInfo.refreshCost) > tonumber(self.m_flopCardInfo.coinNum) then
		local function fun(  )
			if FestivalFlopCardController:isActOver() then 
				return
			end
			self:goToLibao()
		end

	    local tip = getLang("9200649")  	--9200649=您的幸运币不足，购买礼包可额外获赠幸运币
		if FestivalFlopCardController:isActOver() then 
		   tip = getLang("9200699") 		--9200699=您的幸运币不足
		   YesNoDialog:call("show", tip)
		   return
		end
		YesNoDialog:call("show", tip, cc.CallFunc:create(fun)) 
	elseif tonumber(FestivalFlopCardController:getNextCardLimit()) > tonumber(FestivalFlopCardController:getNowShowCardsNum()) then
		YesNoDialog:call("show", getLang("9200648", FestivalFlopCardController.getNextCardLimit(), self.m_flopCardInfo.refreshCost))
	else

		if skipDailyNotice then
			self.m_inQueringRefresh = self:canAutoFlop()
			self:callBackToRefresh()
			return
		end

		local saveTime = cc.UserDefault:getInstance():getStringForKey("FLOPCARD_DRAW_TIPS_SHOW", "")
        if saveTime ~= "" then
            saveTime = tonumber(saveTime)
            local curTime = getWorldTime()
            if curTime < saveTime then
                self:callBackToRefresh()
            else
		        local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self.m_flopCardInfo.refreshCost, self.m_idx, callFromRefresh)
		        PopupViewController:addPopupView(view)
            end
        else
	        local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self.m_flopCardInfo.refreshCost, self.m_idx, callFromRefresh)
	        PopupViewController:addPopupView(view)
        end
	end
end

function FlopCardView:afterAskAutoFlop(  )
	self:onPlayClick(self.ui.m_playBtn,nil,nil,true)
end

function FlopCardView:onPlayClick( pSender, event, call_by_code, call_by_ask )
	if self:canAutoFlop() then
		-- 金币不够
		if not self:canCoinNumTriggerAuto() then
			if pSender.m_freeFlag then
				self:_onPlayClick() --处于免费刷新
			else
				local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self.m_flopCardInfo.refreshCost, self.m_idx, "callFromNotEnoughCoin")
		        PopupViewController:addPopupView(view)
	        end
			return
		end

		if not call_by_code and not call_by_ask then
			self.m_autoAsk = nil
		end

		-- 二次检测
		local saveTime = utils.accessLocal(FestivalFlopCardController:getTodayAutoFlopKey(),nil,"")
	    if not string.isNilOrEmpty(saveTime) then
	    	local timeArr = string.split(saveTime,";")
	    	local f1 = timeArr[1] == "1"
	    	local f2 = tonumber(timeArr[2])

	    	if (f1 and f2 and utils.timeNow() < f2) then
	    	else
	    		if not self.m_autoAsk then
	    			self.m_autoAsk = true
		    		local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self:_getCardColor(), self.m_idx, "callFromTodayAuto")
			        PopupViewController:addPopupView(view)

			        return
		        end
	    	end
	    else
	    	utils.accessLocal(FestivalFlopCardController:getTodayAutoFlopKey(),"0;0")
	    	if not self.m_autoAsk then
	    		self.m_autoAsk = true
		    	local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):create(self:_getCardColor(), self.m_idx, "callFromTodayAuto")
		        PopupViewController:addPopupView(view)
		        return
	        end
	    end
		
		if not call_by_code then
			self.m_nowQueringCount = 0
		end
		local now_set_is_choose = self.m_nowCardSet == self:serverType2CardSet(self.m_flopCardInfo.cardType)
		
		if now_set_is_choose then
			if pSender.m_freeFlag then
				self:_onPlayClick() --处于免费刷新
			else
				if not call_by_code then
					self:setTouchBtnVis(true)
				end
				self.ui.m_touchBtn:setVisible(true)
				self:onFlopAllClick(self.ui.m_flopAllBtn,nil,true)
			end
		else
			if pSender.m_freeFlag then
				self:_onPlayClick() --处于免费刷新
			else
				if not call_by_code then
					self:setTouchBtnVis(true)
				end
				self:_onPlayClick(true)
			end
		end
		return
	end

	self:_onPlayClick()
end

function FlopCardView:onViewClick(  )
	local view = Drequire("game.activity.festivalFlopCard.FlopCardShowView"):create(self.m_flopCardInfo)
	PopupViewController:addPopupView(view)
end

function FlopCardView:onAskClick(  )
	if not self.m_flopCardInfo then
		return
	end
	local view = Drequire("game.activity.festivalFlopCard.FlopCardTipsView"):create(self.m_flopCardInfo, FestivalFlopCardController:getAllGroupRate())
	PopupViewController:addPopupView(view)
	self.ui.node_particle:setVisible(false)
end

function FlopCardView:createCardParticle( goodsNode1 )
	local resName = "UIGlow_UD_1"
    local particle = ParticleController:call("createParticle", resName)
    particle:setPosition(cc.p(0, 90))
    particle:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle)

	resName = "UIGlow_UD_1"
    local particle2 = ParticleController:call("createParticle", resName)
    particle2:setPosition(cc.p(0, -90))
    particle2:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle2)

	resName = "UIGlow_UD_2"
    local particle3 = ParticleController:call("createParticle", resName)
    particle3:setPosition(cc.p(0, 0))
    particle3:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle3)

	resName = "UIGlow_LR_1"
    local particle4 = ParticleController:call("createParticle", resName)
    particle4:setPosition(cc.p(90, 0))
    particle4:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle4)

	resName = "UIGlow_LR_1"
    local particle5 = ParticleController:call("createParticle", resName)
    particle5:setPosition(cc.p(-90, 0))
    particle5:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle5)

	resName = "UIGlow_LR_2"
    local particle6 = ParticleController:call("createParticle", resName)
    particle6:setPosition(cc.p(0, 0))
    particle6:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle6)

	resName = "UIGlow_LR_3"
    local particle7 = ParticleController:call("createParticle", resName)
    particle7:setPosition(cc.p(0, 0))
    particle7:setContentSize(cc.size(9999, 9999))
    goodsNode1:addChild(particle7)

end

function FlopCardView:removeWaitInterface( )
	if self.m_waitInterface then
    	self.m_waitInterface:call("remove")
    	self.m_waitInterface = nil
	end
end

function FlopCardView:addWaitInterface( )
	local touchSize = self.ui.node_waitInterface:getContentSize()
    self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.ui.node_waitInterface)
    self.m_waitInterface:setPosition(ccp(touchSize.width / 2, touchSize.height / 2))
end

function FlopCardView:_getToggleCardSet(  )
	local togState = self.m_cardSet
	if not togState then
		togState = utils.toNumberEnum({
			{"White",1},
			{"Blue"},
			{"Orange"},
		})
		self.m_cardSet = togState
	end

	return togState
end

function FlopCardView:toggleAutoRefreshText( to_cardSet )
	if not FestivalFlopCardController:isOptimizationV1() then
		return
	end

	local togState = self:_getToggleCardSet()
	to_cardSet = to_cardSet or togState.Orange
	if self.m_nowCardSet == to_cardSet then
		return
	end

	self.m_nowCardSet = to_cardSet

	local card_txt_arr = self.m_card_txt_arr
	if not card_txt_arr then
		card_txt_arr = {
			{getLang("9461117"),cc.c3b(255,255,255)},
			{getLang("9461116"),cc.c3b(61,164,198)},
			{getLang("9461115"),cc.c3b(208,124,68)},
		}
		self.m_card_txt_arr = card_txt_arr
	end

	local txt = card_txt_arr[to_cardSet][1]
	local color = card_txt_arr[to_cardSet][2]
	self.ui.m_checkLabelV1:setString(txt)
	self.ui.m_checkLabelV1:setColor(color)
	self.ui.m_checkBtnV1.m_ud = to_cardSet
end

function FlopCardView:initWhenOptimizationV1(  )
	if FestivalFlopCardController:isOptimizationV1() then
		self:toggleAutoRefreshText(3)
		local is_check = FestivalFlopCardController:accessFlopV1() == '1'
		self:setAutoFlopChecked(is_check)
		self.ui.m_sprTxt:setString(getLang("9200698"))
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_playSpr,true)
		self.ui.m_playSpr:setVisible(false)

		-- self.ui.m_playSpr:setVisible(true)
		-- self.ui.m_playSpr:setPositionY(self.ui.m_playSpr:getPositionY() + 200)

	end
	self:showCheck(false)

	local realSize = cc.Director:getInstance():getIFWinSize()
	self.ui.m_touchBtn:setVisible(false)
	self.ui.m_touchBtn:setPreferredSize(realSize)
end

function FlopCardView:onToggleTxt(pSender, event)
	local togState = self:_getToggleCardSet()
	local prev_state = self.m_nowCardSet or togState.Orange
	local now_state = prev_state - 1
	now_state = now_state == 0 and togState.Orange or now_state
	self:toggleAutoRefreshText(now_state)
end

function FlopCardView:setAutoFlopChecked( is_check )
	if self.ui.m_playBtn.m_freeFlag then
		return
	end
	self.ui.m_checkBoxV1:setVisible(is_check)
	self.ui.m_flopAllBtn:setEnabled(not is_check)
	
	-- if is_check and self.ui.m_flopAllBtn:isVisible() then
	-- 	self.ui.m_playSpr:setVisible(true)
	-- 	self.ui.m_sprTxt:setColor(cc.c3b(126,103,66))
	-- else
	-- 	self.ui.m_playSpr:setVisible(false)
	-- end
	self.ui.m_flopAllBtn:setVisible(not is_check)

	self.ui.m_playSpr:setVisible(is_check)
	self.ui.m_sprTxt:setColor(is_check and cc.c3b(126,103,66) or cc.c3b(255,200,113))
end

function FlopCardView:onClickCehckBox(pSender, event)
	local prev_checked = FestivalFlopCardController:accessFlopV1() == '1'
	local now_checked = not prev_checked
	local save_str = now_checked and '1' or '0'
	FestivalFlopCardController:accessFlopV1(save_str)
	self:setAutoFlopChecked(now_checked)
end

function FlopCardView:showCheck( isShow )
	self.ui.m_finishShareNode:setVisible(isShow)
end

function FlopCardView:getMaxFlopV1Count(  )
	return 0xffffffff
end

function FlopCardView:serverType2CardSet( st )
	local cs = self:_getToggleCardSet()
	if st == "3" then
		return cs.Blue
	elseif st == "1" then
		return cs.White
	elseif st == "5" then
		return cs.Orange
	end

	utils.flyHint('unkonw card set ' .. st)
	return cs.White
end

function FlopCardView:canAutoFlop(  )
	return FestivalFlopCardController:isOptimizationV1() and FestivalFlopCardController:accessFlopV1() == '1'
end

function FlopCardView:_setPlayBtn(  )
	local freeFlag = tonumber(self.m_flopCardInfo.refreshCost) == 0
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_playBtn, getLang(freeFlag and "9200655" or "104932"))
	self.ui.m_playBtn.m_freeFlag = freeFlag
end

function FlopCardView:canCoinNumTriggerAuto(  )
	return true
end

function FlopCardView:getAutoFlopCoinThres(  )
	return FestivalFlopCardController:getAutoFlopCoinThres()
end

function FlopCardView:onTouchBtn(pSender, event)
	pSender:setVisible(false)
	self.m_keepAutoFlop = false
	self.m_nowQueringCount = 0
end

function FlopCardView:setTouchBtnVis( isVis )
	self.ui.m_touchBtn:setVisible(isVis)
	self.m_keepAutoFlop = isVis
end

function FlopCardView:_getCardColor(  )
	local r = self.m_cardColor
	if not r then
		r = {
			getLang("9461136"),
			getLang("9461137"),
			getLang("9461138")
		}
		self.m_cardColor = r
	end

	return r[self.m_nowCardSet or togState.Orange]
end

return FlopCardView
