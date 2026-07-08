-- @Author: yanwei
-- @Date:   2020-09-18 10:40:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-30 10:50:37
--湖中剑某个部位
local SwordPartIconBase = Drequire('game.swordOfKnight.main.SwordPartIconBase')
local SwordPartIconH = class('SwordPartIconH', SwordPartIconBase)
function SwordPartIconH:ctor()
    SwordPartIconBase.ctor(self)
	CCBLoadFile('SOKSwordPartIconH', self)
	self:initNode()
end

function SwordPartIconH:initNode(  )
	self:registerLifeHandler()
	
end

function SwordPartIconH:refresh( ... )
    -- 刷新
    self:showStarts(6, 3)
end

function SwordPartIconH:showStarts( total, now )
	-- 展示星级
	local down = "ICON_xingxing02.png"
    local up = "ICON_xingxing01.png"
    local scale = 0.3
    local iconWidth = 16
    local space = 0
    local tWidth = total*iconWidth+total*space
    local start = -tWidth/2+iconWidth/2
    for i = 0, total-1 do
    	local idx = i+1
    	local posX = start+(iconWidth+space)*i
    	local spr = self.m_nodeStar:getChildByName('down_'..idx)
    	if not spr then
    		Dprint('createStar1')
    		spr = CCLoadSprite:createSprite(down)
    		spr:setScale(0.3)
    		self.m_nodeStar:addChild(spr)
    		spr:setName('down_'..idx)
    	end
    	spr:setPositionX(posX)
    	--up m_node
    	spr = self.m_nodeStar:getChildByName('up_'..idx)
    	if idx<=now then
    		if not spr then
    			Dprint('createStar2')
    			spr = CCLoadSprite:createSprite(up)
    			spr:setScale(0.3)
	    		self.m_nodeStar:addChild(spr)
	    		spr:setName('up_'..idx)
    		end
    		spr:setPositionX(posX)
    		spr:setVisible(true)
    	else
    		if spr then
    			spr:setVisible(false)
    		end
    	end
    end
end

function SwordPartIconH:onClickSelf(  )
	--湖中剑升星
    local view = Drequire("game.swordOfKnight.main.SOKHPartUpgradeView").new(self.m_info)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function SwordPartIconH:onEnter(  )
	
end

function SwordPartIconH:onExit(  )
	
end

return SwordPartIconH