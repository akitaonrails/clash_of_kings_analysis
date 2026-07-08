local ActivityMapleStoryPropertyDlgCell = class("ActivityMapleStoryPropertyDlgCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryPropertyDlgCell.__index = ActivityMapleStoryPropertyDlgCell

function ActivityMapleStoryPropertyDlgCell:create()
	local view = ActivityMapleStoryPropertyDlgCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryPropertyDlgCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryPropertyDlgCell:ctor()
    
end

function ActivityMapleStoryPropertyDlgCell:initView()
	-- local scrollView = cc.ScrollView:create()
    -- scrollView:setViewSize(CCSize(350, 40))
    -- scrollView:setContentSize(CCSize(350, 40))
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
end

function ActivityMapleStoryPropertyDlgCell:refreshCell(info)
    if next(info) then
        for k, v in pairs(info) do
			local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(k))
			local value = DataController.LuaEffectController:getEffectFormatStr(k, v)
			self.ui.m_lblText:setString(desc)
			self.ui.m_lblNum:setString(value)
		end
    end
end

return ActivityMapleStoryPropertyDlgCell