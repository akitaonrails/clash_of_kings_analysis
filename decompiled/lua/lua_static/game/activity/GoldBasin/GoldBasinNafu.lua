-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-23 18:19:20
local GoldBasinNafu = class("GoldBasinNafu", cc.Layer,utils.getExtendClass("adaptXSBottomClass"),
	utils.getExtendClass("adaptPadClass"))
local LuaAdController = require("game.controller.LuaAdController").getInstance()

function GoldBasinNafu:ctor()
end   

function GoldBasinNafu:create(data,mgrIns)
    local view = GoldBasinNafu.new()
    Drequire("game.activity.GoldBasin.GoldBasinNafu_ui"):create(view, 0)
    if view:initView(data,mgrIns,true) then return view end
end

function GoldBasinNafu:onEnter()
	--cclog("GoldBasin : onEnter")
	--cclog("check color %s",CCCommonUtilsForLua:call("getToolBgByColor", 2))
	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onEnter()
	end

    registerScriptObserver(self, self.refresh, 'msg.getAdReward.refresh')
    registerScriptObserver(self, self.refresh, "LuaAdController:adsFinishPreload")
end

function GoldBasinNafu:onExit()
  	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onExit()
	end

	unregisterScriptObserver(self, 'msg.getAdReward.refresh')
    unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
	if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
    end
end

function GoldBasinNafu:onCleanup()
	--cclog("GoldBasinNafu:onCleanup()")
	self.dataController:getBowlPrayEvent():remove(self.onPrayResp,self)
	self.dataController:getNafuRecordEvent():remove(self.onNafuRecordResp,self)

	local shopMallCtrl = require("game.shop.ShopMallController")
	shopMallCtrl.getAfterBuyTicketEvent():remove(self.refreshTicket,self)

	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onCleanup()
	end
end

function GoldBasinNafu:getBasinKey(  )
	return "basinv1"
end

function GoldBasinNafu:initView(data,mgrIns,isNafu)
	-- utils.dump(mgrIns,"GoldBasinNafu:initView")
	self.m_data = data
	self.m_localCheckKey = "GoldBasinUseCheck"
	self.m_basinKey = self:getBasinKey() or "basinv1"
	self.dataController = mgrIns or DataController.GoldBasinControllerInst
	self.m_lotteryType = self.dataController:getLotteryType() or 0
	self.dataController:getBowlPrayEvent():add(self.onPrayResp,self)
	self.dataController:getNafuRecordEvent():add(self.onNafuRecordResp,self)

	local shopMallCtrl = require("game.shop.ShopMallController")
	shopMallCtrl.getAfterBuyTicketEvent():add(self.refreshTicket,self)

	local itemInBasin = self.dataController:getItemInBasin()

	local isIpad = CCCommonUtilsForLua:isIosAndroidPad()
	local basin_oval_cfg = isIpad and {cc.size(640,250),cc.p(0,60),0.7,-70,0.8,30,0.8} or {cc.size(520,300),cc.p(0,-50),1,0,0.9,50,1}
	self.m_basin_oval_cfg = basin_oval_cfg
	local ui_cfg = isIpad and {{"m_coinBg1",0},{"m_introBg",0},{"m_boxNode",0}} or 
						      {{"m_coinBg1",-20},{"m_introBg",60},{"m_boxNode",30}}

	local top_oy = isIpad and 0 or -15
    self.ui.m_topRoot:setPositionY(self.ui.m_topRoot:getPositionY() + top_oy)

	local itemRoot = cc.Node:create()
	self.ui.m_circleNode:addChild(itemRoot)
	local items = {}
	local tc = nil
	for i,itemInfo in ipairs(itemInBasin) do
		itemInfo.uiIns = self
		local tr = Drequire("game.activity.GoldBasin.BasinItem"):create(itemInfo)
		itemRoot:addChild(tr)
		table.insert(items,tr)
	end


	local funcs = {}

	for i,v in ipairs(items) do
		table.insert(funcs,utils.handler(nil,function ( item,tx,ty,ts,tz )
			-- body
			item:setPosition(cc.p(tx,ty))
			item:setScale(ts)
			item:setLocalZOrder(tz)
		end,v))
	end

	local circleClass = Drequire("utils.ovalWheel")
	local tc = circleClass.create(basin_oval_cfg[1],funcs,{0.6,0.9},- math.angle2radian(11))
	self.ui.m_circleNode:addChild(tc)
	tc:enableAutoSpin(false)
	self.ui.m_circleNode:setPositionX(self.ui.m_circleNode:getPositionX() + basin_oval_cfg[4])
	-- self.ui.m_coinBg1:setPositionX(self.ui.m_coinBg1:getPositionX() + basin_oval_cfg[5])
	-- self.ui.m_circleNode:setPosition(basin_oval_cfg[2])
	local px,py = self.ui.m_centerBasin:getPosition()
	local tp = cc.pAdd(cc.p(px,py),basin_oval_cfg[2])
	self.ui.m_centerBasin:setPosition(tp)
	self.ui.m_centerBasin:setScale(basin_oval_cfg[3])
	self.ui.m_boxImage:setScale(basin_oval_cfg[5])
	self.ui.m_boxImage:setPositionY(self.ui.m_boxImage:getPositionY() + basin_oval_cfg[6])
	self.m_circleComp = tc
	for i,item in ipairs(items) do
		item:getClickEvent():add(function (  )
			-- tc:centerIndex(i)

			-- self.dataController:showGoldBasinRewardPreview(data)
		end)
	end

	for _,v in ipairs(ui_cfg) do
		local tn = self.ui[v[1]]
		tn:setPositionY(tn:getPositionY() + v[2])
	end

	-- self:runAction(utils.getDelayAction(1,function (  )
	-- 	tc:setDebug(false)
	-- end))
	local buttonTextArr = {
		{self.ui.m_switchBtn1,"176882"},
		{self.ui.m_switchBtn2,"176884"},
		{self.ui.m_recordButton,"176885"},
	}

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	local staticTextArr = {
		{self.ui.m_congraTxt,"176886"},
		{self.ui.m_totalCoinDesc,"176887"},
		{self.ui.m_nafuDesc,"176889"},
		{self.ui.m_rewardPreview,"660042"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

	local t_w = self.ui.m_rewardPreview:getContentSize().width
	local prev_size = self.ui.m_rewardPreviewLine:getContentSize()
	t_w = math.max(t_w,prev_size.width)
	self.ui.m_rewardPreviewLine:setContentSize(cc.size(t_w,prev_size.height))
	self.ui.m_rewardPreviewLine:setPositionX(self.ui.m_rewardPreview:getPositionX() - t_w/2)
	-- local _precessData = self.dataController:getProgressData()
 --    if _precessData and #(_precessData) > 0 then
 --        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 580)
 --        if _view then
 --            self.ui.m_boxNode:removeAllChildren()
 --            self.ui.m_boxNode:addChild(_view)
 --            self.ui.m_boxNode:setScale(basin_oval_cfg[7])
 --        end
 --    end
 	self:refreshBox()

    self:prepareButton(data)
    --[[
    	set server data to ui
    ]]
    self:setAllServerGold(data)

    self.ui.m_boxBg:setScale(self.ui.m_boxImage:getScale())
    self.ui.m_previewNode:setPositionY(self.ui.m_introBg:getPositionY() + 54)
    self:handleOpenRank()

    -- 视频广告
	self.ui.m_nodeAd:setVisible(false)
	if isNafu then
		self.adType = AD_TYPE.NAFU_DRAW
	else
		self.adType = AD_TYPE.FESTIVAL_DRAW
	end
	self:initAd()
	self:refresh()

    self:refreshTicket()

    self:resetTicketIcon()

    self:adaptForXS({{node=self.ui.m_TenTimeButton,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_oneTime,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_bt1,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_juanSpr,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_finishShareNode,offy=Cocos_iPhoneXBottomSpace},
		{node=self.ui.m_juantxt,offy=Cocos_iPhoneXBottomSpace}},nil,
        {{node=self.ui.m_pLayerColor70,addH=Cocos_iPhoneXBottomSpace}})
    self:adaptForPad({
    	{node=self.ui.m_coinBg1,offy=14},
		})

    self:initCheckBox()
    self:requestServerTicketId()

    self.m_nowCheckState = not(utils.accessLocal(self.m_basinKey,nil,'0') == '1')
    self:onClickCehckBox2()
    return true
end

function GoldBasinNafu:initAd()
	local function callback()
		self.dataController:reqLuckDrawByAd(self.adType)
	end

	LuaAdController:initAd(self.adType)
	LuaAdController:getData({self.adType})
	LuaAdController:initTypViewMgr(self.adType, callback)
end

function GoldBasinNafu:refresh(  )
    -- cclog("GoldBasinNafu:refresh")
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
function GoldBasinNafu:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
    local adInfo = LuaAdController:getDataByTypes(self.adType)
    -- utils.dump( adInfo, "updateAd~~~~~~~~~" )
	if adInfo and adInfo.open > 0 and adInfo.cur < adInfo.max then
		self.ui.m_nodeAd:setVisible(true)
		self.ui.m_btnAd:setEnabled(_offset <= 0)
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
function GoldBasinNafu:onClickBtnAd()
	--local view = Drequire("game.CommonPopup.commonAdView"):create("80000315",self.adType)
	local view = Drequire("game.CommonPopup.commonAdView"):create(self.adType)
    PopupViewController:addPopupView(view)
	-- LuaAdController:playVideo(self.adType)
	-- LuaAdController:callback( self.adType )
end

function GoldBasinNafu:setAllServerGold( data )
	self.ui.m_totalCoin:setString(utils.splitNum(tonumber(data.allServerGold)))
end

function GoldBasinNafu:resetTicketIcon(  )
	local r = {
		self.ui.m_coinSpr1,
		self.ui.m_coinSpr2,
		self.ui.m_juanSpr
	}
	local itemId = self.dataController:getTicketId()
	for i,v in ipairs(r) do
		utils.resetItemIcon(v,itemId)
	end
end

function GoldBasinNafu:refreshTicket(  )
	local itemId = self.dataController:getTicketId()
	local _,info = utils.getItemNameByItemId(itemId)
	self.ui.m_juantxt:setString(CC_CMDITOA(info and info:call("getCNT") or 0))
end

function GoldBasinNafu:refreshBox(  )
	local _precessData = self.dataController:getProgressData()
    if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 580)
        if _view then
            self.ui.m_boxNode:removeAllChildren()
            self.ui.m_boxNode:addChild(_view)
            self.ui.m_boxNode:setScale(self.m_basin_oval_cfg[7])
        end
    end
end

function GoldBasinNafu:prepareButton( data )
	self.ui.m_TenTimeButton.m_uiarrs = {self.ui.m_txt1,self.ui.m_txt2,self.ui.m_coinSpr1}
    self.ui.m_oneTime.m_uiarrs = {self.ui.m_txt3,self.ui.m_txt4,
    self.ui.m_coinSpr2,self.ui.m_txt5,self.ui.m_txt6}
    self.ui.m_TenTimeButton.m_uiarrs[1]:setString(getLang("140458"))
    self.ui.m_oneTime.m_uiarrs[4]:setString(getLang("140457"))
    self.ui.m_oneTime.m_uiarrs[5]:setString(getLang("111124"))

    local ttime = tonumber( data.nextFreeTime) / 1000
    self.m_freeComp = utils.getFreeTimeButtonClass().create(self.ui.m_oneTime,
    	-- tonumber( data.nextFreeTime) / 1000,
    	ttime,
    	1,
    	function ( coinNum )
    		--cclog("call hrere %s",coinNum)
    	self.dataController:tryPray(coinNum,1,coinNum > 0,"nafu")
    end)

    self:_setButtonUseCoin(self.ui.m_TenTimeButton,true,1 * 10 )
end

function GoldBasinNafu:handleOpenRank(  )
	local isOpen,offsetY = self.dataController:getRandkOpenFlag()
	if not isOpen then
		self.ui.m_topRoot:setPositionY(self.ui.m_topRoot:getPositionY() + offsetY)
	end
end

-- function GoldBasinNafu:setFreeButton( timeStamp )
-- 	timeStamp = timeStamp or 0
-- 	local timeNow = utils.timeNow()
-- 	local leftTime = timeStamp - timeNow
-- 	local canFree = leftTime <= 0
	
-- 	--cclog("setFreeButton canFree is %s,%s",canFree,timeStamp)
-- 	for k,v in ipairs(self.ui.m_oneTime.m_uiarrs) do
-- 		if k == 4 then
-- 			v:setVisible(canFree)
-- 		else
-- 			v:setVisible(not canFree)
-- 		end
-- 	end

-- 	if not canFree then
-- 		self:_setButtonUseCoin(self.ui.m_oneTime,true,tonumber( self.m_data.lotteryCost))
-- 		self:refreshFreeCD(timeStamp)
-- 	else
-- 		self:_setButtonUseCoin(self.ui.m_oneTime,false,0)
-- 	end
-- end

-- function GoldBasinNafu:refreshFreeCD( timeStamp )
-- 	local t2 = self.ui.m_oneTime.m_uiarrs[1]
-- 	local tc = self.m_freeComp
-- 	if not tc then
-- 		tc = utils.attachCDForLabel(t2,timeStamp,{{func = function (  )
-- 			--cclog("do called end here")
-- 			self:setFreeButton(0)
-- 		end}})
-- 		self.m_freeComp = tc
-- 	else
-- 		tc:reset(timeStamp)
-- 	end
-- end

function GoldBasinNafu:_setButtonUseCoin( btn,isUse,coinNum )
	local _,txt1,spr1 = unpack(btn.m_uiarrs)
	spr1:setVisible(isUse)
	txt1:setString(utils.splitNum(coinNum))
	btn.m_curCoinNum = isUse and coinNum or 0
end

function GoldBasinNafu:onNafuRecordResp( resp )
	self.ui.m_recordButton.m_hadClick = false
	self.dataController:showNaFuRecord(resp)
end

function GoldBasinNafu:refreshGoldInBasin( gold_str )
	self.ui.m_totalCoin:setString(CC_CMDITOA(gold_str))
end

function GoldBasinNafu:onPrayResp( resp )
	if resp then
		self:refreshTicket()
		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(tonumber( resp.nextFreeTime) / 1000)
			-- self:setFreeButton(tonumber( resp.nextFreeTime) / 1000)
		end

		if resp.m_prayFrom == "nafu" and not table.isNilOrEmpty(resp.itemArray) and
		 		not string.isNilOrEmpty(resp.luckyNumListStr) then

		 	self.dataController:showNaFuCongra(resp)
		end


		if not string.isNilOrEmpty(resp.allServerGold) then
			self:refreshGoldInBasin(resp.allServerGold)
		end

		if not string.isNilOrEmpty(resp.newProcess) then
			self:refreshBox()
		end
	end
end

-- function GoldBasinNafu:tryPray( coinNum,prayNum,costCoin )
-- 	--cclog("tryPray %s",coinNum)
-- 	if coinNum == 0 then
-- 		self.dataController:requestBowlPray(prayNum,not costCoin)
-- 	else
-- 		local mygold = GlobalDataCtr.getPlayerGold()
-- 		if mygold >= coinNum  then
-- 			self.dataController:requestBowlPray(prayNum,false)
-- 		else
-- 			CCCommonUtilsForLua:call("flyHint", "", "", getLang("111909"))
-- 		end
-- 	end
-- end

function GoldBasinNafu:onTenTimeClick(pSender, event)
	if self.m_inTen then
		return
	end

	self.m_inTen = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inTen = false
	end))

	self.dataController:tryPray(pSender.m_curCoinNum,10,nil,"nafu")
end

function GoldBasinNafu:onOneTimeClick(pSender, event)
	if self.m_inOne then
		return
	end

	self.m_inOne = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inOne = false
	end))
	self.m_freeComp:onClick()
end

function GoldBasinNafu:onHelpClick(pSender, event)
	local params = {}
    params.title = getLang("176897") --102271=详情

    local td = self.m_data.paramObj
    local p1,p2,p3,p4 = td.initGoldPool,td.eachTicketAddNum,td.initGoldPool,td.globalRankScoreLimit
    params.info = getLang("176898",p1,p2,p3,p4)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GoldBasinNafu:onRecordClick(pSender, event)
	if pSender.m_hadClick then
		return
	end

	pSender.m_hadClick = true
	self.dataController:requestNafuRecord()

end

function GoldBasinNafu:onPreviewClick(pSender, event)
	self.dataController:showGoldBasinRewardPreview(self.m_data)
end

function GoldBasinNafu:onClickCehckBox(pSender, event)
	local preve_check = not not self.m_isCheckFlag
	self:setCheckBox(not preve_check)
end

function GoldBasinNafu:setCheckBox( isCheck )
	if self.m_isCheckFlag == isCheck then
		return
	end

	self.m_isCheckFlag = isCheck
	self.ui.m_checkBox:setVisible(self.m_isCheckFlag)
	utils.accessLocal(self.m_localCheckKey,self.m_isCheckFlag and '1' or '0')
	self.dataController:setCheckFlag(self.m_isCheckFlag)
end

function GoldBasinNafu:initCheckBox(  )
	self.ui.m_finishShareNode:setVisible(false)
	if self.ui.m_finishShareNode then
		if self:isTicketOpen() then
			local check_s = utils.accessLocal(self.m_localCheckKey,nil,'0')
			local be_check = check_s == '1'
			self:setCheckBox(be_check)

			self.ui.m_shareLab:setString(getLang("176939"))
		end
	end
end

function GoldBasinNafu:requestServerTicketId(  )
	if self:isTicketOpen() then
		local ShopMallController = require("game.shop.ShopMallController")
		ShopMallController.showBuyTicketView( self.m_lotteryType,function ( tbl )
			if self.ui then
				self.m_lotteryId = tbl and tbl.goodsArray and tbl.goodsArray[1].targetId
				self.ui.m_finishShareNode:setVisible((not not self.m_lotteryId) and self:isTicketOpen())
				self.dataController:setLotteryId(self.m_lotteryId)
			end
		end)
	end
end

function GoldBasinNafu:isTicketOpen(  )
	-- 聚宝默认使用抽奖券抽
	return true
end

function GoldBasinNafu:onClickCehckBox2(pSender, event)
	local prev_state = self.m_nowCheckState
	local next_state = not prev_state
	self.m_nowCheckState = next_state
	utils.accessLocal(self.m_basinKey,next_state and '1' or '0')
	self.ui.m_checkBox2:setVisible(next_state)
	require("game.flyHint.PushNoticeMgr").getInstance():setNoticeState("176946",not next_state)
	if not self.m_setShareLab then
		self.m_setShareLab = true
		self.ui.m_shareLab2:setString(getLang("176940"))
	end
end

return GoldBasinNafu