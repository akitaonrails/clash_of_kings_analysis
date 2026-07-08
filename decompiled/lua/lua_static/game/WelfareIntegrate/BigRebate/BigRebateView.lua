-- @Author:fenghaibin 
-- @Date: 2020-12-24
-- @Description: 钜惠返利 主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local BigRebateView = class("BigRebateView", function() 
    return cc.Layer:create() 
end)

function BigRebateView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"BigRebateView.ccbi",0,viewSize,true,
    {'onClickBtnInfo','onFreeBoxBtn','onOneKeyClick'})
	self:initView() 
end

function BigRebateView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.BigRebate.BigRebateMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function BigRebateView:initView()
    self.ui.m_actDestxt:setString(getLang('351155'))  --351155=本活动不参与任何其他充值活动
    self.ui.m_oneKeyTxt:setString(getLang('52190125'))  --52190125=一键领取
    self.ui.m_redNode:setVisible(false)
    self:initParticle( )
    self:initTableView()
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:getMgrIns():reqData()
end

function BigRebateView:initParticle( )
    self.ui.m_particle:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            self.ui.m_particle:addChild(particle)
        end
    end
end

function BigRebateView:updateView(data)
    local redCount = self:getMgrIns():getRedDotCount()
    self.ui.m_questTipNum:setString(redCount)
    local canClickOnKey = redCount and redCount > 0
    self.ui.m_redNode:setVisible(canClickOnKey)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_onkeySpr, not canClickOnKey)
    self.m_redCount = redCount

    self.m_data = data
    local cellListData = self:getMgrIns():getGiftInfo()
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", cellListData)
	if not self.m_hadInit then
		self.m_hadInit = true
	else
		self.ui.m_contentTable:setContentOffset(offset)
	end
end

function BigRebateView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.BigRebate.BigRebateCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "BigRebateCell")
end

function BigRebateView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function BigRebateView:cellSizeForTable(tab, idx)
    if idx == self:getMgrIns():getMaxCellIdx() then
        return 640, 210
    else
        return 640, 145
    end
end

function BigRebateView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
end

function BigRebateView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
end

function BigRebateView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function BigRebateView:payFinished()
    self:getMgrIns():reqData()
end

function BigRebateView:onClickBtnInfo()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52092009")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BigRebateView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTimeLast = ""
        local strBuyDes = getLang("52092002") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTimeLast)
            self.ui.m_desTxt:setString(getLang('9461162')) --9461162=购买已结束
            self.ui.m_boxNode:setVisible(false)
        else
            self.ui.m_timeActTxt:setString(strTimeLast .. format_time(last))
            local nowtime = getTimeStamp()
            local canBuyTime = self:getMgrIns():getCanBuyTime()
            local buyLast = canBuyTime - nowtime
            if buyLast == 0 then
                self:updateView(self.m_data)
            end
            if buyLast < 0 then 
                self.ui.m_desTxt:setString(getLang('9461162')) --9461162=购买已结束
                self.ui.m_boxNode:setVisible(false)
            else
                self.ui.m_desTxt:setString(strBuyDes .. format_time(buyLast))
                local nextFreeTime = self:getMgrIns():getNextFreeTime()
                local freeLast = nextFreeTime - nowtime
                local desTxt = freeLast > 0 and '' or getLang("137702")
                self.ui.m_freeBoxOpen:setVisible( freeLast > 0 )
                self.ui.m_freeBoxClosed:setVisible( freeLast <= 0 )
                self.ui.m_FreeBoxBtn:setEnabled( freeLast <= 0 )
                self.ui.m_pLabelGetFree:setString(desTxt)
                if freeLast > 0 then
                    self.ui.m_freeLastTime:setString(format_time(freeLast))
                else
                    self.ui.m_freeLastTime:setString('')
                end
            end
        end
    end)
end

function BigRebateView:onFreeBoxBtn( pSender, event )
    if utils.delayClickBtn( pSender, 1 ) or not self:getMgrIns():isCanGetFreeRwd() then
        return
    end
    self:getMgrIns():reqFreeReward()
end

function BigRebateView:onOneKeyClick(pSender)
    if utils.delayClickBtn( pSender, 1 ) 
    or not self.m_redCount or self.m_redCount == 0 then
        return
    end
    self:getMgrIns():reqAllReward()
end

return BigRebateView