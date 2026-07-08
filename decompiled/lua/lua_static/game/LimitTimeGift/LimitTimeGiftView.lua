-- 限时礼包 - 主界面
local LimitTimeGiftView = class("LimitTimeGiftView", function()
    return PopupBaseView:create()
end)

local LimitTimeGiftController = require("game.LimitTimeGift.LimitTimeGiftController").getInstance()

local CELL_WIDTH  = 640
local CELL_HEIGHT = 952

local BiSlideLine = 0  -- 只有一行

function LimitTimeGiftView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "LimitTimeGift_face")
    utils.loadDynamicResourceByFoldName("LimitTimeGift_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")

    local view = LimitTimeGiftView.new()
    Drequire("game.LimitTimeGift.LimitTimeGiftView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function LimitTimeGiftView:onEnter()

    registerScriptObserver(self, self.onClose, "LimitTimeGiftView_onClose")
    registerScriptObserver(self, self.onReload, "LimitTimeGiftView_reload")
    registerTouchHandler(self)
    -- local touchLayer = cc.Layer:create()
    -- self:addChild(touchLayer)
    -- local function touchHandle( eventType, x, y )
    --     if eventType == "began" then
    --         return self:onTouchBegan(x, y)
    --     elseif eventType == "moved" then
    --     	-- return self:onTouchMoved(x, y)
    --     else
    --         self:onTouchEnded(x, y)
    --     end
    -- end
    -- touchLayer:registerScriptTouchHandler(touchHandle)
    -- touchLayer:setTouchEnabled(true)
    -- touchLayer:setSwallowsTouches(true)
end

function LimitTimeGiftView:onExit()
    unregisterScriptObserver(self, "LimitTimeGiftView_onClose")
    unregisterScriptObserver(self, "LimitTimeGiftView_reload")
end

function LimitTimeGiftView:onClose()
    PopupViewController:call("goBackPopupView")
end

-- Cell 倒计时结束 / 支付成功通知：重新加载数据
function LimitTimeGiftView:onReload()
    LimitTimeGiftController:check()
    self.m_dataList = LimitTimeGiftController:getGiftList()
    if not self.m_dataList or #self.m_dataList == 0 then
        self:onClose()
        return
    end
    self:refreshView()
end

function LimitTimeGiftView:initView()
    self.m_dataList = LimitTimeGiftController:getGiftList()
    self.m_curIndex = 0  -- BiSlideView 的当前 index（0-based）

    self:initBiSlideView()
    self.ui.m_bNode:setVisible(false)

    self:call("setModelLayerDisplay", false)

    performWithDelay(self, function()
        self.ui.m_bNode:setVisible(true)
        self:refreshView()
        self:call("setModelLayerDisplay", true)
    end, 0.01)

    return true
end

---------------------------------------------------------------------------
-- BiSlideViewDelegate 接口实现
---------------------------------------------------------------------------
function LimitTimeGiftView:viewSize()
    return self.ui.m_viewList:getContentSize()
end

function LimitTimeGiftView:numberOfLinesInBiSlideView()
    return 1
end

function LimitTimeGiftView:cellSizeOfBiSlideViewLine(line)
    return cc.size(CELL_WIDTH, CELL_HEIGHT)
end

function LimitTimeGiftView:cellCountOfLine(line)
    return #self.m_dataList
end

function LimitTimeGiftView:currentIndexOfLine(line)
    return self.m_curIndex
end

function LimitTimeGiftView:cellAtPosition(line, index)
    local cell = Drequire("game.LimitTimeGift.LimitTimeGiftCell"):create()
    if cell then
        cell:setData(self.m_dataList[index + 1], index + 1)
    end
    return cell
end

function LimitTimeGiftView:bgCellAtLine(line)
    return nil
end

function LimitTimeGiftView:changeToIndexOfLine(line, index)
    self.m_curIndex = index
    self:refreshBottomNode()
end

function LimitTimeGiftView:cellSingleTouched(line, index)
    -- 单击 cell 的处理
end

function LimitTimeGiftView:getSlideType()
    return "single"
end

function LimitTimeGiftView:getActiveCellScale()
    return 1
end

function LimitTimeGiftView:isTouchInside(node, touch)
    return isTouchInside(node, touch)
end

function LimitTimeGiftView:onSwallowTouch()
    -- 触摸结束后的吞触处理
end

---------------------------------------------------------------------------
-- BiSlideView 初始化与刷新
---------------------------------------------------------------------------
function LimitTimeGiftView:initBiSlideView()
    local viewSize = self.ui.m_viewList:getContentSize()
    self.m_slideView = Drequire("utils.BiSlideView"):create(self, viewSize)
    self.m_slideView:setPosition(0, 0)
    self.m_slideView:setBounceable(false)
    self.m_slideView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.ui.m_viewList:addChild(self.m_slideView)
end

function LimitTimeGiftView:refreshView()
    if self.m_slideView then
        self.m_slideView:reloadData()
    end
    self:refreshBottomNode()
end

function LimitTimeGiftView:refreshBottomNode()
    local idx = self.m_curIndex  -- 0-based
    local dataCnt = #self.m_dataList
    local lastIdx = dataCnt - 1  -- 最后一个的 0-based index

    if idx == 0 then
        -- 第一个：没有上一条
        self.ui.m_bottomNode1:setVisible(false)
        self.ui.m_bottomNode2:setVisible(true)
        self:setNodeData(2, self.m_dataList[1])
        if dataCnt >= 2 then
            self.ui.m_bottomNode3:setVisible(true)
            self:setNodeData(3, self.m_dataList[2])
        else
            self.ui.m_bottomNode3:setVisible(false)
        end
    elseif idx == lastIdx then
        -- 最后一个：没有下一条
        self.ui.m_bottomNode1:setVisible(true)
        self.ui.m_bottomNode2:setVisible(true)
        self.ui.m_bottomNode3:setVisible(false)
        self:setNodeData(1, self.m_dataList[idx])
        self:setNodeData(2, self.m_dataList[idx + 1])
    else
        -- 中间：三个都有
        self.ui.m_bottomNode1:setVisible(true)
        self.ui.m_bottomNode2:setVisible(true)
        self.ui.m_bottomNode3:setVisible(true)
        self:setNodeData(1, self.m_dataList[idx])
        self:setNodeData(2, self.m_dataList[idx + 1])
        self:setNodeData(3, self.m_dataList[idx + 2])
    end
end

function LimitTimeGiftView:setNodeData(index, data)
    local nodeName = "m_giftName" .. index
    local giftNameNode = self.ui[nodeName]
    if giftNameNode and data and data.name then
        giftNameNode:setString(getLang(data.name))
    end
    local spNodeName = "m_bottomSp" .. index
    local spNode = self.ui[spNodeName]
    
    if spNode and data and data.popup_image then
        local spName = data.popup_image.."_2.png"
        local spBG = CCLoadSprite:call("getSF", spName)
        if spBG then
            spNode:setSpriteFrame(spBG)
        end
    end
end

function LimitTimeGiftView:onClickClose()
    PopupViewController:call("goBackPopupView")
end

function LimitTimeGiftView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_bottomSp1, x, y) and self.ui.m_bottomNode1:isVisible() then
        return true
    end
    if isTouchInside(self.ui.m_bottomSp2, x, y) and self.ui.m_bottomNode2:isVisible() then
        return true
    end
    if isTouchInside(self.ui.m_bottomSp3, x, y) and self.ui.m_bottomNode3:isVisible() then
        return true
    end
    return false
end

function LimitTimeGiftView:onTouchEnded(x, y)
    local idx = self.m_curIndex
    if isTouchInside(self.ui.m_bottomSp1, x, y) and self.ui.m_bottomNode1:isVisible() then
        -- 点击上一条 → 切到前一个
        if idx > 0 then
            self.m_slideView:scrollToIndex(idx - 1)
        end
    elseif isTouchInside(self.ui.m_bottomSp3, x, y) and self.ui.m_bottomNode3:isVisible() then
        -- 点击下一条 → 切到下一个
        local lastIdx = #self.m_dataList - 1
        if idx < lastIdx then
            self.m_slideView:scrollToIndex(idx + 1)
        end
    elseif isTouchInside(self.ui.m_bottomSp2, x, y) and self.ui.m_bottomNode2:isVisible() then
        -- 点击当前条 → 无需切换
    end
end

return LimitTimeGiftView
