-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 王座节点
local ThroneRebuildUI = class("ThroneRebuildUI", cc.Node)

function ThroneRebuildUI:ctor()
    self:initSelf()
end

function ThroneRebuildUI:initSelf()
    local node = cc.Node:create()
    self:addChild(node)
    local pic = 'ThroneRebuild_throne.png'
    local spr = CCLoadSprite:call("createSprite", pic)
    if spr then
        spr:setPosition(ccp(0,25))
        spr:setScale(1.2)
        node:addChild(spr)
    end
end

return ThroneRebuildUI