-- @Author: yanwei
-- @Date:   2020-08-26 10:32:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-03 13:55:02
-- 道具详情界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTAuctionItemDetail = class('FTAuctionItemDetail', PopupBaseView)

function FTAuctionItemDetail:create( productInfo, params )
	local view = FTAuctionItemDetail.new()
	Drequire("game.formationTrain.auction.FTAuctionItemDetail_ui"):create(view, 1)
	if view:initView(productInfo, params) then
		return view
	end
end

function FTAuctionItemDetail:initView( productInfo, params )
	self:registerTouchFuncs()
	self.productInfo = productInfo
	self.params = params or {}
	self.control = FormationTrainCtr:getInstance()

	--标题
	if params.title then
		self.ui.m_titleLabel:setString(params.title)
	end

	--{btn1 = {title = 'title', callBack = function, close = true}}
	if params.btn1 and params.btn2 then
		self:setBtnType(params.btn1, self.ui.m_btnOk)
		self:setBtnType(params.btn2, self.ui.m_btnCancel)
	elseif (not params.btn1) and not (params.btn2) then
		self.ui.m_nodeBtn:setVisible(false)
	elseif params.btn1 then
		self.ui.m_btnCancel:setVisible(false)
		self.ui.m_btnOk:setPositionX(0)
		self:setBtnType(params.btn1, self.ui.m_btnOk)
	elseif params.btn2 then
		self.ui.m_btnOk:setVisible(false)
		self.ui.m_btnCancel:setPositionX(0)
		self:setBtnType(params.btn2, self.ui.m_btnCancel)
	end

	self:setPros()

	--时间
	local endTime = tonumber(self.productInfo.endTime)/1000
	local nowTime = getTimeStamp()
	local timeDesc = Utils.formatAuctLeftTime(endTime-nowTime)
	self.ui.m_lblTime:setString(timeDesc)

	return true
end

function FTAuctionItemDetail:setBtnType( config, btn )
	-- 设置btn信息
	local title = config.title
	CCCommonUtilsForLua:setButtonTitle(btn, title)
end

function FTAuctionItemDetail:setPros()
	local itemObj = self.productInfo.itemObj
	if not itemObj then
		return
	end
	local itemNum = tonumber(itemObj.num)
	CCCommonUtilsForLua:createGoodsIcon(itemObj.itemId, self.ui.m_picNode1, cc.size(94, 94))
	local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemObj.itemId))
	self.ui.m_itemName:setString(toolInfo:call('getName'))
	self.ui.m_numLabel1:setString(CC_CMDITOA(itemNum))
	local desc = toolInfo:getProperty("des")
	self.ui.m_lblDesc:setString(getLang(desc))
end

function FTAuctionItemDetail:onClickOK(  )
	-- 点击确定
	local config = self.params.btn1 or {}
	if config.callBack then
		config.callBack()
		if config.close then
			self:call("closeSelf")
		end
	else
		self:call("closeSelf")
	end
end

function FTAuctionItemDetail:onClickCancel(  )
	-- 点击取消
	local config = self.params.btn2 or {}
	if config.callBack then
		config.callBack()
		if config.close then
			self:call("closeSelf")
		end
	else
		self:call("closeSelf")
	end
end

function FTAuctionItemDetail:setAuctionView( )
	-- info拍卖信息，showAuctBtn是否展示竞拍按钮
	local info = self.productInfo
	self.ui.m_nodeBtn:setVisible(false)
	self.ui.m_nodeBtnAuction:setVisible(true)
	self.control:setAuctionItem(self.ui.m_sprItem1)
	self.control:setAuctionItem(self.ui.m_sprItem2)
	if true then
		self.ui.m_lblJP:setString(getLang('6000005'))--6000005 	竞拍
		self.ui.m_lblYKJ:setString(getLang('6000006'))--6000006 	一口价
		local state = info.userState
		state = tonumber(state)
		local buyPrice = info.buyPrice or 0
		self.ui.m_nodeBuy:setVisible(true)
		self.ui.m_nodeAuction:setVisible(true)
		if tonumber(buyPrice)>0 then
			--两个
			self.ui.m_nodeBuy:setVisible(true)
			self.ui.m_nodeBuy:setPositionX(146)
			self.ui.m_nodeAuction:setPositionX(-146)
			self.ui.m_lblBuyNum:setString(buyPrice)
		else
			--一个
			self.ui.m_nodeBuy:setVisible(false)
			self.ui.m_nodeAuction:setPositionX(0)
		end
		if state == 1 then
			--已竞购
			self.ui.m_lblJP:setString(getLang('6000064'))--6000064 	已出价
			self.ui.m_btnAuction:setEnabled(false)
		else
			self.ui.m_btnAuction:setEnabled(true)
		end
		local price = tonumber(info.auctionPrice)
		if price == 0 then
			price = tonumber(info.initPrice)
		end
		self.ui.m_lblAuctionNum:setString(price)
	end

end

function FTAuctionItemDetail:onClickAuction(  )
	--竞拍
	self:call("closeSelf")
	
	local view = Drequire('game.formationTrain.auction.FTAuctionAuct'):create(self.productInfo)
	PopupViewController:addPopupView(view)

end

function FTAuctionItemDetail:onClickBuy(  )
	--买
	self:call("closeSelf")
	
	local view = Drequire('game.formationTrain.auction.FTAuctionBuy'):create(self.productInfo)
	PopupViewController:addPopupView(view)
end

function FTAuctionItemDetail:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function FTAuctionItemDetail:onTouchMoved(x, y)
	
end

function FTAuctionItemDetail:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function FTAuctionItemDetail:onEnter(  )
	
end

function FTAuctionItemDetail:onExit(  )
	
end

return FTAuctionItemDetail