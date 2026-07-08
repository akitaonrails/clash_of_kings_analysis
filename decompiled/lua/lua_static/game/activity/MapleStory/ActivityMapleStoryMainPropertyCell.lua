local ActivityMapleStoryMainPropertyCell = class("ActivityMapleStoryMainPropertyCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryMainPropertyCell.__index = ActivityMapleStoryMainPropertyCell

function ActivityMapleStoryMainPropertyCell:create()
	local view = ActivityMapleStoryMainPropertyCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryMainPropertyCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryMainPropertyCell:ctor()
    --self.unlock = true
end

function ActivityMapleStoryMainPropertyCell:initView()
	-- local scrollView = cc.ScrollView:create()
    -- scrollView:setViewSize(CCSize(400, 40))
    -- scrollView:setContentSize(CCSize(400, 40))
    -- scrollView:ignoreAnchorPointForPosition(true)
    -- scrollView:setPosition(cc.p(self.ui.m_lblText:getPositionX(), 0))
    -- scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    -- -- scrollView:setClippingToBounds(false)
    -- -- scrollView:setBounceable(false)
    -- self.ui.m_lblText:getParent():addChild(scrollView)
    -- self.m_scrollView = scrollView

	-- self.ui.m_lblText:setString("")
	-- self.lblTxt = cc.LabelTTF:create("", "Helvetica", 20)
	-- self.lblTxt:setColor(cc.c3b(150,137,109))
	-- self.lblTxt:setPosition(cc.p(0, 10))
	-- self.lblTxt:ignoreAnchorPointForPosition(false)
	-- self.lblTxt:setAnchorPoint(cc.p(0, 0.5))
	-- self.lblTxt:setString("")
	-- scrollView:addChild(self.lblTxt)
	self.ui.m_lblText:setString("")
end

function ActivityMapleStoryMainPropertyCell:refreshCell(info)
    if next(info) then
		for k, v in pairs(info) do
			local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(k))
			local value = DataController.LuaEffectController:getEffectFormatStr(k, v)
			self.ui.m_lblText:setString(desc)
			self.ui.m_lblNum:setString(value)
		end
    end
end

return ActivityMapleStoryMainPropertyCell