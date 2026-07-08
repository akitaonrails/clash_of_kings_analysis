-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-24 16:55:35

--[[
    描述:简单红点生成类
]]

local redDot = class("redDot",cc.Node)
utils.redDot = redDot

function redDot:ctor( ... )
    local bg_png,fontSize,fontColor = ...
    bg_png = bg_png or "mail_unread_Icon.png"
    fontSize = fontSize or 14

    local redDotSprite = CCLoadSprite:call("createSprite", bg_png)
    redDotSprite:setScale(0.5)
    self:addChild(redDotSprite)

    self.m_redDotSprite = redDotSprite

    self.m_redDotLabel = cc.LabelTTF:create("", "Helvetica", fontSize)

    if fontColor then
        self.m_redDotLabel:setColor(fontColor)
    end
    self:addChild(self.m_redDotLabel)
end

function redDot:setDotNum( str_num )
    self.m_redDotLabel:setString(tostring(str_num))
end

return redDot