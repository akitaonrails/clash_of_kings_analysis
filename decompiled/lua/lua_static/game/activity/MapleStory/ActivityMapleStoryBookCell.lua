local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryBookCell = class("ActivityMapleStoryBookCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryBookCell.__index = ActivityMapleStoryBookCell

function ActivityMapleStoryBookCell:create()
	local view = ActivityMapleStoryBookCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryBookCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryBookCell:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_banner_face")
end

function ActivityMapleStoryBookCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function ActivityMapleStoryBookCell:refreshCell(info)
	self.ui.m_sprSelect:setVisible(false)
	self.data = info
	if next(info) then
		self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("icon_ms_%s.png", info.banner)))
		self.ui.m_lblName:setString(getLang(info.area_name))
		self.ui.m_sprSelect:setVisible(info.select)
		if info.unlock == "1" then
			self.ui.m_sprLock:setVisible(false)
			CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprIcon, false)
		else
			self.ui.m_sprLock:setVisible(true)
			CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprIcon, true)
		end
	end
end

function ActivityMapleStoryBookCell:getData()
	return self.data
end

function ActivityMapleStoryBookCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        return true
    end
    return false
end

function ActivityMapleStoryBookCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function ActivityMapleStoryBookCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        if self.ui.m_touchNode:isVisible() and isTouchInsideVis(self.ui.m_touchNode, x, y) then
			
        end
    end
end

return ActivityMapleStoryBookCell