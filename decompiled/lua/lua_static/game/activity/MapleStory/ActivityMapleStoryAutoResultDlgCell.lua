local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryAutoResultDlgCell = class("ActivityMapleStoryAutoResultDlgCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryAutoResultDlgCell.__index = ActivityMapleStoryAutoResultDlgCell

function ActivityMapleStoryAutoResultDlgCell:create()
	local view = ActivityMapleStoryAutoResultDlgCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryAutoResultDlgCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryAutoResultDlgCell:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_banner_face")
end

function ActivityMapleStoryAutoResultDlgCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function ActivityMapleStoryAutoResultDlgCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function ActivityMapleStoryAutoResultDlgCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        if self.ui.m_touchNode:isVisible() and isTouchInsideVis(self.ui.m_touchNode, x, y) then
			
        end
    end
end

function ActivityMapleStoryAutoResultDlgCell:refreshCell(data, idx)
    self.data = data
    if next(self.data) then
        self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("loadResource", data.icon .. "_icon.png"))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 94, true)

        self.ui.m_lblCount:setString(tostring(data.num))
    end
end

return ActivityMapleStoryAutoResultDlgCell