--@author: mm
--@date: 2017-01-05

--pre decl
-- local math = math
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local WorldResourceType = WorldResourceType
-- local tonumber = tonumber
-- local pairs = pairs
-- local ipairs = ipairs
-- local table = table
-- local PopupViewController = PopupViewController
-- local tostring = tostring

local WorldMineListCell = Drequire("game.city.WorldMineListCell")

--class
local WorldMineListView = class("WorldMineListView",
    function()
        return PopupBaseView:create()
    end
)

--fields
WorldMineListView.m_data = nil --dictTable
WorldMineListView.m_dataCount = 0
WorldMineListView.m_titleLabel = nil
WorldMineListView.m_desLabel = nil
WorldMineListView.m_beganPoint = cc.p(0, 0)
WorldMineListView.m_tabView = nil --tableview

--functions
function WorldMineListView:create() --view|void
    local view = WorldMineListView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function WorldMineListView:initView(dictTable)
    if self:init(true) == false then
        Dprint("WorldMineListView init error")
        return false
    end

    self:setIsHDPanel(true)

    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineListView_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineListView loadccb error")
        return false
    else
        Dprint("WorldMineListView loadccb done")
    end

    if m_bIsPad then
        nodeccb:setScale(2.0)
    end
    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    -- --设置全屏触控。
    -- local screenSize = cc.Director:getInstance():getIFWinSize()
    -- self.m_touchNode:setContentSize(screenSize)

    self.m_tabView = cc.TableView:create(self.m_listNode:getContentSize())
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_listNode:addChild(self.m_tabView)
    
    -- local ndSize = self.m_listNode:getContentSize()
    -- Dprint("m_listNode size=", ndSize.width, ndSize.height)
    -- local x, y = self.m_tabView:getPosition()
    -- Dprint("m_tabView x,y=", x, y)

    registerNodeEventHandler(self)
    registerTableViewHandler(self, self.m_tabView)
    registerTouchHandler(self)
end

function WorldMineListView:onEnter()
    self:setTouchEnabled(true)
    local WorldMineListCommand = Drequire("game.command.WorldMineListCommand")
    local function laFunc(dictTable)
        self:refreshView(dictTable)
    end
    local cmd = WorldMineListCommand:create(laFunc)
    cmd:send()
end

function WorldMineListView:onExit()
    self:setTouchEnabled(false)
end

function WorldMineListView:refreshView(dictTable)
    -- dump(dictTable)
    self.m_data = dictTable
    self.m_dataCount = table.nums(self.m_data.infolist)
    Dprint("WorldMineListView.dataCount=", self.m_dataCount)
    self:updateInfo()
    self.m_tabView:reloadData()
end

function WorldMineListView:scrollViewDidScroll(view)
    local mindy = self.m_tabView:minContainerOffset().y - 10 --MAYBE DONE: 留意，如果有问题，可能是因为这个可能没有。
    local dy = self.m_tabView:getContentOffset().y;
    if ( dy < mindy) then
        self.m_tabView:setContentOffset(cc.p(0, mindy))
    end
end

function WorldMineListView:cellSizeForTable(tab,idx)
    return 540, 92 
end

function WorldMineListView:tableCellAtIndex(tab, idx)
    if (idx >= self.m_dataCount) then
        return nil
    end
-- //    auto &items = ToolController::getInstance()->m_toolMerchantInfos;
    local cell = tab:dequeueCell() --MerchantTabelCell
    if (cell) then
        Dprint("WorldMineListView:tableCellAtIndex(tab, idx)， refresh", idx)
        cell:refreshView(idx, self.m_data.infolist[idx + 1])
    else
        Dprint("WorldMineListView:tableCellAtIndex(tab, idx)， create", idx)
        cell = WorldMineListCell:create(idx, self.m_data.infolist[idx + 1])
    end
    return cell
end

function WorldMineListView:numberOfCellsInTableView(tab)
    return self.m_dataCount
end

function WorldMineListView:onTouchBegan(x, y)
    Dprint("WorldMineListView:onTouchBegan! x/y=", x, y)
    if (self.m_touchNode1 and isTouchInside(self.m_touchNode1, x, y)) then
        Dprint("WorldMineListView:onTouchBegan hit touch node!")
        self.m_beganPoint = cc.p(x, y)
        return true
    elseif self.m_touchNode1 and isTouchInside(self.m_touchNode1, x, y) == false then
        self:closeSelf()
        return false
    end
    return false
end

function WorldMineListView:onTouchEnded(x, y)
    Dprint("WorldMineListView:onTouchEnded!")
    if (math.abs(y - self.m_beganPoint.y) >= 20 or math.abs(x - self.m_beganPoint.x) >= 20) then
        return
    end
end

--void|void
function WorldMineListView:updateInfo()
    --{infolist[{stage,worldid,type,owner}]}
    --stage:0-不显示，1-准备中，2-争夺中，3-争夺已结束，4-采集中
    --1/2/3属于争夺阶段，4属于采集阶段。
    if table_is_empty(self.m_data.infolist) then
        return
    end
    local randomStage = tonumber(table.firstvalue(self.m_data.infolist).stage)
    MyPrint("WorldMineListView:updateInfo() randomStage=", randomStage)

    if randomStage == 1 or randomStage == 2 or randomStage == 3 then --争夺中
        self.m_titleLabel:setString(_lang("165169")) --争夺阶段
        self.m_desLabel:setString(_lang("165171")) --您只能前往***
    elseif randomStage == 4 then --采集中
        self.m_titleLabel:setString(_lang("165170")) --采集阶段
        self.m_desLabel:setString(_lang("165172")) --您只能前往***
    end
end

return WorldMineListView



