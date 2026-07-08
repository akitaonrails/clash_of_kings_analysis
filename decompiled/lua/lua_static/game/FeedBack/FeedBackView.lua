local FeedBackView = class("FeedBackView",
    function()
        return PopupBaseView:create()
    end
)
FeedBackView.__index = FeedBackView

function FeedBackView:create(info)
    local view = FeedBackView.new()
    Drequire("game.FeedBack.FeedBackView_ui"):create(view, 0)
    if view:initView(info) then
        return view
    end
end

function FeedBackView:initView(info)
    dump("FeedBackView:initView ")
    self:registerTouchFuncs()
    self.m_info = info

    self.ui.m_titleLabel:setString(getLang(self.m_info.title))
    -- self.ui.m_desLabel:setString(getLang(self.m_info.description))
    self.testLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(520,0))
    self.testLabel:setVisible(false)
    self:addChild(self.testLabel, -1)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang("114047"))
    self:initDataList()
    return true
end

function FeedBackView:onEnter()
    self.needUpdate = false
    registerScriptObserver(self, self.updateAnswerNotify, "msg_feed_back_answer_update")
    registerScriptObserver(self, self.updateView, "msg_feed_back_view_update")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 0.1, false)
end

function FeedBackView:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end

    unregisterScriptObserver(self, "msg_feed_back_answer_update")
    unregisterScriptObserver(self, "msg_feed_back_view_update")
end

-- 显示问题逻辑
function FeedBackView:initDataList()
    -- 可提交册数
    local leftTime = tonumber(self.m_info.feedback_times) - tonumber(self.m_info.cur_feedback_times)
    self.ui.m_sug:setString(getLang("9441412", leftTime))
    self.ui.m_goButton:setEnabled(false)

    if self.suggestList == nil then
        local tmp = string.split(self.m_info.dialog, ";")
        self.suggestList = {}
        self.suggestList[1] = {
            cellType = 1,
            index = 0,
            quest = self.m_info.description,
        }
        for i, id in pairs(tmp) do
            self.suggestList[i+1] = {
                index = i,
                quest = id,
                answer = "",
                cellType = 2,
            }
        end
    end

    self.ui:setTableViewDataSource("m_pTableView11", self.suggestList)
end

function FeedBackView:onTouchBegan(x, y)
    -- dump("FeedBackView onTouchBegan ~~~~~~~~~~~~~~")
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
        return true
    end

    return false
end

function FeedBackView:onTouchMoved(x, y)
    -- dump("FeedBackView onTouchMoved ~~~~~~~~~~~~~~")
end

function FeedBackView:onTouchEnded(x, y)
    -- dump("FeedBackView onTouchEnded ~~~~~~~~~~~~~~")
    if self.touchType == 1 and not touchInside(self.ui.m_touchNode, x, y) then
        self:call("closeSelf")
    end
end

function FeedBackView:onTipClick()
    local view = Drequire("game.FeedBack.FeedBackRewardView"):create(self.m_info)
    PopupViewController:addPopupView(view)
end

function FeedBackView:cellSizeForTable(tab, idx)
    -- 根据数量进行判断
    local data = self.suggestList[idx + 1]

    if data then
        if data.cellType == 1 then
            local text = getLang(data.quest)
            self.testLabel:setString(text)
            local size = self.testLabel:getContentSize()
            return 560, size.height + 10
        else
            local answerPosY = 75
            local answerHeight = 25
            data.titlePos = answerPosY + answerHeight
            if data.answer ~= "" then
                local text = "A: " .. data.answer
                self.testLabel:setString(text)
                local size = self.testLabel:getContentSize()
                if size.height > 25 then
                    -- dump(size.height, "size.height is: ")
                    answerHeight = size.height
                    data.titlePos = answerHeight + answerPosY
                end
            end

            local text = data.index..":"..getLang(data.quest)
            self.testLabel:setString(text)
            local size = self.testLabel:getContentSize()
            -- dump(text, " height is: "..size.height)
            return 560, data.titlePos+size.height + 5
        end
    else
        return 560, 130
    end
end

function FeedBackView:onEnterFrame(dt)
    if self.needUpdate then
        self.needUpdate = false
        local offset = self.ui.m_pTableView11:getContentOffset()
        -- self.ui:setTableViewDataSource("m_pTableView11", self.suggestList)
        self.ui.m_pTableView11:reloadData()
        self.ui.m_pTableView11:setContentOffset(offset)

        if (tonumber(self.m_info.feedback_times) - tonumber(self.m_info.cur_feedback_times)) > 0 then
            for _, data in pairs(self.suggestList) do
                if data.answer and data.answer ~= "" then
                    dump(data.answer, " data.answer is: ")
                    self.ui.m_goButton:setEnabled(true)
                    return
                end
            end
        end
        self.ui.m_goButton:setEnabled(false)
        -- dump("FeedBackView:updateAnswerNotify ~~~~~~~~~~2222222222")
    end
end

function FeedBackView:updateAnswerNotify()
    self.needUpdate = true
end

function FeedBackView:updateView()
    self.m_info.cur_feedback_times = FeedBackController:getFeedBackTimes()
    for _, data in pairs(self.suggestList) do
        data.answer = ""
    end
    local leftTime = tonumber(self.m_info.feedback_times) - tonumber(self.m_info.cur_feedback_times)

    self.ui.m_sug:setString(getLang("9441412", leftTime))
    self.ui.m_goButton:setEnabled(false)
    self.ui.m_pTableView11:reloadData()
    LuaController:flyHint("", "", getLang("137690"))
    -- self:initDataList()
end

function FeedBackView:onGoButtonClick()
    local suggest = {}
    local hasMsg = false
    for _, data in pairs(self.suggestList) do
        if data.answer ~= "" then
            suggest["suggestion" .. data.index] = data.answer
            hasMsg = true
        end
    end

    if hasMsg then
        suggest.modelIdStr = self.m_info.id
        -- dump(suggest, " FeedBackView:onGoButtonClick suggest is: ")
        FeedBackController:sendSuggest(suggest)
    else
        LuaController:flyHint("", "", getLang("E000000"))
    end
end

return FeedBackView