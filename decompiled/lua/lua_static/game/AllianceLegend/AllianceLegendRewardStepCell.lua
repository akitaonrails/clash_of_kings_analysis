local AllianceLegendRewardStepCell = class("AllianceLegendRewardStepCell", function()
        return cc.Layer:create()
    end
)

AllianceLegendRewardStepCell.__index = AllianceLegendRewardStepCell


function AllianceLegendRewardStepCell:create(idx)
	local cell = AllianceLegendRewardStepCell.new()
	Drequire("game.AllianceLegend.AllianceLegendRewardStepCell_ui"):create(cell)
	if cell:initView(idx) == false then
      return nil
    end
	return cell 
end

function AllianceLegendRewardStepCell:initView( idx )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false) 
	return true
end

function AllianceLegendRewardStepCell:refreshCell( info, idx )
	self.m_info = info
    -- dump(self.m_info, "AllianceLegendRewardStepCell:refreshCell")
    local prePoint = self.m_info.prePoint or 0 
    local curPoint = self.m_info.curPoint
    local userPoint = self.m_info.userPoint
    self.ui.m_curPointLbl:setString(tostring(curPoint))
    MyPrint("llianceLegendRewardStepCell:refreshCell", idx, prePoint, curPoint, userPoint)
    if userPoint > curPoint then
        self.ui.m_curIcon:setVisible(false)
        self.ui.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangkaijin.png"))
        self.ui.m_progress:setVisible(true)
        self.ui.m_progress:setScaleX(1)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardBg, false)
    elseif userPoint <= curPoint and userPoint >= prePoint then 
        self.ui.m_curIcon:setVisible(true)
        -- CCSafeNotificationCenter:call("postNotification", "refresh_alliance_legend_reward")
        self.ui.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangjin.png"))
        -- 进度条
        local offset = curPoint - prePoint
        local length = (userPoint - prePoint)/offset 
        if length > 0 then
            self.ui.m_progress:setVisible(true)
            self.ui.m_progress:setScaleX(length)
        else
            self.ui.m_progress:setVisible(false)
        end
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardBg, false)
    else
        self.ui.m_curIcon:setVisible(false)
        self.ui.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangjin.png"))
        self.ui.m_progress:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardBg, true)
    end
end


function AllianceLegendRewardStepCell:onTouchBegan( x,y )

end
function AllianceLegendRewardStepCell:onTouchEnded( x,y )

end

function AllianceLegendRewardStepCell:onEnter()

end

function AllianceLegendRewardStepCell:onExit()
end



return AllianceLegendRewardStepCell