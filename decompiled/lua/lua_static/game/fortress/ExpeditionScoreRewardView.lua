-- 远征积分额外奖励界面
local ExpeditionScoreRewardView = class("ExpeditionScoreRewardView",
	function() 
		return PopupBaseView:create()
	end
)

function ExpeditionScoreRewardView:create(rewardTab1, rewardTab2, titleName)
	local view = ExpeditionScoreRewardView.new()
	Drequire("game.fortress.ExpeditionScoreRewardView_ui"):create(view, 0)
	if view:initView(rewardTab1, rewardTab2, titleName) then
		return view
	end
end

function ExpeditionScoreRewardView:initView(rewardTab1, rewardTab2, titleName)
	self.callBack = nil
	self.ui.m_titleLabel1:setString(getLang("350120"))
	self.ui.m_titleLabel2:setString(titleName or "")
	self:getStarReward(rewardTab1)
	self.ui:setTableViewDataSource("m_listTableView2", rewardTab2)

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	return true
end

function ExpeditionScoreRewardView:getStarReward(rewardStar)
	local rewardArr = string.split(rewardStar, "|")

	local rewards = {}
	local stars = {}
	for i=1, #rewardArr do
		local per = rewardArr[i]
		rewards[i] = atoi(string.split(per, ";")[2])
		stars[i] = atoi(string.split(per, ";")[1])
	end

	local rewardsData = {}
	local function doRefresh()
		self.ui:setTableViewDataSource("m_listTableView1", rewardsData)
	end
	XEvtTimer:getMultiReward(rewards, function()
		for i = 1, #rewards do
			XEvtTimer:getRewardById(rewards[i], function(rwdData)
				for k=1, #rwdData do 
					rwdData[k].maxStar = atoi(FortressController.getInstance().countryData[1].countryStar)
					rwdData[k].star = stars[i]
					table.insert( rewardsData, #rewardsData+1, rwdData[k])
				end				
			end)
		end
		doRefresh()
	end)
end

function ExpeditionScoreRewardView:setCalllBack( call )
	self.callBack = call
end

function ExpeditionScoreRewardView:setButtonTitle( str )
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnGet, str)
end

function ExpeditionScoreRewardView:setMsgLabel1( str )
	self.ui.m_des1:setString(str)
end

function ExpeditionScoreRewardView:setMsgLabel2( str )
	self.ui.m_des2:setString(str)
end

function ExpeditionScoreRewardView:onClickGet()
	if nil ~= self.callBack then
		self.callBack()
	end
	self:call("closeSelf")
end

function ExpeditionScoreRewardView:onCloseBtnClick()
	self:call("closeSelf")
end

function ExpeditionScoreRewardView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_sprBg, x, y) then
		return false
	end
	return true
end

function ExpeditionScoreRewardView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_sprBg, x, y) then
		return
	end
	self:call("closeSelf")
end

return ExpeditionScoreRewardView