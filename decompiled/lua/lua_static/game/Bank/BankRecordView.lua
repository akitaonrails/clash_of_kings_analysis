--@author:mm
--@date:2017.02.07

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local math = math
local isTouchInside = isTouchInside
local CC_CMDITOA = CC_CMDITOA 
local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local PopupViewController = PopupViewController
local CCLoadSprite = CCLoadSprite
local pairs = pairs
local ipairs = ipairs
local table = table
local tonumber = tonumber
local tostring = tostring
local isTouchTriggered = isTouchTriggered

local BankRecordCell = Drequire("game.Bank.BankRecordCell")

--class
local BankRecordView = class("BankRecordView",
    function()
        return PopupBaseView:create()
    end
)

--fields
BankRecordView.m_labelTitle = nil --label
BankRecordView.m_labelNotice = nil --label
BankRecordView.m_btnIncome = nil --label
BankRecordView.m_btnSaveDraw = nil --label
BankRecordView.m_clickArea = nil --node
BankRecordView.m_listNode = nil --node
BankRecordView.m_incomeData = nil --arrayT
BankRecordView.m_savedrawData = nil --arrayT
BankRecordView.m_type = 0 --当前记录的类型。1=收益，2=存取
BankRecordView.m_isClickClose = false --本次点击是否准备关闭界面。

--functions
function BankRecordView:create()
    local ret = BankRecordView.new()
    if (ret and ret:initView()) then
        --
    else
        ret = nil
    end
    return ret
end

function BankRecordView:initView()
    if self:init(true, 7) == false then
        Dprint("BankRecordView init error")
        return false
    end

    self:setIsHDPanel(true)

    --读取ccbi
    if CCBLoadFile("ccbi/BankRecordView_Lua.ccbi", self) == nil then
        return false
    end

    if CCCommonUtils:isIosAndroidPad() then
        self:setScale(2.0)
    end

    self.m_labelTitle:setString(_lang("149208"))
    self.m_labelNotice:setString(_lang("149259"))

    CCCommonUtils:setButtonTitle(self.m_btnIncome, _lang("149223"))
    CCCommonUtils:setButtonTitle(self.m_btnSaveDraw, _lang("149224"))
    self.m_btnIncome:setTitleColorForState(cc.c3b(255, 238, 146), cc.CONTROL_STATE_DISABLED)
    self.m_btnSaveDraw:setTitleColorForState(cc.c3b(255, 238, 146), cc.CONTROL_STATE_DISABLED)

    --滑动面板。
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    -- scrollView:setPosition(cc.p(50, 130))
    self.m_listNode:addChild(scrollView)
    self.m_scrollView = scrollView

    -- self.m_tabView = cc.TableView:create(self.m_listNode:getContentSize())
    -- self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    -- self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_listNode:addChild(self.m_tabView)

    -- registerTableViewHandler(self, self.m_tabView)
    registerTouchHandler(self)
    registerNodeEventHandler(self)

    return true
end

function BankRecordView:refreshView(dictT)
    Dprint("BankRecordView:refreshView")
    self.m_incomeData = dictT["incomes"]
    self.m_savedrawData = dictT["charges"]

    self:switchPage(1)
end

function BankRecordView:onEnter()
    Dprint("BankRecordView:onEnter")
    -- self:setTitleName(_lang("171014"))
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)

    local function laFunc(dictT)
        self:refreshView(dictT)
    end
    local cmd = BalanceHistoryCmd:create(laFunc)
    cmd:send()
    -- PopupBaseView:onEnter()
end

function BankRecordView:onExit()
    Dprint("BankRecordView:onExit")
    self:setTouchEnabled(false)
    -- PopupBaseView:onExit()
end

function BankRecordView:onTouchBegan(x, y)
    Dprint("BankRecordView:onTouchBegan(x, y) =", x, y)
    if ( not isTouchInside(self.m_clickArea, x, y) ) then
        self.m_isClickClose = true
    else
        self.m_isClickClose = false
    end
    return true
end

function BankRecordView:onTouchEnded(x, y)
    Dprint("BankRecordView:onTouchEnded(x, y) =", x, y)
    if ( not isTouchInside(self.m_clickArea, x, y) and self.m_isClickClose) then
        self:closeSelf()
        self.m_isClickClose = false
    end
end

function BankRecordView:scrollViewDidScroll(view)
    local mindy = self.m_tabView:minContainerOffset().y - 20 --TODO: 留意，如果有问题，可能是因为这个可能没有。
    local dy = self.m_tabView:getContentOffset().y;
    if ( dy < mindy) then
        self.m_tabView:setContentOffset(cc.p(0, mindy))
    end
end

function BankRecordView:cellSizeForTable(table)
    Dprint("BankRecordView:cellSizeForTable, type=", self.m_type)
    if (1 == self.m_type) then
        return 530, 40
    else
        return 530, 70
    end
end

function BankRecordView:tableCellAtIndex(table, idx) -- cell|
    Dprint("BankRecordView:tableCellAtIndex")
    if self.m_data == nil then
        return nil
    end

    local count = #self.m_data
    Dprint("BankRecordView:tableCellAtIndex count=", count, ", type=", self.m_type, ", idx=", idx)
    if (idx >= count) then
        return nil
    end
    
    local cell = table:dequeueCell() --BankRecordCell
    if (idx < count) then
        local info = self.m_data[idx + 1]
        if (cell) then
            Dprint("BankRecordView:tableCellAtIndex refreshView idx=", idx)
            cell:refreshView(type, info)
        else
            Dprint("BankRecordView:tableCellAtIndex create idx=", idx)
            cell = BankRecordCell:create(type, info)
        end
    end
    return cell
end

function BankRecordView:numberOfCellsInTableView(table)
    Dprint("BankRecordView:numberOfCellsInTableView")
    if self.m_data == nil then
        return 0
    else
        return #self.m_data
    end
end

function BankRecordView:switchPage(type)
    self.m_type = type
    if 1 == self.m_type then
        self.m_data = self.m_incomeData
        self.m_btnIncome:setEnabled(false)
        self.m_btnSaveDraw:setEnabled(true)
    else
        self.m_data = self.m_savedrawData
        self.m_btnIncome:setEnabled(true)
        self.m_btnSaveDraw:setEnabled(false)
    end
    Dprint("BankRecordView:switchPage type=", self.m_type)

    self.m_scrollView:getContainer():removeAllChildren()

    local page = cc.Node:create()

    local count = #self.m_data
    local cellHeight = 1 == self.m_type and 42 or 65
    for i = count, 1, -1 do
        cell = BankRecordCell:create(type, self.m_data[i])
        page:addChild(cell)
        cell:setPositionY( (count - i) * cellHeight )
    end
    self.m_scrollView:addChild(page)
    self.m_scrollView:setContentSize(cc.size(self.m_listNode:getContentSize().width, cellHeight * count))
    self.m_scrollView:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - cellHeight * count))

    --无记录显示提示文本
    Dprint("BankRecordView:switchPage count=", count)
    self.m_labelNotice:setVisible(count <= 0)

    -- page:setPositionY(self.m_scrollView:getContentSize().height - count * cellHeight)

    -- self.m_tabView:reloadData()
end

function BankRecordView:onIncomeClick(pSender, event)
    Dprint("onRecordClick")
    self:switchPage(1)
end

function BankRecordView:onSaveDrawClick(pSender, event)
    Dprint("onSaveClick")
    self:switchPage(2)
end

return BankRecordView



