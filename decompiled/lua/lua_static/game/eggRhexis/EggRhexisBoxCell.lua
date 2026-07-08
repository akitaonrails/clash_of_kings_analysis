local EggRhexisBoxCell = class("EggRhexisBoxCell")

EggRhexisBoxCell.__index = EggRhexisBoxCell
local EggRhexisBoxCell = class("EggRhexisBoxCell", 
	function()
		return cc.TableViewCell:create()
	end
)

function EggRhexisBoxCell:create()
	local view = EggRhexisBoxCell.new()
	Drequire("game.eggRhexis.EggRhexisBoxCell_ui"):create(view,1)
	if view:initView() == true then
		return view
	end
end

function EggRhexisBoxCell:initView()
	self.m_clickCancel = false
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self.m_clickCancel = true
			local scale_factor = 0.6
			self.ui.m_rewardSp:setScale(scale_factor)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self:setContentSize(120,110)
	self.m_index = index
	return true
end

function EggRhexisBoxCell:refreshCell(info, idx)
	if info == nil then 
		return 
	end
	self.m_isCanReward = false
	self.m_data = info
	self.m_index = idx
	self:setBoxStatus()

	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.rwdData = arrayToLuaTable(rwd)
	if #self.rwdData == 0 then 
		GlobalData:call("checkAndRequestRewardData", self.reward_id)
	else
		self:getRewardDetailBack(CCString:create(self.reward_id))
	end

end

function EggRhexisBoxCell:setBoxStatus()
	
	for score,reward in pairs(self.m_data) do 
		self.m_score = score
		self.reward_id = reward
	end
	self.m_isCanReward = false
	self.ui.m_numLabel:setString(self.m_score)
	local score = EggController:getInstance():getInstance():getScore()
	if EggController:getInstance():getInstance():isBoxRewardOpen(self.m_index) == true then 
		self:setBoxOpen()
	elseif tonumber(score) < tonumber(self.m_score) then 
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, true)
	else
		self.m_isCanReward = true
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, false)
	end
end

function EggRhexisBoxCell:onEnter() 
    local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")


    local function onEggSmashingCallBack( ref )--单独杂碎一个蛋就不能全砸了
    	self:setBoxStatus()
    end
    local handler3 = self:registerHandler(onEggSmashingCallBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3,"MSG_SMASHING_EGG_ALL") 
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_SMASHING_EGG")
end

function EggRhexisBoxCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SMASHING_EGG")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SMASHING_EGG_ALL")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function EggRhexisBoxCell:getRewardDetailBack(ref)
	local rwdId = ref:getCString()
	if tonumber(self.reward_id) ~= tonumber(rwdId) then
		return 
	end
	local rwd = GlobalData:call("getCachedRewardData", self.reward_id)
	self.m_rwdData = arrayToLuaTable(rwd)
end

function  EggRhexisBoxCell:onTouchBegan( x,y )

	if touchInside(self, x, y) == true then 
		local scale_factor = 0.6
		self.ui.m_rewardSp:setScale(scale_factor)
		local scale = self.ui.m_rewardSp:getScale()
		local scaleTo = cc.ScaleTo:create(0.2,0.55)
		
		scaleTo:setTag(1234)
		if self.ui.m_rewardSp:getActionByTag(1234) == nil then 
			self.ui.m_rewardSp:runAction(scaleTo)
		end
		self.m_clickCancel = false
		return true
	end
	return false
end

function EggRhexisBoxCell:onTouchEnded( x,y )
	local scale_factor = 1
	local scale = self.ui.m_rewardSp:getScale()
	local scaleTo = cc.ScaleTo:create(0.2,0.6)
	scaleTo:setTag(4321)
	if self.ui.m_rewardSp:getActionByTag(4321) == nil then 
		self.ui.m_rewardSp:runAction(scaleTo)
	end

	if self.m_clickCancel == true then 
		return 
	end
	
	if self.m_isCanReward  == true then 
		self:getBoxReward()
		self:setBoxOpen()
	elseif self.m_rwdData~= nil and #self.m_rwdData > 0 then 
		myRequire("game.CommonPopup.RewardShowView")
		local view = RewardShowView.create(self.m_rwdData, getLang("175400"))
		PopupViewController:call("addPopupView", view)
	end
end

function EggRhexisBoxCell:setBoxOpen( )
	self.m_isCanReward  = false
	self.ui.m_rewardSp:setSpriteFrame("quest_box.png")
	self.ui.m_rewardSp:setScale(0.7)
end

function EggRhexisBoxCell:getBoxReward( ... )
	local command = require("game.command.EggBoxRewardCmd"):create(self.m_index)
	command:send()
	local rwdArr = luaToArray(self.m_rwdData)
	PortActController:call("flyReward", rwdArr, true)
	RewardController:call("retReward", rwdArr)
end

return EggRhexisBoxCell
