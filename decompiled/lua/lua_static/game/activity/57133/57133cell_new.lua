local activityView = class("activityView", 
    function() 
        return PopupBaseView:create()
    end
)
activityView.__index = activityView


local rewardListOffset = 220
local rewardListStartX = 30

local function getRewardListStartX(index)
    return (2-index)*rewardListOffset
end

-------------------------------------------- noteListCell Start --------------------------------------------
local noteListCell = class("noteListCell", function()
    return CCTableViewCell:new()
end)
local noteListCellSize = CCSize(640, 70)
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

function activityView:create()
    -- body
    local view = activityView.new()
    Drequire("game.activity.57133.ActivityView_57133_new_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function activityView:initView()
    self.ui.m_titleTxt:setString(getLang("151974"))  -- 151974=联盟团购
    self.m_id = "57133"

    local act = ActivityController:call("getActObj", self.m_id)

    -- 活动图
    local sf = act:getAdFrame()
    if sf ~= nil then
        spr = cc.Sprite:createWithSpriteFrame(sf)
    else
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    end
    self.ui.m_headPicNode:addChild(spr)

    -- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_infoList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_infoList:addChild(scrollView)
    self.m_scrollView = scrollView

    -- self.ui.m_contentView:retain()
    self.ui.m_contentView:removeFromParentAndCleanup(false)
    scrollView:addChild(self.ui.m_contentView)
    self.ui.m_contentView:setPosition(cc.p(0, 0))
    scrollView:setVisible(false)
    self.ui.m_noteBaseListView:setVisible(false)
    self.m_contentSize = self.ui.m_contentView:getContentSize()
    scrollView:setContentSize(m_contentSize)

    for i = 1, 2 do
        self.ui["m_buyGold"..i]:setEnabled(false)
    end

    self.ui["m_buyNode"..1]:getChildByTag(2):setString(getLang("151943", 1))  -- 151943=买{0}份
    self.ui["m_buyNode"..2]:getChildByTag(2):setString(getLang("151943", 5))  -- 151943=买{0}份

    self.heroBuyList = {}
    local controllerPath = "game.activity."..tostring(57133).."."..tostring(57133).."controller"
    local ctr = Drequire(controllerPath).getInstance()
    self.activityController = ctr
    local rewardIdInfo = CCCommonUtilsForLua:getGroupByKey("alliance_groupbuys")
    self.rewardName = {}
    for key, reward in pairs(rewardIdInfo) do
        self.rewardName[reward.rewards] = reward.name
    end

    self:initRewardList()

    self.lineBgSize = self.ui.m_lineBg:getContentSize()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)

    return true
end

function activityView:onEnter()
    -- dump("activityView:onEnter ~~~~~~~~~~~~~~~~~~~~~~")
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
    -- dump("activityView:onExit ~~~~~~~~~~~~~~~~~~~~~~")
    unregisterScriptObserver(self, "activityGetInfo_57133")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.activityController:purge()
end

function activityView:onTouchBegan(x, y)
    -- dump("activityView:onTouchBegan ~~~~~~~~~~")
    self.touchType = nil
    self.isMoving = 0
    if self.contentShow and touchInside(self.ui.m_cellBg, x, y) then
        self.touchType = 1
        return true
    elseif touchInside(self.ui.m_reawrdListNode, x, y) then
        self.touchType = 2
        self.touchDrag = false
        self.nextRewardIndex = nil
        self.curOffset = self.ui.m_rewardScrollview:getContentOffset()
        self.touchPos = self.ui.m_reawrdListNode:convertToNodeSpace(cc.p(x,y))
        return true
    end
end

function activityView:onTouchMoved(x, y)
    -- dump("activityView:onTouchMoved ~~~~~~~~~~")
    if self.touchType == 2 then
        local pos = self.ui.m_reawrdListNode:convertToNodeSpace(cc.p(x,y))
        if not self.touchDrag and ccpSquareDistance(self.touchPos, pos) < 100 then
            -- 没有拖动
        else
            if not self.touchDrag then
                local offX = math.abs(pos.x - self.touchPos.x)
                local offY = math.abs(pos.y - self.touchPos.y)
                if offX > offY then
                    -- 横向移动
                    self.isMoving = 1
                    self.m_scrollView:setTouchEnabled(false)
                else
                    self.isMoving = 2
                    self.touchType = nil
                    return 
                end
            end
            self.touchDrag = true
            -- 移动
            self:moveRewardList(pos)
        end
    end
end

function activityView:onTouchEnded(x, y)
    -- dump("activityView:onTouchEnded ~~~~~~~~~~")
    if self.touchType == 1 and touchInside(self.ui.m_cellBg, x, y) then
        self:setContentShow(false)
    elseif self.touchType == 2 then
        if not self.touchDrag then
        else
            self:moveEndRewardList()
        end
        self.m_scrollView:setTouchEnabled(true)
    end

    self.touchType = nil
end

function activityView:update()
    if not self.hasInit then
        return
    end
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
        self.ui.m_timeLbl:setString(getLang("151985"))
    elseif curTime > self.activityInfo.sTime then
        self.curState = 1
        self.ui.m_timeLbl:setString(format_time(self.activityInfo.cTime - curTime)..getLang("151984"))
    end
end


function activityView:setContentShow(beShow)
    self.contentShow = beShow
    self.ui.m_noteBaseListView:setVisible(not beShow)
    self.m_scrollView:setVisible(beShow)
end

function activityView:onPayFinished()
    self.hasInit = false
    self.activityController:initBaseInfo()
end

function activityView:getDataBack()
    self.hasInit = true
    self.activityInfo = self.activityController:getActivityInfo()
    self:setActivitData()
    self:setRewardList()
    self:setContentShow(true)
    self:update(0)
end


function activityView:initRewardList()
    self.m_rewardScrollview = tolua.cast(self.ui.m_rewardScrollview, "cc.ScrollView")
    self.m_rewardContainer = self.ui.m_rewardContainer
    local sprTbl = {"item674.png","item674.png","item675.png","item675.png","item676.png","item676.png"}
    for i = 1, 6 do
        self.ui.m_rewardContainer:getChildByTag(i):setScale(0.8)
        local baseSprite = self.ui.m_rewardContainer:getChildByTag(i):getChildByTag(3)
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
    local text = getLang("151946")
    self.ui.m_ruleContent:setString(text)
    self.ui.m_buyTimeLbl:setString(getLang("9450194", self.activityInfo.userPoint, (self.activityInfo.buyMax - self.activityInfo.userPoint)))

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
        self.ui.m_buyNode2:setVisible(false)
        self.ui.m_buyNode1:setVisible(false)
    else
        local goldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
        for key, goldItem in ipairs(self.goldList) do
            local baseNode = self.ui["m_buyNode"..key]
            goldItem.item = goldExchangeList[goldItem.id]
            local label = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)
            baseNode:getChildByTag(3):setString(label)

            if self.activityInfo.userPoint + goldItem.num > self.activityInfo.buyMax then
                self.ui["m_buyGold"..key]:setEnabled(false)
            else
                self.ui["m_buyGold"..key]:setEnabled(true)
            end
            -- 位置偏移
            local size2 = baseNode:getChildByTag(2):getContentSize()
            local size3 = baseNode:getChildByTag(3):getContentSize()
            local width = (size2.width + size3.width)*0.5
            baseNode:getChildByTag(2):setPositionX(size2.width - width)
            baseNode:getChildByTag(3):setPositionX(width - size3.width)
        end
        self.ui.m_buyNode2:setVisible(true)
        self.ui.m_buyNode1:setVisible(true)
    end

    -- 第一个购买记录数据
    local arr = self.activityInfo.buyArr[1]
    if arr then
        self.ui.m_noteLbl:setString(getLang("151945", arr.name, arr.point))
    else
        self.ui.m_noteLbl:setString(getLang("105514"))
    end

    -- self.m_countLbl:setString("联盟购买了"..self.activityInfo.totalBuy)

    self:setNoteListView()
end

local itemCellSize = cc.size(640, 80)
local rightOffset = 70
local rightOffY = 90
function activityView:createRewardItemCell(itemData, nextItem)
    local baseNode = cc.Node:create()
    baseNode:setContentSize(cc.size(640, itemCellSize.height))
    local startX = 50
    local halfItemSizeWidth = 30
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    local halfHeight = itemCellSize.height*0.5
    itemkuang:setPosition(cc.p(startX + halfItemSizeWidth, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 70, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setPosition(cc.p(startX + halfItemSizeWidth, halfHeight))

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(255, 220, 160))
    nameLabel:setPosition(cc.p(startX + halfItemSizeWidth * 2 + 10, halfHeight))
    nameLabel:setAnchorPoint(cc.p(0, 0.5))
    baseNode:addChild(nameLabel)
    nameLabel:setDimensions(250, 0)

    local offNum = 0
    if nextItem then
        local addNum = nextItem.num - itemData.num
        local addNumLabel = cc.Label:createWithSystemFont("+"..tostring(addNum), "Helvetica", 22, cc.size(0.0,0))
        addNumLabel:setColor(cc.c3b(90, 237, 0))
        addNumLabel:setPosition(cc.p(itemCellSize.width - (rightOffY), halfHeight))
        baseNode:addChild(addNumLabel)

        local arrow = CCLoadSprite:call("createSprite", "VIP_lvjiantou.png")
        baseNode:addChild(arrow)
        arrow:setRotation(90)
        arrow:setPosition(cc.p(itemCellSize.width - (rightOffY+rightOffset), halfHeight))
        offNum = 2
    end

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(255, 220, 160))
    numLabel:setPosition(cc.p(itemCellSize.width - (rightOffY+rightOffset*offNum), halfHeight))
    baseNode:addChild(numLabel)

    local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 60, nameLabel, numLabel)

    return baseNode
end

function activityView:setRewardItemView()
    -- dump("self.curRewardIndex is: "..tostring(self.curRewardIndex))
    local data = self.activityInfo.rewardArr[self.curRewardIndex]
    if not data then
        return 
    end
    -- dump(data, " setRewardItemView data is: ")
    -- self:showRewardPanel({data})
    local itemList = {}
    
    for _, reward in pairs(data.reward) do
        local newTbl = {}
        newTbl.type = 0
        local rewardType = tonumber(reward.type)
        if rewardType == RewardTypeConfig.R_GOODS then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
        elseif rewardType == RewardTypeConfig.R_EQUIP then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
            newTbl.type = 1
        elseif rewardType == RewardTypeConfig.R_DRAGON_SKILL_ID then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
            newTbl.type = 2
        else
            newTbl.num = reward.value
            newTbl.itemId = reward.type
        end
        itemList[#itemList + 1] = newTbl
    end

    -- 下一档位数据修改
    local nextItemList = {}
    local data = self.activityInfo.rewardArr[self.curRewardIndex + 1] or {}
    for _, reward in pairs(data.reward or {}) do
        local newTbl = {}
        newTbl.type = 0
        local rewardType = tonumber(reward.type)
        if rewardType == RewardTypeConfig.R_GOODS then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
        elseif rewardType == RewardTypeConfig.R_EQUIP then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
            newTbl.type = 1
        elseif rewardType == RewardTypeConfig.R_DRAGON_SKILL_ID then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
            newTbl.type = 2
        else
            newTbl.num = reward.value
            newTbl.itemId = reward.type
        end
        nextItemList[newTbl.itemId] = newTbl
    end

    local baseNode = self.ui.m_itemBaseNode
    baseNode:removeAllChildren()

    local height = 0
    -- 创建标题数据
    local cell = cc.Node:create()
    height = height - 30
    cell:setPosition(cc.p(0, height))
    baseNode:addChild(cell)
    local halfHeight = 12
    local offNum = 0
    if not table_is_empty(nextItemList) then
        local numLabel = cc.Label:createWithSystemFont(getLang("9450196"), "Helvetica", 20, cc.size(0.0,0))
        numLabel:setColor(cc.c3b(90, 237, 0))
        numLabel:setPosition(cc.p(itemCellSize.width - (rightOffY), halfHeight))
        cell:addChild(numLabel)
        numLabel:setScaleX(0.95)
        offNum = 2
    end
    local numLabel = cc.Label:createWithSystemFont(getLang("9450195"), "Helvetica", 20, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(255, 220, 160))
    numLabel:setPosition(cc.p(itemCellSize.width - (rightOffY+rightOffset*offNum), halfHeight))
    cell:addChild(numLabel)
    numLabel:setScaleX(0.95)


    for _, item in pairs(itemList) do
        height = height - itemCellSize.height
        local nextItem = nextItemList[item.itemId]
        local cell = self:createRewardItemCell(item, nextItem)
        cell:setPosition(cc.p(0, height))
        baseNode:addChild(cell)
    end
    height = 0 - height
    self.ui.m_itemInfoList:setContentSize(self.ui.m_itemInfoList:getContentSize().width, height+25)
    local heightOffset = height + 80
    local newSize = cc.size(self.lineBgSize.width, self.lineBgSize.height + height)
    self.ui.m_lineBg:setContentSize(newSize)
    self.ui.m_lineBg:setPreferredSize(newSize)

    self.ui.m_contentView:setPositionY(heightOffset)
    self.m_scrollView:setContentSize(cc.size(self.m_contentSize.width, self.m_contentSize.height + heightOffset))

    local contentSize = self.m_scrollView:getContentSize()
    local viewSize = self.m_scrollView:getViewSize()
    if contentSize.height < viewSize.height then
        self.m_scrollView:setTouchEnabled(false)
    end
    self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
end

function activityView:setNoteListView()
    if self.m_noteListTableView then
        self.m_noteListTableView:reloadData()
    else
        local listViewSize = self.ui.m_noteListView:getContentSize()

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
        self.ui.m_noteListView:addChild(self.m_noteListTableView)
    end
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
        baseNode:getChildByTag(6):setColor(cc.c3b(0, 0, 0))
        baseNode:getChildByTag(6):setOpacity(100)
    end

    if self.curRewardIndex == nil then
        self.curRewardIndex = 1
    end

    self.m_rewardContainer:getChildByTag(self.curRewardIndex):setScale(1.1)
    self.m_rewardContainer:getChildByTag(self.curRewardIndex):getChildByTag(6):setOpacity(0)
    self.m_rewardScrollview:setVisible(true)
    self.m_rewardListMaxOffset = getRewardListStartX(1)
    self.m_rewardListMinOffset = getRewardListStartX(6)
    -- dump(" self.m_rewardListMaxOffset x: "..self.m_rewardListMaxOffset)
    -- dump(" self.m_rewardListMinOffset x: "..self.m_rewardListMinOffset)

    self.m_rewardScrollview:setContentSize(self.m_rewardContainer:getContentSize())
    self.m_rewardScrollview:setContentOffset(cc.p(getRewardListStartX(self.curRewardIndex), 0))


    self:setRewardItemView()
end


function activityView:setBoxOpacity(baseNode, opacity)
    -- for i = 1, 3 do
    --     baseNode:getChildByTag(i):setOpacity(opacity)
    -- end
    baseNode:getChildByTag(6):setOpacity(opacity)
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
        self:setBoxOpacity(self.m_rewardContainer:getChildByTag(i), (255) * (1.1 - scale))
    end

    local startX = getRewardListStartX(self.curRewardIndex)
    local curIndex = (0-newOffset)/200 + 2
    local flag = offset > 0 and 0 or 1
    self.nextRewardIndex = math.floor(curIndex + 0.5 * flag)
    if self.nextRewardIndex < 1 then
        self.nextRewardIndex = 1
    elseif self.nextRewardIndex > 6 then
        self.nextRewardIndex = 6
    end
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

        self:setBoxOpacity(self.m_rewardContainer:getChildByTag(i), (255) * (1.1 - endScale))
        self.m_rewardContainer:getChildByTag(i):runAction(sc)
    end
    self.curRewardIndex = curIndex
    self:setRewardItemView()
end

function activityView:onArrowBtnClick()
    self:setContentShow(true)
end

function activityView:onTipBtnClick()
    LuaController:call("showFAQ","45259")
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
            self.ui["m_buyGold"..i]:setEnabled(false)
        end
        LuaController:call("callPayment", goldItem.id)
    end
end

return activityView
 