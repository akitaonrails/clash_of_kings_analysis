local ShopMallController = require("game.shop.ShopMallController")
local integrateSignInView = class("integrateSignInView", function()
    return cc.Layer:create()
end)

function integrateSignInView:create (viewSize, ctl)
    local view = integrateSignInView.new(ctl)
    Drequire("game.WelfareIntegrate.signIn.integrateSignInView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

--构造
function integrateSignInView:ctor (ctl)
    Drequire("game.WelfareIntegrate.signIn.integrateSignInController")

    CCLoadSprite:call("doResourceByCommonIndex", 101, true)
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)

    self.ctl = ctl
    self.m_tableViewTask = nil
    self.curSel = 1 --1～5天

end

function integrateSignInView:onCleanup()
	ShopMallController.getAfterBuyTicketEvent():remove(self.confirmLostSign,self)
    self.ctl:getLostSignEvent():remove(self.handleLostSign,self)
end

function integrateSignInView:initView ()
    -- MyPrint("integrateSignInView:initView")
    
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, _lang(''))
    self.ui.m_desLostSignIn:setString(getLang("9800348"))
    self.ui.m_desLostSignIn:setVisible(false)
    self.ui.m_lostSignInFinish:setString(getLang("9800350"))
    self.ui.m_lostSignInFinish:setVisible(false)
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnLostSignIn, getLang("9461127"))-- 9461127=补签

    self.progressWidth = self.ui.m_progress:getContentSize().width

    self.m_isPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_isPad then
        self.ui.m_nodeHead:setPositionY(self.ui.m_nodeHead:getPositionY() + 30)
        self.ui.m_nodeWeekdays:setPosition(110, self.ui.m_nodeWeekdays:getPositionY() + 50)
        self.ui.m_nodeWeekdays:setScale(0.68)

        self.ui.m_nodeProg:setScaleY(0.8)
        -- self.ui.m_nodeHeadBg:setScaleY(0.6)

        self.ui.m_nodeDays:setScale(0.68)
        self.ui.m_nodeDays:setPositionY(self.ui.m_nodeDays:getPositionY() + 150)
        -- self.ui.m_listBg:setScaleY(0.71)
        -- self.ui.m_listBg:setPositionY(self.ui.m_listBg:getPositionY() + 230)

        self.ui.m_rwdBtn:setPositionY(self.ui.m_rwdBtn:getPositionY() - 20)
    end

    ShopMallController.getAfterBuyTicketEvent():add(self.confirmLostSign,self)
    self.ctl:getLostSignEvent():add(self.handleLostSign,self)
    
    if not self.ctl:checkNewSignData() then
        self:refreshView()
    else
        self:refreshBeforeHasData()
    end
    -- self.ctl:requestData()

    -- local month = self.ctl.getMonth()
    -- self.ctl:sendGetRewardDetail(month)
    
    return true
end

function integrateSignInView:onWaitRwdId(ref)
    if nil == ref then 
        dump("integrateSignInView:onWaitRwdId ref is nil")
        return 
    end
    local rewardId = ref:getCString()
    if not rewardId or rewardId == "" then 
        return
    end
    if not self.ctl or (not self.ctl.waitingRwdId and not self.ctl.waitingRwdIdChest) then 
        return
    end
    if self.ctl.waitingRwdId == rewardId then
        self.ctl.waitingRwdId = nil
    elseif self.ctl.waitingRwdIdChest == rewardId then
        self.ctl.waitingRwdIdChest = nil
    else
        return
    end
    
    local rwd = GlobalData:call("getCachedRewardData", rewardId)
    local rwdData = arrayToLuaTable(rwd)
    if not rwdData or #rwdData == 0 then
        dump(rewardId,"error,still no rwd data+++")
        return
    end

    local arr = {}
    for k, v in pairs(rwdData) do
        local value = v.value
        dump(value, 'value')
        -- obj = {}
        -- obj.itemId = value.id
        -- obj.rewardAdd = value.num
        obj = {
            type = v.type or "7",
            value = {
                itemId = value.id,
                rewardAdd = value.num
            }
        }
        arr[k] =  obj
    end
    dump(arr, 'integrateSignInController:onChestRet88 rwd')
    createGCMRewardByRewardAdd(arr)
    -- GCMRewardController:call("flyToolReward", luaTableToArray(arr))
end

function integrateSignInView:refreshBeforeHasData()
    self.ui.m_label0:setString('Sun.')
    self.ui.m_label1:setString('Mon.')
    self.ui.m_label2:setString('Tues.')
    self.ui.m_label3:setString('Wed.')
    self.ui.m_label4:setString('Thur.')
    self.ui.m_label5:setString('Fri.')
    self.ui.m_label6:setString('Sat.')
    -- self:refreshChests()
    self:refreshProgress(0)
end

function integrateSignInView:refreshView ()

    self.ui.m_label0:setString('Sun.')
    self.ui.m_label1:setString('Mon.')
    self.ui.m_label2:setString('Tues.')
    self.ui.m_label3:setString('Wed.')
    self.ui.m_label4:setString('Thur.')
    self.ui.m_label5:setString('Fri.')
    self.ui.m_label6:setString('Sat.')

    if not _signInMonthChestCfg or 0 == #_signInMonthChestCfg then
        return
    end

    self:refreshLostSign()

    self:refreshDays()

    self:refreshChests()

    self:refreshRwdBtn()

    self:refreshProgress()
end

function integrateSignInView:refreshChests ()
    self.ui.m_nodeChests:removeAllChildren()
    local totalDay = #self.ctl.signedDays
    self.chests = {}
    local initOffsetX = 50
    local month = self.ctl.getMonth()
    local offsetX = self.progressWidth / #_signInMonthChestCfg[month]
    local x = 1
    for k,cfg in pairs(_signInMonthChestCfg[month]) do
        local d = cfg.day

        -- local label = cc.LabelTTF:create(d, '', 18)
        -- label:setColor(cc.c3b(200, 200, 200))
        -- label:setPosition(initOffsetX + offsetX * x, -40)
        -- self.ui.m_headNode:addChild(label)

        -- local spDeli = CCLoadSprite:createSprite('1_26.png')
        -- spDeli:setPosition(initOffsetX + offsetX * x, 0)
        -- self.ui.m_headNode:addChild(spDeli)

        -- local spChest
        -- if self.ctl.claimedChests[d] then
        --     spChest = CCLoadSprite:createSprite('quest_box.png')
        -- else
        --     spChest = CCLoadSprite:createSprite('item302.png')
        --     if totalDay < d then
        --         CCCommonUtilsForLua:call("setSpriteGray", spChest, true)
        --     end
        -- end
        -- spChest:setScale(0.6)
        -- spChest:setPosition(initOffsetX + offsetX * (x - 0.5), 45)
        -- self.ui.m_headNode:addChild(spChest)
        -- table.insert(self.chests, spChest)
        
        local chestNode = Drequire('game.WelfareIntegrate.signIn.integrateSignInChest'):create(self.ctl, k)
        chestNode:setPosition(initOffsetX + offsetX * (x - 0.15), 70)
        if self.m_isPad then
            chestNode:setPosition(initOffsetX + 7 + offsetX * (x - 0.15), 70)
            chestNode:setScale(0.4)
            chestNode:setPositionY(70)
            chestNode.m_rewardNode:setPositionY(100)
            chestNode.m_pointTTF:setPositionY(-45)
        end
        self.ui.m_nodeChests:addChild(chestNode)

        x = x + 1
    end
end

function integrateSignInView:refreshDaysQuick()
    dump("integrateSignInView:refreshDaysQuick+++")
    local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", getWorldTime())
    MyPrint('integrateSignInView:refreshDays', ymd) --2018-05-15  15:23:54
    local vec = string.split(ymd, ' ')
    vec = string.split(vec[1], '-')
    local year = tonumber(vec[1])
    local month = tonumber(vec[2])
    local dayInMonth = tonumber(vec[3])
    for i = 1, self.dayNum do
        if not self.ctl.monthDaysCfg[month] then 
            dump(month,"error, no data in month+++")
            return
        end
        local info = self.ctl.monthDaysCfg[month][i]
        local cell = self.ui.m_nodeDays:getChildByTag(60000+i)
        if info and cell then
            info.day = i
            info.signed = self.ctl.signedDaysMark[i]
            info.isToday = i == dayInMonth
            info.passed = i < dayInMonth
            cell:refreshCellQuick(info, self.lostSignInMode)
            if info.isToday then
                cell:setZOrder(1)
            else
                cell:setZOrder(0)
            end
        end
    end
end

function integrateSignInView:refreshDays ()
    dump("integrateSignInView:refreshDays+++")
    if self.ctl.signedDaysReturned and self.dayNum and tonumber(self.dayNum) > 0 and tonumber(self.dayNum) < 32 then 
        self:refreshDaysQuick()
        return
    end
    self.ui.m_nodeDays:setVisible(true)
    -- self.ui.m_rwdBtn:setVisible(true)

    local integrateSignInCell = Drequire('game.WelfareIntegrate.signIn.integrateSignInCell')
    -- local weekDay = CCCommonUtilsForLua:call("getWeekDay", getWorldTime())
    -- MyPrint('worldTime', getWorldTime())
    local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", getWorldTime())
    MyPrint('integrateSignInView:refreshDays', ymd)
    local vec = string.split(ymd, ' ')
    vec = string.split(vec[1], '-')
    local year = tonumber(vec[1])
    local month = tonumber(vec[2])
    local dayInMonth = tonumber(vec[3])
    -- local weekDay = tonumber(os.date('%w', getWorldTime()))
    local weekDay = CCCommonUtilsForLua:call("getWeekDay", getWorldTime())
    MyPrint('weekDay', weekDay)
    -- local dayInMonth = self.ctl.dayOfMonth()
    MyPrint('dayInMonth', dayInMonth)
    local weekDayFirstDay = (weekDay - dayInMonth + 1) % 7
    MyPrint('weekDayFirstDay', weekDayFirstDay)
    -- local year = self.ctl.getYear()
    MyPrint('year', year)
    -- local month = self.ctl.getMonth()
    MyPrint('month', month)
    local dayNum = self.ctl.dayNumOfMonth(year, month)
    self.ui.m_nodeDays:removeAllChildren()
    local nodeSize = self.ui.m_nodeDays:getContentSize()
    local initOffset = {x = 20, y = nodeSize.height - 60}
    local offset = {x = 86, y = -86}
    self.dayNum = dayNum

    local function refreshOneCell(i)
        weekDay = (weekDayFirstDay + i - 1) % 7
        local y = math.floor((weekDayFirstDay + i - 1) / 7)
        if self.ctl.monthDaysCfg[month] == nil then
            dump(month, "current month+++") 
            dump(self.ctl.monthDaysCfg, "error, client cfg data wrong,check the xml file+++")
            return 
        end
        local info = self.ctl.monthDaysCfg[month][i]
        if info then
            info.day = i
            info.signed = self.ctl.signedDaysMark[i]
            info.isToday = i == dayInMonth
            info.passed = i < dayInMonth
            local cell = integrateSignInCell:create(info, nil, self.ctl)
            cell:setPosition(initOffset.x + offset.x * weekDay, initOffset.y + offset.y * y)
            -- MyPrint('integrateSignInCell', i, cell:getPositionX(), cell:getPositionY())
            -- cell:setScale(0.95)
            cell:setTag(60000+i)
            self.ui.m_nodeDays:addChild(cell)
            if info.isToday then
                -- MyPrint('cell:setZOrder(1)')
                cell:setZOrder(1)
            else
                -- MyPrint('cell:setZOrder(0)')
                cell:setZOrder(0)
            end
            if info.isToday then 
                self.ctl.currentDayInfo = info
            end
        end
    end
    for i = 1,dayNum do
        refreshOneCell(i)   
    end
    -- if self.ctl:checkNewSignData() then
    --     XEvtTimer:asyncTasks(tonumber(dayNum), function(i)
    --         refreshOneCell(i)
    --     end, 0.05, function()
    --         if self.ctl and self.ui and self.ui.m_nodeDays then
    --             return false
    --         else
    --             return true
    --         end
    --     end)
    -- else
    --     for i = 1,dayNum do
    --         refreshOneCell(i)   
    --     end
    -- end

end

function integrateSignInView:refreshRwdBtn ()
    local day = self.ctl.dayOfMonth()
    if self.ctl.signedDaysMark[day] then
        self.ui.m_rwdBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rwdBtn, getLang("101312"))
    else
        if not self.ctl.signedDaysReturned then
            self.ui.m_rwdBtn:setEnabled(false)
        else
            self.ui.m_rwdBtn:setEnabled(true)
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rwdBtn, getLang("101313"))
    end
end

function integrateSignInView:refreshLostSign()
    local day = self.ctl.dayOfMonth()
    if CCCommonUtilsForLua:isFunOpenByKey("monthly_lost_sign") then
        local isShowLostSign = false
        if self.ctl.signedDaysMark[day] then
            for i = 1,day do
                if not self.ctl.signedDaysMark[i] then
                    isShowLostSign = true
                end
            end
        end
        if self.ctl.leftLostSignTimes then
            local times = tonumber(self.ctl.leftLostSignTimes)
            if times > 0 then
                self.ui.m_btnLostSignIn:setVisible(isShowLostSign)
                self.ui.m_lostSignInFinish:setVisible(false)
            else
                self:setLostSignInMode(false)
                self.ui.m_lostSignInFinish:setVisible(isShowLostSign)
                self.ui.m_btnLostSignIn:setVisible(false)
            end
        end
    else
        self.ui.m_btnLostSignIn:setVisible(false)
        self.ui.m_lostSignInFinish:setVisible(false)
    end
end

function integrateSignInView:refreshProgress(asDays)
    -- dump(self.ctl.signedDaysMark, 'integrateSignInView:refreshProgress self.ctl.signedDaysMark')
    local totalDay = #(self.ctl.signedDays)
    if asDays ~= nil then
        totalDay = asDays
    end
    MyPrint('integrateSignInView:refreshProgress totalDay', totalDay)
    local unpassed
    local lastPassed = 0
    local month = self.ctl.getMonth()
    for k,cfg in pairs(_signInMonthChestCfg[month]) do
        if cfg.day > totalDay then
            unpassed = k
            break
        end
        lastPassed = k
    end
    if unpassed then
        local lastPassedDay = unpassed > 1 and _signInMonthChestCfg[month][unpassed-1].day or 0
        local unpassedDay = _signInMonthChestCfg[month][unpassed].day
        self.ui.m_progress:setPreferredSize(CCSize(
            self.progressWidth * ((lastPassed + (totalDay-lastPassedDay)/(unpassedDay-lastPassedDay))/#_signInMonthChestCfg[month]),
            self.ui.m_progress:getContentSize().height))
    else
        self.ui.m_progress:setPreferredSize(CCSize(self.progressWidth, self.ui.m_progress:getContentSize().height))
    end

    MyPrint('integrateSignInView:refreshProgress totalDay', totalDay)
    self.ui.m_labelProgress:setString(totalDay .. '/' .. _signInMonthChestCfg[month][#_signInMonthChestCfg[month]].day)
end

function integrateSignInView:onEnter ()
    MyPrint('integrateSignInView:onEnter')
    -- MyPrint('integrateSignInController.dayNumOfMonth', self.ctl.dayNumOfMonth(2018, 1))

    local function onRefresh (ref)
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'integrateSignInView:refresh')

    -- local function onInfoRet (ref)
    --     local tbl = dictToLuaTable(ref)
    --     self:refreshFromData(tbl)
    -- end
    -- registerScriptObserver(self, onInfoRet, 'MSG_SIGNIN_INFO_RET')

    local function onClaimRet (ref)
        -- self:refreshDays()
        -- self:refreshChests()
        -- self:refreshProgress()
        -- self:refreshRwdBtn()
        self:refreshView()
    end
    local handler2 = t:registerHandler(onClaimRet)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, 'integrateSignInView:onClaimRet')

    -- self.timeoutId = self:getScheduler():scheduleScriptFunc(function(dt) 
    --     self:getScheduler():unscheduleScriptEntry(self.timeoutId)
    --     self.timeoutId = nil
    self.ctl:requestData()
    -- end, 0.1, false)
    
    local month = self.ctl.getMonth()
    self.ctl:sendGetRewardDetail(month)
    registerScriptObserver(self, self.onWaitRwdId, 'MSG_GET_REWARD_DETAIL_BACK')
end

function integrateSignInView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'integrateSignInView:refresh')
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'integrateSignInView:onClaimRet')
    unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
    -- if self.timeoutId then
    --     self:getScheduler():unscheduleScriptEntry(self.timeoutId)
    -- end
end

function integrateSignInView:onClickRwdBtn ()
    if self.ctl.signedDaysMark[self.dayInMonth] then
        return
    end

    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_rwdBtn:setEnabled(false)
    self.ctl:claim()
    -- self.ctl:chest(3)
end

function integrateSignInView:getGuideNode (key)
    if key == "LUA_NEWRD_get" and self.m_rwdBtn then
        return self.m_rwdBtn
    elseif key == "LUA_NEWRD_next" and self.m_rd2Node then
        return self.m_rd2Node
    end
end

function integrateSignInView:scheduleLogic (dt)
    local day = self.ctl.dayOfMonth()
    if not self.lastDay then
        self.lastDay = day
        return
    end
    if day ~= self.lastDay then
        self.ctl:requestData()
    end

    self.lastDay = day
end

function integrateSignInView:onBtnLostSignIn(pSender)
    if utils.delayClickBtn( pSender, 0.2, true ) then
		return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:setLostSignInMode(not self.lostSignInMode)
    self:refreshDaysQuick()
end

function integrateSignInView:setLostSignInMode( isLostSignInMode )
    self.ui.m_desLostSignIn:setVisible(isLostSignInMode)
    self.lostSignInMode = isLostSignInMode
end

function integrateSignInView:handleLostSign(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    self.lostSignInDay = tbl.day
    if self.ctl.leftLostSignTimes then
        local times = tonumber(self.ctl.leftLostSignTimes)
        if times > 0 then
            local _,info = utils.getItemNameByItemId("36004443") -- 每月签到补签卡道具id
            local hasMoney = info and info:call("getCNT") or 0
            -- cclog("handleLostSign~~~~~~ %s %s",times,hasMoney)
            if hasMoney == 0 then
                self:buyTicket()
            else
                self:confirmLostSign()
            end
        else
            LuaController:flyHint("", "", getLang("169948"))   -- 169948=剩余次数不足
        end
    end
end

function integrateSignInView:buyTicket()
    ShopMallController.showBuyTicketView(ShopMallController.getTicketType().LostSignInCard, 
        function ( tbl )
            local param = ShopMallController.prepareParam(tbl)
            local tView = Drequire("game.shop.StoreBuyTicket"):create(param,tbl,true)
            PopupViewController:call("addPopupView", tView) 
        end)
end

function integrateSignInView:confirmLostSign()
    YesNoDialog:call("showYesNoFun", getLang("9461130"), cc.CallFunc:create(function (  )
        self.ctl:reqLostSign(self.lostSignInDay)
    end), getLang("confirm"), cc.CallFunc:create(function (  )
    end), getLang("cancel_btn_label"))
end
-----------------------

return integrateSignInView
