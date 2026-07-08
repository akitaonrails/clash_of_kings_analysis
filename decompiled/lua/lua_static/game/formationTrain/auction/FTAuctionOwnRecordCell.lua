-- @Author: yanwei
-- @Date:   2020-06-24 11:52:56
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-09 17:11:59
-- 卖出记录、竞拍记录 cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAuctionOwnRecordCell = class('FTAuctionOwnRecordCell', CCTableViewCell)
local BGColorName = {
	Yellow = 'Yello',
	Red = 'Red',
	Green = 'Green'
}
function FTAuctionOwnRecordCell:create( tpe )
	-- body
	local view = FTAuctionOwnRecordCell.new()
	CCBLoadFile('FTAuctionOwnRecordCell', view)
	if view:initView(tpe) then
		return view
	end
end

function FTAuctionOwnRecordCell:initView( tpe )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.control = FormationTrainCtr:getInstance()
    self._tpe = tpe
    self._isSellRecord = tpe == 'SellRecord'

    self.m_auctPriceDes:setString(getLang("6000034"))--6000034 	竞拍价：
    self.m_buyPriceDes:setString(getLang("6000024"))--6000024 	一口价：
    self.control:setAuctionItem(self.m_sprItem1)
	self.control:setAuctionItem(self.m_sprItem2)
	self.control:setAuctionItem(self.m_sprItem3)
	self.control:setAuctionItem(self.m_sprItem4)
	return true
end

function FTAuctionOwnRecordCell:refreshCell(info , idx)
	self._info = info
	-- common
	self:setItem()
	self.m_auctPrice:setString(info.initPrice)
	self.m_buyPrice:setString(info.buyPrice or 0)
	local time = tonumber(info.upTime or info.endTime)--最后一次变动的时间
	local time = getDateTime(time,"%Y-%m-%d %H:%M:%S")
	self.m_lblTime:setString(time)
	-- diff
	self.m_nodeSell:setVisible(self._isSellRecord)
	self.m_nodeBuy:setVisible(not self._isSellRecord)
	if self._isSellRecord then
		-- 我的出售
		--[[
			state 0未卖出 1已卖出
			earn 如果已卖出，卖了多少钱
		]]
		self.m_sellResult:setVisible(false)
		self.m_sellEarn:setVisible(false)
		local state = tonumber(info.sellState)
		local stateDialog = ''
		if state == 0 then
			stateDialog = getLang('6000035')--6000035 	未卖出
			self.m_sellResult:setVisible(true)
			self.m_sellResult:setString(getLang('6000037'))-- 6000037 	物品已下架至背包
		elseif state == 1 then
			stateDialog = getLang('6000036')--6000036 	已卖出
			self.m_sellEarn:setVisible(true)
			self.m_sellEarnNum:setString(info.earn)
		end
		self.m_lblState:setString(stateDialog)
	else
		-- 我的竞拍
		--[[
			state 0已经被别人竞价获得 1已经被别人一口价拍下 2竞拍购得 3一口价购得
			repay 未拍下时返还的费用
		]]
		self.m_buyResult:setVisible(false)
		self.m_buyBack:setVisible(false)
		local state = tonumber(info.auctionState)
		local stateDialog = ''
		local colorName = BGColorName.Green
		if state == 0 then
			stateDialog = getLang('6000092')-- 6000092 	已经被别人竞价获得
			self.m_buyBack:setVisible(true)
			self.m_buyBackDes:setString(getLang('6000057', info.repay))--6000057 	{0}已经被收回
			colorName = BGColorName.Red
		elseif state == 1 then
			stateDialog = getLang('6000059')-- 6000059 	已经被别人一口价拍下
			self.m_buyBack:setVisible(true)
			self.m_buyBackDes:setString(getLang('6000057', info.repay))--6000057 	{0}已经被收回
			colorName = BGColorName.Yellow
		elseif state == 2 then
			stateDialog = getLang('6000072')-- 6000072 	竞拍购得
			self.m_buyResult:setVisible(true)
			self.m_buyResult:setString(getLang('6000058'))--6000058 	物品已存放至背包
		elseif state == 3 then
			stateDialog = getLang('6000073')-- 6000073 	一口价购得
			self.m_buyResult:setVisible(true)
			self.m_buyResult:setString(getLang('6000058'))--6000058 	物品已存放至背包
		end
		self.m_lblState:setString(stateDialog)
		self:changeStateBg(colorName, self.m_lblState)
	end
end

function FTAuctionOwnRecordCell:setItem(  )
	local handleID = tonumber(self._info.handleID) or AuctionType.AuctionFTObj
	self.m_ftNode:setVisible(false)
	self.m_itemNode:setVisible(false)
	if handleID == AuctionType.AuctionFTObj then
		self.m_ftNode:setVisible(true)
		FTIconBase:setNormalPros({
			icon = self.m_icon, 
			bg = self.m_kuang_bg, 
			name_pos = self.m_name, 
		}, self._info.ftObj)
	elseif handleID == AuctionType.AuctionItem then
		self.m_itemNode:setVisible(true)
		local itemObj = self._info.itemObj
		if not itemObj then
			return
		end
		local itemNum = tonumber(itemObj.num)
		CCCommonUtilsForLua:createGoodsIcon(itemObj.itemId, self.m_picNode1, cc.size(94, 94))
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemObj.itemId))
		self.m_name:setString(toolInfo:call('getName'))
		self.m_numLabel1:setString(CC_CMDITOA(itemNum))
	end
end

function FTAuctionOwnRecordCell:changeStateBg( colorName, label )
	-- 改变状态的bg, 根据label的宽度改变宽度
	self.m_sprStateBg:setSpriteFrame(CCLoadSprite:call("loadResource", "ftAuct_title"..colorName..".png"))
	local width = label:getContentSize().width+30
	self.m_sprStateBg:setContentSize(cc.size(width, self.m_sprStateBg:getContentSize().height))
end

function FTAuctionOwnRecordCell:onClickRecord(  )
	-- 出价记录
	local view = Drequire('game.formationTrain.auction.FTAuctionPriceRecord'):create(self._info)
	PopupViewController:addPopupView(view)
end

function FTAuctionOwnRecordCell:onEnter(  )
	
end

function FTAuctionOwnRecordCell:onExit(  )
	
end

return FTAuctionOwnRecordCell