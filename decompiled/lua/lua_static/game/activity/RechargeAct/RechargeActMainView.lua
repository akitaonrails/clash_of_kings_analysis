local RechargeActMainView = class("RechargeActMainView",
    function()
        return PopupBaseView:create()
    end
)
RechargeActMainView.__index = RechargeActMainView

function RechargeActMainView:create(_actId)
    local view = RechargeActMainView.new()

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.RechargeAct.RechargeActMainView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,4,winSize,66,"m_rootNode")
   -- Drequire("game.activity.RechargeAct.RechargeActMainView_ui"):create(view,4)
    if view:initView(_actId) then
        return view
    end
end


function RechargeActMainView:onCleanup()
    GlobalDataCtr.setGoldButtonByBullionPaymement(true,"m_goldNewNode")
end 
function RechargeActMainView:initView(_actId)
    --活动图
   -- UiCompoentControoller.layer:
 
    self.actId = _actId
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc") 
    self.name = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name")
    local pictureName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")..".png"
    local desc_info = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
    self.ui.m_tipsLabel:setString(getLang(desc_info))
    local sf = CCLoadSprite:call("getSF", pictureName)    
    if sf ~= nil then
        self.ui.m_picNode:removeAllChildren()
        local spr = CCLoadSprite:call("createSprite", pictureName)
        spr:setAnchorPoint(ccp(0,0))
        self.ui.m_picNode:addChild(spr)
    end
    self.v_controller = require("game.activity.RechargeAct.RechargeActController").getInstance(self.actId)
    self.v_controller:reqData()

    local obj = ActivityController:call("getActObj", self.actId)        
    if obj then
        self.endTime = tonumber(obj:getProperty("endTime"))
    end
    utils.attachBackFrom(self, self.actId)
    return true
end

function RechargeActMainView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
        local bw = sw / #names
        if #names > 3 then
            bw = math.floor(sw / 3.5)
        end
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,56,bw},parKey="SignInGiftView"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function RechargeActMainView:onEnter()
    self:setTitleName(getLang(self.name))
    registerScriptObserver(self, self.refreshView, "msg.RechargeActMainView.refreshView")
    self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false)) 
    GlobalDataCtr.setGoldButtonByBullionPaymement(false,"m_goldNewNode")
   
end

function RechargeActMainView:onExit()
    unregisterScriptObserver(self,"msg.RechargeActMainView.refreshView")
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function RechargeActMainView:onEnterFrame(dt)
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local lessTime = self.endTime - nowtime
    if lessTime >= 0 then
        self.ui.m_timeLeftLbl:setString(CC_SECTOA(lessTime))
    else
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function RechargeActMainView:toggleIdx(index)
    self.btnIndex = index   
    local data = self.tabData[index].levelAry or {}
    self.ui:setTableViewDataSource("m_pTableView24",data)
    local curTimes = self.tabData[index].curTimes or "0"
    local maxTimes = self.tabData[index].maxTimes or "0"
    if maxTimes ~= "0" then
        self.ui.m_tipsLabel:setPositionY(57)
        self.ui.m_timeLabel:setString(getLang("9461028",curTimes.."/"..maxTimes))
    else
        self.ui.m_tipsLabel:setPositionY(80)
        self.ui.m_timeLabel:setString("")
    end
end

function RechargeActMainView:refreshView()
    self.tabData = self.v_controller.tabData    
    self.m_switchNames = {}
    for index=1, #self.tabData do
        local dialog = self.tabData[index].group_dialog
        table.insert(self.m_switchNames,getLang(dialog))
    end

    self:setSwitch()
    if self.btnIndex then
        self.m_touchGroup:highLight(self.btnIndex)
    else
        self.m_touchGroup:highLight(1)
    end
end

function RechargeActMainView:onHelpButtonClick( )
	local view = Drequire("commonView.commonTipsView"):create({text = getLang(self.desc)})
    PopupViewController:addPopupView(view)
end

return RechargeActMainView