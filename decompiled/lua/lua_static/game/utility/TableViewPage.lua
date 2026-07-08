-- Add by ZT 20180313
-- 仿照旧有的tableviewExt类新建一个可左右滑动tableview，外部不可以实现触摸拖拽
-- 使用方式与tableviewCircle类似

local TableViewExt = require("game.utility.TableViewExt")
local TableViewPage = class("TableViewPage", TableViewExt)

--kCCScrollViewDirectionVertical     上下滑动
--kCCScrollViewDirectionHorizontal   水平滑动

function TableViewPage:ctor(param)
    dump("TableViewPage ctor")
    -- local _viewSize    = param.size          --可视区域
    local _direction   = param.direction or kCCScrollViewDirectionHorizontal    --滑动方向
    -- local _cellNum     = param.cellNum  or 0   --节点个数
    -- local _cellSize    = param.cellSize      --每个节点大小
    --  param.cellMoveEvent   -- 每次界面滑动通知回调
    --  param.cellTouchedEvent   -- 每次界面点击通知回调

    local _createFunc  = param.createFunc    --创建节点函数
    local _refreshFunc = param.refreshFunc   --刷新节点函数
    self.touchMoveStar = param.touchMoveStar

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
    
    if param.numFunc then
        self.numFunc = param.numFunc
    end

    self.super.ctor(self, param)
    self:setTouchEnabled(false)
    
    self.maxOffset = self:maxContainerOffset()
    self.minOffset = self:minContainerOffset()
    self.touchType = 0

    self:tableCellShow(0)
end

function TableViewPage:onTouchBegan(x, y)
    dump(self.touchType, "TableViewPage:onTouchBegan self.touchType is: ")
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

function TableViewPage:onTouchMoved(x, y)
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

function TableViewPage:onTouchEnded(x, y)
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

function TableViewPage:tableViewTouched(x, y, isEnd)
    Dprint("@@@tableViewTouched")
    local cellNum = self:getCellNum()
    if cellNum <= 1 then
        return
    end

    if self.param.direction == kCCScrollViewDirectionHorizontal then
        local distance = (x - self.touchPos.x)
        local offX
        self.touchMove = true
        if isEnd then
            if self.curOffset.x + distance > self.maxOffset.x 
                or self.curOffset.x + distance < self.minOffset.x 
                then
                return
            end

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
            if  self.touchMoveStar then
                -- body
                self.touchMoveStar()
            end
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
            if self.curOffset.y + distance > self.maxOffset.y 
                or self.curOffset.y + distance < self.minOffset.y 
                then
                return
            end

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
            -- 转换为对应的0 - N
            baseNum = cellNum - 1 + baseNum
            offY = 0 - self.param.cellSize.height*(cellNum - 1 - baseNum)
            if  self.touchMoveStar then
                -- body
                self.touchMoveStar()
            end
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

function TableViewPage:moveNextCell(cellIndex, isAnim)
    local newIndex = cellIndex
    local cellNum = self:getCellNum()
    if cellNum <= 1 then
        return
    end
    if self.param.direction == kCCScrollViewDirectionHorizontal then
        local offX = 0 - self.param.cellSize.width*newIndex
        if isAnim then
            self:setContentOffset(cc.p(offX, 0), false)
            if  self.touchMoveStar then
                -- body
                self.touchMoveStar()
            end
            self:tableCellShow(newIndex)
        else
            self:setContentOffsetInDuration(cc.p(offX, 0), 0.25)
            self.touchType = 2
            if  self.touchMoveStar then
                -- body
                self.touchMoveStar()
            end
            runTimeDelayFunc(self, function()
                    self:tableCellShow(newIndex)
                end, 0.25)
        end
    else
        local offY = 0 - self.param.cellSize.height*(cellNum - 1 - newIndex)
        if isAnim then
            self:setContentOffset(cc.p(0, offY), false)
            if  self.touchMoveStar then
                -- body
                self.touchMoveStar()
            end
            self:tableCellShow(newIndex)
        else
            self:setContentOffsetInDuration(cc.p(0, offY), 0.25)
            self.touchType = 2
            if  self.touchMoveStar then
                -- body
                self.touchMoveStar()
            end
            runTimeDelayFunc(self, function()
                    self:tableCellShow(newIndex)
                end, 0.25)
        end
    end
end


function TableViewPage:tableCellTouched(x, y)
     if self.param.cellTouchedEvent then
        local cell = self:cellAtIndex(self.curShowCellIndex)
        if cell and touchInside(cell, x, y) then
            self.param.cellTouchedEvent(cell)
        end
    end
end

function TableViewPage:tableCellShow(index)
    self.touchType = 0
    local newIndex = index
    self.curShowCellIndex = index
    if self.param.cellMoveEvent then
        local cell = self:cellAtIndex(index)
        return self.param.cellMoveEvent(cell, newIndex)
    end
end

function TableViewPage:setTableTouchEnabled(beEnabled)
    self._touchLayer:setTouchEnabled(beEnabled)
end

function TableViewPage:getCellNum()
    if self.numFunc then
        return self.numFunc()
    else
        return self._cellNum
    end
end

return TableViewPage
