
local NewWorldNeuralActivity = class("NewWorldNeuralActivity", cc.Node)

local NeuralActivityController = require("game.NewWorldNeural.NeuralActivityController").getInstance()

function NewWorldNeuralActivity:create(viewSize)
	local view = NewWorldNeuralActivity.new()
	Drequire("game.NewWorldNeural.NewWorldNeuralActivity_ui"):create(view, 0,viewSize)
	if view:initView() == false then
		return nil
	end
  	return view
end

function NewWorldNeuralActivity:initView()
	
	self.ui.m_lbState:setString(getLang("53169832"))
	--self.ui.m_lbState:setString(getLang("53169831"))
	self:setScrollableLabelText(getLang("53169833"))
	self.ui.m_nodeTime:setVisible(false)
    return true
end

-- m_pNodeLable 上挂 ScrollView + 多行 Label，视口同槽尺寸，超高可滑，字色 BCBCBC
function NewWorldNeuralActivity:setScrollableLabelText(text)
    local holder = self.ui and self.ui.m_pNodeLable
    if not holder or not holder.getContentSize then
        return
    end
    text = tostring(text or "")
    holder:removeAllChildren()
    local viewSize = holder:getContentSize()
    local vw, vh = viewSize.width, viewSize.height
    if vw < 1 or vh < 1 then
        return
    end
    local scroll = cc.ScrollView:create()
    scroll:setViewSize(cc.size(vw, vh))
    scroll:setPosition(cc.p(0, 0))
    scroll:setAnchorPoint(cc.p(0, 0))
    scroll:ignoreAnchorPointForPosition(true)
    scroll:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scroll:setClippingToBounds(true)
    scroll:setBounceable(true)
    scroll:setTouchEnabled(true)
    holder:addChild(scroll, 20)
    local c3b = (utils and utils.c3bFromColorKey) and utils.c3bFromColorKey("BCBCBC") or cc.c3b(0xBC, 0xBC, 0xBC)
    local label = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(vw, 0))
    label:setColor(c3b)
    label:setAnchorPoint(0, 1)
    local lh = label:getContentSize().height
    if lh < 1 then
        lh = 1
    end
    local layer = cc.Layer:create()
    layer:setContentSize(cc.size(vw, lh))
    label:setPosition(0, lh)
    layer:addChild(label)
    scroll:addChild(layer)
    scroll:setContentSize(cc.size(vw, lh))
    scroll:setContentOffset(cc.p(0, vh - lh))
    if scroll.updateInset then
        scroll:updateInset()
    end
    self._scrollableDescScroll = scroll
    self._scrollableDescLabel = label
end

function NewWorldNeuralActivity:refrshView(tbl)
	self.v_endTime = (tonumber(tbl.nextOldCreateTime) or 0) / 1000
	if self.v_endTime >0 then
		self.ui.m_nodeTime:setVisible(true)
		self:updateActityTime()
	end
end

function NewWorldNeuralActivity:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function NewWorldNeuralActivity:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp + 3 -- 加3秒延迟 再去请求服务器数据
    if _time >= 0 then
        local str = CC_SECTOA(_time)
        self.ui.m_lbTime:setString(str)
    else
        self.ui.m_nodeTime:setVisible(false)
    end
end




function NewWorldNeuralActivity:onEnter()
	gNotifierCenter:listen("updateActivityData", self.refrshView, self)
	NeuralActivityController:requestData()
	NeuralActivityController:markWelfareFirstEnterSeen()
	NeuralActivityController:notifyIntegrateTipRefresh()
end

function NewWorldNeuralActivity:onExit()

	gNotifierCenter:ignore("updateActivityData", self.refrshView, self)
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
	
end



function NewWorldNeuralActivity:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

-- 打开帮助界面
function NewWorldNeuralActivity:onClickFaq()
    self:playClickSound()
    local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53169831")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NewWorldNeuralActivity:onButtonGo()
    self:playClickSound()
    local view = Drequire("game.NewWorldNeural.NewWorldNeuralBuilding"):create(param)
    if view then
        PopupViewController:addPopupView(view)
    end

end 
function NewWorldNeuralActivity:onButtonReward()
    self:playClickSound()
    local view = Drequire("game.NewWorldNeural.NeuralActivityRewardView"):create(param)
    if view then
        PopupViewController:addPopupView(view)
    end
end

return NewWorldNeuralActivity







