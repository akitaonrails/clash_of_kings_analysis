-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 抽奖页

local ChristmasGiftBasin = class("ChristmasGiftBasin", cc.Layer)

function ChristmasGiftBasin:ctor(params)
	local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftBasin.ccbi",0,viewSize,true,
    {'onClickBtnFaq','onPreviewClick','onClickCehckBox2','onOneTimeClick','onTenTimeClick'})
    self:initView(params)
end

function ChristmasGiftBasin:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ChristmasGiftBasin:initView(params)
    self.m_data = params.data
	local itemInBasin = self:getMgrIns():getItemInBasin()
	self:getMgrIns():getBowlPrayEvent():add(self.onPrayResp,self)
	self:getMgrIns():getRefreshBasinEvent():add(self.updateView,self)
	registerScriptObserver(self, self.refreshTicket, PAYMENT_COMMAND_RETURN)
	local basin_oval_cfg = {cc.size(520,300),cc.p(0,0),1,0,0.9,50,1}
	self.m_basin_oval_cfg = basin_oval_cfg

	self.m_basinKey = self:getBasinKey()
	self.m_nowCheckState = not(utils.accessLocal(self.m_basinKey,nil,'0') == '1')
    self:onClickCehckBox2()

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
			item:setPosition(cc.p(tx,ty))
			item:setScale(ts)
			item:setLocalZOrder(tz)
		end,v))
	end

	local circleClass = Drequire("utils.ovalWheel")
	local tc = circleClass.create(basin_oval_cfg[1],funcs,{0.6,0.9}, -math.angle2radian(11))
	self.ui.m_circleNode:addChild(tc)
	tc:enableAutoSpin(false)
	self.ui.m_circleNode:setPositionX(self.ui.m_circleNode:getPositionX() + basin_oval_cfg[4])
	-- local px,py = self.ui.m_centerBasin:getPosition()
	-- local tp = cc.pAdd(cc.p(px,py),basin_oval_cfg[2])
	-- self.ui.m_centerBasin:setPosition(tp)
	-- self.ui.m_centerBasin:setScale(basin_oval_cfg[3])
	-- self.ui.m_boxImage:setScale(basin_oval_cfg[5])
	-- self.ui.m_boxImage:setPositionY(self.ui.m_boxImage:getPositionY() + basin_oval_cfg[6])
    self.m_circleComp = tc
    
	local staticTextArr = {
		{self.ui.m_congraTxt,"176886"},
		{self.ui.m_totalCoinDesc,"176887"},
		{self.ui.m_nafuDesc,"9461534"},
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
    
    self:refreshBox()
    self:makeCdTime()
    self:prepareButton(self.m_data)
    self:refreshTicket()
    self:resetTicketIcon()
	-- self:initAnimAndParNode()
end

function ChristmasGiftBasin:onCleanup()
	self:getMgrIns():getBowlPrayEvent():remove(self.onPrayResp,self)
	self:getMgrIns():getRefreshBasinEvent():remove(self.updateView,self)
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onCleanup()
	end
end

function ChristmasGiftBasin:updateView(tbl)
	self.m_data = tbl
end

--特殊特效动画在这里添加
function ChristmasGiftBasin:initAnimAndParNode()
	local animaObj1 = utils.createSpine( 'ChristmasGiftBasinBack_face', 'animation' )
	if animaObj1 then
		self.ui.m_animBack:removeAllChildren()
		self.ui.m_animBack:addChild(animaObj1)
	end
	local animaObj2 = utils.createSpine( 'ChristmasGiftBasinMid_face', 'animation' )
	if animaObj2 then
		self.ui.m_animMid:removeAllChildren()
		self.ui.m_animMid:addChild(animaObj2)
	end
	local animaObj3 = utils.createSpine( 'ChristmasGiftBasinFront_face', 'animation' )
	if animaObj3 then
		self.ui.m_animFront:removeAllChildren()
		self.ui.m_animFront:addChild(animaObj3)
	end
end

function ChristmasGiftBasin:refreshBox(  )
    local _precessData = self:getMgrIns():getProgressData()
    if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 580)
        if _view then
            self.ui.m_boxNode:removeAllChildren()
            self.ui.m_boxNode:addChild(_view)
            self.ui.m_boxNode:setScale(self.m_basin_oval_cfg[7])
        end
    end
end

function ChristmasGiftBasin:makeCdTime(  )
	local _,ed = self:getMgrIns():isActivityOpenWithTime()
	if ed then
		utils.attachCDForLabel( self.ui.m_leftTime2, ed,nil,nil,nil,'182078' )
	end
end

function ChristmasGiftBasin:prepareButton( data )
	self.ui.m_TenTimeButton.m_uiarrs = {self.ui.m_txt1,self.ui.m_txt2,self.ui.m_coinSpr1}
    self.ui.m_oneTime.m_uiarrs = {self.ui.m_txt3,self.ui.m_txt4,
    self.ui.m_coinSpr2,self.ui.m_txt5,self.ui.m_txt6}
    self.ui.m_TenTimeButton.m_uiarrs[1]:setString(getLang("9461536"))
    self.ui.m_oneTime.m_uiarrs[4]:setString(getLang("9461535"))
    self.ui.m_oneTime.m_uiarrs[5]:setString(getLang("111124"))

    local ttime = tonumber( data.nextFreeTime) / 1000
    self.m_freeComp = utils.getFreeTimeButtonClass().create(self.ui.m_oneTime,
    	ttime,
    	1,
    	function ( coinNum )
    	self:getMgrIns():tryPray(coinNum,1,coinNum > 0,"ChristmasGift")
    end)

    self:_setButtonUseCoin(self.ui.m_TenTimeButton,true,1 * 10 )
end

function ChristmasGiftBasin:_setButtonUseCoin( btn,isUse,coinNum )
	local _,txt1,spr1 = unpack(btn.m_uiarrs)
	spr1:setVisible(isUse)
	txt1:setString(utils.splitNum(coinNum))
	btn.m_curCoinNum = isUse and coinNum or 0
end

function ChristmasGiftBasin:resetTicketIcon(  )
	local r = {
		self.ui.m_coinSpr1,
		self.ui.m_coinSpr2,
		self.ui.m_juanSpr
	}
    local itemId = self:getMgrIns():getTicketId()
	for i,v in ipairs(r) do
		utils.resetItemIcon(v,itemId)
	end
end

function ChristmasGiftBasin:refreshTicket(  )
    local itemId = self:getMgrIns():getTicketId()
	local _,info = utils.getItemNameByItemId(itemId)
	self.ui.m_juantxt:setString(CC_CMDITOA(info and info:call("getCNT") or 0))
end

function ChristmasGiftBasin:prepareData( data )
	local res = {}
	if not table.isNilOrEmpty(data.goodsArray) then
		local total = 0
		for i,v in ipairs(data.goodsArray) do
			total = total + tonumber(v.power)
		end
		for i,v in ipairs(data.goodsArray) do
			table.insert(res,string.format("%.4f",tonumber(v.power) / total * 100))
		end
	end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              
	return res
end

function ChristmasGiftBasin:getRateData( data )
	local rate_data = self.m_rateData
	if not rate_data then
		rate_data = {titleName=getLang("102139"),btnName=getLang("101274"),rewardId=""}
		local reward = {}
		rate_data.reward = reward
		local rate_r = self:prepareData(data)
		for i,v in ipairs(data.goodsArray) do
			local t = {type='7',value={id=v.goodsId,num=v.goodsNum,rate=rate_r[i]}}
			table.insert(reward,t)
		end
		self.m_rateData = rate_data
	end
	return rate_data
end

function ChristmasGiftBasin:onPreviewClick(pSender, event)
	local view = Drequire("commonView.RewardListShowView"):create(self:getRateData(self.m_data))
	PopupViewController:addPopupView(view)
end

function ChristmasGiftBasin:getBasinKey(  )
	return "basinChristmasGift"
end

function ChristmasGiftBasin:onTenTimeClick(pSender, event)
	if self.m_inTen then
		return
	end
	self.m_inTen = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inTen = false
	end))
	self:getMgrIns():tryPray(pSender.m_curCoinNum,10,nil,"ChristmasGift")
end

function ChristmasGiftBasin:onOneTimeClick(pSender, event)
	if self.m_inOne then
		return
	end
	self.m_inOne = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inOne = false
	end))
	self.m_freeComp:onClick()
end

function ChristmasGiftBasin:onPrayResp( resp )
	if resp then
		self:refreshTicket()
		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(tonumber( resp.nextFreeTime) / 1000)
		end
		if resp.m_prayFrom == "ChristmasGift" and not table.isNilOrEmpty(resp.itemArray) then
			self:getMgrIns():showNaFuCongra(resp)
		end
		if not string.isNilOrEmpty(resp.newProcess) then
			self:refreshBox()
		end
	end
end

function ChristmasGiftBasin:onClickCehckBox2(pSender, event)
	local prev_state = self.m_nowCheckState
	local next_state = not prev_state
	self.m_nowCheckState = next_state
	utils.accessLocal(self.m_basinKey,next_state and '1' or '0')
	self.ui.m_checkBox2:setVisible(next_state)
	require("game.flyHint.PushNoticeMgr").getInstance():setNoticeState("9461531",not next_state)
	if not self.m_setShareLab then
		self.m_setShareLab = true
		self.ui.m_shareLab2:setString(getLang("176940"))
	end
end

function ChristmasGiftBasin:getBasinKey(  )
	return "christmas_gift"
end

return ChristmasGiftBasin