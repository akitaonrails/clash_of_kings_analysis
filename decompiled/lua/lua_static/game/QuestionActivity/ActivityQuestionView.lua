
local Drequire = Drequire
require("game.CommonPopup.ActivityDetailBase")

local ActivityQuestionView = class("ActivityQuestionView", ActivityDetailBase)

function ActivityQuestionView.create (id)
    MyPrint("ActivityQuestionView.create")
	local ret = ActivityQuestionView.new(id)
	if ret:initSelf() ~= true then
        MyPrint("not true !!!!!")
		ret = nil
	end
    MyPrint("ActivityQuestionView.create end ", ret)
	return ret
end

function ActivityQuestionView:ctor (id)
	ActivityDetailBase.ctor(self, id)
    self.m_id = id

    -- 1 活动准备阶段
    -- 2 阶段答题准备阶段
    -- 3 阶段答题阶段
    -- 4 活动结束状状态
    -- 5 特殊的一种状态，最后一期的结束时间和总活动时间结束阶段
    self.m_state = 1
    -- 0 未参加活动
    -- 1 参加活动但还是活动中
    -- 2 正常结束
    self.m_activityType = 0

    self.m_currentStageEndTime = 0
    self.m_nextStageStartTime = 0
    self.m_helpNum = 0
    self.m_curStage = 0
    self.m_totalStage = 0
end

function ActivityQuestionView:initSelf ()
	MyPrint("ActivityQuestionView:initSelf")
	local obj = self:getObj()
	if nil == obj then
		return false
	end
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ccbi/ActivityQuestionView.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)
    local function onNodeEvent (event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self:initScrollView()
    
    self.m_labelCardTitle:setString(_lang_1('4510059', '')) -- 我的助答卷

    CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang('4510060'))

    self:refreshUI()

    MyPrint("ActivityQuestionView:initSelf end")
    return true
end

function ActivityQuestionView:refreshUI ()
    self.m_btn:setEnabled(3 == self.m_state)
    self.m_nodeCd:setVisible(2 == self.m_state or 3 == self.m_state)

    self.m_labelCard:setString(tostring(self.m_helpNum))

    local obj = self:getObj()
    if nil == obj then
        return
    end
    
    local story = obj:getProperty("story")
    -- MyPrint('ActivityQuestionView:refreshUI story', story)
    local mStory = getLang(story, self.m_helpNum, self.m_totalStage, self.m_curStage)
    self.descLabel:setString(mStory)
end

function ActivityQuestionView:onClickBtn ()
    MyPrint("onClick clickBtn")
    local view = Drequire("game.QuestionActivity.QuestionAnswerView"):create(self.m_questData)
    PopupViewController:addPopupView(view)
end

function ActivityQuestionView:initScrollView ()
    local obj = self:getObj()
    if nil == obj then
        return
    end

    local node = cc.Node:create()

    local curY = 0

    -- 描述
    self.descLabel = cc.Label:create()
    local story = obj:getProperty("story")
    -- MyPrint('ActivityQuestionView:refreshUI story', story)
    local mStory = getLang(story, self.m_helpNum, self.m_totalStage, self.m_curStage)
    self.descLabel:setString(mStory)
    self.descLabel:setSystemFontSize(18)
    self.descLabel:setColor(cc.c3b(147, 122, 92))
    self.descLabel:setDimensions(518, 0)
    self.descLabel:setAnchorPoint(cc.p(0.5, 1))
    self.descLabel:setPosition(cc.p(0, curY))
    self.descLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    self.descLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    node:addChild(self.descLabel)
    curY = curY - self.descLabel:getContentSize().height

    -- 描述
    -- local labelDesc = cc.Label:create()
    -- labelDesc:setString(_lang('4510053'))
    -- labelDesc:setSystemFontSize(18)
    -- labelDesc:setDimensions(518, 0)
    -- labelDesc:setAnchorPoint(cc.p(0.5, 1))
    -- labelDesc:setPosition(cc.p(0, curY))
    -- labelDesc:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    -- node:addChild(labelDesc)
    -- curY = curY - labelDesc:getContentSize().height

    -- 空
    curY = curY - 10

    -- 奖励
    local rewardIds = obj:getProperty("rewardIds")
    if #rewardIds > 0 then
        -- local view = ActivityShowCellView.new(self)
        -- self.m_toolShowView = view
        -- -- 150217=在奖励中有几率获得
        -- view:setTitle(getLang("150217"))
        -- view:reloadData()
        -- node:addChild(view)
        -- view:setAnchorPoint(cc.p(0.5, 1))
        -- view:setPosition(cc.p(0, curY))
        -- curY = curY - view:getContentSize().height

        -- curY = curY - 10
    end

    local view = cc.ScrollView:create()
    view:setViewSize(self.m_listNode:getContentSize())
    if (math.abs(curY) < self.m_listNode:getContentSize().height) then
        node:setPositionY(self.m_listNode:getContentSize().height / 2.0 + math.abs(curY) / 2.0)
        curY = -self.m_listNode:getContentSize().height
    else 
        node:setPositionY(math.abs(curY))
    end
    view:setContentSize(cc.size(self.m_listNode:getContentSize().width, math.abs(curY)))
    view:addChild(node)
    node:setPositionX(view:getContentSize().width / 2)
    view:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - view:getContentSize().height))
    view:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    view:setDelegate()
    local function scrollViewDidScroll ()
        self:scrollViewDidScroll(view)
    end
    view:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_listNode:addChild(view)
end

function ActivityQuestionView:scrollViewDidScroll (view)
    local mindy = view:minContainerOffset().y
    local maxdy = view:maxContainerOffset().y
    local dy = view:getContentOffset().y
    if (dy < mindy) then
        view:setContentOffset(cc.p(0, mindy))
    end
    if (dy > maxdy) then
        view:setContentOffset(cc.p(0, maxdy))
    end
end

function ActivityQuestionView:onEnterFrame ()
	local obj = self:getObj()
    if nil == obj then
        return
    end

    local cdTime = 0
    if 2 == self.m_state or (3 == self.m_state and 2 == self.m_activityType) then
        cdTime = self.m_nextStageStartTime - getTimeStamp()
        self.m_labelCdTitle:setString(_lang_1('4510046', CCCommonUtilsForLua:call('timeLeftToCountDown', cdTime))) -- 距离下次答题活动开始还有{0}
    else
        cdTime = self.m_currentStageEndTime - getTimeStamp()
        self.m_labelCdTitle:setString(_lang_1('4510044', CCCommonUtilsForLua:call('timeLeftToCountDown', cdTime))) -- 本次答题活动{0}后结束
    end
    if cdTime < 0 and not self.resentAfterCd then
        self.resentAfterCd = true
        local cmd = Drequire("game.QuestionActivity.QuestionActivityCmd")('cmd')
        cmd:send()
    end
    MyPrint('ActivityQuestionView:onEnterFrame cdTime', cdTime)
end

-- 可重载
function ActivityQuestionView:cellWidth (view)
    return ActivityShowCellViewDelegate.cellWidth(self, view)
end

function ActivityQuestionView:cellCount (view)
    if view == nil then
        return 0
    end
    local obj = self:getObj()
    if nil == obj then
        return 0
    end

    local rewardIds = obj:getProperty("rewardIds")
    return #rewardIds
end

function ActivityQuestionView:createCellAtIdx (view, idx)
    MyPrint("ActivityQuestionView:createCellAtIdx", view, idx)
    local obj = self:getObj()
    if nil == obj or nil == view then
        return nil
    end

    local rewardIds = obj:getProperty("rewardIds")
    if idx > #rewardIds then
        return nil
    end

    local cell = ActivityCommonShowToolCell.new(rewardIds[idx], self.m_listNode)
    return cell
end

function ActivityQuestionView:getDetailCallBack (dictTable)
    self.resentAfterCd = false
    local tbl = dictToLuaTable(dictTable)

    self.m_questData = tbl
    -- 1 活动准备阶段
    -- 2 阶段答题准备阶段
    -- 3 阶段答题阶段
    -- 4 活动结束状状态
    -- 5 特殊的一种状态，最后一期的结束时间和总活动时间结束阶段
    self.m_state = tonumber(tbl.state)
    -- 0 未参加活动
    -- 1 参加活动但还是活动中
    -- 2 正常结束
    self.m_activityType = tonumber(tbl.activityType)

    if tbl.currentStageEndTime then
        self.m_currentStageEndTime = tonumber(tbl.currentStageEndTime) * 0.001
    end
    if tbl.nextStageStartTime then
        self.m_nextStageStartTime = tonumber(tbl.nextStageStartTime) * 0.001
    end

    self.m_helpNum = tbl.helpNumber or 0
    self.m_totalStage = tbl.stageNum or 0
    self.m_curStage = tbl.stageIndex or 0

    self:refreshUI()

    dump(self.m_questData, 'ActivityQuestionView:getDetailCallBack')
end

function ActivityQuestionView:onEnter ()
	self:onEnterFrame()
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 0.5, false))

    registerScriptObserver(self, self.getDetailCallBack, "question_answer_detail")

    self.m_questData = {}
    -- local cmd = Drequire("game.command.QuestionDetailCmd").create()
    local cmd = Drequire("game.QuestionActivity.QuestionActivityCmd")('cmd')
    cmd:send()
end

function ActivityQuestionView:onExit ()
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "question_answer_detail")
end

return ActivityQuestionView

