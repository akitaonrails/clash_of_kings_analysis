-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-19 18:54:00
local DragonWeekReward = class("DragonWeekReward", cc.Layer)
DragonWeekReward.__index = DragonWeekReward

function DragonWeekReward:ctor()
end
   

function DragonWeekReward:create(width,eId)
    local view = DragonWeekReward.new()
    Drequire("game.activity.UserReward.DragonWeekReward_ui"):create(view, 0)
    if view:initView(width,eId) then return view end
end
function DragonWeekReward:onEnter()

end

function DragonWeekReward:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DragonWeekReward:onExit()
  
end

function DragonWeekReward:initView(width,eId)
	width = width or 518
	self.dataController = UserRewardController
	local _precessData = self.dataController:getProgressData(eId)
    if not table.isNilOrEmpty( _precessData ) then
        local pro_len = #_precessData
        local interval = math.max( math.floor( (width - 60) / pro_len) * 0.88,98 )
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, width, interval, 680)
        if _view then
            self.ui.m_progressNode:removeAllChildren()
            self.ui.m_progressNode:addChild(_view)
        end
    end

    -- self.ui.m_eachWeek:setString(getLang("9800004"))
    self.ui.m_hadGetDays:setString(getLang("9800005",self.dataController:getHadGetDays(eId)))
    return true
end

function DragonWeekReward:setBgSizeH( th )
	local s1 = self.ui.m_bgLayer:getContentSize()
	self.ui.m_bgLayer:setContentSize(cc.size(s1.width,th))
end

function DragonWeekReward:setBgSize( ts )
	self.ui.m_bgLayer:setContentSize(ts)
end

function DragonWeekReward:getBgSize(  )
	return self.ui.m_bgLayer:getContentSize()
end

return DragonWeekReward