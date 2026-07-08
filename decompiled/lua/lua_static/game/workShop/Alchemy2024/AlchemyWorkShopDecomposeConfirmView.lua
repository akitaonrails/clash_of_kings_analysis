-- 分解确认
local AlchemyWorkShopDecomposeConfirmView = class("AlchemyWorkShopDecomposeConfirmView", function()
    return PopupBaseView:create()
end)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()
local NUM_CELLS = 5
local CELL_WIDTH = 101
local CELL_HEIGHT = 101

function AlchemyWorkShopDecomposeConfirmView:create(data, okCallBack)
    local view = AlchemyWorkShopDecomposeConfirmView.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopDecomposeConfirmView_ui"):create(view, 0)
	if view:initView(data, okCallBack) == false then
		return nil
	end
  	return view
end

function AlchemyWorkShopDecomposeConfirmView:initView(data, okCallBack)
    self.data = data
    self.okCallBack = okCallBack
    
    local titleStr = data.title or getLang("107527")
    self.ui.m_title:setString(titleStr)
    if data.descStr then
        AwsCtl:setLogDesc(self.ui.m_infoList, data.descStr, 20, cc.c3b(89,89,89))
    end
    if data.subTitleStr1 then
        self.ui.m_subTitle1:setString(data.subTitleStr1)
    end
    if data.subTitleStr2 then
        self.ui.m_subTitle2:setString(data.subTitleStr2)
    end

    self.showData = data.showData or {}
    self:initTableView()
    AwsCtl:addAlchemyItemNode(self.ui.m_listNode2, data.decomposeGets, 0, 0)

    registerTouchHandler(self)
end

function AlchemyWorkShopDecomposeConfirmView:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode1:removeAllChildren()
    local size = self.ui.m_listNode1:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode1:addChild(self.m_tableView)

    self.m_tableView:reloadData()
end

function AlchemyWorkShopDecomposeConfirmView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.showData) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.showData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell"):create() 
    end
    local params = self.showData[luaIdx]
    cell:refreshCell(params, idx)
    cell:setScale(0.8)
    return cell
end


function AlchemyWorkShopDecomposeConfirmView:numberOfGridsInCell()
    return NUM_CELLS
end

function AlchemyWorkShopDecomposeConfirmView:gridSizeForTable(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

function AlchemyWorkShopDecomposeConfirmView:numberOfCellsInTableView()
    return (self.showData and #self.showData ~= 0) and math.ceil(#self.showData / NUM_CELLS) or 1
end

function AlchemyWorkShopDecomposeConfirmView:onOkBtnClick()
    self:call("closeSelf")
    if self.okCallBack then 
        self.okCallBack()
    end
end

function AlchemyWorkShopDecomposeConfirmView:onCloseButtonClick()
    self:call("closeSelf")
end

function AlchemyWorkShopDecomposeConfirmView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function AlchemyWorkShopDecomposeConfirmView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

return AlchemyWorkShopDecomposeConfirmView