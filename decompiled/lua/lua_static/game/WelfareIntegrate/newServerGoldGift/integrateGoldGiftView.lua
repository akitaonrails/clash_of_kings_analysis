--新服金币礼包 fhb 20190926

local integrateGoldGiftLayer = Drequire("game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftLayer")
local integrateGoldGiftView = class("integrateGoldGiftView", function() return cc.Layer:create() end)
integrateGoldGiftView.__index =  integrateGoldGiftView

local GoldGiftController = require("game.WelfareIntegrate.newServerGoldGift.GoldGiftController").getInstance()

function integrateGoldGiftView:create(viewSize)
    local view = integrateGoldGiftView.new()
    Drequire("game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function integrateGoldGiftView:initView(viewSize)
    self.m_data = GoldGiftController:getGiftInfo()
    if table.isNilOrEmpty(self.m_data) then 
        return 
    end
    --self.m_recordCount = 1
    self.m_recordCount = #self.m_data
    self.m_viewSize = viewSize

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_layerBaseNode:setContentSize(viewSize)
        self.ui.m_btnNode:setPositionY(self.ui.m_btnNode:getPositionY() - 125)
    end

    self:addDownScrollToNode(viewSize)
    self:addChangePointTag()
    self:initBtnEvent()
    return true
end

function integrateGoldGiftView:refreshUI()
    self.m_data = GoldGiftController:getGiftInfo()
    if self.m_tableViewList then
        self:refreshTableView()
    end
end

function integrateGoldGiftView:addDownScrollToNode(viewSize)
    local listViewSize = viewSize
    cclog("listViewSize = %s, %s",listViewSize.width,listViewSize.height)
    if self.m_tableViewList then
        self.m_tableViewList:removeFromParent()
        self.m_tableViewList = nil
    end

    -- local data = self.m_data
    local function createFunc(index)
        local cell = integrateGoldGiftLayer.new()
        cell:create({
            params = self.m_data[index + 1],
            index = index+1,
            viewSize = listViewSize,
            })
        return cell
    end
    local function refreshFunc(cell, index)
        cell:refresh({
            params = self.m_data[index + 1],
            index = index+1,
            viewSize = listViewSize,
            })
    end
    local function cellMoveEvent(cell, index)
        self.curMoveIndex = index
        self.m_curCell = cell
        self.touchMoveBtnIndex = nil
        self:addChangePointTag()
    end

    self.m_isFirst = true
    
    self.m_tableViewList = Drequire("game.utility.TableViewCircle").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = self.m_recordCount,
        cellSize    = listViewSize,
    })

    if self.m_tableViewList then
        self.m_tableViewList:moveNextCell(0, true)
        self.m_isFirst = false

        self.curMoveIndex = 0
        self.m_curCell = self.m_tableViewList:cellAtIndex(0)
    end
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(self.m_tableViewList)
end

function integrateGoldGiftView:refreshTableView()
    local m_curIndex = self.curMoveIndex
    self.m_tableViewList:reloadData()
    self.m_tableViewList:moveNextCell(m_curIndex, true)
end

function integrateGoldGiftView:initBtnEvent(  )
    if self.m_recordCount <= 1 then
        self.ui.m_btnNode:setVisible(false)
        return
    end

    self.ui.m_btnLeft:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(0)
    end, CCControlEventTouchUpInside)

    self.ui.m_btnRight:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(1)
    end, CCControlEventTouchUpInside)
end

function integrateGoldGiftView:touchMoveCell( side )
    if self.touchMoveBtnIndex == nil then
        if self.m_tableViewList then
            local index  =  self.curMoveIndex - 1 + side * 2
            self.m_tableViewList:moveNextCell(index)
            -- MyPrint("integrateGoldGiftView:touchMoveCell index ",index)
            self.touchMoveBtnIndex = true 
        end
    end
end

function integrateGoldGiftView:addChangePointTag()
    if self.m_recordCount <= 1 then
        return
    end

    self.ui.m_pointNode:removeAllChildren()
    local leftBeginPos = -50
    if self.m_recordCount%2 == 0 then 
        leftBeginPos = -25 
    end
    for i=1,self.m_recordCount do
        local pointBg = CCLoadSprite:createSprite("icon_yebiao.png")
        self.ui.m_pointNode:addChild(pointBg)
        pointBg:setTag(i)
        pointBg:setPositionX(leftBeginPos + (i - 1) * 50)
    end
    local pointSpr = CCLoadSprite:createSprite("icon_yebiao2.png")
    self.ui.m_pointNode:addChild(pointSpr)
    --cclog("integrateGoldGiftView:addChangePointTag self.curMoveIndex=%s",self.curMoveIndex)
    pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(self.curMoveIndex+1):getPositionX())
end

function integrateGoldGiftView:onEnter()
    registerScriptObserver(self, self.refreshUI, "NewServer_Gold_Gift_refresh")
end

function integrateGoldGiftView:onExit()
    unregisterScriptObserver(self, "NewServer_Gold_Gift_refresh")
end

return integrateGoldGiftView