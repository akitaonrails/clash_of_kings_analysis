-- @Author: yanwei
-- @Date: 2021-05-17 17:49:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-17 17:49:11
-- 建筑名字
local NCFunBuildName = class('NCFunBuildName', cc.Node)

function NCFunBuildName:create(msg)
    local node = NCFunBuildName.new()
    node:initName(msg)
    return node
end

function NCFunBuildName:initName(msg)
    self.m_msg = msg
    registerNodeEventHandler(self)

    local namebg = CCLoadSprite:createSprite("night_city_build_name_bg.png");
    namebg:setScale(1.6)
    self:addChild(namebg)

    local name = CCLabel:create()
    name:setSystemFontSize(24)
    name:setDimensions(200, 0)
    name:setAnchorPoint(ccp(0.5, 0.5))
    name:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    name:setVerticalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    name:setString(msg)
    self:addChild(name)
    local nameTmpHeight = name:getContentSize().height
    if nameTmpHeight > 30 then
        namebg:setScaleY(3.2)
    end
    self:setVisible(true)
end

function NCFunBuildName:onShow()
    self:setVisible(true)
end

function NCFunBuildName:onHide()
    self:setVisible(false)
end

function NCFunBuildName:onEnter()
    
end

function NCFunBuildName:onExit()
    -- body
end

return NCFunBuildName