local AnswerQuestionRaceView =
    class(
    "AnswerQuestionRaceView",
    function()
        return PopupBaseView:call("create")
    end
)
AnswerQuestionRaceView.__index = AnswerQuestionRaceView
-- local StateTypes = {
--     start_in_room = "start_in_room",
--     prepare = "prepare",
--     choice_begin = "choice_begin",
--     choice_end = "choice_end",
--     show_correct = "show_correct",
--     report = "report",
-- }

local AnswerQuestionRaceController = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceController")

local StateTypes = AnswerQuestionRaceController.StateTypes

function AnswerQuestionRaceView:create(raceId)
    local view = AnswerQuestionRaceView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "festival_answer_question_race_face")
    CCLoadSprite:call("loadDynamicResourceByName", "answer_question_choice_ani_face")
    Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceView_ui"):create(view, 0)
    if view:initView(raceId) == false then
        return nil
    end
    return view
end

function AnswerQuestionRaceView:initView(raceId)
    -- dump(data, "AnswerQuestionRaceView:initView")
    registerNodeEventHandler(self)

    -- self.ui.m_judgeMaskNode:setTouchEnabled(true)
    -- self.ui.m_judgeMaskNode:setSwallowsTouches(true)

    self.ctl = AnswerQuestionRaceController.new(raceId)

    -- XEvtTimer:on("AnswerQuestionRaceView:refreshPerson", function()
    --     self:refreshViewOfPerson()
    -- end)
    XEvtTimer:on(
        "AnswerQuestionRaceBaseState:onEnter",
        function(param)
            self:stateEnter(param)
        end
    )
    XEvtTimer:on(
        "AnswerQuestionRaceBaseState:onExit",
        function(param)
            self:stateExit(param)
        end
    )

    XEvtTimer:on(
        "AnswerQuestionRaceView:close",
        function()
            self:onClickClose()
        end
    )

    XEvtTimer:on(
        "AnswerQuestionRaceCmd.resp.info",
        function(data)
            self:refreshViewOfPerson()

            local nextReqInfoTick = data and data.nextReqInfoTick and data.nextReqInfoTick / 1000
            local last = 5
            if nextReqInfoTick then
                last = getTimeStamp() - nextReqInfoTick
                if last > 0 and last < 10 then
                else
                    last = 5
                end
            end
            if self.reqInfoTimer1 then
                XEvtTimer:cancelTimer(self.reqInfoTimer1)
                self.reqInfoTimer1 = nil
            end
            self.reqInfoTimer1 =
                XEvtTimer:delayTimer(
                last,
                function()
                    self.ctl:doReqInfo()
                end
            )
        end
    )

    self.ui.m_nextQuestionTimerNode:setVisible(false)
    self.ui.m_judgeRootNode:setVisible(false)

    self:initPersonAniView()
    self.ctl:changeStateByType(StateTypes.start_in_room)

    return true
end

function AnswerQuestionRaceView:onCleanup()
    if self.questionTimeoutId then
        XEvtTimer:cancelTimer(self.questionTimeoutId)
        self.questionTimeoutId = nil
    end
    if self.reqInfoTimer1 then
        XEvtTimer:cancelTimer(self.reqInfoTimer1)
        self.reqInfoTimer1 = nil
    end
    if self.nextQuestionTimeoutId then
        XEvtTimer:cancelTimer(self.nextQuestionTimeoutId)
        self.nextQuestionTimeoutId = nil
    end

    XEvtTimer:off("AnswerQuestionRaceView:close")
    -- XEvtTimer:off("AnswerQuestionRaceView:refreshPerson")
    XEvtTimer:off("AnswerQuestionRaceBaseState:onEnter")
    XEvtTimer:off("AnswerQuestionRaceBaseState:onExit")
    XEvtTimer:off("AnswerQuestionRaceCmd.resp.info")

    XEvtTimer:post("AnswerQuestionRaceView:onCleanup")
end

function AnswerQuestionRaceView:onEnter()
end

function AnswerQuestionRaceView:onExit()
end

function AnswerQuestionRaceView:stateEnter(param)
    local type = param.type

    if type == StateTypes.start_in_room then
        self.ctl:doReqInfo()
        self.ui.m_topInfoRootNode:setVisible(false)
        self.ui.m_questionRootNode:setVisible(false)
        self:closeIfCorrect()
        -- self:refreshViewAll()
        self:refreshViewOfPerson()
        self:refreshViewOfQuestion()
    elseif type == StateTypes.prepare then
        self.ui.m_topInfoRootNode:setVisible(false)
        self.ui.m_questionRootNode:setVisible(false)
        self:showPrepareView()
    elseif type == StateTypes.choice_begin then
        self:refreshViewOfQuestion()
        self:resetMyselfPersonAniView()
    elseif type == StateTypes.choice_end then
        self:refreshViewOfQuestion()
        self:refreshViewOfPerson()
    elseif type == StateTypes.show_correct then
        -- self:refreshViewOfJudge()
        self:showIfCorrect()
    elseif type == StateTypes.report then
        self:showResultView()
    end
end

function AnswerQuestionRaceView:stateExit(param)
    local type = param.type

    if type == StateTypes.start_in_room then
        self.ui.m_topInfoRootNode:setVisible(true)
        self.ui.m_questionRootNode:setVisible(true)
    elseif type == StateTypes.prepare then
        self.ui.m_topInfoRootNode:setVisible(true)
        self.ui.m_questionRootNode:setVisible(true)
        self:closePrepareView()
    elseif type == StateTypes.choice_begin then
    elseif type == StateTypes.choice_end then
    elseif type == StateTypes.show_correct then
        self:closeIfCorrect()
        self:resetPersonAniView()
    elseif type == StateTypes.report then
    end
end

-- function AnswerQuestionRaceView:refreshViewAll()
--     self:refreshViewOfPerson()
--     self:refreshViewOfQuestion()
--     -- self:refreshViewOfJudge()
--     -- self:refreshViewOfEndResult()
-- end

function AnswerQuestionRaceView:refreshViewOfPerson()
    self.ui.m_goldPoolCountLabel:setString(self.ctl:getGoldPoolLast() or 0)
    self.ui.m_totalPlayersLabel:setString(self.ctl:getTotalPlayerCount() or 0)
    self.ui.m_lastPlayersLabel:setString(self.ctl:getLastPlayerCount() or 0)

    local count1, count2 = self.ctl:getChoicePlayerCount()

    self.ui.m_choice1CountLabel:setString(getLang("650432", count1))
    self.ui.m_choice2CountLabel:setString(getLang("650432", count2))

    -- self.ui.m_awardLabel:setString(self.ctl:getMyGainGoldCount())
    -- self.ui.m_lifeLabel:setString(self.ctl:getMyRemainLifeTimes())
    -- self.ui.m_lifeDescLabel:setString(getLang("650435"))
    local richText = IFHyperlinkText:call("create", getLang("650433", self.ctl:getMyGainGoldCount()), cc.size(640, 0))
    richText:setAnchorPoint(ccp(0, 0.5))
    richText:setPosition(0, 0)
    self.ui.m_awardLBNode:removeAllChildren()
    self.ui.m_awardLBNode:addChild(richText)

    richText = IFHyperlinkText:call("create", getLang("650434", self.ctl:getMyRemainLifeTimes()), cc.size(640, 0))
    richText:setAnchorPoint(ccp(0, 0.5))
    richText:setPosition(0, 0)
    self.ui.m_lifeLBNode:removeAllChildren()
    self.ui.m_lifeLBNode:addChild(richText)

    self:refreshPersonAniView()
end

function AnswerQuestionRaceView:refreshViewOfQuestion()
    if self.questionTimeoutId then
        XEvtTimer:cancelTimer(self.questionTimeoutId)
        self.questionTimeoutId = nil
    end
    self.questionTimeoutId =
        XEvtTimer:createCounterTimer(
        self.ctl:getCurStageTimeoutAt(),
        function(last)
            if last < 0 then
                if self.questionTimeoutId then
                    XEvtTimer:cancelTimer(self.questionTimeoutId)
                    self.questionTimeoutId = nil
                end
                self.ui.m_timerLabel:setString("")
                self.ctl:doReqInfo()
            else
                self.ui.m_timerLabel:setString(format_time(last))
            end
        end
    )

    self.ui.m_questionOrderLabel:setString(getLang("4510071", self.ctl:getCurStageNum() or 0)) -- 4510071=题目{0}
    local config = self.ctl:getCurQuestionConfig()
    if not config then
        return
    end
    self.ui.m_questionContentLabel:setString(getLang(config.question))
    for i = 1, 2 do
        self.ui["m_answer" .. i .. "Label"]:setString(getLang(config.sections[i]))
    end

    local type = self.ctl:getCurStateType()
    if type == StateTypes.choice_begin then
        for i = 1, 2 do
            self.ui["m_selectSpr" .. i]:setVisible(false)
        end
    else
        local sel = self.ctl:getMySection()
        for i = 1, 2 do
            self.ui["m_selectSpr" .. i]:setVisible(sel == i)
        end
    end
end

-- function AnswerQuestionRaceView:refreshViewOfJudge()

-- end

-- function AnswerQuestionRaceView:refreshViewOfEndResult()
--     local type = self.ctl:getCurStateType()
--     if type == StateTypes.report then

--     end
-- end

function AnswerQuestionRaceView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function AnswerQuestionRaceView:onClickSection1()
    self.ctl:doReqMakeChoice(1)
end

function AnswerQuestionRaceView:onClickSection2()
    self.ctl:doReqMakeChoice(2)
end

function AnswerQuestionRaceView:showPrepareView()
    local view =
        Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRacePrepareView"):create(
        self.ctl:getRaceStartAt(),
        self.ctl:getGoldPoolLast()
    )
    if view then
        if self.prepareView then
            PopupViewController:call("removePopupView", self.prepareView)
        end
        PopupViewController:call("addPopupView", view)
        self.prepareView = view
    end
end

function AnswerQuestionRaceView:closePrepareView()
    if self.prepareView then
        PopupViewController:call("removePopupView", self.prepareView)
        self.prepareView = nil
    end
end

function AnswerQuestionRaceView:showIfCorrect()
    self.ui.m_judgeRootNode:setVisible(true)
    if self.ctl:getQuestionCorrectAnswer() == self.ctl:getMySection() then
        self.ui.m_questionResultDesc1Label:setString(getLang("670531"))
        self.ui.m_questionResultDescLabel:setString(getLang("670532"))
        self.ui.m_wrongAnswerBgNode:setVisible(false)
        self.ui.m_correctAnswerBgNode:setVisible(true)
    else
        self.ui.m_questionResultDesc1Label:setString(getLang("670533"))
        self.ui.m_questionResultDescLabel:setString(getLang("670534"))
        self.ui.m_wrongAnswerBgNode:setVisible(true)
        self.ui.m_correctAnswerBgNode:setVisible(false)
    end

    if self.ctl:getNextQuestionBeginAt() > 0 then
        self.ui.m_nextQuestionTimerNode:setVisible(true)

        if self.nextQuestionTimeoutId then
            XEvtTimer:cancelTimer(self.nextQuestionTimeoutId)
            self.nextQuestionTimeoutId = nil
        end
        self.nextQuestionTimeoutId =
            XEvtTimer:createCounterTimer(
            self.ctl:getNextQuestionBeginAt(),
            function(last)
                if last < 0 then
                    if self.nextQuestionTimeoutId then
                        XEvtTimer:cancelTimer(self.nextQuestionTimeoutId)
                        self.nextQuestionTimeoutId = nil
                    end
                    self.ui.m_nextQuestionTimerLabel:setString("")
                    self.ui.m_nextQuestionTimerNode:setVisible(false)
                else
                    self.ui.m_nextQuestionTimerLabel:setString(format_time(last))
                end
            end
        )
    else
        self.ui.m_nextQuestionTimerNode:setVisible(false)
    end
end

function AnswerQuestionRaceView:closeIfCorrect()
    self.ui.m_judgeRootNode:setVisible(false)
    if self.nextQuestionTimeoutId then
        XEvtTimer:cancelTimer(self.nextQuestionTimeoutId)
        self.nextQuestionTimeoutId = nil
    end
end

function AnswerQuestionRaceView:showResultView()
    local view =
        Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceResultView"):create(self.ctl:getRaceReport())
    if view then
        if self.reportView then
            PopupViewController:call("removePopupView", self.reportView)
        end
        PopupViewController:call("addPopupView", view)
        self.reportView = view
    end
end

function AnswerQuestionRaceView:initPersonAniView()
    local node = self:createPersonAni()
    if node then
        self.ui.m_personStartNode:addChild(node)
        node:setPosition(0, -100)
    else
        return
    end
    self.CenterPersonAni = node

    node = self:createPersonAni(true)
    if node then
        self.ui.m_personStartNode:addChild(node)
        node:setPosition(0, 50)
    else
        return
    end
    self.MyPersonAni = node

    local row = 5
    local line = 5
    local areaSize = self.ui.m_aniAreaNode:getContentSize()
    local dx = areaSize.width / 2 / (row + 1)
    local dy = areaSize.height / (line + 1)

    local myRow = math.ceil(row / 2)
    local myLine = math.ceil(line / 2)

    local left = {}
    local right = {}
    for j = 1, line do
        if j ~= myLine then
            for i = 1, row do
                if i ~= myRow then
                    local x = 0 + i * dx
                    local y = areaSize.height - j * dy
                    table.insert(left, ccp(x, y))
                    x = areaSize.width - x
                    table.insert(right, ccp(x, y))
                end
            end
        end
    end
    self.MyAniPos = {
        ccp(myRow * dx, myLine * dy),
        ccp(areaSize.width - myRow * dx, myLine * dy)
    }
    self.AniStartPos = ccp(areaSize.width / 2, areaSize.height / 2 - 100)
    self.MyAniStartPos = ccp(areaSize.width / 2, areaSize.height / 2 + 50)
    self.AniPosArr = {left, right}
    self.aniCurCount = {0, 0}
    self.AniSideMaxCount = (row - 1) * (line - 1)
end

function AnswerQuestionRaceView:resetMyselfPersonAniView()
    self.MyPersonAni:setVisible(true)
    self.myAniSide = nil
    self.ui.m_myAniAreaNode:removeAllChildren()
end

function AnswerQuestionRaceView:resetPersonAniView()
    self.ui.m_aniAreaNode:removeAllChildren()
    self.aniCurCount = {0, 0}

    self.CenterPersonAni:setVisible(true)
    self:resetMyselfPersonAniView()
end

function AnswerQuestionRaceView:createAndMoveAPersonToSide(side)
    local pos = self:getNextPersonAniPos(side)
    if not pos then
        return
    end

    local node = self:createPersonAni()
    self.ui.m_aniAreaNode:addChild(node)
    node:moveToPos(pos, self.AniStartPos)

    self.aniCurCount[side] = self.aniCurCount[side] + 1
    node:setTag(side * 1000 + self.aniCurCount[side])
end

function AnswerQuestionRaceView:moveMyselfToSide(side)
    local pos = self.MyAniPos[side]
    if not pos or self.myAniSide then
        return
    end

    local node = self:createPersonAni(true)
    self.ui.m_myAniAreaNode:addChild(node)

    node:moveToPos(pos, self.MyAniStartPos)

    node:setTag(side * 10000 + side)

    self.MyPersonAni:setVisible(false)
end

function AnswerQuestionRaceView:getNextPersonAniPos(side)
    if not self.aniCurCount[side] then
        return
    end
    local idx = self.aniCurCount[side] + 1
    if idx > self.AniSideMaxCount then
        return
    end
    return self.AniPosArr[side][idx]
end

function AnswerQuestionRaceView:getMyPersonAniPos(side)
    return self.MyAniPos[side]
end

-- function AnswerQuestionRaceView:createPersonAni()
--     -- AvatarController:getInstance():createNodeByAvatarConfig("xueguai_walk")
--     -- local pack = "answer_question_choice_ani_face"
--     local ani = "answer_question_choice_ani_face_idle"

--     local node = cc.Node:create()
--     local aniObj = Drequire("game.avatar.AvatarFaceShowView").new("CityBalloon_face")
--     aniObj:setScale(0.2)
--     node:addChild(aniObj)
--     return node
-- end

function AnswerQuestionRaceView:createPersonAni(glow)
    local ani = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceAni"):create()
    ani:setGlow(glow)
    return ani
end

function AnswerQuestionRaceView:refreshPersonAniView()
    if self.ctl:getCurStateType() ~= StateTypes.choice_end then
        return
    end
    local count1, count2 = self.ctl:getChoicePlayerCount()
    local total = self.ctl:getLastPlayerCount()

    local aniCount1
    local aniCount2
    if total <= self.AniSideMaxCount then
        aniCount1 = count1
        aniCount2 = count2
    else
        aniCount1 = math.floor(count1 / total * self.AniSideMaxCount)
        aniCount2 = math.floor(count2 / total * self.AniSideMaxCount)
    end
    if aniCount1 > count1 then
        aniCount1 = count1
    end
    if aniCount2 > count2 then
        aniCount2 = count2
    end

    local side1, side2 = self.aniCurCount[1], self.aniCurCount[2]
    for i = side1 + 1, aniCount1 do
        self:createAndMoveAPersonToSide(1)
    end
    for i = side2 + 1, aniCount2 do
        self:createAndMoveAPersonToSide(2)
    end

    if count1 + count2 >= total then
        self.CenterPersonAni:setVisible(false)
    end

    if not self.myAniSide then
        local sel = self.ctl:getMySection()
        if sel == 1 or sel == 2 then
            self:moveMyselfToSide(sel)
            self.myAniSide = sel
        end
    end
end

return AnswerQuestionRaceView
