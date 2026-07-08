local RechargeLegendKingdomView =
    class(
    "RechargeLegendKingdomView",
    function()
        return PopupBaseView:create()
    end
)
RechargeLegendKingdomView.__index = RechargeLegendKingdomView

function RechargeLegendKingdomView:create()
    local view = RechargeLegendKingdomView.new()
    Drequire("game.RechargeLegendKingdom.RechargeLegendKingdomView_ui"):create(view, 4)
    if view:initView() then
        return view
    end
    return false
end

function RechargeLegendKingdomView:initView()
    dump("RechargeLegendKingdomView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "57225_face")
    self:setTitleName(RechargeLegendController:getTitle())

    --活动图
    local spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    local icon = CCLoadSprite:call("getSF", "57225_ad1_new.png")
    if icon ~= nil then
        spr = CCLoadSprite:call("createSprite", "57225_ad1_new.png")
    else
        dump("error:recharge legend bg icon is not found+++1")
    end
    self.ui.m_pNodeIcon:addChild(spr)

    self.m_entryId =
        self:getScheduler():scheduleScriptFunc(
        function(dt)
            self:update(dt)
        end,
        1,
        false
    )
    self:update(0)
    function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self.levelNode = {}
    self.levelNode[1] = self.ui.m_level1
    self.levelNode[2] = self.ui.m_level2
    self.levelNode[3] = self.ui.m_level3
    self.levelNode[4] = self.ui.m_level4
    self.levelNode[5] = self.ui.m_level5
    utils.attachBackFrom(self,"57225")
    return true
end

function RechargeLegendKingdomView:update(dt)
    self:updateTimeLeft()
end

function RechargeLegendKingdomView:updateTimeLeft()
    local obj = ActivityController:call("getInstance"):call("getActObj", "57225")
    if obj then
        self.ui.m_timeOverLabel:setString(obj:call("getGameTickStr"))
    end
end

function RechargeLegendKingdomView:onPayDataBack()
    RechargeLegendController:pullRechargeLegendViewData()
end

function RechargeLegendKingdomView:onEnter()
    UIComponent:call("showPopupView", 4)
    -- registerScriptObserver(self, self.updateView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.onPayDataBack, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.onKingdomRechargeGetDataMsg, KingdomRechargeGetDataMsg)
    self:getMgrIns():getFreeRewardEvent():add(self.afterGetFreeReward,self)
    RechargeLegendController:pullRechargeLegendViewData()
end

function RechargeLegendKingdomView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, KingdomRechargeGetDataMsg)
    self:getMgrIns():getFreeRewardEvent():remove(self.afterGetFreeReward,self)
    -- unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function RechargeLegendKingdomView:onTouchBegan(x, y)
    if self.userChargeLevel then
        for key, node in pairs(self.levelNode) do
            if touchInside(node, x, y) then
                self.touchPoint = cc.p(x, y)
                local curView = PopupViewController:call("getCurrentPopupView")
                if curView then
                    local newPos = curView:convertToNodeSpace(cc.p(x, y))
                    local nameDialog = "920075" .. key
                    local contentDialog = tostring(9200744 + key)
                    local descNode =
                        CommonItemDescNode:call(
                        "create",
                        getLang(nameDialog),
                        getLang(contentDialog, string.split(self.userChargeLevel[key], ";")[1]),
                        false
                    )
                    curView:addChild(descNode)
                    local size = descNode:getContentSize()
                    local winSize = curView:getContentSize()
                    if newPos.x < size.width * 0.5 + 10 then
                        newPos.x = size.width * 0.5 + 10
                    elseif newPos.x > winSize.width - size.width * 0.5 - 10 then
                        newPos.x = winSize.width - size.width * 0.5 - 10
                    end
                    newPos.y = newPos.y + size.height * 0.5
                    if newPos.y > winSize.height - size.height * 0.5 - 10 then
                        newPos.y = winSize.height - size.height * 0.5 - 10
                    end
                    descNode:setPosition(newPos)
                    self.descNode = descNode
                    return true
                end
            end
        end
    end
    return false
end

function RechargeLegendKingdomView:onTouchMoved(x, y)
    if self.descNode and cc.pGetDistance(self.touchPoint, cc.p(x, y)) > 20 then
        self.descNode:removeFromParent()
        self.descNode = nil
    end
end

function RechargeLegendKingdomView:onTouchEnded(x, y)
    if self.descNode then
        self.descNode:removeFromParent()
        self.descNode = nil
    end
end

function RechargeLegendKingdomView:onKingdomRechargeGetDataMsg()
    self:updateView()
end

function RechargeLegendKingdomView:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require('game.RechargeLegendKingdom.RechargeLegendKingdomMgr').getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function RechargeLegendKingdomView:afterGetFreeReward( tbl )
    self.m_data.canFreeReward = tbl.canFreeReward
    self:updateViewV1()
end

function RechargeLegendKingdomView:updateViewV1()
    if self.m_data then

        assert(self.m_data.rechargeLevel,"no rechargeLevel in kingdom.recharge.getInfo")
        local rechargeLevel_arr = string.splitNSep(self.m_data.rechargeLevel,"|;")
        assert(self.m_data.rechargePic,"no rechargePic in kingdom.recharge.getInfo")
        local pic_arr = string.splitNSep(self.m_data.rechargePic,"|;")

        local tl = {}
        for i,v in ipairs(pic_arr) do
            local t1 = v[1]
            local tInfo = table.find(rechargeLevel_arr,function ( cur )
                return cur[1] == t1
            end)

            table.insert(tl,tInfo[2] .. ";" .. v[2])
        end

        self.userChargeLevel = tl


        self.ui.m_labelTotal:setString(getLang("9200740") .. self.m_data.userCharge)
        
        self.ui.m_pLabelPro0:setString("0")
        local level_coin_arr = {}
        for i=1,5 do
            local ti = string.split(self.userChargeLevel[i], ";")[1]
            table.insert(level_coin_arr,ti)
            self.ui["m_pLabelPro" .. i]:setString(ti)
        end

        local scale = 0
        for i = 1, #self.userChargeLevel do
            if tonumber(self.m_data.userCharge) >= tonumber(string.split(self.userChargeLevel[i], ";")[1]) then
                scale = scale + 0.2
            else
                if i == 1 then
                    scale = 0.2 * tonumber(self.m_data.userCharge) / tonumber(string.split(self.userChargeLevel[i], ";")[1])
                    break
                else
                    scale =
                        scale +
                        0.2 *
                            (tonumber(self.m_data.userCharge) -
                                tonumber(string.split(self.userChargeLevel[i - 1], ";")[1])) /
                            (tonumber(string.split(self.userChargeLevel[i], ";")[1]) -
                                tonumber(string.split(self.userChargeLevel[i - 1], ";")[1]))
                    break
                end
            end
        end
        if scale < 0 then
            scale = 0
        end
        self.ui.m_levelBar:setScaleX(scale)

        local cellData = {}
        table.sort(self.m_data.taskArray,function ( f,s )
            -- return tonumber(f.taskType) * 1000 + tonumber(f.index) < tonumber(s.taskType) * 1000 + tonumber(s.index)
            return tonumber(f.index) < tonumber(s.index)
        end)

        -- local k5_arr = string.splitNSep(self.m_data.k5,"|;")
        local pic_arr = string.split(self.m_data.rechargePic,"|")
        for i,v in ipairs(pic_arr) do
            pic_arr[i] = string.split(v,";")
        end

        local target_kingdom_num = self.m_data.freeRewardGoldLimit
        table.insert(cellData,{
            type = 5,
            taskType = 5,
            index = -1,
            kingdom = target_kingdom_num,
            personal = 0,
            reward = self.m_data.freeRewardId,
            current = self.m_data.kingdomCharge or self.m_data.kingdomNum,
            userCharge = self.m_data.userCharge,
            rewardCharge = self.m_data.rewardCharge,
            level = 0,
            pic = "",
            level_coin = 0,
            canFreeReward = self.m_data.canFreeReward,
        })

        for i,v in ipairs(self.m_data.taskArray) do
            if v.rewardLimit ~= '0' then
                local data = {}
                -- local cv = k5_arr[tonumber(v.rewardLimit)]
                local picInfo = table.find(pic_arr,function ( cur )
                    return cur[2] == v.rechargeLevelPic
                end)

                local rechargeLevelId = picInfo and picInfo[1] or "1"
                local tr = table.find(rechargeLevel_arr,function ( cur )
                    return cur[1] == rechargeLevelId
                end)
                local pic = v.rechargeLevelPic --picInfo and picInfo[3] or ""
                data.type = tonumber(v.taskType)
                data.taskType = v.taskType
                data.index = v.index
                data.kingdom = v.target 
                data.personal = tr and tr[2] or "0" --v.target --v.rechargeLevelPic --cv[1] 
                data.reward = v.rewardId
                data.current = v.taskType == '1' and self.m_data.kingdomCharge or self.m_data.kingdomNum
                data.userCharge = self.m_data.userCharge
                data.rewardCharge = self.m_data.rewardCharge
                data.level = picInfo and tonumber(picInfo[1]) or i
                data.pic = pic or ""
                data.finishCount = v.finishCount
                data.level_coin = level_coin_arr[data.level] or 0
                table.insert(cellData, data)
            end
        end

        

        for i,v in ipairs(self.m_data.exchangeArray or {}) do
            v.type = 4
            -- v.taskType = v.exchangeType == '1' and 0 or 1.5
            local nowValue = v.exchangeType == '1' and self.m_data.kingdomCharge or self.m_data.kingdomNum
            local needNum = table.find(rechargeLevel_arr,function ( cur )
                return cur[1] == v.exchangeLimit
            end)
            needNum = needNum[2] and tonumber(needNum[2]) or 0
            v.isCondOk = tonumber(self.m_data.userCharge) >= needNum and tonumber(nowValue) >= tonumber(v.target)
            v.nowValue = nowValue
            table.insertWithSort(cellData,v,function ( f,s )
                -- return tonumber(f.taskType) * 1000 + tonumber(f.index) < tonumber(s.taskType) * 1000 + tonumber(s.index)
                return tonumber(f.index) < tonumber(s.index)
            end)
        end

        local des = {}
        des.type = 3
        table.insert(cellData, des)
        table.stable_sort(cellData,function ( a, b )
            if a.type == 3 then
                return false
            elseif b.type == 3 then
                return true
            end

            if a.current and a.kingdom and tonumber(a.current) < tonumber(a.kingdom) then
                return false
            elseif b.current and b.kingdom and tonumber(b.current) < tonumber(b.kingdom) then
                return true
            end

            if a.canFreeReward and a.canFreeReward == '0' then
                return false
            elseif b.canFreeReward and b.canFreeReward == '0' then
                return true
            end

            if a.buyLimit and a.nowBuyTime and tonumber(a.buyLimit) <= tonumber(a.nowBuyTime) or a.isCondOk == false then
                return false
            elseif b.buyLimit and b.nowBuyTime and tonumber(b.buyLimit) <= tonumber(b.nowBuyTime) or b.isCondOk == false then
                return true
            end

            return tonumber(a.finishCount or '0') < tonumber(b.finishCount or '0')
        end)
        self.ui:setTableViewDataSource("m_rewardListNode", cellData)
    end
end

function RechargeLegendKingdomView:updateView()
    self.m_data = RechargeLegendController:getKingdomRechargeLegendData()
    if self.m_data and self.m_data.taskArray then
        self:updateViewV1()
        return
    end
    if self.m_data then
        self.ui.m_labelTotal:setString(getLang("9200740") .. self.m_data.userCharge)
        self.userChargeLevel = string.split(self.m_data.k5, "|")
        self.ui.m_pLabelPro0:setString("0")
        self.ui.m_pLabelPro1:setString(string.split(self.userChargeLevel[1], ";")[1])
        self.ui.m_pLabelPro2:setString(string.split(self.userChargeLevel[2], ";")[1])
        self.ui.m_pLabelPro3:setString(string.split(self.userChargeLevel[3], ";")[1])
        self.ui.m_pLabelPro4:setString(string.split(self.userChargeLevel[4], ";")[1])
        self.ui.m_pLabelPro5:setString(string.split(self.userChargeLevel[5], ";")[1])

        local scale = 0
        for i = 1, #self.userChargeLevel do
            if tonumber(self.m_data.userCharge) >= tonumber(string.split(self.userChargeLevel[i], ";")[1]) then
                scale = scale + 0.2
            else
                if i == 1 then
                    scale = 0.2 * tonumber(self.m_data.userCharge) / tonumber(string.split(self.userChargeLevel[i], ";")[1])
                    break
                else
                    scale =
                        scale +
                        0.2 *
                            (tonumber(self.m_data.userCharge) -
                                tonumber(string.split(self.userChargeLevel[i - 1], ";")[1])) /
                            (tonumber(string.split(self.userChargeLevel[i], ";")[1]) -
                                tonumber(string.split(self.userChargeLevel[i - 1], ";")[1]))
                    break
                end
            end
        end
        if scale < 0 then
            scale = 0
        end
        self.ui.m_levelBar:setScaleX(scale)

        local cellData = {}
        local personalIcon = string.split(self.m_data.k5, "|")
        local iconMap = {}
        local levelMap = {}
        for k, v in ipairs(personalIcon) do
            local arr = string.split(v, ";")
            if tonumber(arr[1]) then
                iconMap[tonumber(arr[1])] = arr[2]
                levelMap[tonumber(arr[1])] = k
            end
        end
        local kingdomChargeGold = string.split(self.m_data.k1, "|")
        local kingdomChargeGoldRwd = string.split(self.m_data.k3, "|")
        for i = 1, #kingdomChargeGold do
            local data = {}
            local gold = string.split(kingdomChargeGold[i], ";")
            local reward = string.split(kingdomChargeGoldRwd[i], ";")
            -- local pic = string.split(personalIcon[i], ";")
            local pic = iconMap[tonumber(gold[2])]
            data.type = 1
            data.kingdom = gold[1]
            data.personal = gold[2]
            data.reward = reward[2]
            data.current = self.m_data.kingdomCharge
            data.userCharge = self.m_data.userCharge
            data.rewardCharge = self.m_data.rewardCharge
            data.level = levelMap[tonumber(gold[2])] or i
            data.pic = pic or ""
            table.insert(cellData, data)
        end
        local kingdomChargePeople = string.split(self.m_data.k2, "|")
        local kingdomChargePeopleRwd = string.split(self.m_data.k4, "|")
        for i = 1, #kingdomChargePeople do
            local data = {}
            local gold = string.split(kingdomChargePeople[i], ";")
            local reward = string.split(kingdomChargePeopleRwd[i], ";")
            -- local pic = string.split(personalIcon[i], ";")
            local pic = iconMap[tonumber(gold[2])]
            data.type = 2
            data.kingdom = gold[1]
            data.personal = gold[2]
            data.reward = reward[2]
            data.current = self.m_data.kingdomNum
            data.userCharge = self.m_data.userCharge
            data.rewardNum = self.m_data.rewardNum
            data.pic = pic or ""
            data.level = levelMap[tonumber(gold[2])] or i
            table.insert(cellData, data)
        end
        local des = {}
        des.type = 3
        table.insert(cellData, des)
        self.ui:setTableViewDataSource("m_rewardListNode", cellData)
    end
end

function RechargeLegendKingdomView:onHelpBtnClick()
    CCCommonUtilsForLua:call("flyText", getLang(9200744))
end

function RechargeLegendKingdomView:onClickChargeBtn()
    local path = "game.LiBao.LibaoCommonPopupView"
    local view = Drequire(path):create()
    PopupViewController:addPopupView(view)
end

return RechargeLegendKingdomView
