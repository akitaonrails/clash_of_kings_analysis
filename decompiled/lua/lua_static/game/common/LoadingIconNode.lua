--[[ 
    加载图标动画
 ]]
local LoadingIconNode = class("LoadingIconNode", function() return cc.Node:create() end)

function LoadingIconNode.create()
	local node = LoadingIconNode.new()
	node:initNode()
	return node
end

function LoadingIconNode:initNode()
    self.m_sprBg = CCLoadSprite:createSprite("loading_icon_bg.png")
    self:addChild(self.m_sprBg)

    self.m_sprIcon1 = CCLoadSprite:createSprite("loading_icon_1.png")
    self:addChild(self.m_sprIcon1)

    local spr_icon2 = CCLoadSprite:createSprite("loading_icon_2.png")
    spr_icon2:setPositionY(-20)
    self:addChild(spr_icon2)

    self:setVisible(false)
end

function LoadingIconNode:showAnim()
    self:setVisible(true)
    
    self.m_sprBg:stopAllActions()
    self.m_sprBg:runAction(cc.RepeatForever:create(
        cc.Sequence:create(
            cc.RotateTo:create(1.5, 720)
        )
    ))

    self.m_sprIcon1:stopAllActions()
    local time = 0.8
    self.m_sprIcon1:runAction(cc.RepeatForever:create(
        cc.Sequence:create(
            cc.Spawn:create(
                cc.EaseExponentialOut:create(cc.MoveTo:create(time, ccp(0, 7))),
                cc.FadeTo:create(time, 255)
            ),
            cc.Spawn:create(
                cc.EaseSineIn:create(cc.MoveTo:create(time, ccp(0, -2))),
                cc.FadeTo:create(time, 150)
            )
        )
    ))
end

function LoadingIconNode:hideAnim()
    self:setVisible(false)
    self.m_sprBg:stopAllActions()
    self.m_sprIcon1:stopAllActions()
end

return LoadingIconNode