
--[[
    修改前必看
    isBuy:是否买过黑龙
    isBuy1:是否买过蓝龙
    
    领取标记
    acceptArr:黑龙 flag:正常  flag1:特殊
    acceptArr1:蓝龙 flag:正常  flag1:特殊
    
]]

local off_y_for_ui = 230
local integrateDragonGiftView = class("integrateDragonGiftView", cc.Layer, utils.getAutoManageClass())

function integrateDragonGiftView:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "GoldBasin_face")
    local view = integrateDragonGiftView.new()
    Drequire("game.WelfareIntegrate.dragonGift.integrateDragonGiftView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function integrateDragonGiftView:makeAddPic( idx )
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonGiftV1_face")
    if not idx then
        local showData = self.dataController.m_data
        local to_blue
        if not table.isNilOrEmpty( showData ) then
            local buy_arr = {showData.isBuy == '1',showData.isBuy1 == '1'}
            local buy_i = table.rFindVar(buy_arr,true) or 1
            to_blue = buy_i == 2

            idx = to_blue and 2 or 1
        end
    end

    local bgSprName = "DragonGift_black.png" 
    if GlobalDataCtr.checkIsGreenServer() then
        bgSprName = "UserDragonRewardGreen.png" 
    end
    if self.dataController:isFlagV1Open() then
        idx = idx or 1
        local tf = idx == 1 and bgSprName or "DragonGift_blue.png"
        local spr = getSafeSprite(tf,"VipActive_ad.png")
        if spr then
            self.ui.m_pNodePic:removeAllChildren()
            self.ui.m_pNodePic:addChild(spr)
        end
    else
        local spr = getSafeSprite(bgSprName,"VipActive_ad.png")
        if spr then
            self.ui.m_pNodePic:addChild(spr)
        end
    end
end

function integrateDragonGiftView:initView()
    self.dataController = UserRewardController
    -- dump("integrateDragonGiftView:initView+++" .. debug.traceback())
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    self:makeAddPic()
    self:showBuyInfo(false)
    
    self.ui.m_pLabelBuyInfo:setString(getLang("9800007")) --176755

    if self.ui.m_switchNode then
        self.ui.m_switchNode:setVisible(false)
    end
    self.m_switchBtns = {self.ui.m_blackBtn,self.ui.m_blueBtn}
    -- self:initView_when_openBlueDragon(1)
    -- self:initWhenOpenClaimNoPurchase(1)

    -- local isBlueDragonOpen = self.dataController:isBlueDragonOpen()
    -- self.m_isBlueDragonOpen = isBlueDragonOpen
    -- off_y_for_ui = isBlueDragonOpen and 230 or 170
    self:refreshBlueDragonOpen()
    self.m_tableViews = {
        self.ui.m_listTableView,
        self.ui.m_listTableView1
    }

    local tv = tolua.cast(self.ui.m_listTableView1, "cc.TableView")
    tv:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)

    self.dataController:getBoxEvent():add(self.reCreateBox,self)

    if self.ui.m_cdNode then
        self.ui.m_cdNode:setVisible(false)
    end

    AvatarController:getInstance():getStoreStatusEvent():add(self.onStoreStatus,self)

    self.m_payCondFlag = utils.getExtendClass( "conditionFunc", true ):create({false})
    self:addChild(self.m_payCondFlag)
    return true
end

function integrateDragonGiftView:refreshBlueDragonOpen(  )
    local isBlueDragonOpen = self.dataController:isBlueDragonOpen()
    self.m_isBlueDragonOpen = isBlueDragonOpen
    off_y_for_ui = isBlueDragonOpen and 230 or 170
end

function integrateDragonGiftView:isClaimGiftNoPurchaseOpen( isBlue )
    return self.dataController:isClaimGiftNoPurchaseOpen(isBlue)
end

function integrateDragonGiftView:initWhenOpenClaimNoPurchase(  )
    local isOpen = self:isClaimGiftNoPurchaseOpen()
    -- if isOpen then
    if self.dataController:isFlagV1Open() then
        self:offsetYAndCreateBox()
    end
    -- end

end

function integrateDragonGiftView:initView_when_openBlueDragon(  )
    local isBlueDragonOpen = self.m_isBlueDragonOpen
    if self.ui.m_switchNode then
        self.ui.m_switchNode:setVisible(not not isBlueDragonOpen)
    end

    if isBlueDragonOpen then
        local tip_flag = false
        if self.dataController:hasFirstShowFlag() then
            self.dataController:unSetFirstShowFlag()
            tip_flag = true
        end
        if self.dataController:hasNewFlag() then
            self.dataController:unSetNewFlag()
            tip_flag = true
        end

        if tip_flag then
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
        end

        self:setSwitchButtonName()
        self:offsetYAndCreateBox()

        local to_blue
        if not self.m_indexBeforeBuy then
            local buy_arr = {self.m_isBuy,self.m_isBuy1}
            local buy_i = table.rFindVar(buy_arr,true) or 1
            to_blue = buy_i == 2
        else
            to_blue = self.m_indexBeforeBuy == 2
        end

        if self.m_firstOpenBlue ~= nil then
            to_blue = self.m_firstOpenBlue
            self.m_firstOpenBlue = nil
        end

        if to_blue then
            self:onBlueClick()
        else
            self:onBlackClick()
        end
    end
end

function integrateDragonGiftView:offsetY(  )
    if not self.dataController:isOpenBox(self.m_curIdx == 2) and not self.dataController:isBlueDragonOpen() then
        return
    end

    if self.m_hadOffY then
        return
    end

    self.m_hadOffY = true

    local off_y = off_y_for_ui

    if not self.dataController:isOpenBox(self.m_curIdx == 2) and self.dataController:isBlueDragonOpen() then
        off_y = 66
    end

    self:_offsetY(off_y)
end

function integrateDragonGiftView:_offsetY( off_y )
    local sz1 = self.m_listOriSize
    if not sz1 then
        sz1 = self.ui.m_listNode:getContentSize()
        self.m_listOriSize = sz1
    end
    -- local sz1 = self.ui.m_listNode:getContentSize()
    local sz2 = cc.size(sz1.width,sz1.height - off_y)

    local ori_y = self.m_listOriY
    if not ori_y then
        ori_y = self.ui.m_listNode:getPositionY()
        self.m_listOriY = ori_y
    end
    self.ui.m_listNode:setContentSize(sz2)
    self.ui.m_listNode:setPositionY(ori_y - off_y)

    self.ui.m_listTableView:setViewSize(sz2)
    self.ui.m_listTableView:reloadData()

    self.ui.m_listTableView1:setViewSize(sz2)
    self.ui.m_listTableView1:reloadData()
end

function integrateDragonGiftView:createBox( )
    if not self.dataController:isOpenBox(self.m_curIdx == 2) then
        --cclog("do the return")
        return
    end

    if self.m_hadCreateBox then
        return
    end

    local eids = self.dataController:getExchangeIds()
    -- if #eids ~= 2 then
    --     return
    -- end

    self.m_hadCreateBox = true

    local ar = self:getAllBoxRoots()
    local off_y = off_y_for_ui
    for i,eid in ipairs(eids) do
        local v = ar[i]
        v:removeAllChildren()
        --weekly
        local tn = Drequire("game.activity.UserReward.DragonWeekReward"):create(670,eid)
        tn:setPosition(cc.p(0,-off_y + 33.5))
        v:addChild(tn,-1)

        tn:setBgSizeH(off_y - 68)
    end
end

function integrateDragonGiftView:resetBox(  )
    local isShow = self.dataController:isOpenBox(self.m_curIdx == 2)
    local off_y = isShow and off_y_for_ui or (self.dataController:isBlueDragonOpen() and 66 or 0)
    self:_offsetY(off_y)

    if self.dataController:isFlagV1Open() then
        self:createBox()
    end
end

function integrateDragonGiftView:reCreateBox(  )
    self.m_hadCreateBox = nil
    self:createBox()
    self:updateTipOnSwitchBtn()
end

function integrateDragonGiftView:getAllBoxRoots(  )
    local ar = self.m_allBoxRoots
    if not ar then
        ar = {self.ui.m_boxListNode,self.ui.m_boxListNode1}
        self.m_allBoxRoots = ar
    end
    return ar or {}
end

function integrateDragonGiftView:setSwitchButtonName(  )
    local btnTextArr = self.dataController:isBlueInTab1() and {
        {self.ui.m_blackBtn,"9800002"},
        {self.ui.m_blueBtn,"9800001"},
    } or {
        {self.ui.m_blackBtn,"9800001"},
        {self.ui.m_blueBtn,"9800002"},
    }
    for _,v in ipairs(btnTextArr) do
        CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
    end
end

function integrateDragonGiftView:offsetYAndCreateBox(  )
    --cclog("do offsetYAndCreateBox...")
    self:offsetY()
    self:createBox()
end

function integrateDragonGiftView:toggleIdx( idx )
    if self.dataController:isBlueInTab1() then
        --[[
            为了保持showData 1~7 为黑龙数据 8~14为蓝龙

        ]]
        idx = 3 - idx
    end
    if self.m_curIdx == idx then
        return
    end

    self.m_curIdx = idx

    for k,v in ipairs(self:getAllBoxRoots()) do
        v:setVisible(k == idx and self.dataController:isOpenBox(idx == 2))
    end

    for i,v in ipairs(self.m_tableViews) do
        v:setVisible(i == idx)
    end

    local showData,sKey = self:accessMemberValue("m_showData")
    if not showData then
        return
    end

    -- utils.dump(showData[1],"integrateDragonGiftView:toggleIdx " .. sKey)
    -- --cclog("sKey is %s",sKey)
    -- self:dumpRewards(showData)
    -- self.ui:setTableViewDataSource("m_listTableView", showData)
    -- self.ui.m_listTableView:reloadData()


    local isBuy = self:accessMemberValue("m_isBuy")
    local exchangeId = self:accessMemberValue("m_exchangeId")
    self:setBuyButton(isBuy,exchangeId)
    self:makeAddPic(idx)
    self:resetBox()

    if idx == 2 then
        LogController:postEventLog("LogActivityEntrance", {actId = self.dataController:getBlueDragonId(), pos = 1 , TIME = getTimeStamp()})
    end
end

function integrateDragonGiftView:tellCurIdxIsBlue( idx )
    --cclog("tellCurIdxIsBlue %s",idx)
    if self.dataController:isBlueInTab1() then
        return idx == 1
    end
    return idx == 2
end

function integrateDragonGiftView:cellSizeForTable(table,index)
    -- --cclog("cellSizeForTable %s",debug.traceback())
    local isBlue = false
    -- self.m_curIdx and self.m_curIdx == 2
    -- self.m_curIdx and self.m_curIdx == 2
    local showData = self.m_showData
    -- self:accessMemberValue("m_showData")
    -- 
    local ori_y = 150
    if self:isClaimGiftNoPurchaseOpen(isBlue) then
        ori_y = ori_y + 150
        local rewardNum1 = #showData[index+1].rewards1
        ori_y = ori_y + math.floor((rewardNum1 -1)/5) * 80
    end

    if not showData or not showData[index+1] then
        return 640,ori_y
    end
    local rewardNum = #showData[index+1].rewards
    local width = 640
    local height = ori_y
    if rewardNum > 1 then
        height = ori_y + math.floor((rewardNum-1)/5) * 80
    end

    return width, height
    -- return width, 500
end

function integrateDragonGiftView:cellSizeForTable1(table,index)
    local isBlue = true
    -- self.m_curIdx and self.m_curIdx == 2
    -- self.m_curIdx and self.m_curIdx == 2
    local showData = self.m_showData1
    -- self:accessMemberValue("m_showData")
    local ori_y = 150
    if self:isClaimGiftNoPurchaseOpen(isBlue) then
        ori_y = ori_y + 150
        local rewardNum1 = #showData[index+1].rewards1
        ori_y = ori_y + math.floor((rewardNum1 -1)/5) * 80
    end

    if not showData or not showData[index+1] then
        return 640,ori_y
    end
    local rewardNum = #showData[index+1].rewards
    local width = 640
    local height = ori_y
    if rewardNum > 1 then
        height = ori_y + math.floor((rewardNum-1)/5) * 80
    end

    --cclog("cellSizeForTable1 height %s %s",height,math.floor((rewardNum-1)/5))
    return width, height
    -- return width, 500

end

function integrateDragonGiftView:showBuyInfo( show, leftTimeVisible_flag, disable_avatar_flag )
    self.ui.m_buyButton:setVisible(show)
    self.ui.m_pNodeBuyParent:setVisible(show)

    self.ui.m_pLayerColor19:setVisible(not show or leftTimeVisible_flag)
    
    local effectTxtArr = self.m_effectArr
    if not effectTxtArr then
        effectTxtArr = {self.ui.m_effectTxt,self.ui.m_effectTxt1}
        self.m_effectArr = effectTxtArr
    end
    for i,v in ipairs(effectTxtArr) do
        self.ui.m_effectTxt:setString("")
        self.ui.m_effectTxt1:setString("")
        v:setVisible(i == self.m_curIdx)
    end
    if not show or leftTimeVisible_flag then
        local isBlue = self.m_curIdx == 2
        local _,ownTime = self.dataController:ownDragon(isBlue)
        if ownTime == -2 then
            -- do nothing
        elseif ownTime == -1 then
            self.ui.m_pLayerColor19:setVisible(false)
        else
            local effectTxt = effectTxtArr[self.m_curIdx]
            local other_effect = effectTxtArr[3 - self.m_curIdx]

            local timeNow = utils.timeNow()
            local lt = ownTime / 1000 - timeNow
            local one_day_sec = 86400
            if lt > 0 then
                local wholde_day = self.dataController:getWholeDayByLeftTime(lt)
                -- math.ceil(lt / one_day_sec)
                effectTxt:setString(getLang("101024") .. " : " .. wholde_day)
                -- 15 min 才使用倒计时显示
                if lt < 15 * 60 then
                    if effectTxt:getActionByTag(101) then
                        effectTxt:stopActionByTag(101)
                    end

                    local tact = utils.getDelayAction(math.max(lt,0.1),function (  )
                        self.m_indexBeforeBuy = self.m_curIdx
                        self.dataController:getDataInfo()
                    end)
                    tact:setTag(101)
                    effectTxt:runAction(tact)
                else
                    local toNextDaySec = one_day_sec - (timeNow - utils.trimTimeStampToZero(timeNow))
                    if toNextDaySec < 15 * 60 then
                        if effectTxt:getActionByTag(102) then
                            effectTxt:stopActionByTag(102)
                        end

                        local tact = utils.getDelayAction(math.max(toNextDaySec,0.1),function (  )
                            local lt = ownTime / 1000 - utils.timeNow()
                            local wholde_day = self.dataController:getWholeDayByLeftTime(lt)
                            -- math.ceil(lt / one_day_sec)
                            effectTxt:setString(getLang("101024") .. " : " .. wholde_day)
                        end)
                        tact:setTag(102)
                        effectTxt:runAction(tact)
                    end
                end
            end
        end
    end

    local show_avatar = show and self.m_curIdx == 2 and not disable_avatar_flag
    self.ui.m_nodeAvatar:setVisible(show_avatar)
    if show_avatar then
        self:setAvatar()
    end
end

function integrateDragonGiftView:onEnter()
    -- 获取数据
    self.dataController:getDataInfo()
    registerScriptObserver(self, self.getDataBack, self.dataController.getDataInfoKey)
    registerScriptObserver(self, self.getRewardBack, self.dataController.getRewardInfoKey)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function integrateDragonGiftView:onExit()
    
    unregisterScriptObserver(self, self.dataController.getDataInfoKey)
    unregisterScriptObserver(self, self.dataController.getRewardInfoKey)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function integrateDragonGiftView:onStoreStatus( itemId )
    if itemId and not self.m_hadHandled then
        self.m_hadHandled = true
        local ainfo = AvatarController:call("getAvatarInfoByGoodsId", tonumber( itemId))
        if ainfo then
            self.m_payCondFlag:startCall( function (  )
                local view = Drequire('game.CommonPopup.YesNoDialog2').create('',getLang( '9800227' ),function (  )
                    AvatarController:call("startActiveAvatar", ainfo:call("getStatusId"))
                    if not string.isNilOrEmpty( self.m_curPayAvatarName ) then
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9800061",getLang(self.m_curPayAvatarName)))
                        self.m_curPayAvatarName = nil
                    end
                end)
                PopupViewController:addPopupView(view)
                CCCommonUtilsForLua:setButtonTitle(view.ui.m_btnCancel, getLang( '4510387' ))
                CCCommonUtilsForLua:setButtonTitle(view.ui.m_btnOK, getLang( '4510388' ))
            end)
        end
    end
end

function integrateDragonGiftView:onCleanup(  )
    if not self.m_cleanUse then
        self.m_cleanUse = true
        self.dataController:getBoxEvent():remove(self.reCreateBox,self)

        AvatarController.getInstance():getStoreStatusEvent():remove(self.onStoreStatus,self)
    end
end

function integrateDragonGiftView:updateTipOnSwitchBtn(  )
    if self.m_isBlueDragonOpen then
        local switchBtns = self.m_switchBtns
        if not table.isNilOrEmpty( switchBtns ) then
            for i,v in ipairs(switchBtns) do
                local isBlue = self:tellCurIdxIsBlue(i)
                local tipCount = self.dataController:_getTipCount(isBlue)
                if tipCount > 0 then
                    local redDot = v.m_redDot
                    if not redDot then
                        -- redDot = utils.getExtendClass( 'redDot' ):create('BG_tishidiban.png',40,cc.c3b(85,76,60))
                        redDot = Drequire("utils.redDot"):create('BG_tishidiban.png',20,cc.c3b(85,76,60))
                        v:addChild(redDot)
                        redDot.m_redDotSprite:setScale( 1 )
                        redDot.m_redDotLabel:setPositionY( 4 )
                        local ts = v:getContentSize(  )

                        redDot:setPosition( cc.p(ts.width - 10,ts.height - 10) )
                        v.m_redDot = redDot
                    end
                    redDot:setDotNum(tipCount)
                else
                    local redDot = v.m_redDot
                    if redDot then
                        redDot:setDotNum(0)
                        redDot:setVisible( false )
                    end
                end
            end
        end
    end
end

function integrateDragonGiftView:onBuyButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_buyButton:setEnabled(false)
    local eid = self.ui.m_buyButton.m_exchangeId
    LiBaoController.getInstance():callPayment(eid)
end

function integrateDragonGiftView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateDragonGift"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function integrateDragonGiftView:getDataBack()
    -- dump(self.class, "integrateDragonGiftView:getDataBack()")
    self:refreshBlueDragonOpen()
    self:initData()
    self:initView_when_openBlueDragon()
    self:initWhenOpenClaimNoPurchase()
    self:updateTipOnSwitchBtn()
end

function integrateDragonGiftView:changeAcceptFlag()
    if not self.dataController:isFlagV1Open() then
        -- local showData,key = self:accessMemberValue("m_showData")
        local showData = self.m_showData
        -- --cclog("changeAcceptFlag key %s",key)
        -- dump(showData,"changeAcceptFlag ... " .. self.m_curDay)
        for i=1, #showData do
            if showData[i].myDay == self.m_curDay then 
                --cclog("do set changeAcceptFlag")
                showData[i].flag = 1
            end
        end
    end
end

function integrateDragonGiftView:getRewardBack()
    -- dump(self.dataController.m_data, "integrateDragonGiftView:getRewardBack()")
    local showData = self.dataController.m_data
    self.m_curDay = tonumber(showData.curDay) and tonumber(showData.curDay) or self.m_curDay
    -- self:changeAcceptFlag()

    local firstIdx = self.m_isBlueDragonOpen and self.m_curIdx == 1
    if not self.m_isBlueDragonOpen then
        firstIdx = true
    end
    local first_tab_ignore_flush = not firstIdx
    local second_tab_ignore_flush = not first_tab_ignore_flush
    self.m_isBuy = showData.isBuy == "1"

    local showData_ = self:updateShowData(showData,1,7,false,self.m_isBuy)
    self:changeAcceptFlag()

    self:initRewardList(showData_,first_tab_ignore_flush,1)
    if self.m_isBlueDragonOpen then
        self.m_isBuy1 = showData.isBuy1 == "1"
        local showData_ = self:updateShowData(showData,8,7,true,self.m_isBuy1)
        self:initRewardList(showData_,not first_tab_ignore_flush,2)
    end

    self:updateTipOnSwitchBtn()
end

local function addBlingInfo(rewards, goodsFlash)
    if goodsFlash and #goodsFlash > 0 then 
        for k,itemId in pairs(goodsFlash) do 
            for k1, rwd in pairs(rewards) do 
                if rwd.value and rwd.value.id and itemId == rwd.value.id then 
                    rwd.isBling = true
                    rwd.blingScale = 0.9
                end
            end
        end
    end
end

function integrateDragonGiftView:onBlackClick(pSender, event)
    if pSender ~= nil then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    self.ui.m_blackBtn:setEnabled(false)
    self.ui.m_blueBtn:setEnabled(true)
    self:toggleIdx(1)
end

function integrateDragonGiftView:onBlueClick(pSender, event)
    if pSender ~= nil then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    if FunOpenController:isUnlock("ui_giftDragonBlue", true) then
        self.ui.m_blackBtn:setEnabled(true)
        self.ui.m_blueBtn:setEnabled(false)
        self:toggleIdx(2)
    end
end

function integrateDragonGiftView:firstOpenToBlue( isBlue )
    if not self.m_isBlueDragonOpen then
        return
    end

    self.m_firstOpenBlue = isBlue
end

function integrateDragonGiftView:onClickBtnAvatar(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView"):create("dragonGift_avatar")
    PopupViewController:addPopupView(view)
end

function integrateDragonGiftView:setAvatar(  )
    local _avatarId = self.dataController:getDragonAvatar(self.m_curIdx == 2)
    if _avatarId == "" then
        self.ui.m_nodeAvatar:setVisible(false)
    else
        if not self.m_hadSetAvatar then   
            self.m_hadSetAvatar = true
            local itemId = CCCommonUtilsForLua:call("getPropByIdGroup","status",_avatarId,"itemId")
            if string.isNilOrEmpty(itemId) then
                return
            end
            CCLoadSprite:call("loadDynamicResourceByName", "goods")
            local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemId,"icon")..".png"
            local _iconSpr = CCLoadSprite:createSprite(_iconName,RewardTypeConfig.R_GOODS)
            self.ui.m_nodeAvatarIcon:addChild(_iconSpr)

            local _params = {}
            _params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
            _params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
            _params.isCreateNewParNode = true
            _params.scale = 1
            self.ui.m_nodeAvatarIcon:addChild(createParticlesNode(_params))
        end
    end
end

function integrateDragonGiftView:accessMemberValue( key,value )
    key = self.m_isBlueDragonOpen and self.m_curIdx == 2 and key .. '1' or key
    if value then
        self[key] = value
    end
    return self[key],key
end

function integrateDragonGiftView:dumpRewards( showData )
    -- local res = {}
    -- for _,v in ipairs(showData) do
    --     table.insert(res,v.rewards)
    -- end
    -- utils.dump(res,"dumpRewards")
    -- dump(showData,"dumpRewards")
end

function integrateDragonGiftView:updateShowData( showData,startDay,daynum,isBlue,isBuy )
    -- --cclog("updateShowData +++%s %s,%s",isBlue,startDay,debug.traceback())
    local eId = self.dataController:getExchangeIds()[startDay == 1 and 1 or 2]
    local t = {}
    local buyKey = isBlue and "isBuy1" or "isBuy"
    for i = startDay, startDay + daynum - 1 do
        local day = tonumber(showData.confArr[i].day)
        t[day] = {}
        t[day].rewards = showData.confArr[i].rewards
        
        addBlingInfo(t[day].rewards, showData.confArr[i].goods_flash)
        if showData.confArr[i].specialRewards then
            t[day].rewards1 = showData.confArr[i].specialRewards
            -- addBlingInfo(t[day].rewards1, showData.confArr[i].goods_flash)
        end
        -- t[day].flag = 0
        t[day].currentDay = self.m_curDay
        t[day].myDay = day
        t[day].dataController = self.dataController
        t[day].parentIns = self
        t[day][buyKey] = isBuy
        t[day].exchangeId = eId
    end

    local acceptKey = isBlue and "acceptArr1" or "acceptArr"
    -- utils.dump(showData[acceptKey],"showData[acceptKey] " .. acceptKey)
    for i = 1, 1 + daynum - 1 do
        if showData[acceptKey][i] then
            local day = tonumber(showData[acceptKey][i].day)
            t[day].flag = tonumber(showData[acceptKey][i].flag)
            t[day].flag1 = tonumber(showData[acceptKey][i].flag1)
        end
    end

    --table view从1开始使用数据
    for i=7, 1, -1 do 
        t[i] = t[i-1]
    end

    t = self:putAcceptFirst(t)
    if isBlue then
        self.m_showData1 = t
    else
        self.m_showData = t
    end
    return t
end

function integrateDragonGiftView:initData()
    -- dump(self.dataController.m_data, "integrateDragonGiftView:initData+++",10)
    local showData = self.dataController.m_data
    self.m_curDay = tonumber(showData.curDay)
    self.m_exchangeId = self.dataController:getBlackDragonId()
    self.m_isBuy = false
    if showData.isBuy == "1" then
        self.m_isBuy = true
    end


    self:updateShowData(showData,1,7,false,self.m_isBuy)

    if self.m_isBlueDragonOpen then
        self.m_isBuy1 = showData.isBuy1 == "1"
        self.m_exchangeId1 = self.dataController:getBlueDragonId()
        --cclog("self.m_isBuy1 is %s",self.m_isBuy1)
        self:updateShowData(showData,8,7,true,self.m_isBuy1)
        -- self.m_showData1 = {}

        -- local startDay = 8
        -- for i = startDay, startDay + daynum - 1 do
        --     local day = tonumber(showData.confArr[i].day)
        --     self.m_showData1[day] = {}
        --     self.m_showData1[day].rewards = showData.confArr[i].rewards
        --     addBlingInfo(self.m_showData1[day].rewards, showData.confArr[i].goods_flash)
        --     self.m_showData1[day].flag = 0
        -- end

        -- for i = startDay, startDay + daynum - 1 do
        --     if showData.acceptArr[i] then
        --         local day = tonumber(showData.acceptArr[i].day)
        --         self.m_showData1[day].flag = tonumber(showData.acceptArr[i].flag)
        --     end
        -- end

        -- for i=7, 1, -1 do 
        --     self.m_showData1[i] = self.m_showData1[i-1]
        -- end

        if not self.m_indexBeforeBuy then
            local buy_arr = {self.m_isBuy,self.m_isBuy1}
            local buy_i = table.rFindVar(buy_arr,true) or 1
            buy_i = buy_i or 1

            if buy_i == 1 then
                self:onBlackClick()
            else
                self:onBlueClick()
            end
        end
        
    end


    local firstIdx = self.m_isBlueDragonOpen and self.m_curIdx == 1
    if not self.m_isBlueDragonOpen then
        firstIdx = true
    end
    local first_tab_ignore_flush = not firstIdx
    local second_tab_ignore_flush = not first_tab_ignore_flush
    self:initRewardList(self.m_showData,first_tab_ignore_flush,1)
    if self.m_isBlueDragonOpen then
        self:initRewardList(self.m_showData1,second_tab_ignore_flush,2)
    end
end

--当天领取放在第一位
function integrateDragonGiftView:putAcceptFirst(showData)
    -- dump(showData,"showData here is ...")
    --cclog("#showData is %s",#showData)
    if not showData or #showData ~= 7 then 
        return 
    end

    local tmpTbl = {}
    for i=1, 7 do 
        if (showData[i].myDay == showData[i].currentDay) then 
            local firstDayIndex = i
            if firstDayIndex == 1 then
                return showData
            end
            for j=firstDayIndex, 7 do 
                tmpTbl[#tmpTbl+1] = showData[j]
            end
            for k=1, firstDayIndex-1 do 
                tmpTbl[#tmpTbl+1] = showData[k]
            end
            -- showData = tmpTbl
            return tmpTbl
        end
    end

    return showData
end

function integrateDragonGiftView:setBuyButton( isBuy,exchangeId )
    --cclog("setBuyButton %s,%s",isBuy,exchangeId)
    local can_renew_flag = self.dataController:canReNew(exchangeId)
    if isBuy == false or can_renew_flag then
        local goldList = LiBaoController.getInstance():getGoldExchangeList()
        if not goldList[exchangeId] then
            self:showBuyInfo(false)
        else
            self.m_itemData = clone(goldList[exchangeId])

            -- if self.m_isBlueDragonOpen and self.m_curIdx == 2 then
            --     self.m_itemData.dollar = self.m_itemData.dollar + 4
            --     self.m_itemData.product_id = 'gold_1'
            --     --cclog("do the change..")
            -- end
            local buyButton = self.ui.m_buyButton
            local label = can_renew_flag and getLang( "9800225" ) or LuaController:call("getDollarString", self.m_itemData.dollar, self.m_itemData.product_id)
            -- CCCommonUtilsForLua:setButtonTitle(buyButton, label)
            self.ui.m_pLabelPrice:setString(label)

            if self.payButton then

                if can_renew_flag then
                    self.payButton:setString(getLang("9800225"),false)
                else 
                    local  bullionPrice = math.ceil(tonumber( self.m_itemData.dollar or 0))
                    self.payButton:setString(bullionPrice)
                end 
             
                
               
            end 
            buyButton:setEnabled(true)
            buyButton.m_exchangeId = exchangeId
            self:showBuyInfo(true,can_renew_flag)
        end
        self:setSloganOnAdd(isBuy == false,exchangeId)
    elseif self.dataController:isInRenewState(exchangeId) then
        local buyButton = self.ui.m_buyButton
        self.ui.m_buyButton:setVisible(true)
        self.ui.m_pNodeBuyParent:setVisible(true)
        buyButton:setEnabled( false )
        --CCCommonUtilsForLua:setButtonTitle(buyButton, getLang( "9800226" ))
        if self.payButton then
            self.payButton:setString(getLang("9800226"),false)
        end 
        self.ui.m_pLabelPrice:setString(getLang( "9800226" ))
        self:showBuyInfo(true,true,true)
        self:setSloganOnAdd(isBuy == false,exchangeId)
    else
        self:showBuyInfo(false)
    end

    self:setActEndTime(exchangeId)
end

function integrateDragonGiftView:setSloganOnAdd( isShow,exchangeId )
    local sloganTxt = self:getSlogaonTxt()
    self.ui.m_pNodeBuyParent:setVisible( isShow )
    if isShow then
        local isBlue = exchangeId == self.dataController:getBlueDragonId()
        local actOpen = self.dataController:isActOpen(isBlue)
        sloganTxt:setString(getLang(actOpen and "9800007" or (isBlue and "9800060" or "176755"))) --176755
    else
        sloganTxt:setString( '' )
    end
end

function integrateDragonGiftView:getSlogaonTxt(  )
    local txt = self.m_tipTxt
    if not txt then
        txt = utils.getExtendClass("adaptLabelTTF").create(getLang("9800060"),
            cc.size(420,58),{cc.c3b(255,255,255),16})
        self.m_tipTxt = txt
        local tt = self.ui.m_pLabelBuyInfo
        tt:setVisible(false)
        local tx,ty = tt:getPosition()
        local pa = tt:getParent()
        pa:addChild(self.m_tipTxt)
        self.m_tipTxt:setPosition(cc.p(tx,ty))
    end
    return txt
end

function integrateDragonGiftView:setActEndTime( exchangeId )
    local isBlue = exchangeId == self.dataController:getBlueDragonId()
    local actEndTime = self.dataController:getActEndTime(isBlue)
    self.ui.m_cdNode:setVisible(not not actEndTime)
    if actEndTime then
        local cdComp = self.m_cdComp
        if not cdComp then
            cdComp = utils.attachCDForLabel(self.ui.m_actEndTime,actEndTime,{{func=function (  )
                --cclog("do request data info again")
                self.dataController:getDataInfo()
            end}},nil,getLang("105805"," "))
            self.m_cdComp = cdComp
            self:autoManageNode(cdComp)
        else
            cdComp:reset(actEndTime)
        end
    end
end

function integrateDragonGiftView:tryAttachGuideOnBuyBtn(  )
    local buyButton = self.ui.m_buyButton
    local guideComp = buyButton.m_guideComp
    if not guideComp then
        guideComp = utils.getExtendClass("guideHand").create(2)
        buyButton:addChild(guideComp)
        buyButton.m_guideComp = guideComp
    end
    return guideComp
end

function integrateDragonGiftView:initRewardList(showData,ignore_freshTbview,tab_idx)
    --cclog("initRewardList %s , %s",ignore_freshTbview,#showData)
    local mk = tab_idx == 1 and "m_listTableView" or "m_listTableView1"
    self.ui:setTableViewDataSource(mk, showData)

    if not ignore_freshTbview then
        -- self.ui:setTableViewDataSource("m_listTableView", showData)
        self:setBuyButton(self:accessMemberValue("m_isBuy"),self:accessMemberValue("m_exchangeId"))
    end
    self:pushUpdateTipCountMsg()
end

function integrateDragonGiftView:payFinished()
    self.m_indexBeforeBuy = self.m_curIdx
    self.m_hadCreateBox = nil
    -- 支付成功,刷新界面
    self.dataController:getDataInfo()

    local buyBlue = self.m_indexBeforeBuy == 2
    local avatar_id = self.dataController:getDragonAvatar(buyBlue)
    if avatar_id and buyBlue then
        local t_name = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragonGift_avatar", "k5")
        if not string.isNilOrEmpty(t_name) then
            self.m_curPayAvatarName = t_name
            -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("9800061",getLang(t_name)))
        end
    end

    self:runAction(utils.getDelayAction( 0.1, function (  )
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            curView:registerScriptHandler(function ( event )
                if event == "cleanup" then
                    self.m_payCondFlag:setConditionSlot(1)
                end
            end)
        else
            self.m_payCondFlag:setConditionSlot(1)
        end
    end ))
end

function integrateDragonGiftView:tryShowGuidOnBuyBtn(  )
    local guideComp = self:tryAttachGuideOnBuyBtn()
    if guideComp then
        guideComp:setShow(true)
    end
end

return integrateDragonGiftView
