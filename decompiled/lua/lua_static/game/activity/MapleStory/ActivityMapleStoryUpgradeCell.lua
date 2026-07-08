local ActivityMapleStoryUpgradeCell = class("ActivityMapleStoryUpgradeCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryUpgradeCell.__index = ActivityMapleStoryUpgradeCell

function ActivityMapleStoryUpgradeCell:create()
	local view = ActivityMapleStoryUpgradeCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryUpgradeCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryUpgradeCell:ctor()
    --self.unlock = true
end

function ActivityMapleStoryUpgradeCell:initView()
	-- local scrollView = cc.ScrollView:create()
    -- scrollView:setViewSize(CCSize(250, 30))
    -- scrollView:setContentSize(CCSize(250, 30))
    -- scrollView:ignoreAnchorPointForPosition(true)
    -- scrollView:setPosition(cc.p(10, 0))
    -- scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    -- -- scrollView:setClippingToBounds(false)
    -- -- scrollView:setBounceable(false)
    -- self.ui.m_lblName:getParent():addChild(scrollView)
    -- self.m_scrollView = scrollView

	self.ui.m_lblName:setString("")
	-- self.lblTxt = cc.LabelTTF:create("", "Helvetica", 18)
	-- self.lblTxt:setColor(cc.c3b(182,158,119))
	-- self.lblTxt:setPosition(cc.p(0, 4))
	-- self.lblTxt:ignoreAnchorPointForPosition(false)
	-- self.lblTxt:setAnchorPoint(cc.p(0, 0.5))
	-- self.lblTxt:setString("")
	-- scrollView:addChild(self.lblTxt)
end

function ActivityMapleStoryUpgradeCell:refreshCell(info)
    if next(info) then
		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(info.effect))
		local curValue = DataController.LuaEffectController:getEffectFormatStr(info.effect, info.cur_num)
		local nextValue = DataController.LuaEffectController:getEffectFormatStr(info.effect, info.next_num)
		self.ui.m_lblName:setString(desc)
		self.ui.m_lblCur:setString(curValue)
		if info.isMax == false then
			self.ui.m_lblNext:setString(nextValue)
			if tonumber(info.next_num) > tonumber(info.cur_num) then
				self.ui.m_sprUp:setVisible(true)
				self.ui.m_lblNext:setColor(ccc3(18, 195, 38))
			else
				self.ui.m_sprUp:setVisible(false)
				self.ui.m_lblNext:setColor(ccc3(182, 158, 119))
			end
		else
			self.ui.m_lblNext:setString("Max")
			self.ui.m_sprUp:setVisible(false)
		end
    end
end

return ActivityMapleStoryUpgradeCell