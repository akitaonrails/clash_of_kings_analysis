-- @Author:fenghaibin 
-- @Date: 2021-05-14
-- @Description: 周年庆礼包双倍 主页面

local LibaoMultipleView = class("LibaoMultipleView", PopupBaseView)

function LibaoMultipleView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"LibaoMultipleView.ccbi",0,nil,true,
    {"onBtnActivate", "onClickClose", "onClickBtnFaq", "onBtnRecord"})
	self:initView()
end

function LibaoMultipleView:initView()
    self:registerTouchFuncs()
    self.ui.m_btnActivate:setVisible(false)
    self:initStaticTxt()
    self:initParticle( )
    self:getMgrIns():getEvent('onDataBackEvent'):add(self.onDataBack,self)
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function LibaoMultipleView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_centerTxt1,getLang('380102') }, --380102=活动介绍
		{self.ui.m_centerTxt2,getLang('380103') },
        {self.ui.m_centerTxt3,getLang('380104') },
        {self.ui.m_centerTxt4,getLang('380105') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function LibaoMultipleView:onDataBack(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.ui.m_btnActivate:setVisible(true)
    self.ui.m_btnActivate:setEnabled(data.status ~= '2')
    local txtTbl = {
        ['0'] = getLang('380106'), --380106=激活首充双倍
        ['1'] = getLang('380110'), --380110=取消首充双倍
        ['2'] = getLang('681403'), --681403=已购买
    }
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnActivate, txtTbl[data.status])
    self.ui.m_activityNode:setVisible(data.status == '1')
    self.ui.m_btnRecord:setVisible(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecord, getLang("380114") ) --380114=查看进度
end

function LibaoMultipleView:refreshView(data)
    self:onDataBack(data)
    if data.status == '1' then
        local view = Drequire("game.activity.LibaoMultiple.LibaoMultipleConfirm"):create(data)
        PopupViewController:addPopupView(view)
    end
end

function LibaoMultipleView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.LibaoMultiple.LibaoMultipleMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function LibaoMultipleView:onCleanup()
    self:getMgrIns():getEvent('onDataBackEvent'):remove(self.onDataBack,self)
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function LibaoMultipleView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "380100"   --380100=周年庆首充双倍
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function LibaoMultipleView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function LibaoMultipleView:payFinished()
    self:getMgrIns():reqData()
end

function LibaoMultipleView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("671104") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function LibaoMultipleView:onBtnActivate( pSender )
    if utils.delayClickBtn( pSender, 1, true ) then
        return
    end
    self:getMgrIns():reqSetData()
end

function LibaoMultipleView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function LibaoMultipleView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function LibaoMultipleView:onTouchMoved(x, y)
    self.touchedInView = false
end

function LibaoMultipleView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        PopupViewController:call("removePopupView", self)
    end
end

function LibaoMultipleView:onClickBtnFaq()
	local params = {}
    params.title = getLang("380104")
    params.info = getLang("380105")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function LibaoMultipleView:initParticle( )
    self.ui.m_parNode:removeAllChildren()
    for i = 0, 1 do
        local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
        particle:setScale(3.5)
        particle:setAnchorPoint(ccp(0,0))
        self.ui.m_parNode:addChild(particle)
        particle:setContentSize(cc.size(9999, 9999))
    end
end

function LibaoMultipleView:onBtnRecord()
    dump(self:getMgrIns().m_curData)
    local data = self:getMgrIns().m_curData.productArr
    local view = Drequire("game.activity.LibaoMultiple.LibaoMultipleRecordView"):create(data)
	PopupViewController:addPopupView(view)
end

return LibaoMultipleView