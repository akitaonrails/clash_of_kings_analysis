-- @Author: yanwei
-- @Date:   2020-08-26 17:48:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-27 15:49:46
-- 上架道具详情
local FTAuctionPutOnInfo = Drequire('game.formationTrain.auction.FTAuctionPutOnInfo')
local FTAuctionPutOnItemInfo = class('FTAuctionPutOnItemInfo', FTAuctionPutOnInfo)

function FTAuctionPutOnItemInfo:create( itemInfo )
	local view = FTAuctionPutOnItemInfo.new()
	Drequire('game.formationTrain.auction.FTAuctionPutOnItemInfo_ui'):create(view, 1)
	if view:initView(itemInfo) then
		return view
	end
end

function FTAuctionPutOnItemInfo:initView( itemInfo )
	-- override
	self.itemId = itemInfo.itemId
	self.toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(self.itemId))
	FTAuctionPutOnInfo.initView(self, itemInfo)

	self.m_maxNum = self.toolInfo:call('getCNT')
	self.m_maxNum = math.min(self.m_maxNum, tonumber(self.configData.wing_max_num))
	self.m_wing_max_price = tonumber(self.configData.wing_max_price)
	self.selectNum = self.m_maxNum
	self.oneBuyPrice = 0
	self.oneAuctPrice = 0
	self.m_editBoxPut = self:createEditBox('Put', self.m_maxNum)
	self.m_editBoxPut:setFontColor(cc.c3b(255, 255, 255))
	self:createSlideBar()

	self.control:setAuctionItem(self.ui.m_sprItem6)
	self.control:setAuctionItem(self.ui.m_sprItem7)

	self.ui.m_numMaxText:setString('/'..self.m_maxNum)

	return true
end

function FTAuctionPutOnItemInfo:createSlideBar(  )
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
	local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
	local m_sliderBg = self.ui.m_barNodeSpr
	m_sliderBg:removeFromParent()
    -- m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", self.ui.m_barNode:getContentSize().width / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 1 )
	self.m_controlSlider:setMaximumValue(self.m_maxNum)

	--注册
  	local function valueChanged(pSender)
	    self:sliderValueChanged(pSender)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged) 
	self.ui.m_barNode:addChild(self.m_controlSlider)
	self.m_controlSlider:setValue(self.m_maxNum)
end

function FTAuctionPutOnItemInfo:setItem(  )
	-- override
	local toolInfo = self.toolInfo
	CCCommonUtilsForLua:createGoodsIcon(self.itemId, self.ui.m_picNode1, cc.size(94, 94))
	local itemNum = tonumber(toolInfo:call('getCNT'))
	self.ui.m_itemName:setString(toolInfo:call('getName'))
	self.ui.m_numLabel1:setString(CC_CMDITOA(itemNum))
end

function FTAuctionPutOnItemInfo:updateView(  )
	-- override
	--刷新界面
	local minAuctPrice = tonumber(self._info.minAuctPrice)
	local minBuyPrice = tonumber(self._info.minBuyPrice)
	minAuctPrice = string.format('%.2f',minAuctPrice)
	minAuctPrice = tonumber(minAuctPrice)
	minBuyPrice = string.format('%.2f',minBuyPrice)
	minBuyPrice = tonumber(minBuyPrice)
	--30%限制
	local fix_init_price = tonumber(self.configData.fix_init_price)
	local minValue = minBuyPrice*fix_init_price/100
	self.oneAuctPrice  = math.max(minValue, minAuctPrice)
	self.oneBuyPrice = minBuyPrice
	self.ui.m_desPriceAuct:setString(minAuctPrice)
	self.ui.m_desPriceBuy:setString(minBuyPrice)
	self._buyPrice = math.ceil(self.oneBuyPrice*self.selectNum)
	self._auctPrice = math.ceil(self.oneAuctPrice*self.selectNum)
	self.m_editBoxAuct:setText(self._auctPrice)
	self.m_editBoxBuy:setText(self._buyPrice)
	self.ui.m_onePriceAuct:setString(self.oneAuctPrice)
	self.ui.m_onePriceBuy:setString(self.oneBuyPrice)
	self:refreshRateFee()
end

function FTAuctionPutOnItemInfo:sliderValueChanged( pSender )
	if nil == pSender then
        return
    end           
    local pControl = pSender
    local changedInt = math.ceil(pControl:getValue())
	self:checkPutValid(changedInt)
	self.m_editBoxPut:setText(self.selectNum)
end

function FTAuctionPutOnItemInfo:editBoxTextChanged( text, editBox )
	-- override
	FTAuctionPutOnInfo.editBoxTextChanged(self, text, editBox)
	if(editBox == self.m_editBoxPut) then
		self:checkPutValid(tonumber(text))
		self.m_controlSlider:setValue(self.selectNum)
	end
end

function FTAuctionPutOnItemInfo:checkPutValid( value )
	if not value then
		value = 1
	end
	if value > self.m_maxNum then
		value = self.m_maxNum
	end
	if value < 1 then
		value = 1
	end
	self.selectNum = value

	--设置竞拍价，一口价
	self._buyPrice = math.ceil(self.oneBuyPrice*self.selectNum)
	self._auctPrice = math.ceil(self.oneAuctPrice*self.selectNum)
	self.m_editBoxAuct:setText(self._auctPrice)
	self.m_editBoxBuy:setText(self._buyPrice)
	self:refreshRateFee()

	return value
end

function FTAuctionPutOnItemInfo:checkBuyValid(  )
	-- override
	--判断单价上限
	local nowValue = tonumber(self.m_editBoxBuy:getText()) or 0
	local onePrice = nowValue/self.selectNum
	if onePrice>self.m_wing_max_price then
		self.m_editBoxBuy:setText(math.floor(self.m_wing_max_price*self.selectNum))
		LuaController:flyHint("", "", getLang('6100041', self.m_wing_max_price))--6100041=天使羽毛宝箱一口价单价不能高于{0}，请重新设置！
	end

	FTAuctionPutOnInfo.checkBuyValid(self)
	self.oneBuyPrice = string.format('%.2f', self._buyPrice/self.selectNum)
	self.oneBuyPrice = tonumber(self.oneBuyPrice)
	self.ui.m_onePriceBuy:setString(self.oneBuyPrice)
end

function FTAuctionPutOnItemInfo:checkAuctValid(  )
	-- override
	FTAuctionPutOnInfo.checkAuctValid(self)
	self.oneAuctPrice = string.format('%.2f', self._auctPrice/self.selectNum)
	self.oneAuctPrice = tonumber(self.oneAuctPrice)
	self.ui.m_onePriceAuct:setString(self.oneAuctPrice)
end

function FTAuctionPutOnItemInfo:reqGetPutOnInfo(  )
	-- override
	local AuctionType = FormationTrainCtr.AuctionType
	local cmd = self.control:getAuctionCmd()
	cmd:reqGetPutOnInfo(self.itemId, AuctionType.AuctionItem)
end

function FTAuctionPutOnItemInfo:reqPutOn(free, auctPrice, buyPrice, time )
	-- override
	-- 请求上架
	--6000097={0}白金币将被扣除，是否确定上架？
	--6100039={0}即将上架，竞拍价{1}，一口价{2}，上架手续费{3},以及如果提前下架需要支持一定比例的手续费，是否确认上架？
	local toolName = self.toolInfo:call('getName')
	local fee = self.ui.m_rateFee:getString()
	YesNoDialog:call("showYesDialog", getLang("6100039", toolName, auctPrice, buyPrice, fee), false, cc.CallFunc:create(function ( ... )
		local cmd = self.control:getAuctionCmd()
		cmd:reqPutOn(self.itemId, auctPrice, buyPrice, time, self.selectNum)
		self:call("closeSelf")

		PopupViewController:call("goBackPopupView")
	end), false)
end

function FTAuctionPutOnItemInfo:onClickPutAdd(  )
	local value = self.selectNum+1
	self:checkPutValid(value)
	self.m_controlSlider:setValue(self.selectNum)
	self.m_editBoxPut:setText(self.selectNum)
end

function FTAuctionPutOnItemInfo:onClickPutCut(  )
	local value = self.selectNum-1
	self:checkPutValid(value)
	self.m_controlSlider:setValue(self.selectNum)
	self.m_editBoxPut:setText(self.selectNum)
end

return FTAuctionPutOnItemInfo