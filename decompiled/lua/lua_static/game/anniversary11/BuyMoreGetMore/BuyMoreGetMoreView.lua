local cell_height = 136
local BuyMoreGetMoreView = class("BuyMoreGetMoreView", cc.Node)

function BuyMoreGetMoreView:create(id, viewSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11BuyMoreGetMore_face")
    local view = BuyMoreGetMoreView.new()
    Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function BuyMoreGetMoreView:initView(id)
    self.m_id = id
    self.ctrl = require("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreController").getInstance()
    self.ui.m_lbDes:setString(getLang("53119807"))
    self.ui.m_lbScoreDes:setString(getLang("53119809"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGotoBuy, getLang("53119810"))

    self:refreshButton()
    return true
end

function BuyMoreGetMoreView:refreshButton()
    local obj = ActivityController:call("getInstance"):call("getActObj", "57615")
    if obj then
        local startTime = obj:getProperty("startTime")
        local endTime = obj:getProperty("endTime")
        local _stamp = GlobalData:call("getTimeStamp")
        self.ui.m_btnGotoAcitvity:setVisible(_stamp >= startTime and _stamp <= endTime)
    end
end

function BuyMoreGetMoreView:onEnter()
    registerScriptObserver(self, self.reqActivityInforCallback, "BuyMoreGetMoreController_reqActivityInfor_callback")
    self.ctrl:reqActivityInfor()
end

function BuyMoreGetMoreView:onExit()
    unregisterScriptObserver(self, "BuyMoreGetMoreController_reqActivityInfor_callback")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function BuyMoreGetMoreView:reqActivityInforCallback()
    self.m_data = self.ctrl.m_activityData
    self.m_arrayData = self.m_data.rewards
    self.ui:setTableViewDataSource("m_tableView", self.m_arrayData)
    self.ui.m_lbScore:setString(tostring(self.m_data.points))
    self.curLevel = 0
    self.doneNum = 0
    for index, value in ipairs(self.m_arrayData) do
        if value.state == "1" then
            self.curLevel = tonumber(value.stage)
            break
        elseif value.state == "0" then
            self.curLevel = tonumber(value.stage)
            break
        elseif value.state == "2" then
            self.doneNum = self.doneNum + 1
        end
        if index == #self.m_arrayData then
            self.curLevel = #self.m_arrayData
        end
    end
    self:setTabContentOffset(self.ui.m_nodeList2:getContentSize())
    self:updateView()
end

function BuyMoreGetMoreView:onBtnGotoBuyClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:comFunc("removeLastPopupView", 0)
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function BuyMoreGetMoreView:onClickGoToAcitvity()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    CCCommonUtilsForLua.jumpToTarget(8, "57615")
end

function BuyMoreGetMoreView:setTabContentOffset(viewSize)
	if self.m_arrayData == nil then
        return
    end

	local len = #self.m_arrayData
    if len == 0 or self.curLevel < 0 or self.curLevel > len then
		return
	end
    if self.doneNum == len then
       return -- 全部领取不需要再设置位置
    end
	local offSet = ccp(0, 0)
	local cellY = self.curLevel - 1
	if cellY < 0 then
		cellY = 0
	end
	offSet.y = viewSize.height - (len - cellY)*cell_height
	if len * cell_height > viewSize.height and offSet.y > 0 then --列表高度超出视图高度情况下，当上滑超过视图底部，默认显示到底部位置
		offSet.y = 0
	end
	self.ui.m_tableView:setContentOffset(offSet)
end

function BuyMoreGetMoreView:updateView()
    if not self.updateStamp then
        return
    end
    -- 剩余时间
    self.v_endTime = (tonumber(self.m_data.endTime) or 2199990000000) / 1000
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function BuyMoreGetMoreView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end

    self:refreshButton()
end

function BuyMoreGetMoreView:onClickTip( )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271")
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_id, "desc")
    params.info = getLang(desc) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return BuyMoreGetMoreView