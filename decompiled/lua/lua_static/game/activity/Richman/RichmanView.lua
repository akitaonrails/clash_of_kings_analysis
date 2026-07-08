-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 主页面

local RichmanView = class("RichmanView", PopupBaseView)
function RichmanView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "FlopGift_face")
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onClickAddTicket", "onBtnTask", "onBtnPlay", "onAddClick", "onSubClick",
    "onBtnSkipAnim", "onBtnSkipRwd", "onBtnPreview" })
	self:initView()
end

local SKIP_ANIM_SAVE_KEY = 'richman_skip_anim'
local SKIP_REWARD_SAVE_KEY = 'richman_skip_rwd'
local DICE_NUM = 5
function RichmanView:initView()
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():getEvent('onPlayDiceBack'):add(self.onPlayDiceBack,self)
    self.itemPosTbl = {
        { -30,175 },{ 27,143 },{ 84,111 },{ 141,143 },{ 198,111 },{ 255,79 },
        { 198,47 },{ 255,15 },{ 198,-17 },{ 141,-49 },{ 198,-81 },{ 255,-113 },
        { 198,-145 },{ 141,-177 },{ 198,-209 },{ 255,-241 },{ 198,-273 },{ 141,-305 },
        { 84,-273 },{ 27,-241 },{ -30,-273 },{ -87,-241 },{ -144,-273 },{ -201,-241 },
        { -144,-209 },{ -201,-177 },{ -144,-145 },{ -201,-113 },{ -258,-81 },{ -201,-49 },
        { -144,-17 },{ -201,15 },{ -258,47 },{ -201,79 },{ -144,111 },{ -87,143 },
    }
    self.m_orderTbl = { 
        1, 2, 4, 3, 5, 6,
        7, 8, 9, 10, 11, 12,
        13, 14, 15, 16, 17, 20,
        19, 18, 36, 35, 34, 33,
        32, 31, 30, 29, 28, 27,
        26, 25, 22, 21, 24, 23,
    }

    self.m_dicePos = {
        {ccp(0,0)},
        {ccp(-80,0), ccp(80,0)},
        {ccp(-80,-80), ccp(0,50), ccp(80,-80)},
        {ccp(-80,0), ccp(0,80), ccp(80,0), ccp(0,-80)},
        {ccp(0,0), ccp(-80,0), ccp(0,80), ccp(80,0), ccp(0,-80)},
    }
    
    self:initStaticTxt()
    self:initAnimAndParNode( )
    self:initInputNumber()

    local skip_anim = cc.UserDefault:getInstance():getIntegerForKey(SKIP_ANIM_SAVE_KEY, 0)
    local skip_rwd = cc.UserDefault:getInstance():getIntegerForKey(SKIP_REWARD_SAVE_KEY, 0)
    self.m_skip_anim = skip_anim == 1
    self.m_skip_rwd = skip_rwd == 1
    self.ui.m_selectedIconSkipAnim:setVisible(self.m_skip_anim)
    self.ui.m_selectedIconSkipRwd:setVisible(self.m_skip_rwd)
    self.ui.m_nodeColumn1:setVisible(false)
    self.ui.m_btnTask:setEnabled(false)
    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function RichmanView:refreshView()
    self:refreshNodes()
    if not self.m_hadInit then
        self.m_hadInit = true
        self:resetTicketIcon(  )
        -- 添加棋子
        local animationObj = utils.createSpine( 'RichmanChess_face' )
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "2_loop", true)
            self.ui.m_itemsRoot:addChild(animationObj)
            self.m_chessObj = animationObj
            self:setChessPos()
        end
        self.ui.m_btnTask:setEnabled(true)
        if self:getMgrIns():checkShowFAQ() then
            self:onClickBtnFaq()
        end
        local saveKey = self:getMgrIns():getSaveKey()
        cc.UserDefault:getInstance():setIntegerForKey(saveKey, self:getMgrIns():getActivityEndAt())
    end
    self.ui.m_coinNum:setString('x'..self:getTicketCount())
    self:refreshBottomNodes()
    self:checkRedDot()
end

function RichmanView:setChessPos(nowIndex)
    if not nowIndex then
        nowIndex = tonumber(self:getMgrIns():getCurDataMem('nowIndex'))
    end
    local pos = ccp(self.m_itemsDataTbl[nowIndex]:getPositionX(), self.m_itemsDataTbl[nowIndex]:getPositionY())
    self.m_chessObj:setPosition(pos)
    self.chessPos = nowIndex
end

function RichmanView:refreshNodes()
    local itemsDataTbl = self.m_itemsDataTbl or {}
    if table.isNilOrEmpty(itemsDataTbl) then
        self.ui.m_itemsRoot:removeAllChildren()
    end
    for _,order in ipairs(self.m_orderTbl) do
        local posData = self.itemPosTbl[order]
        local _nodeItem = nil
        local latticeData = self:getMgrIns():getCurDataMem("latticeData")
        if not self.m_hadInitNode then
            _nodeItem = Drequire("game.activity.Richman.RichmanViewNode"):create()
            _nodeItem:setPosition(posData[1],posData[2])
            self.ui.m_itemsRoot:addChild(_nodeItem)
            table.insert(itemsDataTbl, _nodeItem)
        else
            _nodeItem = itemsDataTbl[order]
        end
        _nodeItem:refreshCell(latticeData[order], order)
    end
    if not self.m_hadInitNode then
        table.sort(itemsDataTbl, function(a, b)
            return a.m_idx < b.m_idx
        end)
        self.m_hadInitNode = true
    end
    self.boardSize = #itemsDataTbl
    self.m_itemsDataTbl = itemsDataTbl
end

function RichmanView:refreshBottomNodes()
    local canFreeThrow = self:getMgrIns():checkCanFreePlay()
    self.m_editBox:setTouchEnabled(not canFreeThrow)
    if canFreeThrow then
        self.ui.m_itemCount:setString(getLang('139381'))
    else
        self:onNumberChange(self.m_curPlayNum)
    end
end

function RichmanView:onPlayDiceBack(data)
    local circleRwd = data.rewardTypeA
    if not table.isNilOrEmpty(circleRwd) then
        local tmpRwd = clone(circleRwd[1])
        for idx,one_reward in ipairs(circleRwd) do
            if idx ~= 1 then
                for k,v in ipairs(one_reward) do
                    local info = table.find(tmpRwd, function(cur)
                        return cur.value.itemId == v.value.itemId
                    end)
                    if info then
                        info.value.rewardAdd = tostring(atoi(info.value.rewardAdd) + atoi(v.value.rewardAdd))
                    else
                        table.insert(tmpRwd, v)
                    end
                end
            end
        end
        self.m_circleRwd = tmpRwd
    else
        self.m_circleRwd = nil
    end

    self.m_nodeRwd = data.rewardTypeB
    local diceCount = 0
    local diceCounts = data.diceCounts
    for _,v in ipairs(diceCounts) do
        diceCount = diceCount + atoi(v)
    end
    self.m_diceCount = diceCount
    self.m_diceCounts = diceCounts
    self:getDiceNum()
    self:checkRedDot()
end

function RichmanView:checkRedDot()
    local redCount = self:getMgrIns():getTaskCanGetRwdCount()
    self.ui.m_taskRedDot:setVisible(redCount > 0)
end

function RichmanView:resetData()
    self.m_circleRwd = nil
    self.m_nodeRwd = nil
    self.m_diceCount = nil
    self.m_diceCounts = nil
end

function RichmanView:initInputNumber()
    self.m_maxPlayNum = 5
    self.m_minPlayNum = 1
    self.m_curPlayNum = 1
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
    self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox:setFontSize(22)
    self.m_editBox:setFontColor(cc.c3b(255,255,255))
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
    self.m_editBox:setPlaceHolder("1")
    -- self.m_editBox:setTouchEnabled(false)
    if self.m_maxPlayNum <= 0 then
        self.m_editBox:setPlaceHolder("0")
    end
    self.m_editLastTime = "0"--控制数字输出
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
        elseif tostring(pSender) == "ended" then
        elseif tostring(pSender) == "return" then
            if self.m_editBox:getText() ~= nil then
                local num = atoi(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxPlayNum), self.m_minPlayNum)
                self.m_curPlayNum = num
                self:onNumberChange(self.m_curPlayNum)
            end
        elseif tostring(pSender) == "changed" then
            if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
                self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            if tonumber(self.m_editBox:getText()) ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxPlayNum), self.m_minPlayNum)
                self.m_curPlayNum = num
                self:onNumberChange(self.m_curPlayNum)
            end
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)
    self.m_editBox:setText(self.m_minPlayNum < 1 and 1 or self.m_minPlayNum)
    self.ui.m_editNode:addChild(self.m_editBox)
end

function RichmanView:onNumberChange( num )
    self.ui.m_itemCount:setString(getLang('351367',num))
    self.m_editBox:setText(num)
end

function RichmanView:onSubClick()
    if self:getMgrIns():checkCanFreePlay() then
        return
    end
    local curNum = self.m_curPlayNum - 1
    curNum = math.max(self.m_minPlayNum,curNum)
    self.m_curPlayNum = curNum
    self:onNumberChange(self.m_curPlayNum)
end

function RichmanView:onAddClick()
    if self:getMgrIns():checkCanFreePlay() then
        return
    end
    local curNum = self.m_curPlayNum + 1
    curNum = math.min(self.m_maxPlayNum,curNum)
    self.m_curPlayNum = curNum
    self:onNumberChange(self.m_curPlayNum)
end

function RichmanView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_itemCount, getLang('351367',1)},
        {self.ui.m_skipAnimDes, getLang('351368')},
        {self.ui.m_skipRwdDes, getLang('351369')},
        {self.ui.m_taskTxt, getLang('351370')},
        {self.ui.m_previewTxt, getLang('350405')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    utils.attachBgToLabel(self.ui.m_taskTxt)
    utils.attachBgToLabel(self.ui.m_previewTxt)
end

function RichmanView:resetTicketIcon(  )
    if not self.m_hasSet then
        self.m_hasSet = true
        local r = {
            self.ui.m_juanSpr1,
            self.ui.m_juanSpr2,
        }
        local itemId = self:getMgrIns():getCurDataMem('itemId')
        -- local itemId = '36005781'
        for i,v in ipairs(r) do
            utils.resetItemIcon(v,itemId)
        end
    end
end

function RichmanView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.Richman.RichmanMgr").getInstance()
    end
    return self.m_mgrIns
end

--特殊特效动画在这里添加
function RichmanView:initAnimAndParNode( )
    self.m_animaObjTbl = {}
    for i = 1, DICE_NUM do
        local animaObj = utils.createSpine( 'RichmanDice_face' )
        if animaObj then
            animaObj:setToSetupPose()
            animaObj:setScale(0.6)
            self.ui.m_animNode:addChild(animaObj)
            animaObj:registerSpineEventHandler(function(event) self:diceCompleteHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            animaObj:setVisible(false)
            table.insert(self.m_animaObjTbl, animaObj)
        end
    end
end

function RichmanView:diceCompleteHandler(event)
    if not self.m_startPlay then
        local nums = {}
        local num = self.m_diceCount
        while num>0 do
            table.insert(nums, num%10)
            num = math.floor(num/10)
        end
        for i = 1, 2 do
            local sprNum = self.ui[table.concat({'m_sprNum1_',i})]
            if nums[i] then
                sprNum:setVisible(true)
                local spriteFrameName = table.concat({"Richman_Num0", nums[i], ".png"})
                local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
                if picFrame then
                    sprNum:setSpriteFrame(picFrame)
                end
            else
                sprNum:setVisible(false)
            end
        end
        if #nums>1 then
            self.ui.m_sprNum1_1:setPositionX(18)
        else
            self.ui.m_sprNum1_1:setPositionX(0)
        end
        self.ui.m_nodeColumn1:setVisible(true)

        self:jumpAni(self.m_diceCount)
    end
    self.m_startPlay = true
end

function RichmanView:getDiceNum()
    local diceCount = self.m_diceCount
    if diceCount and not table.isNilOrEmpty(self.m_animaObjTbl) then
        if self.m_skip_anim then
            local leftChessStep = math.mod(self.chessPos + self.m_diceCount, self.boardSize)
            leftChessStep = leftChessStep == 0 and self.boardSize or leftChessStep
            self:setChessPos()
            self:showRewardView(self.m_circleRwd)
            self:runAction(utils.getDelayAction( 0.2, function (  )
                self:showRewardView(self.m_nodeRwd, nil, true)
                self:resetData()
            end ))
        else
            local count = self:getCurPlayCount()
            for i = 1, count do
                local animaObj = self.m_animaObjTbl[i]
                animaObj:setToSetupPose()
                animaObj:setVisible(true)
                animaObj:setPosition(self.m_dicePos[count][i])
                local showNum = self.m_diceCounts[i]
                animaObj:setAnimation(0, "animation_" .. showNum, false)
            end
        end
    end
end

function RichmanView:jumpAni(jumpNum)
    local chessObj = self.m_chessObj
    if chessObj then
        local aimChessPos = self.chessPos + jumpNum
        local leftChessStep = 0 --套圈后剩余步数
        if aimChessPos > self.boardSize then
            leftChessStep = aimChessPos - self.boardSize
            aimChessPos = self.boardSize
        end
        local itemsDataTbl = self.m_itemsDataTbl
        local startNextPos = self.chessPos == self.boardSize and 1 or self.chessPos+1
        local pos = ccp(itemsDataTbl[startNextPos]:getPositionX(), itemsDataTbl[startNextPos]:getPositionY())
        local move = cc.MoveTo:create(0.2, pos)
        local function onStartIndex()
            self:showRewardView(self.m_circleRwd, leftChessStep-1)
            self.m_circleRwd = nil
        end
        local function callback()
            self.chessPos = self.chessPos + 1 
            if self.chessPos == 1 or self.chessPos > self.boardSize then
                self.chessPos = 1
                onStartIndex()
            elseif aimChessPos > self.chessPos then
                local nextPos = self.chessPos + 1
                pos = ccp(itemsDataTbl[nextPos]:getPositionX(), itemsDataTbl[nextPos]:getPositionY())
                move = cc.MoveTo:create(0.2, pos)
                chessObj:runAction(cc.Sequence:create(move, cc.DelayTime:create(0.25),self.m_callFunc))
                local nodeAnimSeq = cc.Sequence:create(cc.DelayTime:create(0.2),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10)))
                itemsDataTbl[nextPos]:runAction(nodeAnimSeq)
            elseif self.chessPos == self.boardSize and leftChessStep ~= 0 then
                aimChessPos = leftChessStep
                self.chessPos = 0
                local nextPos = self.chessPos + 1
                pos = ccp(itemsDataTbl[nextPos]:getPositionX(), itemsDataTbl[nextPos]:getPositionY())
                move = cc.MoveTo:create(0.2, pos)
                chessObj:runAction(cc.Sequence:create(move, cc.DelayTime:create(0.25),self.m_callFunc))
                local nodeAnimSeq = cc.Sequence:create(cc.DelayTime:create(0.2),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10)))
                itemsDataTbl[nextPos]:runAction(nodeAnimSeq)
            else
                assert(leftChessStep == 0)
                self:showRewardView(self.m_nodeRwd, -1, true)
                self.m_nodeRwd = nil
            end
        end
        self.m_callFunc = cc.CallFunc:create(callback)
        chessObj:runAction(cc.Sequence:create(move,cc.DelayTime:create(0.25), self.m_callFunc))
        local nodeAnimSeq = cc.Sequence:create(cc.DelayTime:create(0.2),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10)))
        itemsDataTbl[startNextPos]:runAction(nodeAnimSeq)
    end
end

function RichmanView:onStartUpdateView( nextChessPos )
    self.ui.m_coinNum:setString('x'..self:getTicketCount())
    self:refreshBottomNodes()
    local latticeData = self:getMgrIns():getCurDataMem("latticeData")
    local itemsDataTbl = self.m_itemsDataTbl
    for idx, _node in ipairs(itemsDataTbl) do
        if idx ~= nextChessPos then
            _node:refreshCell(latticeData[idx], idx)
        end
    end
end

function RichmanView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    self:getMgrIns():getEvent('onPlayDiceBack'):remove(self.onPlayDiceBack,self)
    if self.m_circleRwd then
        createTableFlyReward(self.m_circleRwd)
    end
    if self.m_nodeRwd then
        createTableFlyReward(self.m_nodeRwd)
    end
end

function RichmanView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "351366"
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    UIComponent:call("showPopupView", 1)
    self:updateTimer()
end

function RichmanView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function RichmanView:payFinished()
    self.ui.m_coinNum:setString('x'..self:getTicketCount())
end

function RichmanView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("351382")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function RichmanView:updateTimer()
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

function RichmanView:buyCurrItem()
    local itemId = self:getMgrIns():getCurDataMem('itemId')
    if not string.isNilOrEmpty(itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        PopupViewController:addPopupView(view)
    end
end

function RichmanView:onClickAddTicket(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:buyCurrItem()
end

function RichmanView:onBtnTask(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire("game.activity.Richman.RichmanTaskView"):create()
    PopupViewController:addPopupView(view)
end

function RichmanView:onBtnPlay(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if not table.isNilOrEmpty(self.m_animaObjTbl) then
        local count = self:getCurPlayCount()
        if not self:getMgrIns():checkCanFreePlay() and count>self:getTicketCount() then
            self:buyCurrItem()
            return
        end
        self.ui.m_playBtn:setEnabled(false)
        self:getMgrIns():reqPlayDice(count)
    end
end

function RichmanView:getCurPlayCount()
    local canFreeThrow = self:getMgrIns():checkCanFreePlay()
    local count = canFreeThrow and 1 or self.m_curPlayNum
    return count
end

function RichmanView:showRewardView( rwdData, step, show_multiple )
    if table.isNilOrEmpty(rwdData) then
        return
    end
    local function callBack()
        createTableFlyReward(rwdData)
        if not self.m_skip_anim and step and step > 0 then
            self:onStartUpdateView(step+1)
            self:jumpAni(step)
        else
            self:refreshView()
            self.ui.m_playBtn:setEnabled(true)
            local count = self:getCurPlayCount()
            for i = 1, count do
                self.m_animaObjTbl[i]:setVisible(false)
                self.ui.m_nodeColumn1:setVisible(false)
            end
            self.m_startPlay = false
        end
    end
    local count = self:getCurPlayCount()
    local tmpRwd = clone(rwdData)
    if count > 1 and show_multiple then
        for _,rwd in ipairs(tmpRwd) do
            local rwdAdd = rwd.value.rewardAdd
            local rwdAdd = rwdAdd / count
            rwd.value.rewardAdd = rwdAdd
        end
    end
    local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(tmpRwd, getLang("9200137"))
    if view and not self.m_skip_rwd then
        view:setCalllBack(callBack)
        if count > 1 and show_multiple then
            local adName = table.concat({"Richman_Num0", count, ".png"})
            local adSprSF = CCLoadSprite:call("getSF", adName)
            if not adSprSF then
                adSprSF = CCLoadSprite:call("loadResource", adName)
            end
            local adSpr = cc.Sprite:createWithSpriteFrame(adSprSF)
            local label = cc.Label:createWithSystemFont('x', "Helvetica", 20)
            if not adSpr then
                adSpr = cc.Label:createWithSystemFont(count, "Helvetica", 28)
            end
            label:setPosition(ccp(365,228))
            view.ui.m_nodeContent:addChild(label)
            adSpr:setPosition(ccp(400,228))
            view.ui.m_nodeContent:addChild(adSpr)
        end
        PopupViewController:addPopupView(view)
    else
        callBack()
    end
end

function RichmanView:onBtnSkipAnim(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self.m_skip_anim = not self.m_skip_anim
    self.ui.m_selectedIconSkipAnim:setVisible(self.m_skip_anim)
    cc.UserDefault:getInstance():setIntegerForKey(SKIP_ANIM_SAVE_KEY, self.m_skip_anim and 1 or 0)
end

function RichmanView:onBtnSkipRwd(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self.m_skip_rwd = not self.m_skip_rwd
    self.ui.m_selectedIconSkipRwd:setVisible(self.m_skip_rwd)
    cc.UserDefault:getInstance():setIntegerForKey(SKIP_REWARD_SAVE_KEY, self.m_skip_rwd and 1 or 0)
end

function RichmanView:getTicketCount()
    local itemId = self:getMgrIns():getCurDataMem('itemId')
    local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,itemId)
    return currComp:getNum()
end

function RichmanView:onBtnPreview(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire("game.activity.Richman.RichmanPreView"):create()
    PopupViewController:addPopupView(view)
end

return RichmanView
