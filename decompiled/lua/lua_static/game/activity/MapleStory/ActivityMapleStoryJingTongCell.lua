local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryJingTongCell = class("ActivityMapleStoryJingTongCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryJingTongCell.__index = ActivityMapleStoryJingTongCell

function ActivityMapleStoryJingTongCell:create()
	local view = ActivityMapleStoryJingTongCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryJingTongCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryJingTongCell:ctor()
    --self.unlock = true
end

function ActivityMapleStoryJingTongCell:initView()
	
end

function ActivityMapleStoryJingTongCell:refreshCell(cfgInfo)
	self.info = cfgInfo
	self.ui.m_nodeItem:removeAllChildren()
    if next(cfgInfo) then
        for k, v in pairs(cfgInfo) do
			local data = ActivityMapleStoryConfig:getTreasureConfig(k)
			self.ui.m_lblName:setString(getLang(data.name))
		    self.ui.m_lblTimes:setString(getLang("52792724")..v)

			local iconName = data.icon.."_icon.png"
			local spr = CCLoadSprite:createSprite(iconName)
			local sc = 1
			local w = spr:getContentSize().width
			local h = spr:getContentSize().height
			if w > h then
				sc = 84.0/w
			else
				sc = 84.0/h
			end
			spr:setScale(sc)
			spr:setAnchorPoint(cc.p(0.5, 0.5))
			spr:setPosition(cc.p(50, 50))
			self.ui.m_nodeItem:addChild(spr)
        end
    end
end

return ActivityMapleStoryJingTongCell