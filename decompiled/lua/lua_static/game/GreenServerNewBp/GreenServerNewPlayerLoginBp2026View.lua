local cell_height = 150

local GreenServerNewPlayerLoginBp2026View = class("GreenServerNewPlayerLoginBp2026View", cc.Node)

function GreenServerNewPlayerLoginBp2026View:create(id, viewSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11FestivalSignIn_face")
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServer2026Bp_face")
    local view = GreenServerNewPlayerLoginBp2026View.new()
    Drequire("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026View_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function GreenServerNewPlayerLoginBp2026View:initView(id)
    self.m_id = id
    self.ctrl = require("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Controller").getInstance()
    self.ui.m_lbTitle1:setString(getLang("53119944"))
    self.ui.m_lbTitle2:setString(getLang("53119945"))
    self.ui.m_lbTitle3:setString(getLang("53119946"))
    self.ui.m_lbDes:setString(getLang("53119991"))
    return true
end

function GreenServerNewPlayerLoginBp2026View:onEnter()
    registerScriptObserver(self, self.reqActivityInforCallback, "GreenServerNewPlayerLoginBp2026Controller_reqActivityInfor_callback")
    registerScriptObserver(self, self.reqGetRewardCallback, "GreenServerNewPlayerLoginBp2026Controller_reqGetReward_callback")
    registerScriptObserver(self, self.showPayView, "MsgGreenServerNewPlayerLoginBp2026OpenPayView")
    registerScriptObserver(self, self.reqRward, "MsgGreenServerNewPlayerLoginBp2026GetLevelReward")
    registerScriptObserver(self, self.reqRefreshUI, PAYMENT_COMMAND_RETURN)
    self.ctrl:reqActivityInfor()
end

function GreenServerNewPlayerLoginBp2026View:onExit()
    unregisterScriptObserver(self, "GreenServerNewPlayerLoginBp2026Controller_reqActivityInfor_callback")
    unregisterScriptObserver(self, "GreenServerNewPlayerLoginBp2026Controller_reqGetReward_callback")
    unregisterScriptObserver(self, "MsgGreenServerNewPlayerLoginBp2026OpenPayView")
    unregisterScriptObserver(self, "MsgGreenServerNewPlayerLoginBp2026GetLevelReward")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function GreenServerNewPlayerLoginBp2026View:reqActivityInforCallback()
    self.ctrl:saveRedPoint()
    
    self.m_data = self.ctrl.m_activityData
    self.m_arrayData = self.m_data.rewards
    self.m_day = tonumber(self.m_data.day)
    local array = {}
    for index, value in ipairs(self.m_data.rewards) do
        value.data = {}
        local data1 = {
            group = 1,
            unlock = true,
            view = self,
            receives = tonumber(value.state)
        }
        table.insert(value.data, data1)
        local data2 = {
            group = 3,
            unlock = self.m_data.isPay ~= "0",
            view = self,
            receives = tonumber(value.payState)
        }
        table.insert(value.data, data2)
    end
    self.ui:setTableViewDataSource("m_tableView", self.m_arrayData)
    self:setTabContentOffset(self.ui.m_nodeList2:getContentSize())
    self:updateView()
end

function GreenServerNewPlayerLoginBp2026View:reqGetRewardCallback()
    self.m_inReq = false
    self:reqActivityInforCallback()
end

function GreenServerNewPlayerLoginBp2026View:updateView()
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

function GreenServerNewPlayerLoginBp2026View:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function GreenServerNewPlayerLoginBp2026View:onClickTip( )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271")
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_id, "desc")
    params.info = getLang(desc) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GreenServerNewPlayerLoginBp2026View:showPayView()
	local view = Drequire("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026BuyView"):create()
    PopupViewController:addPopupView(view)
end

function GreenServerNewPlayerLoginBp2026View:reqRward()
    if self.m_inReq then
        return
    end
    self.m_inReq = true
    self.ctrl:reqGetReward()
end

function GreenServerNewPlayerLoginBp2026View:reqRefreshUI()
    self.ctrl:reqActivityInfor()
end

function GreenServerNewPlayerLoginBp2026View:setTabContentOffset(viewSize)
	if self.m_arrayData == nil then
        return
    end

	local len = #self.m_arrayData
    if len == 0 or self.m_day < 0 or self.m_day > len then
		return
	end
	local offSet = ccp(0, 0)
	local cellY = self.m_day - 1
	if cellY < 0 then
		cellY = 0
	end
	offSet.y = viewSize.height - (len - cellY)*cell_height
	if len * cell_height > viewSize.height and offSet.y > 0 then --列表高度超出视图高度情况下，当上滑超过视图底部，默认显示到底部位置
		offSet.y = 0
	end
	self.ui.m_tableView:setContentOffset(offSet)
end

return GreenServerNewPlayerLoginBp2026View
