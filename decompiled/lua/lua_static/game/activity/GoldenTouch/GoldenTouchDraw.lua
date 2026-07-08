-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 抽奖

local GoldenTouchDraw = class("GoldenTouchDraw", cc.Layer)
function GoldenTouchDraw:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchDraw.ccbi",0,viewSize,true,
    {'onDrawItem'})
    self.m_parentIns = params.parentIns
    self:initView()
end

function GoldenTouchDraw:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenTouch.GoldenTouchMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenTouchDraw:initView()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDrawItem, getLang('52145671'))  --52145671=占卜
    self.ui.m_desTxt:setString(getLang('52145668'))
    self.m_selectEvent = utils.getEventClass():create()
    self.m_selectEvent:add(self.refreshSelect,self)
    self:getMgrIns():getEvent('refreshDrawView'):add(self.updateView,self)
    self:getMgrIns():getEvent('refreshGrade'):add(self.updateGrade,self)
    self:updateTimer()
    self:getMgrIns():reqExtractInfo()
end

function GoldenTouchDraw:onCleanup()
    self.m_selectEvent:remove(self.refreshSelect,self)
    self:getMgrIns():getEvent('refreshDrawView'):remove(self.updateView,self)
    self:getMgrIns():getEvent('refreshGrade'):remove(self.updateGrade,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GoldenTouchDraw:updateView(data, fromChoose)
    if table.isNilOrEmpty(data) then
        return 
    end
    self.m_data = data
    self.m_totalGrade = atoi(self.m_data.totalGrade)
    self.m_consumeGrade = atoi(self.m_data.consumeGrade)
    local nodePosTbl = {}
    for i = 1, 7 do
        local nodeName = "m_iconBg" .. i
        local pos_x, pos_y = self.ui[nodeName]:getPosition()
        local tmp_pos = {pos_x, pos_y - 15}
        table.insert(nodePosTbl, tmp_pos)
    end 
    local customExtractItems = string.split(data.customExtractItemIds,';')
    local chooseData = {
        itemId = data.myExtractItemId,
        allItems = customExtractItems,
        isChoose = true
    }
    if fromChoose and self.m_chooseNode then
        self.m_chooseNode:refresh(chooseData)
    else
        local extractItems = string.split(data.extractItemIds,';')
        self.ui.m_iconBase:removeAllChildren()
        for k,v in ipairs(nodePosTbl) do
            local isChoose = k == #nodePosTbl
            local _node = Drequire('game.activity.GoldenTouch.GoldenTouchDrawNode'):create()
            local tmpData = isChoose and chooseData or { itemId = extractItems[k] }
            _node:setPosition(ccp(v[1],v[2]))
            _node:refresh(tmpData)
            self.ui.m_iconBase:addChild(_node)
            if isChoose then
                self.m_chooseNode = _node
            end
        end
    end

    self:updateGrade()
end

function GoldenTouchDraw:updateGrade(tbl)
    if not table.isNilOrEmpty(tbl) then
        self.m_data = tbl
    end
    self.m_totalGrade = atoi(self.m_data.totalGrade)
    self.m_consumeGrade = atoi(self.m_data.consumeGrade)
    local _score = table.concat({getLang('52145669'), ' ', self.m_totalGrade, '/', self.m_consumeGrade})
    self.ui.m_scoreTxt:setString(_score)
end

function GoldenTouchDraw:onSwitchChanged(isSelect)
    if not isSelect then
        return
    end
end

function GoldenTouchDraw:onDrawItem(pSender)
    if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
    if self.m_totalGrade >= self.m_consumeGrade then
        self:getMgrIns():reqDrawExtract(1)
    else
        -- 9461301=积分不足
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461301"))
    end
end

function GoldenTouchDraw:updateTimer()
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

return GoldenTouchDraw