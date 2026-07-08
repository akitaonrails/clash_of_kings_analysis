-- @Author:fenghaibin 
-- @Date: 2022-03-07
-- @Description: 新手付费活动 主页面

local NewUserPayView = class("NewUserPayView", PopupBaseView)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
function NewUserPayView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "libao_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
   
   
    local winSize = GlobalDataCtr.getContentSizeByCokPayment(self)
	local path = "game.activity.NewUserPay.NewUserPayView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,self,0,winSize,66,"m_rootNode")
  --  local winSize =  GlobalDataCtr.setViewCokPaymentLayerSize(cc.Director:getInstance():getIFWinSize(),300)
    --  utils.getExtendClass( "Template_ui" ):create(self,"NewUserPayView.ccbi", 0, nil, true, 
    --  {'onCloseBtnClick'})
    --GlobalDataCtr.setViewCokPaymentLayerOffestY(self.ui.m_rootNode,-66)
    self:initView()
end

function NewUserPayView:initView()
    local size =  self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height - 66))

    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self.ui.m_buyDes:setString(getLang('52512230'))
    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function NewUserPayView:refreshView(data)
    self.m_data = data.dataInfo
    self.m_recordCount = #self.m_data
    if not self.m_hadInit then
        self.m_hadInit = true
        self:addDownScrollToNode()
        self:addChangePointTag()
        self:initBtnEvent()
    end
    if self.m_tableViewList then
        self:refreshTableView()
    end
end

function NewUserPayView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.NewUserPay.NewUserPayMgr").getInstance()
    end
    return self.m_mgrIns
end

function NewUserPayView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function NewUserPayView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
end

function NewUserPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function NewUserPayView:payFinished()
    self:getMgrIns():reqData()
end

function NewUserPayView:addDownScrollToNode()
    local listViewSize =  GlobalDataCtr.setViewCokPaymentLayerSize(getWinSize(),66)
   
    if self.m_tableViewList then
        self.m_tableViewList:removeFromParent()
        self.m_tableViewList = nil
    end

    local function createFunc(index)
        local cell = Drequire('game.activity.NewUserPay.NewUserPayCell'):create({
            params = self.m_data[index + 1],
            index = index+1,
            viewSize = listViewSize,
        })
        return cell
    end
    local function refreshFunc(cell, index)
        cell:refresh({
            params = self.m_data[index + 1],
            index = index+1,
            viewSize = listViewSize,
        })
    end
    local function cellMoveEvent(cell, index)
        self.curMoveIndex = index
        self.m_curCell = cell
        self.touchMoveBtnIndex = nil
        self:addChangePointTag()
        if cell then
            cell:setRwdShow(true)
        end 
    end

    self.m_tableViewList = Drequire("game.utility.TableViewCircle").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = self.m_recordCount,
        cellSize    = listViewSize,
    })

    if self.m_tableViewList then
        self.m_tableViewList:moveNextCell(0, true)
        self.curMoveIndex = 0
        self.m_curCell = self.m_tableViewList:cellAtIndex(0)
    end
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(self.m_tableViewList)
end

function NewUserPayView:refreshTableView()
    local m_curIndex = self.curMoveIndex
    self.m_tableViewList:reloadData()
    self.m_tableViewList:moveNextCell(m_curIndex, true)
end

function NewUserPayView:initBtnEvent(  )
    if self.m_recordCount <= 1 then
        self.ui.m_btnNode:setVisible(false)
        return
    end
    self.ui.m_btnLeft:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(0)
    end, CCControlEventTouchUpInside)

    self.ui.m_btnRight:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(1)
    end, CCControlEventTouchUpInside)
end

function NewUserPayView:touchMoveCell( side )
    if self.touchMoveBtnIndex == nil and self.m_tableViewList then
        local index = self.curMoveIndex - 1 + side * 2
        self.m_tableViewList:moveNextCell(index)
        self.touchMoveBtnIndex = true 
    end
end

function NewUserPayView:addChangePointTag()
    if self.m_recordCount <= 1 then
        return
    end
    
    if not self.m_hadInitPoint then
        self.m_hadInitPoint = true
        local leftBeginPos = -50 * math.floor(self.m_recordCount/2)
        if self.m_recordCount%2 == 0 then 
            leftBeginPos = -25 
        end
        for i=1,self.m_recordCount do
            local pointBg = CCLoadSprite:createSprite("icon_yebiao.png")
            self.ui.m_pointNode:addChild(pointBg)
            pointBg:setTag(i)
            pointBg:setPositionX(leftBeginPos + (i - 1) * 50)
        end
        local pointSpr = CCLoadSprite:createSprite("icon_yebiao2.png")
        self.ui.m_pointNode:addChild(pointSpr)
        self.m_pointSpr = pointSpr
    end
    self.m_pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(self.curMoveIndex+1):getPositionX())
end

function NewUserPayView:setTableViewIndex(showIndex)
    if self.m_tableViewList then
        self.m_tableViewList:reloadData()
        self.m_tableViewList:moveNextCell(showIndex, true)
    end
end

function NewUserPayView:onCloseBtnClick()
    self.__close_by_btn__ = true
    PopupViewController:call("removePopupView", self)
end

function NewUserPayView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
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

return NewUserPayView
