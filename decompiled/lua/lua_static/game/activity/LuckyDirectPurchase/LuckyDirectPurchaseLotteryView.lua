-- @Author:fenghaibin 
-- @Date: 2020-04-27
-- @Description: 幸运直购 抽奖页面
local LuckyDirectPurchaseLotteryView = class("LuckyDirectPurchaseLotteryView", function()
    return cc.Layer:create() 
end)

function LuckyDirectPurchaseLotteryView:create(viewSize)
	local view = LuckyDirectPurchaseLotteryView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyDirectPurchaseLotteryView.ccbi",0,viewSize,true,
        {"onClickRewardRate","onLotteryOneBtn","onLotteryTenBtn"})
    view.ctl = require("game.activity.LuckyDirectPurchase.LuckyDirectPurchaseController").getInstance()
	if view:initView() then 
    	return view 
    end
end

function LuckyDirectPurchaseLotteryView:onEnter()
    registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
    self.ctl.m_rwdRefreshEvent:add(self.refreshView,self)
end

function LuckyDirectPurchaseLotteryView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    self.ctl.m_rwdRefreshEvent:remove(self.refreshView,self)
end

function LuckyDirectPurchaseLotteryView:onCleanup()
	self.ctl.m_lotteryEvent:remove(self.onLotteryResp,self)
end

function LuckyDirectPurchaseLotteryView:initView()
    self.m_data = self.ctl.m_curData.goodsArray
    self.luckyNum = self.ctl.m_curData.luckyNum
    self.maxLuckyNum = self.ctl.m_curData.maxLuckyNum
    self.lotteryCost = self.ctl.m_curData.lotteryCost

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_lotteryOneBtn, getLang("9461392", 1))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_lotteryTenBtn, getLang("9461392", 10))
    if table.isNilOrEmpty( self.m_data ) then
        self.ui.m_lotteryOneBtn:setEnable(false)
        self.ui.m_lotteryTenBtn:setEnable(false)
    else
        self:initTableView()
        self:prepareData()
    end
    self.ctl.m_lotteryEvent:add(self.onLotteryResp,self)
    self:refreshView()
    return true
end

function LuckyDirectPurchaseLotteryView:refreshView()
    local info = ToolController:call("getToolInfoForLua",  tonumber(self.ctl:getCurTicketId()))
    self.ticketNum = info and info:call("getCNT") or 0
    self.ui.m_partiTxt:setString(getLang("9461388", self.ticketNum))
    self.ui.m_ticketNumTxt:setString(getLang("9461395", self.lotteryCost))    --9461395=每次消耗{0}张幸运礼券
    if self.luckyNum and self.maxLuckyNum then
        local num = tonumber(self.maxLuckyNum) - tonumber(self.luckyNum)
        -- local firstItem_cp = utils.getExtendClass( 'itemComponent' ):create(nil, self.m_data[1].goodsType,self.m_data[1].goodsId)
        -- self.ui.m_leftLotteryNum:setString(getLang("9461389", num, firstItem_cp:getName()))
        self.ui.m_leftLotteryNum:setString(getLang("9461389", num))
        self.ui.m_bigRwdGoods:setString(self.ctl.bigRwdName)
    end
end

function LuckyDirectPurchaseLotteryView:onLotteryResp(tbl)
    local la = tbl and tbl.lotteryResultArray
    self.luckyNum = tbl and tbl.luckyNum
	if table.isNilOrEmpty( la ) then
		return
	end

	local find_arr = {}
	for _,v in ipairs(la) do
		local itemId = v.itemId
		local findInfo = table.find(self.m_data,function ( cur )
			return cur.goodsId == itemId
		end)
		if findInfo then
			table.insert(find_arr,{v, findInfo})
		end
	end

	if not table.isNilOrEmpty( find_arr ) then
		local itemArray = {}
		for _,v in ipairs(find_arr) do
			local find_item = table.find(itemArray,function ( cur )
				return cur.value.itemId == v[2].goodsId
			end)
            if find_item then
                local addNum = v[1].addNum and tonumber( v[1].addNum) or 1 
				find_item.value.rewardAdd = tostring( (tonumber( find_item.value.rewardAdd) or 0) + addNum)
			else
				local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,v[2].goodsType)
				table.insert(itemArray,{
					type = item_cp:getRewardType(),
					value = {itemId=v[2].goodsId,rewardAdd= v[1].addNum and v[1].addNum or "1"}}
				)
			end
		end
        createTableFlyReward(itemArray)
        self:refreshView()
	end
end

function LuckyDirectPurchaseLotteryView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)
end

function LuckyDirectPurchaseLotteryView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.LuckyDirectPurchase.LuckyDirectPurchaseCell"):create() 
    end

    local goodsTbl = {}
    local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, self.m_data[luaIdx].goodsType,self.m_data[luaIdx].goodsId)
    goodsTbl.type = item_cp:getRewardType()
    goodsTbl.value = {}
    goodsTbl.value.id = self.m_data[luaIdx].goodsId
    goodsTbl.value.num = self.m_data[luaIdx].goodsNum or "1"
    local isShine = self.m_data[luaIdx].shine
    if isShine and isShine == "1" then
    	goodsTbl.isBling = true
    end

    local newTbl = LibaoCommonFunc.changeRewardToTbl(goodsTbl)
    cell:refreshCell(newTbl)
    return cell
end

function LuckyDirectPurchaseLotteryView:numberOfCellsInTableView()
    return math.ceil(#self.m_data / 4)
end

function LuckyDirectPurchaseLotteryView:numberOfGridsInCell()
    return 4
end

function LuckyDirectPurchaseLotteryView:gridSizeForTable()
    return 140, 140
end

function LuckyDirectPurchaseLotteryView:prepareData( )
    self.rwdData = {}
    if not table.isNilOrEmpty(self.m_data) then
        local total = 0
        for i,v in ipairs(self.m_data) do
            total = total + tonumber(v.power)
        end        
        for i,v in ipairs(self.m_data) do
            local rwdItm = {}
            local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, v.goodsType, v.goodsId)
            rwdItm.type = item_cp:getRewardType()
            rwdItm.value = {}
            rwdItm.value.rate = string.format("%.2f",tonumber(v.power) / total * 100)
            rwdItm.value.itemId = v.goodsId
            rwdItm.value.num = v.goodsNum
            table.insert(self.rwdData, rwdItm)
        end
    end
end

function LuckyDirectPurchaseLotteryView:onClickRewardRate()
    if not table.isNilOrEmpty(self.rwdData) then
        local view = Drequire("game.CommonPopup.RewardListRateView"):create(self.rwdData)
        PopupViewController:addPopupView(view)
    end
end

function LuckyDirectPurchaseLotteryView:onLotteryOneBtn(pSender )
	if utils.delayClickBtn( pSender, 0.5 ) then
		return
    end
    local costNum = tonumber(self.lotteryCost)
    if self.ticketNum and self.ticketNum < costNum then
        LuaController:flyHint("", "", getLang("9461396"))
    else
        self.ctl:requestLoterry(1)
    end
end

function LuckyDirectPurchaseLotteryView:onLotteryTenBtn(pSender )
	if utils.delayClickBtn( pSender, 0.5 ) then
		return
    end
    local totalCost = tonumber(self.lotteryCost) * 10
    if self.ticketNum and self.ticketNum < totalCost then
        LuaController:flyHint("", "", getLang("9461396"))
    else
        self.ctl:requestLoterry(10)
    end
end

return LuckyDirectPurchaseLotteryView