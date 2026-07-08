-- Add by ZT 20161206
-- 仿照旧有的tableviewExt类新建一个可循环滑动tableview，外部不可以实现触摸拖拽
-- 暂时不支持竖直方向，需要的时候联系，再进行添加
-- 
local TableViewExt = require("game.utility.TableViewExt")
local TableViewCircle = class("TableViewCircle", TableViewExt)

--kCCScrollViewDirectionVertical     上下滑动
--kCCScrollViewDirectionHorizontal   水平滑动

function TableViewCircle:ctor(param)
    -- local _viewSize    = param.size          --可视区域
    local _direction   = param.direction or kCCScrollViewDirectionHorizontal    --滑动方向
    -- local _cellNum     = param.cellNum  or 0   --节点个数
    -- local _cellSize    = param.cellSize      --每个节点大小
    --  param.cellMoveEvent   -- 每次界面滑动通知回调
    --  param.cellTouchedEvent   -- 每次界面点击通知回调

    local _createFunc  = param.createFunc    --创建节点函数
    local _refreshFunc = param.refreshFunc   --刷新节点函数

    self.param = param
    self:setContentSize(param.size)
    -- 用于保存就得数目
    self._cellNum = param.cellNum or 0

    local touchLayer = cc.Layer:create()
    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer

    local function newCreateFunc(index)
        local cell = nil
        if self._cellNum > 1 then
            local newIndex 
            if index == 0 then
                newIndex = self._cellNum-1
            elseif index == self._cellNum + 1 then
                newIndex = 0
            else
                newIndex = index - 1
            end
            cell = _createFunc(newIndex)
            cell._cellIndex = newIndex
        else
            cell = _createFunc(index)
            cell._cellIndex = index
        end

        return cell
    end
    param.createFunc = newCreateFunc

    local function newRefreshFunc(cell, index)
        if self._cellNum > 1 then
            local newIndex = index
            if index == 0 then
                newIndex = self._cellNum-1
            elseif index == self._cellNum + 1 then
                newIndex = 0
            else
                newIndex = index - 1
            end
            cell._cellIndex = newIndex
            _refreshFunc(cell, newIndex)
        else
            cell._cellIndex = index
            _refreshFunc(cell, index)
        end
    end
    param.refreshFunc = newRefreshFunc
    
    if param.numFunc then
        self.numFunc = param.numFunc
    -- else
    --     param.cellNum = self._cellNum>1 and (self._cellNum + 2) or self._cellNum
    end

    local function nums()
        if self.numFunc then
            self._cellNum = self.numFunc()
        end
        dump("self._cellNum is: "..tostring(self._cellNum))
        return self._cellNum>1 and (self._cellNum + 2) or self._cellNum
    end
    param.numFunc = nums

    self.super.ctor(self, param)
    self:setTouchEnabled(false)
    local function reInit()
        if self._cellNum > 1 then
            if self.param.direction == kCCScrollViewDirectionHorizontal then
                self:setContentOffset(cc.p(-self.param.size.width, 0))
            else
                self:setContentOffset(cc.p(0, -(self._cellNum) * self.param.size.height ))
            end
            self.curShowCellIndex = 1
        else
            self:setContentOffset(cc.p(0, 0))
            self.curShowCellIndex = 0
        end
        if self.param.cellMoveEvent then
            local cell = self:cellAtIndex(0)
            self.param.cellMoveEvent(cell, 0)
        end

        self.maxOffset = self:maxContainerOffset()
        self.minOffset = self:minContainerOffset()
        -- dump("self.maxOffset.x: "..self.maxOffset.x.." y:"..self.maxOffset.y)
        -- dump("self.minOffset.x: "..self.minOffset.x.." y:"..self.minOffset.y)
    end
    reInit()
    
    local _reloadData = self.reloadData

    local function resetListByNumChange(_, nums)
        self._cellNum = nums
        self:reloadData()
        reInit()
    end
    self.resetListByNumChange = resetListByNumChange

    self.reloadData = function(_)
        _reloadData(_)
        reInit()
    end
end

function TableViewCircle:onTouchBegan(x, y)
    if self.touchType == 2 then
        return
    end
    self.touchType = 0
    if touchInside(self, x, y) then
        local pos = self:convertToNodeSpace(cc.p(x,y))
        self.touchPos = pos
        self.touchType = 1
        self.curOffset = self:getContentOffset()
        self.touchMove = false
        return true
    end

    return false
end

function TableViewCircle:onTouchMoved(x, y)
    if self.touchType == 1 then
        local pos = self:convertToNodeSpace(cc.p(x,y))
        if (touchInside(self, x, y)) then
            if ccpSquareDistance(self.touchPos, pos) >= 100 then
                self:tableViewTouched(pos.x, pos.y, false)
            end
        else
            -- 触摸结束
            self:tableViewTouched(pos.x, pos.y, true)
        end
    end
end

function TableViewCircle:onTouchEnded(x, y)
    if self.touchType == 1 then
        local pos = self:convertToNodeSpace(cc.p(x,y))
        -- 触摸结束
        if self.touchMove == false and ccpSquareDistance(self.touchPos, pos) < 100 then
            self:tableCellTouched(x, y)
        else
            self:tableViewTouched(pos.x, pos.y, true)
        end
    end
end

function TableViewCircle:tableViewTouched(x, y, isEnd)
    if self._cellNum <= 1 then
        return
    end
    if self.param.direction == kCCScrollViewDirectionHorizontal then
        local distance = (x - self.touchPos.x)
        local offX
        self.touchMove = true
        if isEnd then
            local offNum = 0
            local baseNum = 0
            offNum = (self.curOffset.x+distance)/self.param.cellSize.width
            baseNum = math.floor(offNum)
            if distance > 0 then
                if offNum > baseNum + 0.2 then
                    baseNum = baseNum + 1
                end
            else
                if offNum > baseNum + 0.8 then
                    baseNum = baseNum + 1
                end
            end
            offX = baseNum * self.param.cellSize.width
            runTimeDelayFunc(self, function()
                self:tableCellShow(math.abs(baseNum)) 
            end, 0.2)

            self.touchType = 2
        else
            if math.abs(distance) < 10 then
                return
            end
            offX = self.curOffset.x + distance
        end
        if offX > self.maxOffset.x then
            offX = self.maxOffset.x
        end
        if offX < self.minOffset.x then
            offX = self.minOffset.x
        end

        self:setContentOffset(cc.p(offX, 0), isEnd)
    else
        local distance = (y - self.touchPos.y)
        local offY
        self.touchMove = true
        if isEnd then
            local offNum = 0
            local baseNum = 0
            offNum = (self.curOffset.y+distance)/self.param.cellSize.height
            baseNum = math.floor(offNum)
            if distance > 0 then
                if offNum > baseNum + 0.2 then
                    baseNum = baseNum + 1
                end
            else
                if offNum > baseNum + 0.8 then
                    baseNum = baseNum + 1
                end
            end
            -- offY = baseNum * self.param.cellSize.height
            -- 转换为对应的0 - N
            baseNum = self._cellNum + 1 + baseNum
            offY = 0 - self.param.cellSize.height*(self._cellNum + 1 - baseNum)
            -- dump("baseNum:"..baseNum.." TableViewCircle:tableViewTouchedoffY is: "..offY)
            runTimeDelayFunc(self, function()
                self:tableCellShow(math.abs(baseNum)) 
            end, 0.2)

            self.touchType = 2
        else
            if math.abs(distance) < 10 then
                return
            end
            offY = self.curOffset.y + distance
        end

        if offY > self.maxOffset.y then
            offY = self.maxOffset.y
        end
        if offY < self.minOffset.y then
            offY = self.minOffset.y
        end

        self:setContentOffset(cc.p(0, offY), isEnd)
    end
end

function TableViewCircle:moveNextCell(cellIndex, isImmediately)
    local newIndex = cellIndex - 1
    if self._cellNum > 1 then
        newIndex = cellIndex + 1
    else
        return
    end
    if self.param.direction == kCCScrollViewDirectionHorizontal then
        local offX = 0 - self.param.cellSize.width*newIndex
        if isImmediately then
            self:setContentOffset(cc.p(offX, 0), false)
            self:tableCellShow(newIndex)
        else
            self:setContentOffsetInDuration(cc.p(offX, 0), 0.25)
            self.touchType = 2
            runTimeDelayFunc(self, function()
                    self:tableCellShow(newIndex)
                end, 0.25)
        end
    else

        local offY = 0 - self.param.cellSize.height*(self._cellNum + 1 - newIndex)
        if isImmediately then
            self:setContentOffset(cc.p(0, offY), false)
            self:tableCellShow(newIndex)
        else
            self:setContentOffsetInDuration(cc.p(0, offY), 0.25)
            self.touchType = 2
            runTimeDelayFunc(self, function()
                    self:tableCellShow(newIndex)
                end, 0.25)
        end
    end
end


function TableViewCircle:tableCellTouched(x, y)
     if self.param.cellTouchedEvent then
        local cell = self:cellAtIndex(self.curShowCellIndex)
        if cell and touchInside(cell, x, y) then
            self.param.cellTouchedEvent(cell, cell._cellIndex)
        end
    end
end

function TableViewCircle:tableCellShow(index)
    self.touchType = 0
    local newIndex
    if self._cellNum > 1 then
        if self.param.direction == kCCScrollViewDirectionHorizontal then
            if index == 0 then
                -- 蛋疼的自动滑动停止时间不准确，且设置新位置后，还继续滑动导致位置偏移，故而特殊处理取container 停止runaction
                newIndex = self._cellNum-1
                local container = self:getContainer()
                container:stopAllActions()
                self:setContentOffset(cc.p(-(newIndex+1)*self.param.cellSize.width, 0), false)
                index = newIndex+1
            elseif index == self._cellNum + 1 then
                local container = self:getContainer()
                container:stopAllActions()
                newIndex = 0
                self:setContentOffset(cc.p(-self.param.cellSize.width, 0), false)
                index = 1
            else
                newIndex = index - 1
            end
        else
            if index == 0 then
                -- 蛋疼的自动滑动停止时间不准确，且设置新位置后，还继续滑动导致位置偏移，故而特殊处理取container 停止runaction
                newIndex = self._cellNum-1
                local container = self:getContainer()
                container:stopAllActions()
                self:setContentOffset(cc.p(0, -self.param.cellSize.height), false)
                index = newIndex+1
            elseif index == self._cellNum + 1 then
                local container = self:getContainer()
                container:stopAllActions()
                newIndex = 0
                self:setContentOffset(cc.p(0, 0 - (self._cellNum)*self.param.cellSize.height), false)
                index = 1
            else
                newIndex = index - 1
            end
        end
    else
        newIndex = index
    end
    self.curShowCellIndex = index
    if self.param.cellMoveEvent then
        local cell = self:cellAtIndex(index)
        return self.param.cellMoveEvent(cell, newIndex)
    end
end

function TableViewCircle:setTableTouchEnabled(beEnabled)
    self._touchLayer:setTouchEnabled(beEnabled)
end

return TableViewCircle
