local ActivityMapleStoryPropertyDlgCell1 = class("ActivityMapleStoryPropertyDlgCell1", function()
    return cc.Layer:create()
end)

ActivityMapleStoryPropertyDlgCell1.__index = ActivityMapleStoryPropertyDlgCell1

function ActivityMapleStoryPropertyDlgCell1:create()
	local view = ActivityMapleStoryPropertyDlgCell1.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryPropertyDlgCell1_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryPropertyDlgCell1:ctor()
    
end

function ActivityMapleStoryPropertyDlgCell1:initView()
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

function ActivityMapleStoryPropertyDlgCell1:refreshCell(info)
    if next(info) then
		
		if info.level then 
			self.ui.m_lblText:setString("LV."..info.level)
		else
			-- body
			self.ui.m_lblText:setString("")
		end 

		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(info.name))
		local value = DataController.LuaEffectController:getEffectFormatStr(info.name, info.value)
		self.ui.m_lblName:setString(desc)
		self.ui.m_lblNum:setString(value) 
        -- for k, v in pairs(info) do
		-- 	local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(k))
		-- 	local value = DataController.LuaEffectController:getEffectFormatStr(k, v)
		-- 	self.ui.m_lblText:setString(desc)
		-- 	self.ui.m_lblNum:setString(value)
		-- end
    end
end

return ActivityMapleStoryPropertyDlgCell1