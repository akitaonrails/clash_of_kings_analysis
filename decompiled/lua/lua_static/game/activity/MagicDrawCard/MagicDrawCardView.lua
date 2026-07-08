-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-19 15:19:15
local LuaAdController = require("game.controller.LuaAdController").getInstance()
local MagicDrawCardView = class("MagicDrawCardView", PopupBaseView, 
	utils.getExtendClass("adaptXSBottomClass"),
	utils.getExtendClass("adaptPadClass"))

local MagicRope = class("MagicRope",cc.Node)

local MagicCardType = utils.toNumberEnum({
	{"Purple",1},
	{"Red"},
	{"Green"},
	{"Blue"},
	{"Yellow"},
})

local MagicCardConfig = {
	[MagicCardType.Purple] = {picName="mag_ca05.png"},
	[MagicCardType.Red] = {picName="mag_ca10.png"},
	[MagicCardType.Green] = {picName="mag_ca07.png"},
	[MagicCardType.Blue] = {picName="mag_ca09.png"},
	[MagicCardType.Yellow] = {picName="mag_ca06.png"},
}

function MagicRope:ctor(cardType,itemInfo)
	cardType = cardType or MagicCardType.Purple
	self.m_itemInfo = itemInfo
	self.m_idleActTag = 1

	local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/MagicDrawCardRope.ccbi"
    local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if ccbNode == nil then
        dump("MagicDrawCardRope loadccb error")
        return false
    end

    self.m_startY = 115

    self.m_picName = "mag_ca01.png"
    self.m_defName = "blankFrame.png"

    self.m_ropePool = Drequire("utils.nodePool").new(self.m_ropeRoot,function (  )
    	return utils.getSafeSprite( self.m_picName,self.m_defName )
    end)
    self:addChild(ccbNode)

    self:setCardType(cardType)
    self:makeItem(itemInfo)
    self:createShine()

    local del = math.random(1,40000) / 10000
	self:runAction(utils.getDelayAction(del,function (  )
		self:showIdle()	
	end))

	self:makeTouchParticle()

	local btn = utils.makeControlBtn({nil,self.m_iconBg:getContentSize()},handler(self,self.playTouchParticle))
	self:addChild(btn)
	btn:setSwallowsTouches(false)
end

function MagicRope:playTouchParticle(  )
	cclog("playTouchParticle,,, %s",#self.m_touchPars)
	for _,v in ipairs(self.m_touchPars) do
		v:setVisible(true)
		v:resetSystem()
	end
end

function MagicRope:makeTouchParticle(  )
	local tblParticle = {
		{"magicball_lizi7.plist",{0,0}},
	}
	local pars = {}
	for i,v in ipairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(unpack(v[2]))
			particle:setContentSize(999999,9999999)
			particle:setVisible(false)
			particle:stopSystem()
			self:addChild(particle)
			table.insert(pars,particle)
		end
	end
	self.m_touchPars = pars
end

function MagicRope:showIdle(  )
	self:tryCleanActionByTag(self.m_idleActTag)

	local act = utils.getUpDownAction(0,0,5)
	act:setTag(self.m_idleActTag)
	self.m_rootNode:runAction(act)
end

function MagicRope:tryCleanActionByTag( tag )
	if self.m_rootNode:getActionByTag(tag) then
		self.m_rootNode:stopActionByTag(tag)
	end
end

function MagicRope:makeItem( itemInfo )
	if not itemInfo then
		return
	end
	local goods_type = itemInfo.goodsType == "1" and RewardTypeConfig.R_DRAGON_SKILL_ID or RewardTypeConfig.R_GOODS
	-- blankFrame.png
	local goods_icon = utils.makeGoodsIcon(itemInfo.goods_id,itemInfo.goods_num,goods_type,{"blankFrame.png",
        94,1,{cc.c3b(255, 255, 255),20} },{touchShowTime=1})
	self.m_rootNode:addChild(goods_icon,1)

	local icon_bg = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	icon_bg:setSpriteFrame(CCLoadSprite:call("getSF", "blankFrame.png"))


	local numTxt = goods_icon.m_nameTxt
	if numTxt then
		numTxt:setPosition(cc.p(14,-70))
		utils.attachBgToLabel(numTxt)
	end
end

function MagicRope:createShine(  )
	if self.m_itemInfo and self.m_itemInfo.lighten == "1" then
		local particleNode = cc.Node:create()
		local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
	    PaticleEff:setPosition(cc.p(0,0))
	    particleNode:addChild(PaticleEff)
	    local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift4_1")
	    PaticleEff2:setPosition(cc.p(0,0))
	    particleNode:addChild(PaticleEff2)
	    self.m_rootNode:addChild(particleNode,0)
    end
end

function MagicRope:setLength( tLen )
	
	self.m_ropePool:purgeAll()
	for i=1,tLen do
		local tn = self.m_ropePool:getFromPool()
		local th = tn:getContentSize().height
		tn:setPositionY(self.m_startY + (i-1) * th)
	end

end

function MagicRope:setCardType( cardType )
	if self.m_cardType == cardType then
		return
	end

	self.m_cardType = cardType

	local s1,s2 = MagicCardConfig[cardType].picName,"blankFrame.png"

	local sf = utils.getSafeSpriteFrame(s1,s2)
	self.m_iconSpr:setSpriteFrame(sf)
end

local RateViewSuper = Drequire("game.activity.GoldBasin.BasinRateView")
local RateView = class("RateView",RateViewSuper)

function RateView:prepareDataNumber( data )
	-- cclog("RateView:prepareDataNumber,,,")
	return {}
end

function RateView:setSwitch(  )
	-- cclog("RateView:setSwitch,,,")
end


function MagicDrawCardView:create(data)
    local view = MagicDrawCardView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "MagicDrawCard_face")
    Drequire("game.activity.MagicDrawCard.MagicDrawCardView_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function MagicDrawCardView:onEnter()
	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onEnter()
	end

	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("176941"))
	registerScriptObserver(self, self.refresh, 'msg.getAdReward.refresh')
	registerScriptObserver(self, self.refresh, "LuaAdController:adsFinishPreload")
end

function MagicDrawCardView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function MagicDrawCardView:onExit()
  	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onExit()
	end
	unregisterScriptObserver(self, 'msg.getAdReward.refresh')
	unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
end

function MagicDrawCardView:onCleanup()
	local shopMallCtrl = require("game.shop.ShopMallController")
	shopMallCtrl.getAfterBuyTicketEvent():remove(self.refreshTicket,self)

	self.m_mgrIns:getPlayEvent():remove(self.onPlayResp,self)
	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onCleanup()
	end
	if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
	end
end

function MagicDrawCardView:getMgrIns(  )
	return utils.getMemberValue(self,"m_mgrIns",function (  )
		return require("game.activity.MagicDrawCard.MagicDrawCardMgr").getInstance()
	end)
end

function MagicDrawCardView:initView(data)
	self.m_data = data
	self.m_mgrIns = require("game.activity.MagicDrawCard.MagicDrawCardMgr").getInstance()
	self.m_mgrIns:getPlayEvent():add(self.onPlayResp,self)

	LogController:postEventLog("LogActivityEntrance", {actId = self.m_mgrIns:getActId(), pos = 1 , TIME = getTimeStamp()})
	-- self.m_mgrIns:requestInfo()
	self.m_localCheckKey = "MagicDrawCardUseCheck"
	-- 
	self.m_lotteryType = require("game.shop.ShopMallController").getTicketType().MagicDrawCard
	-- self.m_mgrIns:getSpineResName()
	local anim = utils.createSpine("MagicDrawCard2_face","animation")
	assert(anim)
	self.ui.m_ballNode:addChild(anim)
	self.m_anima = anim

	self:makeBallParticle()

	local rope_config = {
		[6] = {
			{cc.p(135 , -304),1,MagicCardType.Purple,4,0.95},
			{cc.p(204 , -424),2,MagicCardType.Green,3,0.95},
			{cc.p(295 , -347),1,MagicCardType.Red,3,0.95},
			{cc.p(381 , -268),2,MagicCardType.Yellow,3,0.95},
			{cc.p(434 , -391),2,MagicCardType.Blue,2,0.95},
			{cc.p(519 , -303),2,MagicCardType.Purple,2,0.95},
		},
		[7] = {
			{cc.p(134 , -291),1,MagicCardType.Purple,4,0.95},
			{cc.p(205 , -411),2,MagicCardType.Green,4,0.95},
			{cc.p(295 , -332),1,MagicCardType.Red,3,0.95},
			{cc.p(330 , -471),2,MagicCardType.Yellow,2,0.95},
			{cc.p(380 , -254),1,MagicCardType.Blue,2,0.95},
			{cc.p(433 , -379),2,MagicCardType.Purple,2,0.95},
			{cc.p(519 , -288),2,MagicCardType.Purple,2,0.95},
		},
		[8] = {
			{cc.p(99 , -291),1,MagicCardType.Purple,4,0.95},
			{cc.p(167 , -410),2,MagicCardType.Green,4,0.95},
			{cc.p(255 , -332),1,MagicCardType.Red,3,0.95},
			{cc.p(292 , -466),2,MagicCardType.Yellow,2,0.95},
			{cc.p(340 , -254),1,MagicCardType.Blue,3,0.95},
			{cc.p(393 , -375),2,MagicCardType.Purple,2,0.95},
			{cc.p(474 , -288),2,MagicCardType.Purple,2,0.95},
			{cc.p(525 , -414),2,MagicCardType.Purple,1,0.95},
		},
		[9] = {
			{cc.p(97 , -295),1,MagicCardType.Purple,4,0.9},
			{cc.p(166 , -409),2,MagicCardType.Green,2,0.9},
			{cc.p(197 , -213),1,MagicCardType.Red,3,0.9},
			{cc.p(252 , -332),2,MagicCardType.Yellow,3,0.9},
			{cc.p(288 , -462),2,MagicCardType.Blue,2,0.9},
			{cc.p(334 , -257),2,MagicCardType.Purple,2,0.9},
			{cc.p(385 , -376),2,MagicCardType.Purple,2,0.9},
			{cc.p(467 , -293),2,MagicCardType.Purple,2,0.9},
			{cc.p(519 , -416),2,MagicCardType.Purple,2,0.9},
		},
		[10] = {
			{cc.p(82 , -290),1,MagicCardType.Purple,4,0.9},
			{cc.p(149 , -407),2,MagicCardType.Green,2,0.9},
			{cc.p(181 , -213),1,MagicCardType.Red,3,0.9},
			{cc.p(232 , -331),2,MagicCardType.Yellow,3,0.9},
			{cc.p(270 , -459),2,MagicCardType.Blue,2,0.9},
			{cc.p(314 , -257),2,MagicCardType.Purple,3,0.9},
			{cc.p(364 , -374),2,MagicCardType.Purple,2,0.9},
			{cc.p(447 , -291),2,MagicCardType.Purple,2,0.9},
			{cc.p(494 , -413),2,MagicCardType.Purple,2,0.9},
			{cc.p(558 , -257),2,MagicCardType.Purple,2,0.9},
		},
		[11] = {
			{cc.p(71 , -290),1,MagicCardType.Purple,4,0.9},
			{cc.p(138 , -406),2,MagicCardType.Green,2,0.9},
			{cc.p(171 , -213),1,MagicCardType.Red,3,0.9},
			{cc.p(222 , -331),2,MagicCardType.Yellow,3,0.9},
			{cc.p(260 , -459),2,MagicCardType.Blue,2,0.9},
			{cc.p(304 , -257),2,MagicCardType.Purple,2,0.9},
			{cc.p(354 , -373),2,MagicCardType.Purple,2,0.9},
			{cc.p(436 , -291),2,MagicCardType.Purple,1,0.9},
			{cc.p(481 , -413),2,MagicCardType.Purple,1,0.9},
			{cc.p(545 , -257),2,MagicCardType.Purple,1,0.9},
			{cc.p(381 , -485),2,MagicCardType.Purple,1,0.9},
		},
		[12] = {
			{cc.p(75 , -290),1,MagicCardType.Purple,4,0.9},
			{cc.p(140 , -400),2,MagicCardType.Green,2,0.9},
			{cc.p(171 , -213),1,MagicCardType.Red,3,0.9},
			{cc.p(222 , -329),2,MagicCardType.Yellow,3,0.9},
			{cc.p(259 , -452),2,MagicCardType.Blue,2,0.9},
			{cc.p(304 , -257),2,MagicCardType.Purple,2,0.9},
			{cc.p(352 , -368),2,MagicCardType.Purple,2,0.9},
			{cc.p(431 , -289),2,MagicCardType.Purple,2,0.9},
			{cc.p(476 , -403),2,MagicCardType.Purple,1,0.9},
			{cc.p(526 , -222),2,MagicCardType.Purple,1,0.9},
			{cc.p(379 , -475),2,MagicCardType.Purple,1,0.9},
			{cc.p(575 , -322),2,MagicCardType.Purple,1,0.9},
		},
	}
	self.m_ropeConfig = rope_config

	local itemInRope = self.m_mgrIns:getItemInRope()
	-- utils.dump(itemInRope,"itemInRope,,,")
	self:changeRopeLayout(itemInRope)

	self:prepareButton(data)

	self:refreshTicket()
	self:resetTicketIcon()

	self:initCheckBox()
    self:requestServerTicketId()
    self.ui.m_rateTxt:setString(getLang("176311"))
    utils.attachBgToLabel(self.ui.m_rateTxt)

    local shopMallCtrl = require("game.shop.ShopMallController")
	shopMallCtrl.getAfterBuyTicketEvent():add(self.refreshTicket,self)

	self:adaptForXS({{node=self.ui.m_pLayerColor70,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_finishShareNode,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_ballNode,offy=Cocos_iPhoneXBottomSpace},
	})

	self:adaptForPad({{node=self.ui.m_ropeNode,offy=60},
	})

	-- 视频广告
	self.ui.m_nodeAd:setVisible(false)
	self.adType = AD_TYPE.MAGICGAMBLE_LOTTERY
	self:initAd(self.adType)
	self:refresh()

	self.m_mgrIns:getRedDotMgrIns():removeDot(self.m_mgrIns:getActId())
    return true
end

function MagicDrawCardView:initAd( adType )
	local function callback( )
		self.m_mgrIns:requestPlay(1, false, "nafu", self.adType)
	end

	LuaAdController:initAd(self.adType)
	LuaAdController:getData({self.adType})
	LuaAdController:initTypViewMgr(self.adType, callback)
end

function MagicDrawCardView:refresh(  )
    -- 刷新广告
	local _isCanPlay = LuaAdController:isCanPlay(self.adType)
	if _isCanPlay then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
		self:updateAd()
		self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) self:updateAd() end, 1, false)
	end
end

-- 更新广告倒计时
function MagicDrawCardView:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
    local adInfo = LuaAdController:getDataByTypes(self.adType)
    -- utils.dump( adInfo, "updateAd~~~~~~~~~" )
	if adInfo and adInfo.open > 0 and adInfo.cur < adInfo.max then
		self.ui.m_nodeAd:setVisible(true)
		if not self.m_inTen then 
			self.ui.m_btnAd:setEnabled(_offset <= 0)
		else
			self.ui.m_btnAd:setEnabled(false)
		end
		if _offset > 0 then
			self.ui.m_labelAd:setString(format_time(_offset))
		else
			self.ui.m_labelAd:setString(string.format('%d/%d', adInfo.max - adInfo.cur, adInfo.max))
		end
	else
		self.ui.m_nodeAd:setVisible(false)
	end

	if self.ui.m_nodeAd:isVisible() == false then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
	end
end

--播放视频广告
function MagicDrawCardView:onClickBtnAd()
	LuaAdController:playVideo(self.adType)
	-- LuaAdController:callback( self.adType )
end

function MagicDrawCardView:onPlayResp( resp )
	if resp then
		self.m_data = resp
		self:refreshTicket()

		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(self:getFreeTimeEndStamp(resp))
		end
	end

end

function MagicDrawCardView:resetTicketIcon(  )
	local r = {
		self.ui.m_coinSpr1,
		self.ui.m_coinSpr2,
		self.ui.m_juanSpr
	}
	local itemId = self.m_mgrIns:getTicketId()
	for i,v in ipairs(r) do
		v:setScale(0.4)
		utils.resetItemIcon(v,itemId)
	end
end

function MagicDrawCardView:getFreeTimeEndStamp( data )
	return tonumber(data.nextFreeTime) / 1000
end

function MagicDrawCardView:_setButtonUseCoin( btn,isUse,coinNum )
	local _,txt1,spr1 = unpack(btn.m_uiarrs)
	spr1:setVisible(isUse)
	txt1:setString(utils.splitNum(coinNum))
	btn.m_curCoinNum = isUse and coinNum or 0
end

function MagicDrawCardView:prepareButton( data )
	self.ui.m_TenTimeButton.m_uiarrs = {self.ui.m_txt1,self.ui.m_txt2,self.ui.m_coinSpr1}
    self.ui.m_oneTime.m_uiarrs = {self.ui.m_txt3,self.ui.m_txt4,
    self.ui.m_coinSpr2,self.ui.m_txt5,self.ui.m_txt6}
    self.ui.m_TenTimeButton.m_uiarrs[1]:setString(getLang("176943"))
    self.ui.m_oneTime.m_uiarrs[4]:setString(getLang("176942"))
    self.ui.m_oneTime.m_uiarrs[5]:setString(getLang("111124"))

    local ttime = self:getFreeTimeEndStamp(data)
    self.m_freeComp = utils.getFreeTimeButtonClass().create(self.ui.m_oneTime,
    	ttime,
    	1,
    	function ( coinNum )
    		--cclog("call hrere %s",coinNum)
    	self.m_mgrIns:tryPlay(coinNum,1,coinNum > 0,"nafu")
    end,function (  )
    	self.m_mgrIns:getRedDotMgrIns():addDot(self.m_mgrIns:getActId())
    end)

    self:_setButtonUseCoin(self.ui.m_TenTimeButton,true,1 * 10 )
end

function MagicDrawCardView:onTenTimeClick(pSender, event)
	if self.m_inTen then
		return
	end

	self.m_inTen = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inTen = false
	end))

	self.m_mgrIns:tryPlay(pSender.m_curCoinNum,10,nil,"nafu")
end

function MagicDrawCardView:onOneTimeClick(pSender, event)
	if self.m_inOne then
		return
	end

	self.m_inOne = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inOne = false
	end))
	self.m_freeComp:onClick()
end

function MagicDrawCardView:onRateClick(pSender, event)
	local view = RateView:create(self.m_data)
	view.ui.m_tableNode:setPositionY(view.ui.m_tableNode:getPositionY() + 80)
	PopupViewController:addPopupView(view)
end

function MagicDrawCardView:refreshTicket(  )
	local itemId = self.m_mgrIns:getTicketId()
	local _,info = utils.getItemNameByItemId(itemId)
	self.ui.m_juantxt:setString(CC_CMDITOA(info and info:call("getCNT") or 0))
	local cp = self.m_labelBgCp
	if not cp then
		cp = utils.attachBgToLabel(self.ui.m_juantxt,nil,12)
		self.m_labelBgCp = cp
	end

end

function MagicDrawCardView:onClickCehckBox(pSender, event)
	local preve_check = not not self.m_isCheckFlag
	self:setCheckBox(not preve_check)
end

function MagicDrawCardView:setCheckBox( isCheck )
	-- cclog("setCheckBox,,, %s %s",isCheck,debug.traceback())
	if self.m_isCheckFlag == isCheck then
		return
	end

	self.m_isCheckFlag = isCheck
	self.ui.m_checkBox:setVisible(self.m_isCheckFlag)
	utils.accessLocal(self.m_localCheckKey,self.m_isCheckFlag and '1' or '0')
	self.m_mgrIns:setCheckFlag(self.m_isCheckFlag)
end

function MagicDrawCardView:initCheckBox(  )
	if self.ui.m_finishShareNode then
		self.ui.m_finishShareNode:setVisible(not not self.m_mgrIns:accessLotteryId())

		if self:isTicketOpen() then
			local check_s = utils.accessLocal(self.m_localCheckKey,nil,'0')
			local be_check = check_s == '1'
			self:setCheckBox(be_check)
			self.ui.m_shareLab:setString(getLang("176945"))
		end
	end
end

function MagicDrawCardView:requestServerTicketId(  )
	-- cclog("requestServerTicketId, %s,%s",self:isTicketOpen() , not self.m_mgrIns:accessLotteryId())
	if self:isTicketOpen() and not self.m_mgrIns:accessLotteryId() then
		local ShopMallController = require("game.shop.ShopMallController")
		ShopMallController.showBuyTicketView(self.m_lotteryType,function ( tbl )
			-- utils.dump(tbl,"requestServerTicketId " .. self.m_lotteryType)
			self.m_lotteryId = tbl and tbl.goodsArray and tbl.goodsArray[1].targetId
			self.ui.m_finishShareNode:setVisible((not not self.m_lotteryId) and self:isTicketOpen())
			self.m_mgrIns:accessLotteryId(self.m_lotteryId)
		end)
	end
end

function MagicDrawCardView:changeRopeLayout( ropeData )
	local tn = math.numInRange(#ropeData,6,12)
	self.ui.m_ropeNode:removeAllChildren()

	local rope_config = self.m_ropeConfig
	for i,v in ipairs(rope_config[tn]) do
		local tn = MagicRope:create(v[3],ropeData[i])
		tn:setLength(v[2])
		tn:setPosition(v[1])
		tn:setLocalZOrder(v[4])
		tn:setScale(v[5])
		self.ui.m_ropeNode:addChild(tn)
	end
end

function MagicDrawCardView:changeRopeLayoutBuyNum( ropeNum )
	local tn = math.numInRange(ropeNum,6,12)
	self.ui.m_ropeNode:removeAllChildren()

	local rope_config = self.m_ropeConfig
	for i,v in ipairs(rope_config[tn]) do
		local tn = MagicRope:create(v[3])
		tn:setLength(v[2])
		tn:setPosition(v[1])
		tn:setLocalZOrder(v[4])
		tn:setScale(v[5])
		self.ui.m_ropeNode:addChild(tn)
	end
end

function MagicDrawCardView:onClickBtnTip(pSender, event)
	-- self.m_testv = (self.m_testv or 6) + 1
	-- self:changeRopeLayoutBuyNum(self.m_testv)
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("176944")
    
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function MagicDrawCardView:isTicketOpen(  )
	-- 默认使用抽奖券抽
	return true
end

function MagicDrawCardView:makeBallParticle(  )
	local tblParticle = {
		{"magicball_lizi1.plist",{-255,0}},
		{"magicball_lizi2.plist",{-255,0}},
		{"magicball_lizi3.plist",{255,0}},
		{"magicball_lizi4.plist",{255,0}},
		{"magicball_lizi5.plist",{0,0}},
		{"magicball_lizi6.plist",{0,248}},
	}
	for i,v in ipairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(unpack(v[2]))
			particle:setContentSize(999999,9999999)
			self.ui.m_ballNode:addChild(particle)
		end
	end
end

return MagicDrawCardView