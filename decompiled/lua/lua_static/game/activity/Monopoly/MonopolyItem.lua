-- @Author: yanwei
-- @Date: 2022-06-27 14:12:14
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-27 14:12:14
-- 大富翁地格
local MonopolyItem = class('MonopolyItem', cc.Node)

function MonopolyItem:create(idx)
    local item = MonopolyItem.new()
    CCBLoadFile('MonopolyItem', item)
    item:initView(idx)
    return item
end

function MonopolyItem:initView(idx)
    self.control = MonopolyController:getInstance()
    self.m_idx = idx --下标
    self.m_multBig = self.control:getActivityPanelByProp('para11')
    self.m_multBig = tonumber(self.m_multBig) --高亮的倍率
    local itemId = self.control:getActivityPanelByProp('para9')
    utils.resetItemIcon(self.m_sprItem,itemId)

    self.m_bonusSpine = nil
    self.m_shuaxinSpine = nil
end

function MonopolyItem:refreshItem(info, ani)
    self.m_info = info
    self:changeStyle()

    if ani then
        if self.m_idx~=1 then
            self:playShuaxin()
        end
    end
end

function MonopolyItem:changeStyle()
    -- 修改样式
    self.m_nodeReward:setVisible(self.m_idx>1)
    local multiplier = tonumber(self.m_info.multiplier)
    local icon = 'monopoly_dafuweng01'
    local color = 'lan'
    if self.m_idx == 1 then
        icon = 'monopoly_dafuweng03'
    elseif multiplier>=self.m_multBig then
        -- 高倍率
        icon = 'monopoly_dafuweng02'
        color = 'hong'
        self:playBonus(true)
    else
        self:playBonus(false)
    end
    self.m_bg:setSpriteFrame(CCLoadSprite:loadResource(icon..'.png'))
    if self.m_idx>1 then
        self.m_nodeNum:removeAllChildren()
        local root = cc.Node:create()
        self.m_nodeNum:addChild(root)
        local width = 0
        local cellWidth = 15
        local str = self.m_info.multiplier
        str = 'x'..str
        for i = 1, string.len(str) do
            local c = string.charAt(str, i)
            local spr = self:getFontSpr(c, color)
            root:addChild(spr)
            spr:setPositionX(width)
            width = width+cellWidth
        end
        root:setPositionX(-width/2)
    end
end

function MonopolyItem:getFontSpr(str, color)
    local path = table.concat({'monopoly_',color,str,'.png'}, '')
    local spr = CCLoadSprite:createSprite(path)
    spr:setAnchorPoint(cc.p(0, 0.5))
    return spr
end

function MonopolyItem:playBonus(play)
    -- 播放bonus动画
    if play and not self.m_bonusSpine then
        local animationObj = utils.createSpine('monopoly_bonus_face')
        if animationObj then
            animationObj:setToSetupPose()
            self.m_animNode2:addChild(animationObj)
            animationObj:setPositionY(13)
            animationObj:setAnimation(0, "animation", true)
        end
        self.m_bonusSpine = animationObj
    end
    if self.m_bonusSpine then
        self.m_bonusSpine:setVisible(play)
    end
end

function MonopolyItem:playShuaxin()
    -- 播放刷新地格动画
    if not self.m_shuaxinSpine then
        local animationObj = utils.createSpine('monopoly_shuaxin_face')
        if animationObj then
            animationObj:setToSetupPose()
            self.m_animNode:addChild(animationObj)
            animationObj:setPositionY(10)
        end
        self.m_shuaxinSpine = animationObj
    end
    if self.m_shuaxinSpine then
        self.m_shuaxinSpine:setToSetupPose()
        self.m_shuaxinSpine:setVisible(true)
        self.m_shuaxinSpine:setAnimation(0, "animation", false)
    end
end

function MonopolyItem:getCenterPos()
    local posx,posy = self:getPosition()
    local posx1,posy2 = self.m_nodeCenter:getPosition()
    return posx+posx1,posy+posy2
end

return MonopolyItem