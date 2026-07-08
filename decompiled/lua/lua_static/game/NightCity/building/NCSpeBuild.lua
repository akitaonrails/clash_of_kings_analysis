-- @Author: yanwei
-- @Date: 2021-07-16 17:14:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-16 17:14:32
-- 特殊建筑
local NightCityScene = require('game.NightCity.NightCityScene')
local NCSpeBuild = class('NCSpeBuild', cc.Node)

function NCSpeBuild:ctor(buildingKey)
    self.m_buildingKey = buildingKey
    self:initBuild(buildingKey)
end

function NCSpeBuild:initBuild(buildingKey)
    -- buildingKey id*1000+pos;
    self.m_buildConfig = NCSpeBuildingConfig[buildingKey]
    local ccbPath = 'NCSpeBuild_8880001'
    local pic = 'pic8880001_2'
    if self.m_buildConfig then
        pic = 'pic'..buildingKey..'_2'
        ccbPath = 'NCSpeBuild_'..buildingKey
    end
    CCBLoadFile(ccbPath, self)
    self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", pic..'.png'))
    registerNodeEventHandler(self)
    self.m_nightCityScene = NightCityScene:getInstance()
    self:setUnselect()
end

function NCSpeBuild:onEnterFrame(dt)
    if self.m_buildState then
        self.m_buildState:onEnterFrame(dt)
    end
end

function NCSpeBuild:setSelect()
    -- 选中
    self.m_spr:setOpacity(255)
end

function NCSpeBuild:setUnselect()
    -- 取消选中
    self.m_spr:setOpacity(0)
end

function NCSpeBuild:playShadow()
    self:setUnselect()
    local fadeIn = cc.FadeIn:create(0.5)
    local fadeOut = cc.FadeOut:create(0.5)
    
    local seq = cc.Sequence:create(fadeIn, fadeOut)
    if self.m_spr then
        self.m_spr:runAction(CCRepeatForever:create(seq))
    end
end

function NCSpeBuild:stopShadow()
    if self.m_spr then
        self.m_spr:stopAllActions()
    end
    self:setUnselect()
end

function NCSpeBuild:getMainSize()
    -- 建筑真正的size
    return self.m_mainNode:getContentSize()
end

function NCSpeBuild:addFunBuildName()
    -- 建筑名字
    if self.m_buildName then
        self.m_buildName:removeFromParent()
        self.m_buildName = nil
    end
    local name = self.m_buildConfig.name

    local NCFunBuildName = Drequire('game.NightCity.building.NCFunBuildName')
    self.m_buildName = NCFunBuildName:create(getLang(name))
    local parent = self.m_nightCityScene:getBuildNameBgLayer()
    parent:addChild(self.m_buildName)

    local x, y = self:getParent():getPosition()
    local size = self:getMainSize()
    self.m_buildName:setPosition(x, y + size.height / 2 + 88)
end

function NCSpeBuild:showName(show)
    if self.m_buildName then
        self.m_buildName:setVisible(show)
    end
end

function NCSpeBuild:addFunBuildState()
    -- 建筑状态
    self:removeFunBuildState()
    self.m_buildState = NCFunBuildController:getInstance():createSpeBuildState(self.m_buildingKey, self)
    local parent = self.m_nightCityScene:getBuildStateLayer()
    parent:addChild(self.m_buildState)
    self.m_buildState:setPosition(self:getParent():getPosition())
end

function NCSpeBuild:removeFunBuildState()
    if self.m_buildState then
        self.m_buildState:removeFromParent()
        self.m_buildState = nil
    end
end

function NCSpeBuild:onTouchBegan(x, y)
    -- 判断点击
    if isTouchInside(self.m_touchNode, x, y) then
        return true
    end
end

function NCSpeBuild:onTouchMoved(x, y)
end

function NCSpeBuild:onTouchEnded(x, y)
    -- 判断点击
    if isTouchInside(self.m_touchNode, x, y) then
        -- 直接点击
        if self.m_buildState and self.m_buildState:isCanClick() then
            self.m_buildState:onClickState()
            return
        end
        -- 展示菜单
        self:onClickSelf()
    end
end

function NCSpeBuild:onClickSelf()
    -- check open
    local open = true
    if self.m_buildConfig.isOpen then
        open = self.m_buildConfig.isOpen()
    end
    if not open then
        return
    end
    self:playShadow()
    NightCityController:getInstance():trigger(NightCityEvents.TouchEndBuild, ccp(self:getParent():getPosition()), self.m_buildingKey, true)
end

function NCSpeBuild:onEnter()
    self:addFunBuildName()
    self:addFunBuildState()
end

function NCSpeBuild:onExit()
    
end

function NCSpeBuild:onCleanUp()
    -- 销毁建筑管理的节点
end

return NCSpeBuild