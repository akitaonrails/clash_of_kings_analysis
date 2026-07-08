-- @Author: yanwei
-- @Date: 2022-06-27 09:55:13
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-27 09:55:13
-- 大富翁
local MonopolyView = class('MonopolyView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function MonopolyView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "FlopGift_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Monopoly_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Richman_face")
    local view = MonopolyView.new()
    Drequire("game.activity.Monopoly.MonopolyView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function MonopolyView:initView()
    registerTouchHandler(self)
    self.control = MonopolyController:getInstance()
    self.m_totalItem = 26 --总共格子
    self.m_items = {} --item node
    self.m_isSkip = false --跳过动画
    self.m_curPlayNum = 0 --当前选择的总的投掷次数
    self.m_curRoundNum = 0 --当前投掷的次数
    self.m_roundObj = nil --投掷的结果数据
    self.m_firstLoadData = true --第一次进游戏
    self.m_isRefresh = false -- 正在刷新倍率

    self:initEndTime()
    self:initInputNumber()
    self:initItems()
    self:initSpine()
    --auto
    self.m_autoBtn = Drequire('game.activity.Monopoly.MonopolyAutoBtn'):create()
    self.ui.m_nodeAuto:addChild(self.m_autoBtn)
    --道具
    local itemId = self.control:getActivityPanelByProp('para1')
    utils.resetItemIcon(self.ui.m_sprItem,itemId)
    utils.resetItemIcon(self.ui.m_juanSpr1,itemId)
    utils.resetItemIcon(self.ui.m_juanSpr2,itemId)
    itemId = self.control:getActivityPanelByProp('para9')
    utils.resetItemIcon(self.ui.m_sprItem2,itemId)

    self.ui.m_nodePos:setVisible(false)
    self.ui.m_nodeColumn:setVisible(false)
    self.ui.m_taskTxt:setString(getLang('351370'))--351370=成就
    self.ui.m_lblStore:setString(getLang('4249742'))--4249742=兑换奖励
    self.ui.m_skipAnimDes:setString(getLang('351368')) --351368=跳过动画
    local freshCost = self.control:getActivityPanelByProp('para5')
    self.ui.m_itemCount1:setString('x'..freshCost)
    self.ui.m_itemDes1:setString(getLang('351401'))--351401=刷新倍率
    return true
end

function MonopolyView:updateView(ani)
    -- 刷新界面
    self:firstLoadData()
    self:updateItems(ani)
    self:updateCheckSkip()
    self:onToolChange()
    self:onNumberChange()
    self:onRedPointChange()
end

function MonopolyView:firstLoadData()
    if not self.m_firstLoadData then
        return
    end
    if not self.control:isLoadData() then
        return
    end
    self.m_firstLoadData = false
    -- 第一次加载数据
    local isBonus = self.control:getCurDataMem('isBonus') == '1'
    if isBonus then
        self:playBonusSpine(nil, 'animation_static')
    end
    self.ui.m_refreshBtn:setEnabled(not isBonus)
end

function MonopolyView:updateItems(ani)
    -- 刷新图标
    local latticeData = self.control:getCurDataMem('latticeData')
    for i, v in ipairs(self.m_items) do
        local data = latticeData[i]
        if data then
            v:refreshItem(data,ani)
        end
    end
    -- 光标
    local nowIndex = self.control:getCurDataMem('nowIndex')
    nowIndex = tonumber(nowIndex)
    self.m_chessSpine:setPosition(self.m_items[nowIndex]:getCenterPos())
    --bonus
    local isBonus = self.control:getCurDataMem('isBonus') == '1'
    if not isBonus and self.m_bonusSpine then
        self.m_bonusSpine:setVisible(false)
    end
end

function MonopolyView:updateCheckSkip()
    -- 跳过动画
    local state = self.control:getCheckSkip()
    self.m_isSkip = (state == 1)
    self.ui.m_selectedIconSkipAnim:setVisible(state == 1)
end

function MonopolyView:initItems()
    -- 初始化地格
    local MonopolyItem = Drequire('game.activity.Monopoly.MonopolyItem')
    self.m_items = {}
    local total = 36
    for i = 1, total do
        local node = self.ui['m_node'..i]
        if node then
            local item = MonopolyItem:create(i)
            local tag = node:getTag()
            item:setPosition(node:getPosition())
            item:setZOrder(tonumber(tag))
            self.ui.m_itemsRoot:addChild(item)
            table.insert(self.m_items, item)
        end
    end
end

function MonopolyView:initSpine()
    -- 骰子
    local animaObj = utils.createSpine( 'RichmanDice_face' )
    if animaObj then
        animaObj:setToSetupPose()
        animaObj:setScale(0.6)
        self.ui.m_animNode:addChild(animaObj)
        animaObj:registerSpineEventHandler(function(event) self:diceCompleteHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
        animaObj:setVisible(false)
        self.m_diceSpine = animaObj
        animaObj:setZOrder(1)
    end
    -- 光标
    local animationObj = utils.createSpine( 'RichmanChess_face' )
    if animationObj then
        animationObj:setToSetupPose()
        animationObj:setAnimation(0, "2_loop", true)
        self.ui.m_animNode:addChild(animationObj)
        self.m_chessSpine= animationObj
        animationObj:setPosition(self.m_items[1]:getCenterPos())
    end
end

function MonopolyView:playFreeSpine(play)
    -- 免费的spine
    if play and not self.m_freeSpine then
        local animationObj = utils.createSpine('monopoly_freethrow_face')
        if animationObj then
            animationObj:setToSetupPose()
            self.ui.m_nodeFreeAnim:addChild(animationObj)
            animationObj:setAnimation(0, "animation", true)
        end
        self.m_freeSpine = animationObj
    end
    if self.m_freeSpine then
        self.m_freeSpine:setVisible(play)
    end
end

function MonopolyView:playDice()
    -- 播放骰子
    self.control:dealRound(1)

    if self.m_isSkip then
        self:diceCompleteHandler()
        return
    end
    if self.m_diceSpine then
        self.m_diceSpine:setToSetupPose()
        self.m_diceSpine:setVisible(true)
        local showNum = self.m_roundObj.ranCount
        self.m_diceSpine:setAnimation(0, "animation_" .. showNum, false)
    end
end

function MonopolyView:diceCompleteHandler(event)
    -- 骰子动画结束
    local showNum = self.m_roundObj.ranCount
    self.ui.m_nodeColumn:setVisible(true)
    local spriteFrameName = table.concat({"Richman_Num0", showNum, ".png"})
    local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
    if picFrame then
        self.ui.m_sprNum:setSpriteFrame(picFrame)
    end
    self:playChess()
end

function MonopolyView:playOneChess(startIdx, endIdx, callback)
    -- 移动格子
    if self.m_isSkip then
        -- end
        local endPos = cc.p(self.m_items[endIdx]:getCenterPos())
        self.m_chessSpine:setPosition(endPos)
        if callback then
            callback()
        end
        return
    end
    if startIdx == endIdx then
        -- end
        if callback then
            callback()
        end
        return
    end
    local nextIdx = startIdx+1
    nextIdx = (nextIdx-1)%self.m_totalItem+1
    local startPos = cc.p(self.m_items[startIdx]:getCenterPos())
    local nextPos = cc.p(self.m_items[nextIdx]:getCenterPos())
    self.m_items[nextIdx]:runAction(cc.Sequence:create(
        cc.DelayTime:create(0.2),
        cc.MoveBy:create(0.1,cc.p(0,-10)),
        cc.MoveBy:create(0.1,cc.p(0,10)))
    )
    self.m_chessSpine:runAction(cc.Sequence:create(
        cc.MoveTo:create(0.2, nextPos),
        cc.DelayTime:create(0.25),
        cc.CallFunc:create(function ()
            self:playOneChess(nextIdx, endIdx, callback)
        end))
    )
end

function MonopolyView:playChess()
    -- 光标动画
    if not self.m_diceSpine then
        return
    end
    local roundObj = self.m_roundObj
    local showNum = tonumber(roundObj.ranCount)
    local endIdx = tonumber(roundObj.nowIndex)
    local startIdx = endIdx-showNum+self.m_totalItem
    endIdx = (endIdx-1)%self.m_totalItem+1
    startIdx = (startIdx-1)%self.m_totalItem+1
    self:playOneChess(startIdx, endIdx, function ()
        self:endPlayChess(endIdx)
    end)
end

function MonopolyView:endPlayChess(endIdx)
    -- 光标动画结束
    Dprint('end-', endIdx, self.m_curRoundNum)
    --筛子
    self.ui.m_nodeColumn:setVisible(false)
    self.m_diceSpine:setVisible(false)
    -- 刷新界面
    local roundObj = self.m_roundObj
    local isBonus = roundObj.isBonus == '1'
    self:playFlyItems(function ()
        self.ui.m_refreshBtn:setEnabled(not isBonus)
        self.ui.m_playBtn:setEnabled(true)
        if roundObj.changeBonus then
            self.m_curPlayNum = 1
            self:stopAutoPlay()
        end
        if roundObj.latticeData then
            self:updateItems(true)
            self:onNumberChange()
        end
        --中奖判断
        if roundObj.changeBonus then
            self.ui.m_refreshBtn:setEnabled(false)
            self.ui.m_playBtn:setEnabled(false)
            self:playBonusSpine(function ()
                self.ui.m_playBtn:setEnabled(true)
                -- self:playDice()
            end)
        else
            self:autoPlay()
        end
    end)
    
end

function MonopolyView:playBonusSpine(callback, aniName)
    -- bonus大奖
    if not self.m_bonusSpine then
        local animationObj = utils.createSpine('monopoly_bonustime_face')
        if animationObj then
            animationObj:setToSetupPose()
            self.ui.m_animNode:addChild(animationObj)
            animationObj:setPositionY(-45)
        end
        self.m_bonusSpine = animationObj
    end
    if self.m_bonusSpine then
        self.m_bonusSpine:setToSetupPose()
        self.m_bonusSpine:setVisible(true)
        self.m_bonusSpine:setAnimation(0, aniName or "animation", false)
        self.m_bonusSpine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        self.m_bonusSpine:registerSpineEventHandler(function(event)
            if callback then
                callback()
            end
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
end

function MonopolyView:playFlyItems(callback)
    local roundObj = self.m_roundObj
    local itemId = self.control:getActivityPanelByProp('para9')

    local mParent = cc.Node:create()
    mParent:setZOrder(10)
    mParent:setPositionY(100)
    self.ui.m_animNode:addChild(mParent)
    local node = cc.Node:create()
    mParent:addChild(node)
    node:setPositionY(0)
    local defSize = cc.size(130,130)
    CCCommonUtilsForLua:createGoodsIcon(itemId, node, defSize)
    node:getChildByTag(GOODS_BG_TAG):setVisible(false)
    local lbl = cc.Label:create()
    lbl:setString('+'..roundObj.add)
    lbl:setColor(cc.GREEN)
    lbl:setSystemFontSize(24)
    lbl:setAnchorPoint(cc.p(0.5,0))
    lbl:setPositionY(-65)
    mParent:addChild(lbl)
    local pos = self.ui.m_coinNum2:getParent():convertToWorldSpace(cc.p(self.ui.m_coinNum2:getPosition()))
    pos = self.ui.m_animNode:convertToNodeSpace(pos)
    mParent:runAction(cc.Sequence:create(
        cc.MoveBy:create(0.1,cc.p(0,50)),
        cc.EaseBackIn:create(cc.Spawn:create(cc.MoveTo:create(0.4,pos),cc.ScaleTo:create(0.3, 0.5))),
        cc.CallFunc:create(function ()
            mParent:removeFromParent()
            self.ui.m_coinNum2:setString(roundObj.count)
            if callback then
                callback()
            end
        end)
    ))
    
end

function MonopolyView:initInputNumber()
    -- 输入次数
    self.m_maxPlayNum = self.control:getActivityPanelByProp('para8')
    self.m_maxPlayNum = tonumber(self.m_maxPlayNum)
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
    self:onNumberChange(self.m_curPlayNum)
end

function MonopolyView:onNumberChange( num )
    num = num or self.m_curPlayNum
    self.m_editBox:setText(num)
    self.ui.m_itemDes2:setString(getLang('351400',num))--351400=投掷{0}次
    local baseNum = self.control:getActivityPanelByProp('para10')
    baseNum = tonumber(baseNum)
    local count = baseNum*tonumber(num)
    self.ui.m_itemCount2:setVisible(true)
    self.ui.m_itemCount2:setString('x'..count)
    self.ui.m_itemDes2:setPositionX(self.ui.m_itemCount2:getPositionX()+self.ui.m_itemCount2:getContentSize().width+4)
    self.ui.m_nodeInput:setVisible(true)
    if self.control:isLoadData() then
        local isBonus = self.control:getCurDataMem('isBonus')
        if isBonus=='1' then
            -- free
            self.ui.m_itemCount2:setVisible(false)
            self.ui.m_nodeInput:setVisible(false)
            self.ui.m_itemDes2:setString(getLang('351403'))--351403=免费投掷
        end
        self:playFreeSpine(isBonus=='1')
    end
end

function MonopolyView:onSubClick()
    local curNum = self.m_curPlayNum - 1
    curNum = math.max(self.m_minPlayNum,curNum)
    self.m_curPlayNum = curNum
    self:onNumberChange(self.m_curPlayNum)
end

function MonopolyView:onAddClick()
    local curNum = self.m_curPlayNum + 1
    curNum = math.min(self.m_maxPlayNum,curNum)
    self.m_curPlayNum = curNum
    self:onNumberChange(self.m_curPlayNum)
end

function MonopolyView:initEndTime()
    -- 结束时间
    --lefttime
    local startTime = 0
    local endTime = 0
	local act = ActivityController:call("getInstance"):call("getActObj", self.control:getActivityId())
	if act then
		startTime = act:getProperty("startTime")
		endTime = act:getProperty("endTime")
	end
    self.m_startTime = startTime
    self.m_endTime = endTime
    local now = getWorldTime()
	if self.m_startTime <= now and now < self.m_endTime then -- 进行中
        self:updateEndTime(0)
        self.entryEnd = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateEndTime(dt)
        end, 1, false))
    elseif self.m_startTime < self.m_endTime and self.m_endTime <= now then -- 已结束
        self.ui.m_lblTime:setString(getLang("4249604"))
    else -- 未开始或者没有数据
        local langId = "4249603"
        self.ui.m_lblTime:setString(getLang(langId))
    end
end

function MonopolyView:updateEndTime(dt)
    local now = getWorldTime()
    local leftTime = self.m_endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang('140485')..CC_SECTOA(leftTime))
    else
        -- refresh
        if self.entryEnd then
            self:getScheduler():unscheduleScriptEntry(self.entryEnd)
            self.entryEnd = nil
        end
        CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView")
    end
end

function MonopolyView:updateStoreItem()
    -- 商店道具
    local itemId = self.control:getActivityPanelByProp('para9')
    local count = Utils.getItemNum(itemId)
    self.ui.m_coinNum2:setString(count)
end

function MonopolyView:buyCurrItem()
    local itemId = self.control:getActivityPanelByProp('para1')
    if not string.isNilOrEmpty(itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        PopupViewController:addPopupView(view)
    end
end

function MonopolyView:checkPlayItem()
    --bonus
    local isBonus = self.control:getCurDataMem('isBonus') == '1'
    if isBonus then
        return true
    end
    local baseNum = self.control:getActivityPanelByProp('para10')
    baseNum = tonumber(baseNum)
    local needNum = baseNum*tonumber(1)
    local itemId = self.control:getActivityPanelByProp('para1')
    local totalNum = Utils.getItemNum( itemId )
    if needNum>totalNum then
        self:buyCurrItem()
        return false
    end
    return true
end

function MonopolyView:checkRefreshItem()
    local needNum = self.control:getActivityPanelByProp('para5')
    needNum = tonumber(needNum)
    local itemId = self.control:getActivityPanelByProp('para1')
    local totalNum = Utils.getItemNum( itemId )
    if needNum>totalNum then
        self:buyCurrItem()
        return false
    end
    return true
end

function MonopolyView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("351382")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    view:setCloseCallback(function ()
        if self.control:checkShowFAQ() then
            self.control:setSaveFAQ()
            if self.control:isLoadData() then
                self:updateItems(true)
            end
        end
    end)
    PopupViewController:addPopupView(view)
end

function MonopolyView:onClickAddTicket(pSender, event)
    -- 增加道具
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:buyCurrItem()
end

function MonopolyView:onClickTask()
    -- 成就
    local view = Drequire("game.activity.Monopoly.MonopolyTaskView"):create()
    PopupViewController:addPopupView(view)
end

function MonopolyView:onClickStore()
    -- 商店
    local view = Drequire('game.activity.Monopoly.MonopolyShop'):create(133)
    PopupViewController:addPopupView(view)
end

function MonopolyView:stopAutoPlay()
    self.m_curRoundNum = 0
end

function MonopolyView:autoPlay()
    --检查道具
    if not self:checkPlayItem() then
        return false
    end

    self.m_curRoundNum = self.m_curRoundNum - 1
    if self.m_curRoundNum<0 then
        self:stopAutoPlay()
        return false
    end
    -- self.m_curPlayNum = self.m_curRoundNum+1

    self.ui.m_refreshBtn:setEnabled(false)
    self.ui.m_playBtn:setEnabled(false)
    self.control:reqPlayDice(1)
    return true
end

function MonopolyView:onClickPlay()
    -- 投掷
    self.m_curRoundNum = self.m_curPlayNum
    self:autoPlay()
end

function MonopolyView:stopRefresh()
    -- 停止刷新倍率
    if self.m_isRefresh then
        self.m_isRefresh = false
        self.ui.m_refreshBtn:stopAllActions()
        self.ui.m_refreshBtn:setEnabled(true)
        self.ui.m_playBtn:setEnabled(true)
        self.m_autoBtn:reset()
    end
end

function MonopolyView:onTouchBegan(x,y)
    self:stopRefresh()
    self:stopAutoPlay()
    return false
end

function MonopolyView:onClickRefresh()
    -- 刷新倍率
    self.m_isRefresh = true
    if not self:checkRefreshItem() then
        self:stopRefresh()
        return
    end
    self.ui.m_refreshBtn:setEnabled(false)
    self.ui.m_playBtn:setEnabled(false)
    self.control:reqRefresh()
end

function MonopolyView:onClickSkipAnim()
    -- 跳过动画
    self.control:setCheckSkip()
    self:updateCheckSkip()
end

function MonopolyView:onToolChange()
    -- 刷新道具
    local itemId = self.control:getActivityPanelByProp('para1')
    local count = Utils.getItemNum(itemId)
    self.ui.m_coinNum:setString(count)
end

function MonopolyView:onData(tbl)
    -- 大富翁数据
    self:updateView()
end

function MonopolyView:onDiceBack(tbl)
    -- 筛子回来
    self.m_roundObj = self.control:getRoundsObjs()[1]
    self:playDice()
end

function MonopolyView:onRefresh(tbl)
    local targetMult = self.m_autoBtn:getMult()
    local maxNum = self.control:getHighMultNum()
    if maxNum>=targetMult then
        -- end
        self:stopRefresh()
    elseif self.m_isRefresh then
        self.ui.m_refreshBtn:runAction(cc.Sequence:create(cc.DelayTime:create(1), cc.CallFunc:create(function ()
            self:onClickRefresh()
        end)))
    end
    self:updateItems(true)
end

function MonopolyView:onRedPointChange()
    -- 红点
    if not self.control:isLoadData() then
        return
    end
    local num = self.control:getRedPointNum()
    self.ui.m_taskRedDot:setVisible(num>0)
end

function MonopolyView:onEnter()
    -- body
    self.ui.m_titleTxt:setString(getLang(self.control:getActivityPanelByProp('name')))
    registerScriptObserver(self,self.onToolChange, MSG_TOOL_CHANGE)
    self.control:getEvent(Events.MonopolyOnData):add(self.onData,self)
    self.control:getEvent(Events.MonopolyOnPlayDice):add(self.onDiceBack,self)
    self.control:getEvent(Events.MonopolyOnRefresh):add(self.onRefresh,self)
    self.control:getEvent(Events.MonopolyUpdateStroreItem):add(self.updateStoreItem,self)
    self.control:getEvent(Events.MonopolyPushTask):add(self.onRedPointChange,self)
    self.control:getEvent(Events.MonopolyOnReceiveTask):add(self.onRedPointChange,self)
    self:updateStoreItem()
    self.control:reqData()

    if self.control:checkShowFAQ() then
        self:onClickBtnFaq()
    end
end

function MonopolyView:onExit()
    -- body
    if self.entryEnd then
        self:getScheduler():unscheduleScriptEntry(self.entryEnd)
        self.entryEnd = nil
    end
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    self.control:getEvent(Events.MonopolyOnData):remove(self.onData,self)
    self.control:getEvent(Events.MonopolyOnPlayDice):remove(self.onDiceBack,self)
    self.control:getEvent(Events.MonopolyOnRefresh):remove(self.onRefresh,self)
    self.control:getEvent(Events.MonopolyUpdateStroreItem):remove(self.updateStoreItem,self)
    self.control:getEvent(Events.MonopolyPushTask):remove(self.onRedPointChange,self)
    self.control:getEvent(Events.MonopolyOnReceiveTask):remove(self.onRedPointChange,self)
end

return MonopolyView