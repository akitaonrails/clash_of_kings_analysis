--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     区域 房间地图 房间走廊                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomLinkNode = class("RoomLinkNode", cc.Node)

--[[********************************************************************************************
 * initView -- 设置房间走廊 视图                                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       posX         : 走廊的x位置                                                              *
 *       posY         : 走廊的y位置                                                              *
 *       show         : 走廊是否显示                                                             *
 *       direction    : 走廊的方向,1为纵向，2为横向                                                *
 *       targetLength : 目标长度                                                                *
 *                                                                                             *
 *=============================================================================================]]
function RoomLinkNode:initView(posX, posY, show, direction, targetLength)
    -- local bg = ArkhamFactoryController:getSpriteRes("roomlink")
    local bg = CCLoadSprite:call("createScale9Sprite", "room_link_center.png")
    self:addChild( bg )
    self:setPositionX( posX )
    self:setPositionY( posY )
    local targetCenterLength = targetLength + 36
    local scaleX = targetCenterLength / bg:getContentSize().width
    bg:setScaleX(scaleX)

    local left = ArkhamFactoryController:getSpriteRes("room_link_left")
    left:setAnchorPoint(ccp(1, 0.5))
    left:setPositionX(targetCenterLength/-2)
    self:addChild(left)

    local right = ArkhamFactoryController:getSpriteRes("room_link_right")
    right:setAnchorPoint(ccp(0, 0.5))
    right:setPositionX(targetCenterLength/2)
    self:addChild(right)

    if direction == 1 then
        self:setRotation(90)
        self:setPositionY( posY + 6 )
    end
    self.isShow = show
    self:setVisible( show )
end

--[[********************************************************************************************
 * setShow -- 设置走廊是否显示                                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       show : 是否显示                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function RoomLinkNode:setShow(show)
    self.isShow = show
    self:setVisible( show )
end

--[[********************************************************************************************
 * reDraw -- 更具当前数据状态重绘视图                                                              *
 *                                                                                             *
 *=============================================================================================]]
function RoomLinkNode:reDraw()
    self:setVisible( self.isShow )
end

return RoomLinkNode