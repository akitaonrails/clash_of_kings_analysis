-- @Author: tangwen
-- @Desc:   随选商城 主界面
-- @Note:   None
local RandomBuyView = class("RandomBuyView", PopupBaseView)
local LuaAdController = require("game.controller.LuaAdController").getInstance()

function RandomBuyView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "RanBuy_face")
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"RandomBuyView.ccbi",0,viewSize,true,{"onRefreshClick","onClickBtnTip",
    "onGoodsPreviewClick","onClickGetCurr","onClickBtnAd"})
    self:initView()
end

function RandomBuyView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("9461284"))
	registerScriptObserver(self, self.refresh, 'msg.getAdReward.refresh')
	registerScriptObserver(self, self.refresh, "LuaAdController:adsFinishPreload")
end

function RandomBuyView:onExit()
	unregisterScriptObserver(self, 'msg.getAdReward.refresh')
	unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
end

function RandomBuyView:onCleanup()
	self:getMgrIns():getInfoEvent():remove(self.onDataResp,self)
	self:getMgrIns():getBuyEvent():remove(self.onBuyResp,self)
	self:getMgrIns():getSetRequestEvent():remove(self.onSetRequestRefresh,self)
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
	end
	self:tryCleanAnim()

	for _,v in ipairs(self.m_itemArr or {}) do
		v:onCleanup()
	end
end

function RandomBuyView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RandomBuyView:createAnimation()
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "skinparticle/RanBuy_face.json"
	local atlas = rootPath .. "sk_RanBuy_face.atlas"
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setAnimation(0, "start", true)
			self.ui.m_nodeAni:removeAllChildren()
			self.ui.m_nodeAni:addChild(animationObj)
			local function animationCallBack( event )
				if event ~= nil and event.animation == "start" then
					if event.type == "complete" then
				 	    animationObj:setAnimation(0, "loop", true)
					end
				end  
			end 
			animationObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
			self.animationObj = animationObj
		end
	end
end

function  RandomBuyView:tryCleanAnim( )
	if self.animationObj then
		self.animationObj:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
		self.ui.m_nodeAni:removeAllChildren()
		self.animationObj = nil
	end
end

function RandomBuyView:initView()
	self.m_flopActTag = 1

	local ori_pos = cc.p(110 + 18,-80 + 5)
	local inter_size = cc.size(199,154 - 5)

	local num_perRow = 3
	local total_num = 9

	self.m_total_num = total_num

	local item_arr = {}
	local itemClass = self:getItemClass()
	for i=1,total_num do
		local tn = itemClass:create()
		local pi = (i - 1) % num_perRow + 1
		local pj = math.floor((i - 1) / num_perRow) + 1
		tn:setPosition( cc.p(ori_pos.x + (pi - 1) * inter_size.width,ori_pos.y - (pj - 1) * inter_size.height) )
		self.ui.m_itemRoot:addChild(tn)
		table.insert(item_arr,tn)
	end
	self.m_itemArr = item_arr

	self.maxDiscountNum = CCCommonUtilsForLua:getPropByIdGroup("activity_panel",self:getMgrIns():getActId() ,"para1")
	local maxDiscStr = string.isNilOrEmpty(self.maxDiscountNum) and '00' or string.format('%02d',100-tonumber(self.maxDiscountNum))
	local staticTextArr = {
		{self.ui.m_introDesc,getLang( "9461286" ) },
		{self.ui.m_bottomTxt1,getLang( "9461287" ) },
		{self.ui.m_luckTxt,getLang( "9461288" ) },
		{self.ui.m_maxRateDes,getLang( "9461327", maxDiscStr)},	
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local btns = {
		-- {self.ui.m_refreshBtn,getLang( "9461288" ) },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end


	self.m_flopWenHao = utils.getExtendClass( 'flopNode' ):create({self.ui.m_wenhaoRoot,self.ui.m_discountRoot},0.3)
	self.m_flopWenHao:setShow(1)

	self.m_sprLabel = utils.getExtendClass( "spriteLabel" ).create("10",{
			["0"] = "rabuy_n0.png",
			["1"] = "rabuy_n1.png",
			["2"] = "rabuy_n2.png",
			["3"] = "rabuy_n3.png",
			["4"] = "rabuy_n4.png",
			["5"] = "rabuy_n5.png",
			["6"] = "rabuy_n6.png",
			["7"] = "rabuy_n7.png",
			["8"] = "rabuy_n8.png",
			["9"] = "rabuy_n9.png",
		},{self.ui.m_disPic1,self.ui.m_disPic2})

	self.m_sprLabel:setHideWhenZero(1)
	self:addChild(self.m_sprLabel)

	self.m_layout1 = utils.getExtendClass( "arrangeHorrizenCenter" ).create(self.ui.m_layoutRoot)

	self.m_curTotalComp = utils.getExtendClass( 'arrangeHorrizenCenter' ).create(self.ui.m_curTotalNode)

	self:makeParticle()
	
	self:getMgrIns():getInfoEvent():add(self.onDataResp,self)
	self:getMgrIns():getBuyEvent():add(self.onBuyResp,self)
	self:getMgrIns():getSetRequestEvent():add(self.onSetRequestRefresh,self)

	self:getMgrIns():requestInfo()

	registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)

	-- 视频广告
	self.ui.m_nodeAd:setVisible(false)
	self.adType = AD_TYPE.RANDOMBUY_FRESH
	self:initAd(self.adType)
	self:refresh()

	utils.attachBackFrom(self,self:getMgrIns():getActId())
end

function RandomBuyView:initAd( adType )
	local function callback( )
		self:getMgrIns():requestRefresh(self.adType)
	end

	LuaAdController:initAd(self.adType)
	LuaAdController:getData({self.adType})
	LuaAdController:initTypViewMgr(self.adType, callback)
end

function RandomBuyView:refresh(  )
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
function RandomBuyView:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
    local adInfo = LuaAdController:getDataByTypes(self.adType)
    -- utils.dump( adInfo, "updateAd~~~~~~~~~" )
	if adInfo and adInfo.open > 0 and adInfo.cur < adInfo.max then
		self.ui.m_nodeAd:setVisible(true)
		if not self.m_inRequestRefresh then 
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
function RandomBuyView:onClickBtnAd()
	LuaAdController:playVideo(self.adType)
	-- LuaAdController:callback( self.adType )
end

function RandomBuyView:onSetRequestRefresh(  )
	self.m_inRequestRefresh = true
end

function RandomBuyView:setCurrIcon(  )
	-- cclog("setCurrIcon %s",self:getMgrIns():getRefreshCurrencyComp():getIcon())
	local icon_name = self:getMgrIns():getRefreshCurrencyComp():getIcon()
	local sf = utils.getSafeSpriteFrame( icon_name, 'blankFrame.png' )
	self.ui.m_currIcon:setSpriteFrame(sf)

	local sf = utils.getSafeSpriteFrame( icon_name, 'blankFrame.png' )
	self.ui.m_luckIcon:setSpriteFrame(sf)
end

function RandomBuyView:refreshCurrNum(  )
	local currNum = self:getMgrIns():getRefreshCurrencyComp():getNum()
	
	self.ui.m_planNumLabel:setString(utils.splitNum( currNum ))
	self.m_curTotalComp:refreshLayout()
end

function RandomBuyView:getItemClass(  )
	return Drequire("game.activity.RandomBuy.RandomBuyItem")
end

function RandomBuyView:onRefreshClick( pSender,eventType )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	if self.m_inRequestRefresh then
		return
	end

	repeat
		-- 处于免费刷新
		if self.m_inFreeRefreshStatus then
			break
		end

		local mgr_sv_flag = self:getMgrIns():getTodayNotice()
		-- 处于钩选不再提示
		if not mgr_sv_flag:canSetOneDayFlagTrue() then
			break
		end

		-- 需要选择今日是否提示
		local view
		view = Drequire('game.CommonPopup.YesNoDialog2').create(getLang( '107527' ),getLang( '9461318' ),function (  )
			local lf = view.m_checkFlagComp:getCheckState()
			if lf then
				mgr_sv_flag:setFlag(true)
			end
			self:getMgrIns():requestRefresh()
	    end)
	    PopupViewController:addPopupView(view)

	    local lf = utils.getExtendClass( 'todayCheckBox', true ):create( getLang('169809'),self:getMgrIns():getTodayNoticeName())
	    lf:setPosition( cc.p(-127,-83) )
	    view.ui.m_subNode:addChild(lf)
	    view.m_checkFlagComp = lf
	    return
	until true


	self:getMgrIns():requestRefresh()
end

function RandomBuyView:onGoodsPreviewClick( pSender )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	local view = Drequire("game.activity.RandomBuy.RandomBuyGoodsPreview"):create(self.m_curData)
    PopupViewController:addPopupView(view)
end

function RandomBuyView:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.RandomBuy.RandomBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RandomBuyView:onBuyClick( pSender,eventType )
	utils.requestServer( 'randomdiscountmarket.buy', {{"targetId",CCString:create("202001071518")}}, nil, function ( tbl )
		-- utils.dump( tbl, 'onBuyClick,,,' )
	end )
end

function RandomBuyView:onClickBtnTip(pSender, event)
	local params = {}
    params.title = getLang("102271")

    -- local num_arr = {}
    -- for i=1,10 do
    -- 	table.insert(num_arr,i)
    -- end
    params.info = getLang("9461293")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function RandomBuyView:refreshDiscountNum( tbl )
	local no_discount = tbl.discountNum == '0'
	self.m_flopWenHao:setShow(no_discount and 1 or 2)
	self.m_sprLabel:setString( no_discount and '00' or string.format('%02d',100 - tonumber(tbl.discountNum)) )
	if not no_discount and tbl.discountNum == self.maxDiscountNum then
		self.ui.m_offTxt:setVisible(false)
		self:createAnimation()
	else
		self:tryCleanAnim()
		self.ui.m_offTxt:setVisible(true)
	end
end

function RandomBuyView:onDataResp( tbl,from )
	if table.isNilOrEmpty( tbl ) then
		return
	end

	local mgrIns = self:getMgrIns()
	table.sort( tbl.goodsArray,function ( f,s )
		local fi = mgrIns:getLocalData(f.targetId)
		local si = mgrIns:getLocalData(s.targetId)
		return tonumber( fi and fi.index  or '0') < tonumber(si and si.index or '0')
	end )

	self.m_curData = tbl

	local can_useNUm = table.countKey(tbl.goodsArray,function ( cur )
		return cur.canUse == '1'
	end)


	local has_discount = tbl.discountNum ~= '0'


	self:refreshDiscountNum(tbl)

	local ran_goods = table.findAll( tbl.goodsArray, function ( cur )
		return cur.canUse == '1'
	end )

	if not has_discount then
		ran_goods = table.sub( tbl.goodsArray, 1, 9 )
	end

	self:getMgrIns():applySortRule(ran_goods)

	for i,v in ipairs(self.m_itemArr) do
		local has_ran = not table.isNilOrEmpty( ran_goods[i] )
		v:setVisible( has_ran )
		if has_ran then
			v:refreshData(ran_goods[i],tbl.discountNum,true)
		end
	end

	if has_discount then
		if from == 'refresh' then
			self.m_flopWenHao:setShow(1)
			for i,v in ipairs(self.m_itemArr) do
				v.m_flopComp:setShow(1)
			end

			self:animateToFront()
		else
			self.m_flopWenHao:setShow(2)
			for _,v in ipairs(self.m_itemArr) do
				v.m_flopComp:setShow(2)
			end
		end
	end

	self:getMgrIns():getRefreshCurrencyComp():setCurrency(tbl.refreshCurrType,tbl.refreshCurrId)
	self:setCurrIcon()
	self:refreshCurrNum()
	self:refreshFreeLabel()
	self:refreshLeftFreshTime()
end

function RandomBuyView:refreshFreeLabel(  )
	local tbl = self.m_curData
	if tbl and tbl.refreshPrice then
		self.ui.m_freeTxt1:setString( 'Free' )
		local free_flag = tbl.refreshPrice == '0'
		self.ui.m_freeFlag:setVisible( free_flag )
		self.ui.m_luckIcon:setVisible( not free_flag )
		self.m_inFreeRefreshStatus = free_flag

		if not free_flag then
			local freeTxtCp = self.m_freeTxtCp
			if not freeTxtCp then
			    freeTxtCp = utils.getExtendClass( 'arrangeHorrizenCenter',true ).create(self.ui.m_luckNode,nil,200)
			    self.m_freeTxtCp = freeTxtCp
			end

			self.ui.m_luckNum:setString( utils.splitNum( tbl.refreshPrice ) )
			freeTxtCp:refreshLayout()
		else
			self.ui.m_luckNum:setPositionX( self.ui.m_refreshBtn:getContentSize(  ).width/2 )
		end
	end
end

function RandomBuyView:refreshLeftFreshTime(  )
	local tbl = self.m_curData
	if tbl and tbl.canRefreshTime then
		self.ui.m_bottomTxt1:setString(getLang("9461323",tbl.canRefreshTime))
	end
end

function RandomBuyView:animateToFront(  )
	if self:getActionByTag(self.m_flopActTag) then
		self:stopActionByTag(self.m_flopActTag)
	end

	local secs = {}

	self.m_flopWenHao:setShow(1)
	table.insert(secs,cc.CallFunc:create(function (  )
		self.m_flopWenHao:animateFlop()
	end))

	table.insert(secs,cc.DelayTime:create(0.8))

	for i=1,self.m_total_num do
		local itemNode = self.m_itemArr[i]
		table.insert(secs,cc.CallFunc:create(function (  )
			itemNode:animateToFront()
		end))

		if i < self.m_total_num then
			table.insert(secs,cc.DelayTime:create(0))
		else
			table.insert(secs,cc.CallFunc:create(function (  )
				self.m_inRequestRefresh = false
			end))
		end
	end
	local act = cc.Sequence:create(secs)
	act:setTag(self.m_flopActTag)
	self:runAction(act)
end

function RandomBuyView:onBuyResp(  )
	self:refreshCurrNum()
end

function RandomBuyView:onPaymentBack(  )
	self:runAction(utils.getDelayAction( 1, function (  )
		self:refreshCurrNum()
	end ))
end

function RandomBuyView:makeParticle(  )
	local btnPars = self.m_btnPars
	if not btnPars then
	    btnPars = ParticleController:call("createParticle", "ShengWangTa_1")
	    self.ui.m_goodsPreviewBtn:addChild(btnPars)
	    local bs = self.ui.m_goodsPreviewBtn:getContentSize(  )
	    btnPars:setPosition( cc.p(bs.width/2,bs.height/2) )
	    btnPars:setScale( 0.7 )
	    self.m_btnPars = btnPars
	end
	return btnPars
end

function RandomBuyView:onClickGetCurr( pSender )
	if utils.delayClickBtn( pSender, 2 ) then
		return
	end

	self:getMgrIns():showGetMethodView()
end

return RandomBuyView