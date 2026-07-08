-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买主页面

local MustBuyDailyLayer = class("MustBuyDailyLayer", function() 
    return cc.Layer:create() 
end)

function MustBuyDailyLayer:create()
    local view = MustBuyDailyLayer.new()
    Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyLayer_ui"):create(view, 0)
    view.ctl = require("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyMgr").getInstance()
    view.ctl:initLocalData()

    view:addDownScrollToNode()
    view:initBtnEvent()
    view:initClickTime()
    return view
end

function MustBuyDailyLayer:refreshView()
    self.ui.m_totalDayTxt:setString(getLang("9800230",self.ctl.m_data.process))
    self:updateProgressView()
    self:update()
    self:pushUpdateTipCountMsg()
end

function MustBuyDailyLayer:addDownScrollToNode()
    local listViewSize = self.ui.m_circleNode:getContentSize( )
    self.circleNodeSize = listViewSize
    -- cclog("listViewSize = %s, %s, %s",listViewSize.width,listViewSize.height,#self.ctl.m_data.exchangeArray)

    self.cellCount = #self.ctl.m_data.exchangeArray
    if self.m_tableViewList then
        self.m_tableViewList:reloadData()
        local showIndex = tonumber(self.ctl.m_data.nowDay)
        if showIndex >= self.cellCount then
            showIndex = self.cellCount - 1
        end
        self.m_tableViewList:moveNextCell(showIndex, true)
        return
    end

    local function createFunc(index)
        local cell = Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyCell"):create({
            index = index,
            viewSize = listViewSize,
            })
        return cell
    end
    local function refreshFunc(cell, index)
        cell:refresh({
            index = index,
            viewSize = listViewSize,
            })
    end
    local function cellMoveEvent(cell, index)
        self.curMoveIndex = index
        self.m_curCell = cell
        self.touchMoveBtnIndex = nil
        -- self:addChangePointTag()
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
        cellNum     = self.cellCount,
        cellSize    = listViewSize,
    })

    self.ui.m_circleNode:removeAllChildren()
    self.ui.m_circleNode:addChild(self.m_tableViewList)

    local showIndex = tonumber(self.ctl.m_data.nowDay)
    if showIndex >= self.cellCount then
        showIndex = self.cellCount - 1
    end
    self.m_tableViewList:moveNextCell(showIndex, true)
    local cell = self.m_tableViewList:cellAtIndex(showIndex)
    if cell then
        cell:setRwdShow(true)
    end
end

function MustBuyDailyLayer:initBtnEvent(  )
    self.ui.m_circleLeft:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(0)
    end, CCControlEventTouchUpInside)

    self.ui.m_circleRight:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(1)
    end, CCControlEventTouchUpInside)
end

function MustBuyDailyLayer:initClickTime( )
    local tomorrowtime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setIntegerForKey("IntegrateMustBuyDailyClickedMarkTime", tomorrowtime)
end

function MustBuyDailyLayer:touchMoveCell( side )
    if self.touchMoveBtnIndex == nil then
        if self.m_tableViewList then
            local index  =  self.curMoveIndex - 1 + side * 2
            self.m_tableViewList:moveNextCell(index)
            self.touchMoveBtnIndex = true 
        end
    end
end

function MustBuyDailyLayer:refreshCell(info, idx)
    self:refreshView()
end

function MustBuyDailyLayer:updateProgressView()
    local width = self.ui.m_viewLayer:getContentSize().width - 90
    -- 进度宝箱
    local _precessData = self.ctl:getProgressData()
    -- utils.dump(_precessData,"RechargeEveryDayView:updateProgressView _precessData is ") 
    if _precessData and #(_precessData) > 0 then
        local pro_len = #_precessData
        local interval = math.max( math.floor( (width - 50) / pro_len) * 0.88,98 )
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, width, interval, 680)
        if _view then
            _view:setScaleX(0.95)
            self.ui.m_processNode:removeAllChildren()
            self.ui.m_processNode:addChild(_view)
        end
    end
end

function MustBuyDailyLayer:onEnter()
    registerScriptObserver(self, self.refreshView, "MustBuyDailyView_refresh")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function MustBuyDailyLayer:onExit()
    unregisterScriptObserver(self, "MustBuyDailyView_refresh")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function MustBuyDailyLayer:update( dt )
    local nowtime = tonumber(getWorldTime())
    if not self.ctl.endTime then 
    	return 
    end
    local endtime = self.ctl.endTime
    local actLeftTime = format_time(endtime - nowtime)
    self.ui.m_timeActTxt:setString(getLang("4249502",actLeftTime))
end

function MustBuyDailyLayer:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateMustBuyDaily"), "1")
    cc.UserDefault:getInstance():setIntegerForKey("integrateMustBuyDailyEndTime", self.ctl.endTime)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function MustBuyDailyLayer:onShowDesBtn()
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9800229")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
    -- self.ctl:reqData()
end

return MustBuyDailyLayer