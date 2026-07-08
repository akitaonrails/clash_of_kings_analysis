local MAFQuizView = class("MAFQuizView", function()
	return cc.Layer:create()
end)


function MAFQuizView:create()
	local view = MAFQuizView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "MidAutumnFestival_face")
	Drequire("game.activity.MidAutumnFestival.MAFQuizView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function MAFQuizView:initView()


	self:updateUI()
	local obj = ActivityController:call("getActObj", "57254")
	if obj == nil then 
		self.ui.m_gotoBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("146337"))
		
	else
		local rewardIds = obj:getProperty("rewardIds")
		dump(rewardIds,"sdfsdgfdg")
		local listData = {}
		for i=1, #rewardIds do
			local listObj = {}
			listObj.quiz = true
			listObj.itemId = tostring(rewardIds[i])
			listData[#listData+1] = listObj
		end
		self.ui:setTableViewDataSource("m_listTableView", listData)
	end
	
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_listNode:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang("4249734"), "Helvetica", 18, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
	return true
end

function MAFQuizView:onEnter()

end

function MAFQuizView:onExit()

end

function MAFQuizView:updateUI()

end

function MAFQuizView:onClickGoto()
	-- local view = Drequire("game.QuestionActivity.ActivityQuestionView").create("57254")
	-- PopupViewController:addPopupView(view)
	myRequire("game.CommonPopup.ActivityViewPlus")
	local view = ActivityViewPlus.create("57254")
	PopupViewController:call("addPopupView", view)
end

function MAFQuizView:setReward(rewardId)

end

return MAFQuizView