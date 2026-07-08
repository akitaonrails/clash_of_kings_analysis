--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           区域 节点 连线                                      *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryAreaNodeLine = class("ArkhamFactoryAreaNodeLine", cc.Node)


--[[********************************************************************************************
* createView -- 创建连线                                                                        *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createView(data, parentId, childId)
    --dump(data, "连线的数据")
    if data.dir == "up" then 
        self:createUp(data)
    end
    if data.dir == "bottom" then 
        self:createBottom(data)
    end
    if data.dir == "left" then 
        self:createLeft(data)
    end
    if data.dir == "right" then 
        self:createRight(data)
    end
    if data.dir == "rightBottom" then 
        self:createRightBottom(data)
    end
    if data.dir == "leftBottom" then 
        self:createLeftBottom(data)
    end
    if data.dir == "bottomRight" then 
        self:createBottomRight(data)
    end
    if data.dir == "bottomLeft" then 
        self:createBottomLeft(data)
    end
    if data.dir == "diagonal" then 
        self:createDiagonal(data)
    end

    self.parentId = parentId
    self.childId = childId
end

--[[********************************************************************************************
* createLine -- 创建连线 视图                                                                    *
*                                                                                              *
 * PARMA:                                                                                      *
 *       length : 线的长度                                                                      *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createLine(length)
    --为什么尺寸小于原始尺寸的时候要改成缩放行为
    --应为setSpriteWrapType中，平铺的图像数量必须 大于 1，否则报错
    local line = CCLoadSprite:createSprite("area_line.png")
    if length <= line:getContentSize().width then 
        line:setScaleX( length/line:getContentSize().width )
    else
        line:setWrappingRect(cc.rect(0, 0, length, line:getContentSize().height))
        line:setSpriteWrapType(1)
    end
    line:setAnchorPoint(0, 0.5)
    return line
end

--[[********************************************************************************************
 * setLock -- 设置当前区域锁定状态， 状态应该来源于服务器                                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       lock : 锁定状态                                                                        *
 *                                                                                             *
 *=============================================================================================]]
 function ArkhamFactoryAreaNodeLine:setLock(lock)
    self.lock = lock
    -- self:setVisible(not lock)
    if ArkhamFactoryController:checkAreaIsUnLock(self.parentId) and ArkhamFactoryController:checkAreaIsUnLock(self.childId) then 
        self:setVisible(true)
        return
    end
    self:setVisible(false)
end

function ArkhamFactoryAreaNodeLine:reDraw()
    -- self:setVisible(not self.lock)
    if ArkhamFactoryController:checkAreaIsUnLock(self.parentId) and ArkhamFactoryController:checkAreaIsUnLock(self.childId) then 
        self:setVisible(true)
        return
    end
    self:setVisible(false)
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 上                                                                   *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createUp(data)
    --需要注意一个坑 先调用 setWrappingRect 再调用 setSpriteWrapType
    --因为调用 setSpriteWrapType 后，getContentSize() 值会变成 0,0

    local length = math.abs(data.lineEnd.y - data.lineStart.y)
    local line = self:createLine(length)
    line:setPosition(data.lineStart)
    line:setRotation(-90)
    self:addChild( line )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 下                                                                   *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createBottom(data)
    local length = math.abs(data.lineStart.y - data.lineEnd.y)
    local line = self:createLine(length)
    line:setPosition(data.lineStart)
    line:setRotation(90)
    self:addChild( line )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 左                                                                   *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createLeft(data)
    local length = math.abs(data.lineEnd.x - data.lineStart.x)
    local line = self:createLine(length)
    line:setPosition(data.lineStart)
    line:setRotation(180)
    self:addChild( line )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 右                                                                   *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createRight(data)
    local length = math.abs(data.lineStart.x - data.lineEnd.x)
    local line = self:createLine(length)
    line:setPosition(data.lineStart)
    -- line:setRotation(0)
    self:addChild( line )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 右 折 下                                                              *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createRightBottom(data)
    local length = math.abs(data.lineStart.x - data.lineEnd.x)
    local line1 = self:createLine(length)
    line1:setPosition(data.lineStart)
    -- line1:setRotation(0)
    self:addChild( line1 )

    length = math.abs(data.lineStart.y - data.lineEnd.y)
    local line2 = self:createLine(length)
    line2:setPosition( cc.p(data.lineEnd.x, data.lineStart.y) )
    line2:setRotation(90)
    self:addChild( line2 )

    local lineCorner = CCLoadSprite:createSprite("area_corner.png")
    lineCorner:setPosition( cc.p(data.lineEnd.x, data.lineStart.y) )
    self:addChild( lineCorner )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 左 折 下                                                              *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createLeftBottom(data)
    local length = math.abs(data.lineEnd.x - data.lineStart.x)
    local line1 = self:createLine(length)
    line1:setPosition(data.lineStart)
    line1:setRotation(180)
    self:addChild( line1 )

    length = math.abs(data.lineStart.y - data.lineEnd.y)
    local line2 = self:createLine(length)
    line2:setPosition( cc.p(data.lineEnd.x, data.lineStart.y) )
    line2:setRotation(90)
    self:addChild( line2 )

    local lineCorner = CCLoadSprite:createSprite("area_corner.png")
    lineCorner:setPosition( cc.p(data.lineEnd.x, data.lineStart.y) )
    lineCorner:setRotation(-90)
    self:addChild( lineCorner )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 下 折 右                                                              *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createBottomRight(data)
    local length = math.abs(data.lineStart.x - data.lineEnd.x)
    local line1 = self:createLine(length)
    line1:setPosition(cc.p(data.lineStart.x, data.lineEnd.y))
    -- line1:setRotation(0)
    self:addChild( line1 )

    length = math.abs(data.lineStart.y - data.lineEnd.y)
    local line2 = self:createLine(length)
    line2:setPosition( cc.p(data.lineStart.x, data.lineStart.y) )
    line2:setRotation(90)
    self:addChild( line2 )

    local lineCorner = CCLoadSprite:createSprite("area_corner.png")
    lineCorner:setPosition( cc.p(data.lineStart.x, data.lineEnd.y) )
    lineCorner:setRotation(180)
    self:addChild( lineCorner )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 下 折 左                                                              *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createBottomLeft(data)
    local length = data.lineStart.x - data.lineEnd.x
    local line1 = self:createLine(length)
    line1:setPosition(cc.p(data.lineStart.x, data.lineEnd.y))
    line1:setRotation(180)
    self:addChild( line1 )

    length = data.lineStart.y - data.lineEnd.y
    local line2 = self:createLine(length)
    line2:setPosition( cc.p(data.lineStart.x, data.lineStart.y) )
    line2:setRotation(90)
    self:addChild( line2 )

    local lineCorner = CCLoadSprite:createSprite("area_corner.png")
    lineCorner:setPosition( cc.p(data.lineStart.x, data.lineEnd.y) )
    lineCorner:setRotation(90)
    self:addChild( lineCorner )
end

--[[********************************************************************************************
* createUp -- 创建连线 方向 自由角度                                                              *
*                                                                                              *
 * PARMA:                                                                                      *
 *       data : 连线数据                                                                        *
 *                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeLine:createDiagonal(data)
    local x = math.abs(data.lineStart.x - data.lineEnd.x)
    local y = math.abs(data.lineStart.y - data.lineEnd.y)
    local z = math.sqrt(x*x + y*y)
    local angle = 180 - math.round(math.asin(y/z) / math.pi*180)
    
    local length = z
    local line = self:createLine(length)
    line:setPosition(data.lineStart)
    line:setRotation(angle)
    self:addChild( line )
end

return ArkhamFactoryAreaNodeLine