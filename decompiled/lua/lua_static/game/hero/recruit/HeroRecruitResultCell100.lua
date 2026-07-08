--[[
    英雄多卡池招募：结果单元格
	2021.5.11	Awen
]]

local HeroRecruitResultCell100 = class("HeroRecruitResultCell100", function() return cc.Layer:create() end )

local touchDelta = 100  -- 点触生效距离

function HeroRecruitResultCell100.create(config)
    local ret = HeroRecruitResultCell100.new()
    Drequire("game.hero.recruit.HeroRecruitResultCell100_ui"):create(ret)
    ret:initView(config)
    return ret
end

function HeroRecruitResultCell100:initView(config)
   self:refreshCell(config)
   self:showAnim()
end

function HeroRecruitResultCell100:addParticle(color)
    if color == 5 then
        for i=1,2 do
            local particle = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/QueueGlow_'..i)
            if particle then
               self.ui.m_nodeIcon:addChild(particle)
            end
        end
    end
end

function HeroRecruitResultCell100:refreshCell(config)
    self.ui.m_nodeIcon:setScale(1.0)
    self.ui.m_nodeIcon:setVisible(true)
    self.ui.m_labelCount:setVisible(true)
    self.ui.m_labelName:setVisible(true)
    -- body
    if config then
        self.ui.m_nodeIcon:removeAllChildren()
        if config.heroId then
            local heroInfo = HeroManager.getHeroInfoById(config.heroId)
            if heroInfo then
                local colorName = 'bai'
                local color = atoi(heroInfo.type)
                if color == 1 then colorName = 'cheng'
                elseif color == 2 then colorName = 'lv'
                elseif color == 3 then colorName = 'lan'
                elseif color == 4 then colorName = 'zi'
                elseif color == 5 then colorName = 'huang'
                end
                colorName = string.format("BG_yingxiongpinzhikuang_%s.png", colorName)
                local colorBg = CCLoadSprite:createSprite(colorName)
                colorBg:setScale(1.5)
                self.ui.m_nodeIcon:addChild(colorBg)
    
                local head = HeroManager.createHeroHead(config.heroId)
                if head then
                    head:setScale(0.7)
                    head:setAnchorPoint(cc.p(0.5, 0.5))
                    self.ui.m_nodeIcon:addChild(head)
                end
                self:addParticle(color)
                -- 设置名称
                self.ui.m_labelName:setString(getLang(heroInfo.name))
            end
        else
            local itemColor = CCCommonUtilsForLua:getPropById(config.itemId, "color")
            local colorName = 'bai'
            local color = math.min(math.max(atoi(itemColor) , 0) , 5)
            -- 因为英雄的背景道具背景规则不一致，需要重新匹配，背景以英雄为准
            -- 英雄：012345，白橙绿蓝紫金
            -- 道具：012345，白绿蓝紫橙金
            if color == 1 then colorName = 'lv'
            elseif color == 2 then colorName = 'lan'
            elseif color == 3 then colorName = 'zi'
            elseif color == 4 then colorName = 'cheng'
            elseif color == 5 then colorName = 'huang'
            end
            colorName = string.format("BG_yingxiongpinzhikuang_%s.png", colorName)
            local colorBg = CCLoadSprite:createSprite(colorName)
            colorBg:setScale(1.5)
            self.ui.m_nodeIcon:addChild(colorBg)

            -- 添加图标
            local pic = CCCommonUtilsForLua:call("getIcon", config.itemId)
            if string.isNilOrEmpty(pic) == false then
                local spr = CCLoadSprite:createSprite(pic)
                self.ui.m_nodeIcon:addChild(spr)
            end
            self:addParticle(color)
            self.ui.m_labelCount:setString("x" .. config.count)
            -- 设置名称
            self.ui.m_labelName:setString(CCCommonUtilsForLua:call("getNameById", config.itemId))
        end

       
    end
end

function HeroRecruitResultCell100:showAnim()
    self.ui.m_nodeIcon:setVisible(false)
    self.ui.m_labelCount:setVisible(false)
    self.ui.m_labelName:setVisible(false)
    self.ui.m_nodeIcon:stopAllActions()

    local targetScale =  1
    self.ui.m_nodeIcon:runAction(cc.Sequence:create(
        cc.ScaleTo:create(0.01, targetScale + 3),
        cc.Spawn:create(cc.Show:create(), cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, targetScale))),
        cc.CallFunc:create(function()
            if size == 1 then
                local offset = 30
                self.ui.m_labelCount:setPositionY(self.ui.m_labelCount:getPositionY() - offset)
                self.ui.m_labelName:setPositionY(self.ui.m_labelName:getPositionY() - offset)
            end
            self.ui.m_labelCount:setVisible(true)
            self.ui.m_labelName:setVisible(true)
        end)
    ))
end

return HeroRecruitResultCell100
