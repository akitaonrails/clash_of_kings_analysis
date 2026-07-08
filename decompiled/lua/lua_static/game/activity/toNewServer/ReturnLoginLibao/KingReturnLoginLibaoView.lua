
local KingReturnLoginLibaoView = class("KingReturnLoginLibaoView", cc.Layer)

--itemCell
local itemCell = class("itemCell", function()
    return CCTableViewCell:new()
end)
local itemMonthCellSize = cc.size(640, 252)
-- local itemExchangeCellSize = cc.size(640, 570)
local itemExchangeCellSize = cc.size(640, 1080)
function itemCell:create(param)
    self:refresh(param)
    return self
end

function itemCell:refresh(param)
    if self.cell then
        self.cell:removeFromParent()
        self.cell = nil
    end
    self.itemData = param.itemData
    self.itemType = self.itemData.type
    if self.itemData.eType == 1 then       -- 月卡
        local cell = Drequire("game.WelfareIntegrate.monthCard.integrateMonthCardCell").create(self.itemData.idx)
        cell:refresh(self.itemData.monthCardData, self.itemData.idx)
        self:addChild(cell)
        self.cell = cell
        self:setContentSize(itemMonthCellSize)
    else
        local view = Drequire("game.LiBao.LibaoCommonView")
        local cell = view.new():create({
            viewSize = itemExchangeCellSize,
            showType = 2,
            itemData = self.itemData.exchangeData
        })
        self:addChild(cell)
        self.cell = cell
        self:setContentSize(itemExchangeCellSize)
        -- self.cell:refresh(param)
    end
end


function KingReturnLoginLibaoView:create (viewSize, ctrl)
    local view = KingReturnLoginLibaoView.new(ctrl)
    view:setContentSize(viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnLoginLibaoView:ctor (ctrl)
    MyPrint('KingReturnLoginLibaoView:ctor')
    self.ctl = ctrl
end

function KingReturnLoginLibaoView:initView(viewSize)
    local baseNode = cc.Node:create()
    self:addChild(baseNode)
    baseNode:setContentSize(viewSize)
    self.m_listNode = baseNode
    registerNodeEventHandler(self)

    self:getLiBaoData()
    self:setLibaoView()
    return true
end

function KingReturnLoginLibaoView:getLiBaoData()
    local monthGroupList = MonthCardController.getInstance():getKingReturnCardType()
    local monthCardList = MonthCardController.getInstance():getGroupMonthCardListByGroup(monthGroupList)
    
    local list = {}
    for _, data in pairs(monthCardList) do
        local index = #list + 1
        list[index] = {
            eType = 1,      -- 1为月卡，2为礼包
            monthCardData = data,
            idx = index
        }
    end

    local itemShowType = 239
    -- itemShowType = 100
    local tbl_item = LiBaoController.getInstance():getCurLiBaoMapInLua(itemShowType)
    for _, data in pairs(tbl_item) do
        -- dump(data, "KingReturnLoginLibaoView:getLiBaoData tbl_item is: ")
        list[#list + 1] = {
            eType = 2,      -- 1为月卡，2为礼包
            exchangeData = data,
            idx = index
        }
    end

    -- dump(list, "KingReturnLoginLibaoView:getLiBaoData list is: ")
    self.allExchangeList = list
end

function KingReturnLoginLibaoView:setLibaoView()
    if self.m_exchagneList then
        local offset = self.m_exchagneList:getContentOffset()
        self.m_exchagneList:resetListByNumChange(#self.allExchangeList)
        if self.m_listNum == #self.allExchangeList then
            self.m_exchagneList:setContentOffset(offset)
        end
    else
        local listViewSize = self.m_listNode:getContentSize()
        local function createFunc(index)
            return itemCell.new():create({
                itemData = self.allExchangeList[index + 1]
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.allExchangeList[index+1]
                })
        end

        local function cellSizeFunc(view, index)
            local data = self.allExchangeList[index + 1]
            if data.eType == 1 then
                return itemMonthCellSize
            else
                return itemExchangeCellSize
            end
        end

        local function touchFunc(cell)
            local data = cell.itemData
            if data.eType == 1 then
                if cell.cell then
                    cell.cell:showRewardInfo()
                end
            else
                local path = "game.LiBao.LuaGoldExchangeMoreListView"
                package.loaded[path] = nil
                local moreView = require(path):create(data.exchangeData, false)
                PopupViewController:addPopupView(moreView)
            end
        end

        self.m_exchagneList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.allExchangeList,
            cellSize    = itemMonthCellSize,
            cellSizeFunc = cellSizeFunc,
            touchFunc   = touchFunc,
        })

        self.m_listNode:addChild(self.m_exchagneList)
    end

    -- local contentSize = self.m_exchagneList:getContentSize()
    -- local viewSize = self.m_exchagneList:getViewSize()
    -- if viewSize.height >= contentSize.height then
    --     self.m_exchagneList:setTouchEnabled(false)
    -- else
    --     self.m_exchagneList:setTouchEnabled(true)
    -- end
    self.m_listNum = #self.allExchangeList
end

function KingReturnLoginLibaoView:onEnter ()
    dump("KingReturnLoginLibaoView:onEnter !!!!!!!!!!!!")
    registerScriptObserver(self, self.refreshMonthView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshMonthView, GOLDEXCHANGE_SHOW_COMMAND)
    registerScriptObserver(self, self.refreshExchangeView, "GoldExchange.Change.end")
end

function KingReturnLoginLibaoView:onExit ()
    dump("KingReturnLoginLibaoView:onExit !!!!!!!!!!!!")
    unregisterScriptObserver(self, 'GoldExchange.Change.end')
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
end

function KingReturnLoginLibaoView:refreshExchangeView ()
    dump("KingReturnLoginLibaoView:refreshExchangeView !!!!!!!!!!1")
    self:getLiBaoData()
    self:setLibaoView()
end

function KingReturnLoginLibaoView:refreshMonthView()
    dump("KingReturnLoginLibaoView:refreshMonthView !!!!!!!!!!1")
    self:getLiBaoData()
    self:setLibaoView()
    self:pushUpdateTipCountMsg()
end

function KingReturnLoginLibaoView:pushUpdateTipCountMsg( )
    dump("KingReturnLoginLibaoView:pushUpdateTipCountMsg !!!!!!!!!!1")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateMonthCard"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

return KingReturnLoginLibaoView

