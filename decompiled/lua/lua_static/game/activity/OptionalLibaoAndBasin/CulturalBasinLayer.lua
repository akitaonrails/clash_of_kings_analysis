--[[
Author: zhaibin
Date: 2021-09-03 17:57:24
LastEditTime: 2021-09-03 18:53:10
LastEditors: zhaibin
Description: 
--]]

local superClass = Drequire("game.activity.ChristmasGift.ChristmasGiftBasin")
local CulturalBasinLayer = class("CulturalBasinLayer", superClass)

function CulturalBasinLayer:ctor(params)
	local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftBasin.ccbi",0,viewSize,true,
    {'onClickBtnFaq','onPreviewClick','onClickCehckBox2','onOneTimeClick','onTenTimeClick'})
	self:getMgrIns():getInitEvent():add(self.initView,self)
	self:getMgrIns():requestBowlInfo();
end

function CulturalBasinLayer:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalLibaoAndBasin.CulturalBasinMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function CulturalBasinLayer:initView(data)	
	self.m_data = data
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

	if self.ui.m_finishShareNode2 then
		self.ui.m_finishShareNode2:setVisible(false)
	end

	-- self:initAnimAndParNode()
end

function CulturalBasinLayer:onCleanup()
	self:getMgrIns():getBowlPrayEvent():remove(self.onPrayResp,self)
	self:getMgrIns():getRefreshBasinEvent():remove(self.updateView,self)
	self:getMgrIns():getInitEvent():remove(self.initView,self)

	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onCleanup()
	end
end

function CulturalBasinLayer:onTenTimeClick(pSender, event)
	if self.m_inTen then
		return
	end
	self.m_inTen = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inTen = false
	end))
	self:getMgrIns():tryPray(pSender.m_curCoinNum,10,nil,"CulturalBasin")
end

function CulturalBasinLayer:prepareButton( data )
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
    	    self:getMgrIns():tryPray(coinNum,1,coinNum > 0,"CulturalBasin")
    end)

    self:_setButtonUseCoin(self.ui.m_TenTimeButton,true,1 * 10 )
end


function CulturalBasinLayer:onPrayResp( resp )
	if resp then
		self:refreshTicket()
		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(tonumber( resp.nextFreeTime) / 1000)
		end
		if resp.m_prayFrom == "CulturalBasin" and not table.isNilOrEmpty(resp.itemArray) then
			self:getMgrIns():showNaFuCongra(resp)
		end
		if not string.isNilOrEmpty(resp.newProcess) then
			self:refreshBox()
		end
	end
end

function CulturalBasinLayer:getBasinKey(  )
	return "culturalBasin_gift"
end


return CulturalBasinLayer