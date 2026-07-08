

local KingdomMilepostStageRewardView = class("KingdomMilepostStageRewardView",  function( )
    return PopupBaseView:create()
end)

function KingdomMilepostStageRewardView:create(data)
    local view = KingdomMilepostStageRewardView.new()
    Drequire("game.KingdomMilepost.stagereward.KingdomMilepostStageRewardView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
    return nil
end

function KingdomMilepostStageRewardView:initView(data)
    self.data = data

    --683916	完成度与评级：
    self.ui.m_title2:setString(getLang("683916"))
    --683917	任务根据完成度直接评级，完成度最多计200%。\n里程碑阶段评级，为累加进度/任务总数，取均值。完成度越高，阶段奖励越高。
    self.ui.m_des:setString(getLang("683917"))

    --rewardStatus	int		阶段奖励领奖状态 0 未领奖 1 能领奖 2 已领奖
    if data.rewardStatus==0 or data.rewardStatus==2 then 
        self.ui.m_getRewardBtn:setEnabled(false)
    else
        self.ui.m_getRewardBtn:setEnabled(true)
    end
    if data.rewardStatus==0 or data.rewardStatus==1 then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("561018"))--561018=领取
    else 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("45005633"))--45005633=已领取
    end

    --进度条中的星星进度
    dump(data)
    self.ui.m_p1:setString( tostring(data.stage_grade[1].needProgress).."%" )
    self.ui.m_p2:setString( tostring(data.stage_grade[2].needProgress).."%" )
    self.ui.m_p3:setString( tostring(data.stage_grade[3].needProgress).."%" )

    --multiple	String		奖励倍率小数 1.0
    self.ui.m_multipleLabel:setString(getLang("683948"))
    self.multipleLabel = Drequire("game.components.SimpleBitmapLabel").new()
    self.multipleLabel:setFontPrefix("wangguorenwu_biaoqian_")
    self.multipleLabel:setSpace(-10)
    self.ui.m_mul:addChild( self.multipleLabel )

    local multiple = "?"
    if data.status == 2 then 
        self.ui.m_mul:setPosition(cc.p(160, -38))
        multiple = "x"..tostring(data.multiple*100).."%"
    else
        self.ui.m_mul:setPosition(cc.p(174, -64))
    end
    self.multipleLabel:setString( multiple )

    --奖励物品列表
    registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
    self:justUpdateRewardIcon()
    
    local function onTouch(eventType, x, y)
        if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)

    self.ui.m_touchLayer2:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer2:setTouchEnabled(true)
    self.ui.m_touchLayer2:setSwallowsTouches(true)

    local size = self:getContentSize()
    self.ui.m_touchLayer2:setPositionY((size.height - 780)/2)
    return true
end

function KingdomMilepostStageRewardView:onTouchBegan(x, y)
	self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer2,x,y) then
        self.touchType = 1
        self.touchPoint = ccp(x, y)
        return true
    end  
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
        self.touchPoint = ccp(x, y)
    end    
	return true
end

function KingdomMilepostStageRewardView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInside(self.ui.m_touchLayer2,x,y) and self.touchType == 1 then
        return
    end
    if isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType == 1 then
        self:call("closeSelf")
    end
end

function KingdomMilepostStageRewardView:justUpdateRewardIcon()
    local  rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardid))
    if  table.isNilOrEmpty(rewards) then
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardid)
    else
        self.ui:setTableViewDataSource("m_rewardList", rewards)
        unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    end
end

function KingdomMilepostStageRewardView:onGetRewardClick()
    KingdomMilepostController.getInstance():getReqGetStageReward(self.data.stage, function()
        self.ui.m_getRewardBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("45005633"))--45005633=已领取
    end)
end

return KingdomMilepostStageRewardView