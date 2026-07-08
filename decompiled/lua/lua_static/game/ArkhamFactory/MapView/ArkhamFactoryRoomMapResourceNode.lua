--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                            区域 房间地图 顶部资源icon + 数量 组件                                *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryRoomMapResourceNode = class("ArkhamFactoryRoomMapResourceNode", cc.Node)

--[[********************************************************************************************
* initView -- 初始化视图                                                                        *
*                                                                                             *
* PARMA:                                                                                      *
*       type : 资源类型                                                                        *
*       maxHeight : 组件整体高度                                                                *
*       iconHeight: icon的高度                                                                 *
*       labelFontSize: 数量文本的字体大小                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapResourceNode:initView(type, maxHeight, iconHeight, labelFontSize)
    self.type = type
    self.iconHeight = iconHeight
    self.initIcon = false

    local y = maxHeight/2
    self.icon = CCLoadSprite:call("createSprite",  ArkhamFactoryController:getResourceIconByType(type)..".png")
    self.icon:setPosition(y, y)
    local curWidth = self.icon:getContentSize().width
    self.icon:setScale(self.iconHeight/curWidth)
    self:addChild(self.icon)

    self.titleLabel = cc.Label:createWithSystemFont("", "Helvetica", labelFontSize, cc.size(0.0,0))
    -- self.titleLabel:setColor(cc.c3b(113, 113, 113))
    self.titleLabel:setAnchorPoint(cc.p(0, 0.5))
    self.titleLabel:setPosition(y+iconHeight/2+10, y)
    self:addChild(self.titleLabel)
end

--[[********************************************************************************************
* updateView -- 更新视图                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapResourceNode:updateView()
    local num = ArkhamFactoryController:getResourceNumByType(tostring(self.type))
    self.titleLabel:setString(CC_ITOA_K(tonumber(num)))
end

--[[********************************************************************************************
* getMaxWidth -- 获取当前组件的整体宽度                                                           *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapResourceNode:getMaxWidth()
    return self.titleLabel:getPositionX() + self.titleLabel:getContentSize().width
end

return ArkhamFactoryRoomMapResourceNode