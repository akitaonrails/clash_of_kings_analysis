--[[********************************************************************************************
 ***                                   BiSlideView - 双向滑动视图                                  ***
 ***                                   翻译自 C++ BiSlideView                                     ***
 ***********************************************************************************************
 *                                                                                             *
 *  类结构:                                                                                      *
 *    BiSlideCell       - cell 基类 (Node)                                                        *
 *    BiSlideBgCell     - 背景 cell 基类 (Node)                                                   *
 *    HSlideView       - 水平滑动行                                                              *
 *    BiSlideView       - 双向滑动容器（垂直 ScrollView + 水平 HSlideView）                           *
 *                                                                                             *
 *  用法:                                                                                        *
 *    让你的 View 实现 BiSlideViewDelegate 接口方法，然后:                                             *
 *      local sv = BiSlideView:create(delegate, viewSize)                                        *
 *      sv:reloadData()                                                                         *
 *                                                                                             *
 *- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local HSLIDE_PRECISION         = 10.0
local HSLIDE_DECELERATE_RATE   = 0.7
local HSLIDE_HOMING_TIME       = 0.1
local HSLIDE_SMALLSLIP_PERCENT = 0.1
local HSLIDE_SENSIBILITY       = 0.5
local function _pLen(p) return math.sqrt(p.x * p.x + p.y * p.y) end
local SLIDE_DRAGGING_SENSIBILITY = 3.0
local ACTION_TAG_SCROLL        = 2333

---------------------------------------------------------------------------
-- BiSlideCell
---------------------------------------------------------------------------
local BiSlideCell = class("BiSlideCell", function()
    return cc.Node:create()
end)

---------------------------------------------------------------------------
-- BiSlideBgCell
---------------------------------------------------------------------------
local BiSlideBgCell = class("BiSlideBgCell", function()
    return cc.Node:create()
end)

---------------------------------------------------------------------------
-- HSlideView - 水平滑动行
---------------------------------------------------------------------------
local HSlideView = class("HSlideView", function()
    return cc.Node:create()
end)

function HSlideView:create(delegate, line)
    local ret = HSlideView.new()
    if ret:init(delegate, line) then
        return ret
    end
    return nil
end

function HSlideView:init(delegate, line)
    if not delegate or line < 0 then
        return false
    end

    self.m_delegate = delegate
    self.m_line     = line

    local cellSize = delegate:cellSizeOfBiSlideViewLine(line)
    local viewSize = delegate:viewSize()
    self:setContentSize(cc.size(viewSize.width, cellSize.height))

    local node = cc.Node:create()
    node:setPosition(viewSize.width * 0.5, cellSize.height * 0.5)
    self:addChild(node)

    self.m_container = cc.Node:create()
    local cellCnt = delegate:cellCountOfLine(line)
    for i = 0, cellCnt - 1 do
        local cell = delegate:cellAtPosition(line, i)
        if cell then
            cell:setTag(i)
            cell:setPosition(i * cellSize.width, 0)
            self.m_container:addChild(cell)
        end
    end
    node:addChild(self.m_container)

    self.m_hasCheckDirect = false
    self.m_isDragging     = false

    self.m_index = delegate:currentIndexOfLine(line)
    self:_setContainerOffset(self:_getOffsetByIndex(self.m_index))

    self.m_lastMoveDistance     = cc.p(0, 0)
    self.m_isInTouching         = false
    self.m_bIsTouchEnabled      = true
    self.m_SingleClickDisable   = false
    self.m_LocalZOrderUpdateDisable = false
    self.m_bounceable           = false
    self.m_touches              = {}

    -- 注册节点事件（C++ 中 onEnter/onExit 是虚函数自动调用，Lua 需注册）
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    -- 注册触摸监听
    self:_registerTouchListener()

    return true
end

function HSlideView:onEnter()
    self:_scheduleUpdate()
end

function HSlideView:onExit()
    self:_unscheduleUpdate()
    self:_unscheduleSlide()
    self:_unschedulePerformedAnimatedScroll()
end

-- 每帧更新 - 处理 activeCellScale + ZOrder
function HSlideView:_update(dt)
    local activeCellScale = self.m_delegate:getActiveCellScale()
    -- C++ 注释了 return，所以即使 == 1 也继续更新 ZOrder
    local cellSize = self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line)
    local off = self:_getContainerOffset()
    local index = self:_getCurIndexByOffset()
    local children = self.m_container:getChildren()
    local cnt = #children
    for i = 1, cnt do
        local child = children[i]
        local tag = child:getTag()
        if activeCellScale ~= 1 then
            if tag >= index - 1 and tag <= index + 1 then
                local childPosition = cellSize.width * tag
                local distance = math.abs(off + childPosition)
                distance = math.min(distance, cellSize.width)
                local scale = 1 + (1 - distance / cellSize.width) * (activeCellScale - 1)
                child:setScale(scale)
            else
                if child:getScale() ~= 1 then
                    child:setScale(1)
                end
            end
        end
        -- ZOrder
        if not self.m_LocalZOrderUpdateDisable then
            if tag < index then
                child:setLocalZOrder(tag)
            elseif tag > index then
                child:setLocalZOrder(cnt - 1 - tag)
            else
                child:setLocalZOrder(cnt - 1)
            end
            if tag == self.m_index then
                child:setLocalZOrder(cnt)
            end
        end
    end
end

-- 触摸（项目标准参数格式：x, y）
function HSlideView:_onTouchBegan(x, y)
    if not self.m_bIsTouchEnabled then
        return false
    end

    self.m_touches = { cc.p(x, y) }
    self.m_lastMoveDistance = cc.p(0, 0)
    self.m_isInTouching     = true
    self.m_hasCheckDirect   = false
    self.m_isDragging       = false

    local curOff = self:_getContainerOffset()
    local idxOff = self:_getOffsetByIndex(self.m_index)
    if curOff - idxOff < -HSLIDE_PRECISION or curOff - idxOff > HSLIDE_PRECISION then
        self.m_isDragging = true
    end

    return true
end

function HSlideView:_onTouchMoved(x, y)
    if not self.m_isInTouching or not self.m_bIsTouchEnabled then
        return
    end
    local curPos = cc.p(x, y)
    local prevPos = self.m_touches[#self.m_touches]
    table.insert(self.m_touches, curPos)
    self.m_lastMoveDistance = cc.pSub(curPos, prevPos)
    if _pLen(self.m_lastMoveDistance) > SLIDE_DRAGGING_SENSIBILITY then
        self.m_isDragging = true
    end
    local curOff = self:_getContainerOffset()
    local dx     = self.m_lastMoveDistance.x * HSLIDE_SENSIBILITY
    local minOff = self:_minContainerOffset()
    local maxOff = self:_maxContainerOffset()

    -- 该方向已无元素则禁止拖动：已在最前(maxOff)仍往前(dx>0)，或已在最后(minOff)仍往后(dx<0)
    if (curOff >= maxOff and dx > 0) or (curOff <= minOff and dx < 0) then
        self.m_lastMoveDistance = cc.p(0, self.m_lastMoveDistance.y)
        return
    end
    local newOff = curOff + dx
    if newOff > maxOff then newOff = maxOff end
    if newOff < minOff then newOff = minOff end
    self.m_container:setPositionX(newOff)
end

function HSlideView:_onTouchEnded(x, y)
    if not self.m_isInTouching or not self.m_bIsTouchEnabled then
        return
    end
    local curPos = cc.p(x, y)
    local prevPos = self.m_touches[#self.m_touches]
    table.insert(self.m_touches, curPos)
    self.m_lastMoveDistance = cc.pSub(curPos, prevPos)
    -- C++ 当 lastMoveDistance 为零时，回退取前两帧的差值
    if self.m_lastMoveDistance.x == 0 and self.m_lastMoveDistance.y == 0 then
        local size = #self.m_touches
        if size > 2 then
            self.m_lastMoveDistance = cc.pSub(self.m_touches[size - 1], self.m_touches[size - 2])
        end
    end
    self.m_isInTouching = false
    local curOff = self:_getContainerOffset()
    local dx     = self.m_lastMoveDistance.x * HSLIDE_SENSIBILITY
    local minOff = self:_minContainerOffset()
    local maxOff = self:_maxContainerOffset()
    -- 该方向无元素则不追加位移
    if (curOff >= maxOff and dx > 0) or (curOff <= minOff and dx < 0) then
        dx = 0
    end
    local newOff = curOff + dx
    if newOff > maxOff then newOff = maxOff end
    if newOff < minOff then newOff = minOff end
    self.m_container:setPositionX(newOff)
    self:_doWhenTouchEnd()
    self.m_delegate:onSwallowTouch()
end

-- 注册触摸监听器（项目标准格式：eventType, x, y，需要 cc.Layer）
function HSlideView:_registerTouchListener()
    self.m_touchLayer = cc.Layer:create()
    self.m_touchLayer:setContentSize(self:getContentSize())
    self.m_touchLayer:setPosition(cc.p(0, 0))
    self:addChild(self.m_touchLayer)

    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:_onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:_onTouchMoved(x, y)
        elseif eventType == "ended" then
            return self:_onTouchEnded(x, y)
        end
    end
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:setSwallowsTouches(false)
end

function HSlideView:_doWhenTouchEnd()
    if self.m_isDragging then
        SoundController:call("sharedSound"):call("playEffects", Music_Effect_DRAG_SLIDER)
        self:_scheduleSlide()
        self:_slide(0)
    else
        self:_onSingleClick()
    end
end

-- 单击处理
function HSlideView:_onSingleClick()
    if self.m_SingleClickDisable then
        return
    end
    if #self.m_touches <= 0 then return end

    local cellCnt   = self.m_delegate:cellCountOfLine(self.m_line)
    local cellSize  = self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line)
    local parentPos = self.m_container:getParent():convertToNodeSpace(self.m_touches[#self.m_touches])
    local contPos   = self.m_container:convertToNodeSpace(self.m_touches[#self.m_touches])

    if parentPos.x >= -cellSize.width * 0.5 and parentPos.x <= cellSize.width * 0.5
        and contPos.x >= -cellSize.width * 0.5 and contPos.x <= (cellCnt - 0.5) * cellSize.width then
        local touchIndex = math.floor((contPos.x + cellSize.width * 0.5) / cellSize.width)
        touchIndex = math.min(touchIndex, cellCnt - 1)
        touchIndex = math.max(touchIndex, 0)
        self.m_delegate:cellSingleTouched(self.m_line, touchIndex)
    end

    if parentPos.x > cellSize.width * 0.5 and self.m_index < cellCnt - 1 then
        self.m_index = self.m_index + 1
        self.m_delegate:changeToIndexOfLine(self.m_line, self.m_index)
    elseif parentPos.x < -cellSize.width * 0.5 and self.m_index > 0 then
        self.m_index = self.m_index - 1
        self.m_delegate:changeToIndexOfLine(self.m_line, self.m_index)
    end
    self:_showFixAni(true)
end

-- 松手后惯性滑动
function HSlideView:_slide(dt)
    if self.m_isInTouching then
        self:_unscheduleSlide()
        return
    end

    local offset = self:_getContainerOffset()

    if offset >= self:_minContainerOffset() and offset <= self:_maxContainerOffset() then
        local curOff = self:_getContainerOffset()
        local dx     = self.m_lastMoveDistance.x * HSLIDE_SENSIBILITY
        local minOff = self:_minContainerOffset()
        local maxOff = self:_maxContainerOffset()
        -- 该方向无元素则禁止惯性越界
        if (curOff >= maxOff and dx > 0) or (curOff <= minOff and dx < 0) then
            dx = 0
        end
        local newOff = curOff + dx
        if newOff > maxOff then newOff = maxOff end
        if newOff < minOff then newOff = minOff end
        self.m_container:setPositionX(newOff)
        self.m_lastMoveDistance.x = self.m_lastMoveDistance.x * HSLIDE_DECELERATE_RATE
        if self:_getContainerOffset() < self:_minContainerOffset()
            or self:_getContainerOffset() > self:_maxContainerOffset() then
            self:_unscheduleSlide()
            self:_bounceContainer()
            self:_updateCurrentIndexByOffset()
        elseif math.abs(self.m_lastMoveDistance.x) <= HSLIDE_PRECISION then
            self:_updateCurrentIndexByOffsetInSliding()
            self:_unscheduleSlide()
            self:_showFixAni(true)
        else
            self:_updateCurrentIndexByOffset()
        end
    elseif offset < self:_minContainerOffset() then
        if self.m_lastMoveDistance.x < -HSLIDE_PRECISION then
            self.m_container:setPositionX(self:_getContainerOffset() + self.m_lastMoveDistance.x * HSLIDE_SENSIBILITY)
            self.m_lastMoveDistance.x = 0
            self:_updateCurrentIndexByOffset()
        else
            self:_unscheduleSlide()
            self:_setContainerOffsetInDuration(self:_minContainerOffset(), HSLIDE_HOMING_TIME)
        end
    elseif offset > self:_maxContainerOffset() then
        if self.m_lastMoveDistance.x > HSLIDE_PRECISION then
            self.m_container:setPositionX(self:_getContainerOffset() + self.m_lastMoveDistance.x * HSLIDE_SENSIBILITY)
            self.m_lastMoveDistance.x = 0
            self:_updateCurrentIndexByOffset()
        else
            self:_unscheduleSlide()
            self:_setContainerOffsetInDuration(self:_maxContainerOffset(), HSLIDE_HOMING_TIME)
        end
    end
end

-- 归位动画
function HSlideView:_showFixAni(ease)
    local cellSize = self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line)
    local curOff   = self:_getContainerOffset()
    local destOff  = self:_getOffsetByIndex(self.m_index)
    local dx       = math.abs(destOff - curOff)
    local totalT   = HSLIDE_HOMING_TIME
    if dx < cellSize.width then
        totalT = totalT * (dx / cellSize.width)
    end
    if not ease then
        self:_containerScrollTo(destOff, totalT)
    else
        self:_containerEaseScrollTo(destOff)
    end
end

-- 容器偏移
function HSlideView:_getContainerOffset()
    return self.m_container:getPositionX()
end

function HSlideView:_setContainerOffset(off)
    self.m_container:setPositionX(off)
    self:_updateCurrentIndexByOffset()
end

function HSlideView:_maxContainerOffset()
    return 0
end

function HSlideView:_minContainerOffset()
    local cellCnt = self.m_delegate:cellCountOfLine(self.m_line)
    if cellCnt <= 0 then return 0 end
    return -(cellCnt - 1) * self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line).width
end

function HSlideView:_setContainerOffsetInDuration(off, dt)
    self:_containerScrollTo(off, dt)
    self:_schedulePerformedAnimatedScroll()
end

function HSlideView:_containerScrollTo(off, dt)
    self.m_container:stopActionByTag(ACTION_TAG_SCROLL)
    local x, y = self.m_container:getPosition()
    local mv  = cc.MoveTo:create(0.2, cc.p(off, y))
    local done = cc.CallFunc:create(function()
        self:_onStopAnimatedScroll()
    end)
    local seq = cc.Sequence:create(mv, done)
    seq:setTag(ACTION_TAG_SCROLL)
    self.m_container:runAction(seq)
end

-- 即时设置容器偏移（无动画）
function HSlideView:_containerScrollToInstant(off)
    self.m_container:stopActionByTag(ACTION_TAG_SCROLL)
    self:_onStopAnimatedScroll()
    local x, y = self.m_container:getPosition()
    self.m_container:setPosition(cc.p(off, y))
    self:_updateCurrentIndexByOffset()
end

-- 速度由慢至快
function HSlideView:_containerEaseScrollTo(off)
    self.m_container:stopActionByTag(ACTION_TAG_SCROLL)
    local x,y = self.m_container:getPosition()

    local absdest = math.abs(off - x)
    local dt = 0.02 * math.sqrt(absdest)
    local mv  = cc.MoveTo:create(dt, cc.p(off, y))
    local ease = cc.EaseSineIn:create(mv)
    local done = cc.CallFunc:create(function()
        self:_onStopAnimatedScroll()
    end)
    local seq = cc.Sequence:create(ease, done)
    seq:setTag(ACTION_TAG_SCROLL)
    self.m_container:runAction(seq)
end

function HSlideView:_onStopAnimatedScroll()
    self:_unschedulePerformedAnimatedScroll()
end

function HSlideView:_performedAnimatedScroll(dt)
    self:_updateCurrentIndexByOffset()
end

function HSlideView:_getCurIndexByOffset()
    local cellCnt  = self.m_delegate:cellCountOfLine(self.m_line)
    local cellSize = self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line)
    local f = self:_getContainerOffset() / cellSize.width
    if f >= -0.5 then
        return 0
    end
    if f < -(cellCnt - 0.5) then
        return cellCnt - 1
    end
    local bottom = math.floor(f)
    local up     = math.ceil(f)
    if f - bottom > up - f then
        return math.abs(up)
    else
        return math.abs(bottom)
    end
end

-- 小拖动也改变 index
function HSlideView:_updateCurrentIndexByOffsetInSliding()
    if #self.m_touches < 2 then
        self:_updateCurrentIndexByOffset()
        return
    end
    local dx = self.m_touches[#self.m_touches].x - self.m_touches[1].x
    local cellSize = self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line)
    if math.abs(dx) >= cellSize.width * 2 then
        self:_updateCurrentIndexByOffset()
        return
    end
    local cellCnt = self.m_delegate:cellCountOfLine(self.m_line)
    local curOff  = self:_getContainerOffset()
    local preOff  = self:_getOffsetByIndex(self.m_index)
    if (curOff - preOff) < -HSLIDE_SMALLSLIP_PERCENT * cellSize.width and dx < 0 and self.m_index < cellCnt - 1 then
        self.m_index = self.m_index + 1
        self.m_delegate:changeToIndexOfLine(self.m_line, self.m_index)
    elseif (curOff - preOff) > HSLIDE_SMALLSLIP_PERCENT * cellSize.width and dx > 0 and self.m_index > 0 then
        self.m_index = self.m_index - 1
        self.m_delegate:changeToIndexOfLine(self.m_line, self.m_index)
    end
end

function HSlideView:_updateCurrentIndexByOffset()
    local curIndex = self:_getCurIndexByOffset()
    if self.m_index ~= curIndex then
        self.m_index = curIndex
        self.m_delegate:changeToIndexOfLine(self.m_line, self.m_index)
    end
end

function HSlideView:_bounceContainer()
    if self:_getContainerOffset() > self:_maxContainerOffset() then
        self.m_container:setPositionX(self:_maxContainerOffset())
    elseif self:_getContainerOffset() < self:_minContainerOffset() then
        self.m_container:setPositionX(self:_minContainerOffset())
    end
end

function HSlideView:_getOffsetByIndex(index)
    local cellSize = self.m_delegate:cellSizeOfBiSlideViewLine(self.m_line)
    local cellCnt  = self.m_delegate:cellCountOfLine(self.m_line)
    if index >= cellCnt then
        index = cellCnt - 1
    elseif index < 0 then
        index = 0
    end
    return -index * cellSize.width
end

-- 公开方法
function HSlideView:updateBiTouchEnabled(isEnabled)
    self.m_bIsTouchEnabled = isEnabled
end

function HSlideView:setSingleClickDisable(disable)
    self.m_SingleClickDisable = disable
end

function HSlideView:setLocalZOrderUpdateDisable(disable)
    self.m_LocalZOrderUpdateDisable = disable
end

function HSlideView:setBounceable(bBounceable)
    self.m_bounceable = bBounceable
end

function HSlideView:updateOffsetCurrentIndex()
    self:_setContainerOffset(self:_getOffsetByIndex(self.m_index))
end

function HSlideView:getCellContainer()
    return self.m_container
end

function HSlideView:containerScrollTo(off, dt)
    if dt then
        self:_containerScrollTo(off, dt)
    else
        self:_containerScrollToInstant(off)
    end
end

function HSlideView:setContainerOffset(off)
    self.m_container:setPositionX(off)
    self:_updateCurrentIndexByOffset()
end

-- 调度器封装
function HSlideView:_scheduleUpdate()
    if not self._updateEntry then
        self._updateEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
            self:_update(dt)
        end, 0, false)
    end
end

function HSlideView:_unscheduleUpdate()
    if self._updateEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self._updateEntry)
        self._updateEntry = nil
    end
end

function HSlideView:_scheduleSlide()
    if not self._slideEntry then
        self._slideEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
            self:_slide(dt)
        end, 0, false)
    end
end

function HSlideView:_unscheduleSlide()
    if self._slideEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self._slideEntry)
        self._slideEntry = nil
    end
end

function HSlideView:_schedulePerformedAnimatedScroll()
    if not self._animScrollEntry then
        self._animScrollEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
            self:_performedAnimatedScroll(dt)
        end, 0, false)
    end
end

function HSlideView:_unschedulePerformedAnimatedScroll()
    if self._animScrollEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self._animScrollEntry)
        self._animScrollEntry = nil
    end
end

---------------------------------------------------------------------------
-- BiSlideView - 双向滑动容器
---------------------------------------------------------------------------
local BiSlideView = class("BiSlideView", function()
    return cc.Node:create()
end)

BiSlideView.SlideType_Both   = "both"
BiSlideView.SlideType_Single = "single"

function BiSlideView:create(delegate, viewSize)
    local ret = BiSlideView.new()
    if ret:init(delegate, viewSize) then
        return ret
    end
    return nil
end

function BiSlideView:init(delegate, viewSize)
    self.m_delegate = delegate
    if not self.m_delegate then
        return false
    end
    self:setContentSize(viewSize)
    self:setAnchorPoint(cc.p(0, 0))

    self.m_viewSize = viewSize

    self.m_scrollView = cc.ScrollView:create(viewSize)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:setTouchEnabled(false)
    self.m_scrollView:setPosition(0, 0)
    self:addChild(self.m_scrollView)

    self.m_bgNode = cc.Node:create()
    self.m_bgNode:setLocalZOrder(10)
    self.m_scrollView:addChild(self.m_bgNode)

    self.m_container = cc.Node:create()
    self.m_container:setLocalZOrder(20)
    self.m_scrollView:addChild(self.m_container)

    -- self:setTouchEnabled(true)
    -- self:setSwallowsTouches(true)
    self.m_isScrollActive            = false
    self.m_slideType                 = BiSlideView.SlideType_Single
    self.m_activeCellScale           = 1
    self.m_hasCheckDirect            = false
    self.m_bounceable                = false
    self.m_SingleClickDisable        = false
    self.m_BiTouchEnabled            = true
    self.m_LocalZOrderUpdateDisable  = false
    self.m_touches                   = {}

    return true
end

function BiSlideView:setDirection(direction)
    if self.m_scrollView then
        self.m_scrollView:setDirection(direction)
    end
end

function BiSlideView:setSingleClickDisable(disable)
    self.m_SingleClickDisable = disable
    local children = self.m_container:getChildren()
    for i = 1, #children do
        local child = children[i]
        if child and child.setSingleClickDisable then
            child:setSingleClickDisable(self.m_SingleClickDisable)
        end
    end
end

function BiSlideView:setLocalZOrderUpdateDisable(disable)
    self.m_LocalZOrderUpdateDisable = disable
    local children = self.m_container:getChildren()
    for i = 1, #children do
        local child = children[i]
        if child and child.setLocalZOrderUpdateDisable then
            child:setLocalZOrderUpdateDisable(self.m_LocalZOrderUpdateDisable)
        end
    end
end

function BiSlideView:reloadData()
    self.m_bgNode:removeAllChildren()
    self.m_container:removeAllChildren()

    local lineCnt = self.m_delegate:numberOfLinesInBiSlideView()
    local cury = 0
    for i = 0, lineCnt - 1 do
        local cellSize = self.m_delegate:cellSizeOfBiSlideViewLine(i)
        cury = cury - cellSize.height

        local bgCell = self.m_delegate:bgCellAtLine(i)
        if bgCell then
            bgCell:setPosition(0, cury)
            self.m_bgNode:addChild(bgCell)
        end

        local hv = HSlideView:create(self, i)
        if hv then
            hv:setPosition(0, cury)
            hv:setName("HSlideView")
            hv:setSingleClickDisable(self.m_SingleClickDisable)
            hv:setLocalZOrderUpdateDisable(self.m_LocalZOrderUpdateDisable)
            hv:updateBiTouchEnabled(self.m_BiTouchEnabled)
            hv:setBounceable(self.m_bounceable)
            self.m_container:addChild(hv)
        end
    end

    self.m_bgNode:setPosition(0, -cury)
    self.m_container:setPosition(0, -cury)
    self.m_scrollView:setContentSize(cc.size(self.m_viewSize.width, -cury))
end

function BiSlideView:containerScrollTo(off, dt)
    local children = self.m_container:getChildren()
    for i = 1, #children do
        local child = children[i]
        if child and child.containerScrollTo then
            child:containerScrollTo(off, dt)
        end
    end
end

function BiSlideView:containerOffsetTo(off)
    local children = self.m_container:getChildren()
    for i = 1, #children do
        local child = children[i]
        if child and child.setContainerOffset then
            child:setContainerOffset(off)
        end
    end
end

function BiSlideView:getSingleCellContainer()
    local children = self.m_container:getChildren()
    for i = 1, #children do
        local child = children[i]
        if child and child.getCellContainer then
            return child:getCellContainer()
        end
    end
    return nil
end

function BiSlideView:scrollToIndex(index)
    local slideView = self.m_container:getChildByName("HSlideView")
    if slideView then
        slideView.m_index = index
        slideView:_showFixAni(true)
        -- 通知 delegate index 变化（更新 m_curIndex、刷新 bottomNode 等）
        self:changeToIndexOfLine(0, index)
    end
end


function BiSlideView:setSlideType(type)
    self.m_slideType = type
end

function BiSlideView:getSlideType()
    if self.m_delegate and self.m_delegate.getSlideType then
        return self.m_delegate:getSlideType()
    end
    return self.m_slideType
end

function BiSlideView:setActiveCellScale(scale)
    self.m_activeCellScale = scale
end

function BiSlideView:getActiveCellScale()
    if self.m_delegate and self.m_delegate.getActiveCellScale then
        return self.m_delegate:getActiveCellScale()
    end
    return self.m_activeCellScale
end

-- 触摸
-- function BiSlideView:onTouchBegan(touch, event)
--     if not isTouchInside(self, touch) then
--         return false
--     end
--     self.m_touches = { touch:getLocation() }
--     self.m_hasCheckDirect = false
--     if self.m_scrollView:onTouchBegan(touch, event) then
--         self.m_isScrollActive = true
--         return true
--     end
--     return false
-- end

-- function BiSlideView:onTouchMoved(touch, event)
--     table.insert(self.m_touches, touch:getLocation())
--     if not self.m_isScrollActive then return end
--     if self:_confirmHorizontalDirection() then
--         self.m_isScrollActive = false
--         self.m_scrollView:onTouchEnded(touch, event)
--         return
--     end

--     if self.m_isScrollActive then
--         if self.m_bounceable then
--             local contentOffset = self.m_scrollView:getContentOffset()
--             local minOff = self.m_scrollView:minContainerOffset()
--             local maxOff = self.m_scrollView:maxContainerOffset()
--             if contentOffset.y <= minOff.y + 0.00001 and touch:getLocation().y < touch:getPreviousLocation().y then
--                 return
--             end
--             if contentOffset.y >= maxOff.y - 0.00001 and touch:getLocation().y > touch:getPreviousLocation().y then
--                 return
--             end
--         end
--         self.m_scrollView:onTouchMoved(touch, event)
--     end
-- end

-- function BiSlideView:onTouchEnded(touch, event)
--     table.insert(self.m_touches, touch:getLocation())
--     if not self.m_isScrollActive then return end
--     if self:_confirmHorizontalDirection() then
--         self.m_isScrollActive = false
--         self.m_scrollView:onTouchEnded(touch, event)
--         return
--     end
--     if self.m_isScrollActive then
--         self.m_scrollView:onTouchEnded(touch, event)
--     end
-- end

function BiSlideView:onTouchCancelled(touch, event)
    self:onTouchEnded(touch, event)
end

function BiSlideView:_confirmHorizontalDirection()
    if self.m_slideType == BiSlideView.SlideType_Single and not self.m_hasCheckDirect then
        if #self.m_touches >= 2 then
            local delt  = cc.pSub(self.m_touches[#self.m_touches], self.m_touches[#self.m_touches - 1])
            local tDelt = cc.pSub(self.m_touches[#self.m_touches], self.m_touches[1])
            if _pLen(delt) >= SLIDE_DRAGGING_SENSIBILITY or _pLen(tDelt) >= SLIDE_DRAGGING_SENSIBILITY then
                self.m_hasCheckDirect = true
                if (math.abs(delt.x) >= math.abs(delt.y) and _pLen(delt) >= SLIDE_DRAGGING_SENSIBILITY)
                    or (math.abs(tDelt.x) >= math.abs(tDelt.y) and _pLen(tDelt) >= SLIDE_DRAGGING_SENSIBILITY) then
                    return true
                end
            end
        end
    end
    return false
end

function BiSlideView:setViewSize(size)
    self.m_viewSize = size
    self:setContentSize(size)
    self.m_scrollView:setViewSize(size)
end

function BiSlideView:getViewSize()
    return self.m_viewSize
end

function BiSlideView:getContainerSize()
    return self.m_scrollView:getContentSize()
end

function BiSlideView:isBounceable()
    return self.m_scrollView:isBounceable()
end

function BiSlideView:setBounceable(bBounceable)
    self.m_bounceable = bBounceable
    self.m_scrollView:setBounceable(bBounceable)
    -- 同步给水平滑动行（实际承载水平滑动/惯性逻辑）
    local slideView = self.m_container:getChildByName("HSlideView")
    if slideView and slideView.setBounceable then
        slideView:setBounceable(bBounceable)
    end
end

function BiSlideView:setDelegate(pDelegate)
    self.m_delegate = pDelegate
end

function BiSlideView:getDelegate()
    return self.m_delegate
end

function BiSlideView:setBiTouchEnabled(bTouch)
    self.m_BiTouchEnabled = bTouch
    local slideView = self.m_container:getChildByName("HSlideView")
    if slideView then
        slideView:updateBiTouchEnabled(bTouch)
    end
end

function BiSlideView:setTouchEnabled(enable)
    self:_setTouchEnabled(enable)
    local children = self.m_container:getChildren()
    for i = 1, #children do
        local child = children[i]
        if child and child.setTouchEnabled then
            child:setTouchEnabled(enable)
        end
    end
end

function BiSlideView:getContainerOffset()
    return self.m_scrollView:getContentOffset()
end

function BiSlideView:setContainerOffset(off)
    self.m_scrollView:setContentOffset(off)
end

function BiSlideView:maxContainerOffset()
    return self.m_scrollView:maxContainerOffset()
end

function BiSlideView:minContainerOffset()
    return self.m_scrollView:minContainerOffset()
end

function BiSlideView:setContainerOffsetInDuration(off, dt)
    self.m_scrollView:setContentOffsetInDuration(off, dt)
end

function BiSlideView:resetContainerOffset()
    local slideView = self.m_container:getChildByName("HSlideView")
    if slideView then
        slideView:updateOffsetCurrentIndex()
    end
end

---------------------------------------------------------------------------
-- HSlideView -> BiSlideView 转发方法（C++ 原版 BiSlideView 的转发逻辑）
-- HSlideView 的 delegate 是 BiSlideView 自身，BiSlideView 需要把调用转发给真正的 delegate
---------------------------------------------------------------------------
function BiSlideView:viewSize()
    return self.m_viewSize
end

function BiSlideView:cellSizeOfBiSlideViewLine(line)
    return self.m_delegate:cellSizeOfBiSlideViewLine(line)
end

function BiSlideView:cellCountOfLine(line)
    return self.m_delegate:cellCountOfLine(line)
end

function BiSlideView:currentIndexOfLine(line)
    return self.m_delegate:currentIndexOfLine(line)
end

function BiSlideView:cellAtPosition(line, index)
    return self.m_delegate:cellAtPosition(line, index)
end

function BiSlideView:changeToIndexOfLine(line, index)
    local slideView = self.m_container:getChildByName("HSlideView")
    if slideView and slideView._update then
        slideView:_update(0)
    end
    self.m_delegate:changeToIndexOfLine(line, index)
end

function BiSlideView:cellSingleTouched(line, index)
    if self.m_delegate.cellSingleTouched then
        self.m_delegate:cellSingleTouched(line, index)
    end
end

function BiSlideView:isTouchInside(node, touch)
    if self.m_delegate.isTouchInside then
        return self.m_delegate:isTouchInside(node, touch)
    end
    return isTouchInside(node, touch)
end

function BiSlideView:onSwallowTouch()
    if self.m_delegate.onSwallowTouch then
        self.m_delegate:onSwallowTouch()
    end
end

---------------------------------------------------------------------------
-- BiSlideViewDelegate 接口（由使用者实现）
---------------------------------------------------------------------------
--[[
delegate 需要实现以下方法:

-- 数据
delegate:cellSizeOfBiSlideViewLine(line)           -> cc.size
delegate:cellAtPosition(line, index)                -> BiSlideCell
delegate:bgCellAtLine(line)                         -> BiSlideBgCell | nil
delegate:numberOfLinesInBiSlideView()               -> number
delegate:cellCountOfLine(line)                      -> number
delegate:currentIndexOfLine(line)                   -> number
delegate:viewSize()                                 -> cc.size

-- 显示通知
delegate:changeToIndexOfLine(line, index)
delegate:cellSingleTouched(line, index)             -- 可选

-- 配置
delegate:getSlideType()                             -> "both" / "single"
delegate:getActiveCellScale()                       -> number (默认1)
delegate:isTouchInside(node, touch)                 -> bool (可选)
delegate:onSwallowTouch()                           -> (可选)
]]--

return BiSlideView
