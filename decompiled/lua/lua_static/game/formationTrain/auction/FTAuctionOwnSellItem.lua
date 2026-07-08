-- @Author: yanwei
-- @Date:   2020-06-23 11:14:29
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-12 10:27:29
-- 我的出售Item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAuctionOwnSellItem = class('FTAuctionOwnSellItem', cc.Node)

function FTAuctionOwnSellItem:create(  )
	local item = FTAuctionOwnSellItem.new()
	CCBLoadFile('FTAuctionOwnSellItem', item)
	item:initView()
	return item
end

function FTAuctionOwnSellItem:initView( ... )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_btn:setSwallowsTouches(false)

    self.control = FormationTrainCtr:getInstance()
    self.configModel = self.control:getConfigModel()
    self.auctionModel = self.control:getAuctionModel()
    self.auctionDataConfig = self.configModel:getAuctionDataConfig()
    self.m_close_puton = self.auctionDataConfig.m_close_puton/1000 --合服关闭时间
    self.control:setAuctionItem(self.m_sprItem)
    self.control:setAuctionItem(self.m_lockItem)
end

function FTAuctionOwnSellItem:refreshItem( info, idx )
	-- 刷新Item
	--state=1已上架，2已解锁，3可解锁，4不可解锁
	self.info = info
	self.idx = idx
	local state = info.state
	for i = 1,4 do
		self['m_nodeState'..i]:setVisible(false)
	end
	self['m_nodeState'..state]:setVisible(true)
	if state == 1 then
		self:setItem()
		local price = tonumber(info.auctionPrice)
		if price == 0 then
			price = tonumber(info.initPrice)
		end
		self.m_lblPrice:setString(price)
	elseif state == 3 then
		self.m_lblLock:setString(info.price)
		--居中
		self:adaptLockItem()
	end
	--红点
	self:checkReadPoint()
end

function FTAuctionOwnSellItem:setItem(  )
	-- 设置显示道具
	local handleID = tonumber(self.info.handleID) or AuctionType.AuctionFTObj
	if handleID == AuctionType.AuctionFTObj then
		self.m_ftNode:setVisible(true)
		self.m_itemNode:setVisible(false)
		FTIconBase:setNormalPros({
			icon = self.m_icon, 
			bg = self.m_kuang_bg, 
			name_pos = self.m_name, 
			pros = self.m_prosNode,
		}, self.info.ftObj)
	elseif handleID == AuctionType.AuctionItem then
		self.m_ftNode:setVisible(false)
		self.m_itemNode:setVisible(true)
		local itemObj = self.info.itemObj
		if not itemObj then
			return
		end
		local itemNum = tonumber(itemObj.num)
		CCCommonUtilsForLua:createGoodsIcon(itemObj.itemId, self.m_picNode1, cc.size(94, 94))
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemObj.itemId))
		self.m_itemName:setString(toolInfo:call('getName'))
		self.m_numLabel1:setString(CC_CMDITOA(itemNum))
	end
	
end

function FTAuctionOwnSellItem:adaptLockItem(  )
	-- 金币适配
	local w1 = self.m_lockItem:getBoundingBox().width
	local w2 = 10
	local w3 = self.m_lblLock:getContentSize().width
	local sum = w1+w2+w3
	local x1 = w1/2-sum/2
	local x2 = (w1+w2+w3/2)-sum/2
	self.m_lockItem:setPositionX(x1)
	self.m_lblLock:setPositionX(x2)
end

function FTAuctionOwnSellItem:checkReadPoint(  )
	-- 刷新红点
	local locNum = self.auctionModel:getLocalOpIndex(self.info.uuid)
	local nowNum = tonumber(self.info.opIndex or 0)
	self.spr_redPoint:setVisible(nowNum>locNum)
end

function FTAuctionOwnSellItem:setIdx( idx )
	-- body
end

function FTAuctionOwnSellItem:onClickPutOff(  )
	-- 点击下架
	local initPrice = tonumber(self.info.initPrice)
	local auctionPrice = tonumber(self.info.auctionPrice or 0)
	local putOffFree = 0
	local dialogTitle = getLang("6000098")--6000098=上架手续费无法被退还，是否确定下架？
	if auctionPrice>=initPrice then
		local rate = tonumber(self.auctionDataConfig.put_off_cost)/1000
		putOffFree = math.ceil(auctionPrice*rate)
		dialogTitle = getLang("6100020", putOffFree)--6100020=已经有人参与竞拍，下架需要支付{0}白金币，且上架手续费无法返还，是否确定下架？
	else
		--没有竞拍过下架也有费用
		local rate = tonumber(self.auctionDataConfig.put_off_cost_no_free)/1000
		putOffFree = math.ceil(initPrice*rate)
		dialogTitle = getLang("6200017", putOffFree)--6200017=下架需要支付{0}白金币，且上架的手续费无法退还，是否确定下架？
	end
	Dprint('putOffFree:', putOffFree)
	--判断费用
	if not self.control:checkAuctionItemEnough(putOffFree) then
		return
	end
	--下架 
	YesNoDialog:call("showYesDialog", dialogTitle, false, cc.CallFunc:create(function ( ... )
		local cmd = self.control:getAuctionCmd()
		cmd:reqOff(self.info.uuid, putOffFree)
	end), false)
end

function FTAuctionOwnSellItem:onClickSelf( ... )
	-- 点击cell
	local state = self.info.state
	if state == 1 then
		--已上架
		local handleID = tonumber(self.info.handleID) or AuctionType.AuctionFTObj
		if handleID == AuctionType.AuctionFTObj then
			local FTAuctionDetail = Drequire('game.formationTrain.auction.FTAuctionDetail')
			--6000032 	下架
			local view = FTAuctionDetail:create(self.info.ftObj, {title = getLang('9711885'), btn1 = {title = getLang('6000032'), close = true, callBack = function ( ... )
				self:onClickPutOff()
			end}})
			view:setAuctionView(self.info, false)
			PopupViewController:addPopupView(view)
		elseif handleID == AuctionType.AuctionItem then
			local FTAuctionItemDetail = Drequire('game.formationTrain.auction.FTAuctionItemDetail')
			--6000032 	下架
			--6000105 	商品详情
			local view = FTAuctionItemDetail:create(self.info, {title = getLang('6000105'), btn1 = {title = getLang('6000032'), close = true, callBack = function ( ... )
				self:onClickPutOff()
			end}})
			PopupViewController:addPopupView(view)
		end
	elseif state == 2 then
		--上架
		--判断一下合服需要拦截
		local now = getTimeStamp()
		if self.m_close_puton>0 and now>=self.m_close_puton then
			LuaController:flyHint("", "", getLang('6100012'))-- 6100012=上架不能使用
			return
		end
		local view = Drequire('game.formationTrain.auction.FTAuctionPutOn'):create()
		PopupViewController:addPopupInView(view)
	elseif state == 3 then
		--解锁
		local dialog = getLang('6000067', self.info.price)--6000067 	确认花费{0}，解锁当前商品栏位吗？
		 YesNoDialog:call("showYesNoFun",dialog, cc.CallFunc:create(function ( ... )
		 	-- 确定
		 	--监测货币
		 	local price = tonumber(self.info.price)
		 	if not self.control:checkAuctionItemEnough(price) then
		 		return
		 	end
		 	local cmd = self.control:getAuctionCmd()
			cmd:reqUnlockSell()
		 end),getLang("101274"), cc.CallFunc:create(function ( ... )
		 	-- 取消
		 end), getLang("cancel_btn_label"))
	elseif state == 4 then
		--不能解锁

	end
end

function FTAuctionOwnSellItem:onClickRecord(  )
	if self.spr_redPoint:isVisible() then
		self.auctionModel:setLocalOpIndex(self.info.uuid, self.info.opIndex)
		self:checkReadPoint()
		gNotifierCenter:trigger(Events.FTAuctionOwnSellRedPoint)
	end
	-- 出价记录
	local view = Drequire('game.formationTrain.auction.FTAuctionPriceRecord'):create(self.info)
	PopupViewController:addPopupView(view)
end

function FTAuctionOwnSellItem:onRefresh( tbl )
	-- 刷新商品
	if not self:isVisible(true) then
		return
	end
	local state = tonumber(self.info.state)
	local info = tbl.info
	if state == 1 and self.info.uuid == info.uuid then
		self.m_lblPrice:setString(self.info.auctionPrice)
		self:checkReadPoint()
		gNotifierCenter:trigger(Events.FTAuctionOwnSellRedPoint)
	end
end

function FTAuctionOwnSellItem:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionRefreshItem, self.onRefresh, self)
end

function FTAuctionOwnSellItem:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionRefreshItem, self.onRefresh, self)
end

return FTAuctionOwnSellItem