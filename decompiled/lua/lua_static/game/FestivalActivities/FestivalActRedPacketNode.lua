
local FestivalActRedPacketNode = class("FestivalActRedPacketNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActRedPacketNode_ui"



function FestivalActRedPacketNode:ctor(actId, ccb_ui, view_size)
	CCLoadSprite:call("loadDynamicResourceByName","redPacket_face")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0, view_size)
	self.actId = actId

	self.controller = require("game.FestivalActivities.FestivalActRedPacketCtr").getInstance()
	self:initBase()
	
end

function FestivalActRedPacketNode:create(actId, ccb_ui, view_size)
	local node = FestivalActRedPacketNode.new(actId,ccb_ui,view_size)
	if node:initNode() then return node end
end

function FestivalActRedPacketNode:initNode( )
	return true
end

function FestivalActRedPacketNode:initBase()


	self.controller:reqData(self.actId)
end
function FestivalActRedPacketNode:refreshUI()
     self.ui.m_btnRefresh:setEnabled(true)
   self.ui.m_lbLeftSendTimes:setString(getLang("650504")..": "..self.controller.refreshCount)
   self.ui:setTableViewDataSource("m_tableView",  self.controller.redPacket)
   self.ui.m_lbLeftTimes:setString(getLang("650497",self.controller.sendCount))
   self.ui.m_lbLeftGetTimes:setString(getLang("670345",self.controller.leftGetCount))
end




function FestivalActRedPacketNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActRedPacket_refresh")
	if self.controller:getActEntrance() == '1' then
		self:updateTimer()
	end
end

function FestivalActRedPacketNode:onExit()
	unregisterScriptObserver(self, "FestivalActRedPacket_refresh")
	if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end
-- 点击信息
function FestivalActRedPacketNode:onClickRefresh()

   
	if self.controller.refreshCount <= 0 then
		 CCCommonUtilsForLua:call("flyText",  getLang("650503"))
		return
	end
 
	 --金币不足 
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo:getProperty("gold") < self.controller.refreshGold then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100001")) 
        return
    end

     	
	 local function confirmFunc( )
	 	

        self.ui.m_btnRefresh:setEnabled(false)
        self.controller:reqRefresh()
    end

    local func = cc.CallFunc:create(confirmFunc)
   
    YesNoDialog:call("showButtonAndGold", getLang("134032"), func, getLang("110031"), self.controller.refreshGold)

	
end

function FestivalActRedPacketNode:onBtnRankClick()
      local view = Drequire("game.FestivalActivities.FestivalActRedPacketRankView"):create()
       PopupViewController:addPopupView(view)     
    
end


function FestivalActRedPacketNode:onClickDetailBtn()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("650508",self.controller.getPacketLimit,self.controller.sendPacketLimit))
	PopupViewController:addPopupView(view)
end

function FestivalActRedPacketNode:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self.controller:getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(getLang("52097713"))
        else
            self.ui.m_timeActTxt:setString(format_time(last))
        end
    end)
end

return FestivalActRedPacketNode