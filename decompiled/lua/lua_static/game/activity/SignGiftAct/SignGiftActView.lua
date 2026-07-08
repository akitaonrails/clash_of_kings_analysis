--7日签到好礼界面
local SignGiftActView = class("SignGiftActView", function()
        return PopupBaseView:create()
    end)

function SignGiftActView:ctor()
     self.ctrl = require("game.activity.SignGiftAct.SignGiftActCtr"):getInstance()
     self.curTag = 1
    
end
function SignGiftActView:create(data)
    local view = SignGiftActView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "57674_face")

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.SignGiftAct.SignGiftActView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")
   -- Drequire("game.activity.SignGiftAct.SignGiftActView_ui"):create(view, 1)
    if view:initView(data) then return view end
end
function SignGiftActView:initView(data)
  
    self.ui.m_titleTxt:setString(getLang("9461828"))
    self.ctrl:reqData()
    return true
end

function SignGiftActView:onCleanup()
 
end 
function SignGiftActView:refreshUI()
    self.ui:setTableViewDataSource("m_listTableView",self.ctrl.days)
end


---活动倒计时
function SignGiftActView:updateTime(dt)
	if not self.ctrl.endTime then return end
	   local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end

function SignGiftActView:payFinished(ref)
    if ref and ref:getCString() ~="" then
        for i,v in ipairs(self.ctrl.daysData) do
            if v.exchangeId == ref:getCString() then
                --购买成功
                self.ctrl:reqData()
                break
            end
        end
    end
end

function SignGiftActView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461842"))
	PopupViewController:addPopupView(view)
end
function SignGiftActView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function SignGiftActView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "SignGiftAct_refresh")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function SignGiftActView:onEnter()
    self:setTitleName(getLang("50030101"))
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "SignGiftAct_refresh")
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:updateTime(dt)
           end, 1, false))
     self:updateTime(0)
end
return SignGiftActView
