-- @Author:fenghaibin 
-- @Date: 2021-07-22
-- @Description: 幸运之礼活动 主页面
local CELL_SIZE = 250
local MOVE_TIME = 1
local LuckyGiftView = class("LuckyGiftView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function LuckyGiftView:ctor()

    utils.getExtendClass( "Template_ui" ):create(self,"LuckyGiftView.ccbi",0,nil,true,
    {"onClickClose", "onClickBtnFaq"})
	self:initView()
end

function LuckyGiftView:initView()
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    
    self:registerTouchFuncs()
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPaymentBack,self)
    self:initTableView()

    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function LuckyGiftView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    local offset = self.ui.m_contentTable:getContentOffset()
    self:setTableViewDataSource("m_contentTable", self.m_data.infoArray)
    local curIdx =  self:getMgrIns():getCurIdx()
    if self.m_hadInit then
        self.ui.m_contentTable:setContentOffset(offset)
        if self.curFirstIdx ~= curIdx then
            self:runAction(utils.getDelayAction(0.5, function (  )
                self:setCurRoundOffsetInDuration(curIdx, MOVE_TIME)
            end))
            self.curFirstIdx = curIdx
        end
    else
        self.m_hadInit = true
        self:setCurRoundOffsetInDuration(curIdx, 0)
    end
end

function LuckyGiftView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.LuckyGift.LuckyGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function LuckyGiftView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():remove(self.onPaymentBack,self)
end

function LuckyGiftView:onEnter()
    self:updateTimer()
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "176977"   --176977=幸运之礼
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function LuckyGiftView:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function LuckyGiftView:onPaymentBack()
    self:getMgrIns():reqData()
end

function LuckyGiftView:updateTimer()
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

function LuckyGiftView:onClickClose()
    self.__close_by_btn__ = true
    PopupViewController:call("removePopupView", self)
end

function LuckyGiftView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function LuckyGiftView:onTouchMoved(x, y)
    self.touchedInView = false
end

function LuckyGiftView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

function LuckyGiftView:onClickBtnFaq()
	local params = {}
    params.title = getLang("380104")
    params.info = getLang("176978")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function LuckyGiftView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.LuckyGift.LuckyGiftCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "LuckyGiftCell")
    -- self.ui.m_contentTable:setBounceable(false)
    -- self.ui.m_contentTable:setTouchEnabled(false)
end

function LuckyGiftView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyGiftView:setCurRoundOffsetInDuration(round, dt)
	local infoArray = self.m_data.infoArray
    local minOffset = - (#infoArray - 3) * CELL_SIZE
	local offsetY = CELL_SIZE * (round - 1) + minOffset
    offsetY = offsetY > 0 and 0 or offsetY
    if dt and dt > 0 then
	    self.ui.m_contentTable:setContentOffsetInDuration(ccp(0, offsetY), dt)
    else
        self.ui.m_contentTable:setContentOffset(ccp(0, offsetY))
    end
end

return LuckyGiftView