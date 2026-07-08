require("game.CommonPopup.ActivityDetailBase")

local activityView = class("ActivityView_57133", ActivityDetailBase)

local rewardListOffset = 200
local rewardListStartX = 70
-------------------------------------------- noteListCell Start --------------------------------------------
local noteListCell = class("noteListCell", function()
    return CCTableViewCell:new()
end)
local noteListCellSize = CCSize(538, 70)
function noteListCell:create(param)
    
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/ActivityView_57133_cell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("ActivityBankView loadccb error")
        return false
    end
    self:setContentSize(noteListCellSize)
    self:addChild(nodeccb)
    self:refresh(param)
    return self
end

function noteListCell:refresh(param)
    self.itemData = param.itemData
    self.m_infoTxt:setString(getLang("151945", self.itemData.name, self.itemData.point))
end

-------------------------------------------- noteListCell End --------------------------------------------
function activityView:checkActivitOpen()
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return false
    end

    return true
end

function activityView:ctor(id)
    ActivityDetailBase.ctor(self, id)
    self:init()
end

function activityView:init()
    local proxy = cc.CCBProxy:create()

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)

    local ccbiUrl = "ActivityView_57133"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end
    self:addChild(node)

    self:setContentShow(true)
    self.m_rewardtitle:setString(getLang("151947"))     -- 151947=查看礼包内容
    CCCommonUtilsForLua:setButtonTitle(self.m_Viewbtn, getLang("151949"))       -- 151949=礼包预览
    CCCommonUtilsForLua:setButtonTitle(self.m_investBtn, getLang("151950"))     -- 151950=邀请盟友购买

    self.m_noteLbl:setString(getLang("105514"))
    self:setShowHelpBtn(true)

    registerNodeEventHandler(self)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)

    self["m_buyNode"..1]:getChildByTag(2):setString(getLang("151943", 1))  -- 151943=买{0}份
    self["m_buyNode"..2]:getChildByTag(2):setString(getLang("151943", 5))  -- 151943=买{0}份
    
    -- 部分数据初始化
    for i = 1, 2 do
        self["m_buyGold"..i]:setEnabled(false)
    end
    self.heroBuyList = {}
    -- self:setActivitData()
    -- self.activityController = ActivityController.getInstance():getActivityController("57133")
    local controllerPath = "game.activity."..tostring(57133).."."..tostring(57133).."controller"
    package.loaded[controllerPath] = nil
    local ctr = require(controllerPath).getInstance()
    self.activityController = ctr

    local rewardIdInfo = CCCommonUtilsForLua:getGroupByKey("alliance_groupbuys")
    self.rewardName = {}
    for key, reward in pairs(rewardIdInfo) do
        self.rewardName[reward.rewards] = reward.name
    end

    -- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_contentLblList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    -- scrollView:setPosition(cc.p(50, 130))
    self.m_contentLblList:addChild(scrollView)
    self.m_scrollView = scrollView

    local ruleContent = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    ruleContent:setColor(cc.c3b(147, 122, 92))
    ruleContent:setAnchorPoint(cc.p(0, 0))
    ruleContent:setDimensions(viewSize.width, 0)
    scrollView:addChild(ruleContent)
    self.m_ruleContent = ruleContent

    self:initRewardList()

    -- 是否显示分享按钮
    if CCCommonUtilsForLua:isFunOpenByKey("groupbuys_share") then
        self.m_investShow = true
        self.m_Viewbtn:setPositionX(140)
        self.m_investBtn:setVisible(true)
    else
        self.m_investShow = false
    end
end

function activityView:onEnter()
    self.hasInit = false
    self.curState = 0

    registerScriptObserver(self, self.getDataBack, "activityGetInfo_57133")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    -- 支付回调通知
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.onPayFinished, MSG_PAY_FAILED)
    


    -- 此函数必须在注册通知函数后
    self.activityController:initBaseInfo()
end

function activityView:onExit()
    unregisterScriptObserver(self, "activityGetInfo_57133")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.activityController:purge()
end

function activityView:update(dt)
    if not self.hasInit then

        return
    end
    self:checkInvestBtn()

    local curTime = getTimeStamp()    

    if curTime > self.activityInfo.eTime then
        -- 本轮结束
        local act = ActivityController:call("getActObj", self.m_id)
        if act then
            local endTime = tonumber(act:getProperty("endTime"))
            if endTime > 0 and getWorldTime() > endTime then
                -- 活动结束
                PopupViewController:call("removeLastPopupView")
                return
            end
        end

        self.curState = 0
        self.hasInit = false
        self.activityController:initBaseInfo()
        return
    elseif curTime > self.activityInfo.cTime then
        -- 结算时间
        self.curState = 2
        self.m_timeLbl:setString(getLang("151985"))
    elseif curTime > self.activityInfo.sTime then
        self.curState = 1
        self.m_timeLbl:setString(format_time(self.activityInfo.cTime - curTime)..getLang("151984"))
    end
end

function activityView:getDataBack()
    self.hasInit = true
    self.activityInfo = self.activityController:getActivityInfo()
    self:setActivitData()
    self:setRewardList()

    self:update(0)
end

function activityView:callHelp()
    LuaController:call("showFAQ","45259")
end

function activityView:checkInvestBtn()
    if not self.m_investShow then
        return
    end
    if self.btnSharedTimeLine == nil then
        self.btnSharedTimeLine = 0
        local saveKey = "heroInvestTime_"..GlobalDataCtr.getPlayerName()
        local saveTime = cc.UserDefault:getInstance():getStringForKey(saveKey, "")
        if saveTime ~= "" then
            self.btnSharedTimeLine = tonumber(saveTime) or 0
        end
    end

    local curTime = getWorldTime()
    if self.btnSharedTimeLine > 0 and self.btnSharedTimeLine > curTime then
        -- 尚在冷却中
        self.m_investBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_investBtn, format_time(self.btnSharedTimeLine - curTime))
    else
        -- 可分享
        CCCommonUtilsForLua:setButtonTitle(self.m_investBtn, getLang("151950"))     -- 151950=邀请盟友购买
        self.m_investBtn:setEnabled(true)
    end
end

-- 查看
function activityView:onClickInvestBtn()
    local saveKey = "heroInvestTime_"..GlobalDataCtr.getPlayerName()
    local saveTime = cc.UserDefault:getInstance():getStringForKey(saveKey, "")
    local canInvest = true
    local timeLine = nil
    if saveTime ~= "" then
        saveTime = tonumber(saveTime)
        local curTime = getWorldTime()
        if curTime <= saveTime then
            canInvest = false
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100160"))
            return
        end
    end

    timeLine = math.floor(getWorldTime()/7200 + 1) * 7200

    local info = self.activityInfo
    local needNum = 0
    if self.nextRewardInfo then
        local needNum = self.nextRewardInfo.level - info.userPoint

        local param = {
            {
                type = 0,
                text = tostring(needNum or ""),
            },
            {
                type = 2,
                dialog = tostring(self.nextRewardInfo.name or ""),
            },
        }
        local chat = require("game.controller.ChatSharedController")
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "152010", param, "activityShared_57133")

        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
        cc.UserDefault:getInstance():setStringForKey(saveKey, tostring(timeLine))
        self.btnSharedTimeLine = timeLine
    end
end
-- 奖励预览按钮
function activityView:onClickRewardBtn()
    self:showRewardPanel(self.activityInfo.rewardArr)
end

-- 购买礼包按钮
function activityView:onClickBuyBtn1()
    self:onClickBuyBtn(1)
end
function activityView:onClickBuyBtn2()
    self:onClickBuyBtn(2)
end

function activityView:onClickBuyBtn(index)
    local goldItem = self.goldList[index]

    if self.curState == 2 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("151985"))
        return
    elseif self.activityInfo.userPoint + goldItem.num > self.activityInfo.buyMax then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("151971"))
        return
    else
    end

    if goldItem.item then
        for i = 1, 2 do
            self["m_buyGold"..i]:setEnabled(false)
        end
        LuaController:call("callPayment", goldItem.id)
    end
end

function activityView:onPayFinished()
    self.hasInit = false
    self.activityController:initBaseInfo()
end

function activityView:setContentShow(beShow)
    self.contentShow = beShow
    self.m_noteBaseListView:setVisible(not beShow)
    self.m_contentView:setVisible(beShow)
end

function activityView:onArrowBtnClick()
    self:setContentShow(true)
end

function activityView:onTouchBegan(x, y)
    self.touchType = nil
    if self.contentShow and touchInside(self.m_cellBg, x, y) then
        self.touchType = 1
        return true
    elseif touchInside(self.m_reawrdListNode, x, y) then
        self.touchType = 2
        self.touchDrag = false
        self.nextRewardIndex = nil
        self.curOffset = self.m_rewardScrollview:getContentOffset()
        self.touchPos = self.m_reawrdListNode:convertToNodeSpace(cc.p(x,y))
        return true
    end
end

function activityView:onTouchMoved(x, y)
    if self.touchType == 2 then
        local pos = self.m_reawrdListNode:convertToNodeSpace(cc.p(x,y))
        if not self.touchDrag and ccpSquareDistance(self.touchPos, pos) < 100 then
            -- 没有拖动
        else
            self.touchDrag = true
            -- 移动
            self:moveRewardList(pos)
        end
    end
end

function activityView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.m_cellBg, x, y) then
        self:setContentShow(false)
    elseif self.touchType == 2 then
        if not self.touchDrag then
            -- 点击
            local function touchFunc(index)
                if touchInside(self.m_rewardContainer:getChildByTag(index):getChildByTag(1), x, y) then
                    local data = self.activityInfo.rewardArr[index]
                    self:showRewardPanel({data})
                    return true
                end
            end

            -- 使用ifelse 来减少后续判断逻辑。。。
            if touchFunc(self.curRewardIndex) then
            else 
                if self.curRewardIndex > 1 and touchFunc(self.curRewardIndex - 1) then
                elseif self.curRewardIndex < 6 and touchFunc(self.curRewardIndex + 1) then
                end
            end
        else
            self:moveEndRewardList()
        end
    end

    self.touchType = nil
end

-- 界面数据刷新
function activityView:setActivitData()
    local curAlliencePoint = self.activityInfo.totalBuy
    local needNum = 0
    local nextRewardInfo = nil
    local nextRewardName = ""

    for i, reward in ipairs(self.activityInfo.rewardArr) do
        reward.name = self.rewardName[reward.rewardId]
        if nextRewardInfo == nil and curAlliencePoint < reward.level then
            needNum = reward.level - curAlliencePoint
            nextRewardInfo = reward
            nextRewardName = getLang(reward.name)
        end
    end
    self.nextRewardInfo = nextRewardInfo
    
    -- 购买信息
    local text = getLang("151946", self.activityInfo.userPoint, self.activityInfo.buyMax, self.activityInfo.buyMax)
    -- text = ""
    if nextRewardInfo then
        local rewardInfo = CCCommonUtilsForLua:getGroupByKey(nextRewardInfo.reward)
        text = text..getLang("152010", needNum, nextRewardName)
    end
    self.m_ruleContent:setString(text)
    local contentSize = self.m_ruleContent:getContentSize()
    self.m_scrollView:setContentSize(contentSize)
    local viewSize = self.m_scrollView:getViewSize()
    if contentSize.height < viewSize.height then
        self.m_scrollView:setTouchEnabled(false)
    end
    self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))


    -- 获取礼包数据
    self.goldList = {}
    for key, goldItem in pairs(self.activityInfo.exchangeArr) do
        local tbl = {}
        tbl.id = goldItem.exchangeId
        tbl.product_id = goldItem.product_id
        tbl.dollar = goldItem.dollar
        tbl.num = tonumber(goldItem.exchangePoint)
        self.goldList[#self.goldList + 1] = tbl
    end

    if self.activityInfo.canBuy == false then
        self.m_errorTipLbl:setVisible(true)
        self.m_errorTipLbl:setString(getLang(self.activityInfo.buyCode))
        self.m_buyNode2:setVisible(false)
        self.m_buyNode1:setVisible(false)
    else
        local goldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
        for key, goldItem in ipairs(self.goldList) do
            local baseNode = self["m_buyNode"..key]
            goldItem.item = goldExchangeList[goldItem.id]
            local label = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)
            baseNode:getChildByTag(3):setString(label)

            if self.activityInfo.userPoint + goldItem.num > self.activityInfo.buyMax then
                self["m_buyGold"..key]:setEnabled(false)
            else
                self["m_buyGold"..key]:setEnabled(true)
            end
            -- 位置偏移
            local size2 = baseNode:getChildByTag(2):getContentSize()
            local size3 = baseNode:getChildByTag(3):getContentSize()
            local width = (size2.width + size3.width)*0.5
            baseNode:getChildByTag(2):setPositionX(size2.width - width)
            baseNode:getChildByTag(3):setPositionX(width - size3.width)
        end
        self.m_buyNode2:setVisible(true)
        self.m_buyNode1:setVisible(true)
        self.m_errorTipLbl:setVisible(false)
    end

    -- 第一个购买记录数据
    local arr = self.activityInfo.buyArr[1]
    if arr then
        self.m_noteLbl:setString(getLang("151945", arr.name, arr.point))
    else
        self.m_noteLbl:setString(getLang("105514"))
    end

    -- self.m_countLbl:setString("联盟购买了"..self.activityInfo.totalBuy)

    self:setNoteListView()
end

function activityView:setNoteListView()
    if self.m_noteListTableView then
        self.m_noteListTableView:reloadData()
    else
        local listViewSize = self.m_noteListView:getContentSize()

        local function createFunc(index)
            local item = noteListCell.new()
            return item:create({
                itemData = self.activityInfo.buyArr[index + 1],
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.activityInfo.buyArr[index + 1],
                })
        end

        local function _numFunc()
            return #self.activityInfo.buyArr
        end

        self.m_noteListTableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSize    = noteListCellSize,
        })
        self.m_noteListView:addChild(self.m_noteListTableView)
    end
end

function activityView:initRewardList()
    self.m_rewardScrollview = tolua.cast(self.m_rewardScrollview, "cc.ScrollView")
    local sprTbl = {"item674.png","item674.png","item675.png","item675.png","item676.png","item676.png"}
    for i = 1, 6 do
        self.m_rewardContainer:getChildByTag(i):setScale(0.8)
        local baseSprite = self.m_rewardContainer:getChildByTag(i):getChildByTag(3)
        local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprTbl[i])
        if (ret) then
            baseSprite:setSpriteFrame(CCLoadSprite:call("loadResource", sprTbl[i]))
        else
            baseSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
        end
    end
    self.m_rewardScrollview:setTouchEnabled(false)
    self.m_rewardScrollview:setVisible(false)
end

local function getRewardListStartX(index)
    return (2-index)*rewardListOffset
end

function activityView:setRewardList()
    local totalBuy = self.activityInfo.totalBuy
    self.curRewardIndex = nil
    for i = 1, 6 do
        local rewardInfo = self.activityInfo.rewardArr[i]
        local baseNode = self.m_rewardContainer:getChildByTag(i)
        if totalBuy >= rewardInfo.level then
            baseNode:getChildByTag(4):setColor(cc.c3b(0, 255, 0))
            baseNode:getChildByTag(4):setString(rewardInfo.level)
            if i == 6 then
                self.curRewardIndex = 6
            end
        else
            baseNode:getChildByTag(4):setColor(cc.c3b(255, 0, 0))
            baseNode:getChildByTag(4):setString(totalBuy)
            if self.curRewardIndex == nil then
                self.curRewardIndex = i
            end
        end
        baseNode:getChildByTag(5):setString("/"..rewardInfo.level)
    end

    if self.curRewardIndex == nil then
        self.curRewardIndex = 1
    end

    self.m_rewardContainer:getChildByTag(self.curRewardIndex):setScale(1.1)
    self.m_rewardScrollview:setVisible(true)
    self.m_rewardListMaxOffset = getRewardListStartX(1)
    self.m_rewardListMinOffset = getRewardListStartX(6)

    self.m_rewardScrollview:setContentSize(self.m_rewardContainer:getContentSize())

    self.m_rewardScrollview:setContentOffset(cc.p(getRewardListStartX(self.curRewardIndex), 0))
end

function activityView:setBoxOpacity(baseNode, opacity)
    for i = 1, 3 do
        baseNode:getChildByTag(i):setOpacity(opacity)
    end
end

function activityView:moveRewardList(pos)
    local offset = (pos.x - self.touchPos.x) * 0.8

    local newOffset = self.curOffset.x + offset
    if newOffset > self.m_rewardListMaxOffset then
        newOffset = self.m_rewardListMaxOffset
    end

    if newOffset < self.m_rewardListMinOffset then
        newOffset = self.m_rewardListMinOffset
    end
    self.m_rewardScrollview:setContentOffset(cc.p(newOffset, 0))
    local maxScale = 0
    for i = 1, 6 do
        local dis = math.abs(newOffset - getRewardListStartX(i))
        local scale = 1
        -- local opacity = 178
        if dis >= rewardListOffset then
            scale = 0.8
        else
            scale = 0.8 + (rewardListOffset - dis)/rewardListOffset * 0.3
        end

        if scale > maxScale then
            maxScale = scale
            self.curRewardIndex = i
        end

        self.m_rewardContainer:getChildByTag(i):setScale(scale)
        -- self.m_rewardContainer:getChildByTag(i):setOpacity(opacity)
    end

    local startX = getRewardListStartX(self.curRewardIndex)
    local curIndex = (0-newOffset)/200 + 2
    local flag = offset > 0 and 0 or 1
    self.nextRewardIndex = math.floor(curIndex + 0.5 * flag)
end

function activityView:moveEndRewardList(pos)
    local curIndex = self.nextRewardIndex or self.curRewardIndex
    local curOffset = self.m_rewardScrollview:getContentOffset()
    local endOffset = getRewardListStartX(curIndex)
    local offTime = 0.2
    self.m_rewardScrollview:setContentOffsetInDuration(cc.p(endOffset, 0), offTime)
    for i = 1, 6 do
        local endScale = 0.8
        if i == curIndex then
            endScale = 1.1
        end
        local sc = cc.ScaleTo:create(offTime, endScale)

        -- local ft = cc.FadeTo:create(offTime, opacity)
        -- local swp = cc.Spawn:create(sc,ft)
        self.m_rewardContainer:getChildByTag(i):runAction(sc)
    end
end

function activityView:showRewardPanel(data)
    local path = "game.activity.57133.57133RewardList"
    package.loaded[path] = nil
    local view = require(path):create(data)
    PopupViewController:call("addPopupView", view)
end













return activityView