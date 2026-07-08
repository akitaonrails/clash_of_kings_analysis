--[[
    英雄多卡池招募：卡池上Item单元格
	2021.5.11	Awen
]]

local HeroRecruitItemCell = class("HeroRecruitItemCell", function() return cc.Layer:create() end )

local touchDelta = 100  -- 点触生效距离

function HeroRecruitItemCell:create()
    local ret = HeroRecruitItemCell.new()
    Drequire("game.hero.recruit.HeroRecruitItemCell_ui"):create(ret)
    ret:registerTouch()
    return ret
end

function HeroRecruitItemCell:refreshCell(info, idx)
    self.info = info
    self.canSelect = info.canSelect
    
    LibaoCommonFunc.createRewardItemTouchNode({
        reward = info,
        iconNode = self.ui.m_nodeItem,
        iconSize = 70,
        beTouch = not self.canSelect,
    })

    if self.canSelect then
        self.ui.m_sprSelectFrame:setVisible(true)
        self.ui.m_sprSelect:setVisible(self.info.isSelected)
    end
    self.ui.m_sprFrame:setVisible(self.info.showFrame == true)
end

function HeroRecruitItemCell:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
            self:onTouchEnded(x, y)
        end
    end
    
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
end

function HeroRecruitItemCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_bg, x, y) 
    and self.canSelect then
        self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function HeroRecruitItemCell:onTouchEnded(x, y)
	if self.m_tp and ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
    if self.canSelect then
        local tbl = {
            wishHeroId = self.info.value.id
        }
        self.info.isSelected = not self.info.isSelected
        self.ui.m_sprSelect:setVisible(self.info.isSelected)
        gNotifierCenter:trigger("HeroRecruitSetWishPool:refreshView", tbl)
    end
end

return HeroRecruitItemCell
