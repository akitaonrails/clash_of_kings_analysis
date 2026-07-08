local CallFriendsPointReward = class("CallFriendsPointReward", function()
    return cc.Layer:create()
end)

local dollarId = nil
-------------------------------------------- CallFriendsPointCell Start --------------------------------------------
local CallFriendsPointCell = class("CallFriendsPointCell", function()
    return cc.Node:create()
end)

function CallFriendsPointCell:ctor(param)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/CallFriendsPointCell.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("ActivityBankView loadccb error")
        return false
    end
    -- self:setContentSize(CallFriendsPointCellSize)
    self:addChild(nodeccb)
    registerNodeEventHandler(self)
    self.m_info = param.info
    self:updateBtnState()
    self.m_curPointLbl:setString(tostring(param.info.score))

    local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(dollarId))
    local adSprSF = CCLoadSprite:call("getSF", epicStr)
    if adSprSF then
        self.m_dollarSpr:setSpriteFrame(adSprSF)
    end
    
    return self
end

function CallFriendsPointCell:updateBtnState()
    self.m_parNode:removeAllChildren()
    if self.m_info.hasReward then
        CCCommonUtilsForLua:setSpriteGray(self.m_dollarSpr, true)
        self.m_rewardBtn:setVisible(false)
    else
        self.m_rewardBtn:setVisible(true)
        if self.m_info.curPoint >= self.m_info.score then
        
            local par1 = ParticleController:call("createParticle", "Rose_3")
            self.m_parNode:addChild(par1)
            local par2 = ParticleController:call("createParticle", "VIPGlow_3")
            self.m_parNode:addChild(par2)
            self.m_parNode:setScale(0.6)
        end
    end
end

function CallFriendsPointCell:onClickRewardBtn()
    if self.m_rewardBtn:isVisible(true) then
        if self.m_info.curPoint < self.m_info.score then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("E100148"))
            return
        end
        self.m_info.ctr:getRebateScoreReward(tostring(self.m_info.index))
        self.m_info.hasReward = true
        self:updateBtnState()
    end
end

function CallFriendsPointCell:onEnter()
    registerScriptObserver(self, self.getRewardDetailBack, "MSG_GET_REWARD_DETAIL_BACK")
    self:setRewardValue()
end

function CallFriendsPointCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function CallFriendsPointCell:setRewardValue()
    if not self.m_info.rewardData then
        self.m_curValueLbl:setString("")
        return
    end
    for _, data in pairs(self.m_info.rewardData) do
        if data.type == "7" and data.value.id == tostring(dollarId) then
            self.m_curValueLbl:setString("X"..data.value.num)
        end
    end
end

function CallFriendsPointCell:getRewardDetailBack(ref)
    local rewardId = ""
    if ref then rewardId = ref:getCString() end
    if rewardId == self.m_info.rewardId then
        local rwd = GlobalData:call("getCachedRewardData", rewardId)
        local rwdData = arrayToLuaTable(rwd)
        self.m_info.rewardData = rwdData

        self:setRewardValue()
    end
end

-------------------------------------------- CallFriendsPointCell End --------------------------------------------

-------------------------ExchangeShowCell Start-------------------------
local ExchangeShowCell = class("ExchangeShowCell",
    function()
        return CCTableViewCell:new()
    end
)
ExchangeShowCell.__index = ExchangeShowCell
function ExchangeShowCell:create(param)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/VirtualExchangeShowCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("ActivityBankView loadccb error")
        return false
    end
    -- registerNodeEventHandler(self)
    self:setContentSize(param.viewSize)
    self:addChild(nodeccb)
    self.m_showBtnFunc = param.showBtnFunc
    self:refresh(param)
    return self
end

function ExchangeShowCell:refresh(param)
    self.m_info = param.info
    require("game.VirtualExchange.VirtualExchangeController").setImageShow(self.m_info, self.m_titleSpr)
    self.m_getGoldNumText:setString(self.m_info.gold)
    self:updateBtnState()
end

function ExchangeShowCell:onEnter()
    -- registerScriptObserver(self, self.getRewardDetailBack, "MSG_GET_REWARD_DETAIL_BACK")
    -- registerScriptObserver(self, self.updateBtnState, "VirtualExchangeLiBaoShowView:showLibaoResultView")
end

function ExchangeShowCell:updateBtnState()
    self.m_desLabel:setString(getLang("4250064", tostring(self.m_info.canBuyNum - self.m_info.hasBuyNum)))
    if self.m_info.hasBuyNum > 0 and self.m_info.hasBuyNum >= self.m_info.canBuyNum then
        CCCommonUtilsForLua:call("setButtonTitle", self.m_showBtn, getLang("169108"))
        self.m_showBtn:setEnabled(false)
    else
        CCCommonUtilsForLua:call("setButtonTitle", self.m_showBtn, getLang("115018"))
        self.m_showBtn:setEnabled(true)
    end
end

function ExchangeShowCell:onExit()
    -- unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function ExchangeShowCell:onClickInfoShow()
    if self.m_showBtnFunc then
        self.m_showBtnFunc(self)
    end
end
-------------------------ExchangeShowCell End-------------------------


function CallFriendsPointReward.create(viewSize, ctrl)
    -- dump(viewSize.height, "CallFriendsPointReward.create viewSize.height is: ")
    -- viewSize.height = viewSize.height - 284
    local view = CallFriendsPointReward.new()
    view.viewSize = viewSize
    Drequire("game.activity.CallFriends.CallFriendsPointReward_ui"):create(view, 0, viewSize)
    if view:initView(ctrl) then
        return view
    end
end

function CallFriendsPointReward:initView(ctrl)
    self.ui.m_pointTitle:setString(getLang("9700346"))
    self.ui.m_invitationLabel:setString(getLang("9700348"))
    
    self.ui.m_listName:setString(getLang("9700349"))
    self.ui.m_listRelation:setString(getLang("9700350"))
    self.ui.m_listLevel:setString(getLang("9700351"))
    self.ui.m_listServer:setString(getLang("9700352"))
    -- self.ui.m_listRebate:setString(getLang("9700353"))
    self.ui.m_listPoint:setString(getLang("9700354"))
    self.ui.m_shouldBuyLabel:setString(getLang("9700347"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_invitBtn, getLang("9700357"))

    local pageNode = cc.Node:create()
    self.ui.m_exchangePointNode:addChild(pageNode)
    self.m_pageNode = pageNode

    self.m_exchagneController = Drequire("game.VirtualExchange.VirtualExchangeController").new("rebate_score_exchange")

    self:updateListSize()
    self:updatePlayerPointList()
    self.ui.m_progress:setVisible(false)
    self.ui.m_buyTimeNode:setVisible(false)
    self.m_ctr = ctrl
    self:showInviteBtn()
    return true
end

function CallFriendsPointReward:onEnter( )
    registerScriptObserver(self, self.getDataBack, "callnewuser_rebate_score_ui")
    registerScriptObserver(self, self.updateBuyResult, "VirtualExchangeLiBaoShowView:showLibaoResultView")
    registerScriptObserver(self, self.showInviteBtn, "MSG_CallFriendsPopupUIData_ProcessDone")
    registerScriptObserver(self, self.updateDollarNum, "callnewuser_reward_process_box")

    self.m_ctr:reqRebateScoreUiData()
end

function CallFriendsPointReward:onExit()
    unregisterScriptObserver(self, "callnewuser_rebate_score_ui")
    unregisterScriptObserver(self, "VirtualExchangeLiBaoShowView:showLibaoResultView")
    unregisterScriptObserver(self, "MSG_CallFriendsPopupUIData_ProcessDone")
    unregisterScriptObserver(self, "callnewuser_reward_process_box")
end

function CallFriendsPointReward:getDataBack(dict)
    self.m_data = self.m_ctr:getScoreDataInfo()
    if self.m_data == nil then
        return
    end
    self.dollarId = self.m_data.dollarId
    dollarId = self.dollarId
    local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(dollarId))
    local adSprSF = CCLoadSprite:call("getSF", epicStr)
    if adSprSF then
        self.ui.m_dollarSpr:setSpriteFrame(adSprSF)
        self.ui.m_goldLabel:setPositionX(24)
    end

    self.m_friendList = self.m_data.friendArray

    self:updatePlayerPointList()
    self:updatePointCellList()
    self:updateExchangeView()
end

-- 适配
function CallFriendsPointReward:updateListSize()
    local listSize = self.ui.m_pointList:getViewSize()
    if listSize.height < 150 then
        -- tableView不足150，缩小大小，补足到150
        local upSize = self.ui.m_upNode:getContentSize()
        local offset = 150 - listSize.height
        local scale = upSize.height / (upSize.height + offset)
        -- dump(scale, "scale is: ")
        self.ui.m_upNode:setScale(scale)
        self.ui.m_pointList:setViewSize(cc.size(listSize.width, listSize.height + offset))
        self.ui.m_pointList:setPositionY(self.ui.m_pointList:getPositionY() - offset)
        local bgSize = self.ui.m_listBg:getContentSize()
        self.ui.m_listBg:setContentSize(cc.size(bgSize.width, bgSize.height + offset))
    end
end

-- 玩家积分列表显示
function CallFriendsPointReward:updatePlayerPointList()
    self.ui:setTableViewDataSource("m_pointList", self.m_friendList)
end

-- 当前积分处理
function CallFriendsPointReward:updatePointCellList()
    local length = self.ui.m_progress:getContentSize().width
    self.ui.m_pointBaseNode:removeAllChildren()

    local function getList(str, beNum)
        local tmp = string.split(str, "|")
        local tmpTbl = {}
        for _, value in pairs(tmp) do
            local list = string.split(value, ";")
            tmpTbl[#tmpTbl + 1] = beNum and tonumber(list[2]) or list[2]
        end
        table.sort(tmpTbl)
        return tmpTbl
    end

    local scoreList = getList(self.m_data.targetId2Score, true)
    local rewardList = getList(self.m_data.targetId2Reward)
    local curPoint = tonumber(self.m_data.sumRebateScore)

    local rewardBox = string.split(self.m_data.rewardBox, ";")
    local rewardTbl = {}
    for _, key in pairs(rewardBox) do
        if tonumber(key) then
            rewardTbl[tonumber(key)] = true
        end
    end
    local rewardIdList = {}
    local data = {}
    for i = 1, #scoreList do
        reward_id = rewardList[i]
        data[i] = {
            score = scoreList[i],
            rewardId = rewardList[i],
            curPoint = tonumber(self.m_data.sumRebateScore),
            index = i,
            hasReward = rewardTbl[i],
            ctr = self.m_ctr,
        }
        local rwd = GlobalData:call("getCachedRewardData", reward_id)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then 
            table.insert(rewardIdList, reward_id)
        else
            data[i].rewardData = rwdData
        end
    end
    if #rewardIdList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
    end

    local maxScore = data[#data].score

    for i = 1, #data do
        local cell = CallFriendsPointCell.new({info = data[i]})
        self.ui.m_pointBaseNode:addChild(cell)
        local posX = length * data[i].score / maxScore
        cell:setPositionX(posX)
    end

    self.ui.m_progressLabel:setString(curPoint.."/"..maxScore)
    if curPoint > 0 then
        self.ui.m_progress:setVisible(true)
        if curPoint > maxScore then
            curPoint = maxScore
        end
        self.ui.m_progress:setScale(curPoint/maxScore)
    else
        self.ui.m_progress:setVisible(false)
    end
end


-- 礼包展示逻辑处理
function CallFriendsPointReward:updateExchangeView()
    local tinfo = ToolController:call("getToolInfoForLua", self.dollarId) --“美元”
    if tinfo then
        self.ownGold = tinfo:call("getCNT")
    else
        self.ownGold = 0
    end
    self.ui.m_goldLabel:setString(self.ownGold)

    local tbl = self.m_exchagneController:getAllGiftAndCheckDown()
    self:showPageNode(#tbl)
    local tableSize = self.ui.m_VirtualExchangeNode:getContentSize()
    local exchangeIdMap = {}
    local exchagneIdsTbl = string.split(self.m_data.exchangeId2CountMap, "|")
    local tmp = {}
    for _, info in pairs(exchagneIdsTbl) do
        local tmp = string.split(info, ";")
        local id = tmp[1]
        if exchangeIdMap[id] == nil then
            exchangeIdMap[id] = 0
        end
        exchangeIdMap[id] = exchangeIdMap[id] + (tonumber(tmp[2]) or 1)
    end

    for _, info in pairs(tbl) do
        info.hasBuyNum = exchangeIdMap[info.id] or 0
        info.canBuyNum = tonumber(info.buy_num) or 1
        info.canBuy = info.canBuyNum > info.hasBuyNum
    end
    
    table.sort(tbl, function (a, b)
            if a.canBuy and not b.canBuy then
                return true
            elseif not a.canBuy and b.canBuy then
                return false
            else
                return tonumber(a.id) < tonumber(b.id)
            end

        end)
    self.m_exchangeTbl = tbl
    -- dump(tbl, "CallFriendsPointReward:updateExchangeView tbl is: ")
    if self.m_tableViewList == nil then
        local function createFunc(index)
            return ExchangeShowCell.new():create({
                    info = self.m_exchangeTbl[index + 1],
                    viewSize = tableSize,
                    showBtnFunc = function(cell)
                        self:showLibaoView(cell)
                    end
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                    info = self.m_exchangeTbl[index + 1],
                    viewSize = tableSize,
                })
        end

        local function cellMoveEvent(cell, index)
            self.curMoveIndex = index
            self.currentCell = cell
            self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())
            local dailog = "9700450"
            local infoTbl = self.m_exchangeTbl[index + 1]
            if infoTbl.reset_type ~= "1" then
                dailog = "9700449"
            end
            self.ui.m_buyTimeNode:setVisible(true)
            for i = 0, 4 do
                self.ui["m_buyTimeLbl"..i]:setString(getLang(dailog))
            end
        end

        local function cellTouchedEvent(cell, index)
            self:showLibaoView(cell)
        end
        self.m_tableViewList = require("game.utility.TableViewCircle").new({
            size = tableSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
            cellNum     = #self.m_exchangeTbl,
            cellSize    = tableSize,
        })
        self.ui.m_VirtualExchangeNode:removeAllChildren()
        self.ui.m_VirtualExchangeNode:addChild(self.m_tableViewList)
    else
        self.m_tableViewList:reloadData()
        self.m_tableViewList:tableCellShow(self.curMoveIndex or 1)
    end
end

function CallFriendsPointReward:showPageNode(num)
    local offsetX = 30
    local startX = 0 - (num-1)*0.5*offsetX
    self.m_pageNode:removeAllChildren()
    for i = 1, num do
        local spr = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
        self.m_pageNode:addChild(spr)
        spr:setPositionX(startX + offsetX*(i-1))
        spr:setTag(i)
    end
    local spr = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
    self.m_pageNode:addChild(spr)
    self.m_pageflag = spr
end

function CallFriendsPointReward:showLibaoView(cell)
    if not self:isVisible(true) then
        return
    end
    local info = cell.m_info
    if info.hasBuyNum >= info.canBuyNum then
        return
    end
    local tinfo = ToolController:call("getToolInfoForLua", self.dollarId) --“美元”
    if tinfo then
        self.ownGold = tinfo:call("getCNT")
    else
        self.ownGold = 0
    end
    local isBuy = 0
    if self.ownGold >= tonumber(cell.m_info.price) then
        isBuy = 1
    end
    local function buyReward(id)
        self.m_ctr:buyReward(id)
    end
    local view = Drequire("game.VirtualExchange.VirtualExchangeLiBaoShowView"):create(
        cell.m_info, 
        {isBuy = isBuy, buyRewardFunc = buyReward, tipDialog = "9700341", dollarId = self.dollarId}
        )
    PopupViewController:addPopupView(view)
end

function CallFriendsPointReward:updateDollarNum()
    if self.dollarId == nil or self.dollarId == "" then
        return
    end
    local tinfo = ToolController:call("getToolInfoForLua", self.dollarId) --“美元”
    if tinfo then
        self.ownGold = tinfo:call("getCNT")
        self.ui.m_goldLabel:setString(self.ownGold)
    end
end

-- 购买礼包后的数据刷新
function CallFriendsPointReward:updateBuyResult(ref)
    local tbl = dictToLuaTable(ref)
    if tbl.dollarCount then
        self.ui.m_goldLabel:setString(tbl.dollarCount)
        local tinfo = ToolController:call("getToolInfoForLua", self.dollarId) --“美元”
        if tinfo then
            tinfo:call("setCNT", tonumber(tbl.dollarCount))
        end
        self.ownGold = tonumber(tbl.dollarCount)
    end

    for _, info in pairs(self.m_exchangeTbl) do
        if info.id == tbl.infoDic.targetExchangeId then
            info.hasBuyNum = info.hasBuyNum + 1
            break
        end
    end
    if self.currentCell
        and self.currentCell.m_info 
        and self.currentCell.m_info.id == tbl.infoDic.targetExchangeId
        then
        self.currentCell:updateBtnState()
    end
end

-- 展示邀请按钮逻辑
function CallFriendsPointReward:showInviteBtn()
    if self.m_ctr.mainUiData then
        if tonumber(self.m_ctr.mainUiData.inviteNum) < tonumber(self.m_ctr.mainUiData.inviteNumMax) then
            self.ui.m_invitBaseNode:setVisible(true)
        else
            self.ui.m_invitBaseNode:setVisible(false)
            local height = self.ui.m_invitBaseNode:getContentSize().height
            local tmpSize = self.ui.m_listBg:getContentSize()
            self.ui.m_listBg:setContentSize(cc.size(tmpSize.width, tmpSize.height + height))
            local tmpSize = self.ui.m_pointList:getViewSize()
            self.ui.m_pointList:setViewSize(cc.size(tmpSize.width, tmpSize.height + height))
            self.ui.m_pointList:setPositionY(self.ui.m_pointList:getPositionY() - height)
        end
    end
end

function CallFriendsPointReward:onClickInvitBtn()
    local activityId = self.m_ctr.activityId or ""
    local shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para1")
    local shareCtr = require("game.FestivalActivities.FestivalActivitiesShareController").getInstance()
    shareCtr:setActityAndShardId(activityId,shareId)
    shareCtr:showShareView()
end

-- 说明
function CallFriendsPointReward:onClickDesc()
    local text = getLang("9700428")
    local function getText(text, dailog, key)
        local goldList = CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "32230300", key)
        local tmpList = string.split(goldList, "|")
        for _, info in pairs(tmpList) do
            local tmp = string.split(info, ";")
            if tmp[1] ~= "" then
                local price = LuaController:call("getDollarString", "", tmp[1])
                text = text.."\n"..getLang(dailog, price, tmp[2])
            end
        end
        return text
    end
    text = getText(text, "9700429", "k2")
    text = getText(text, "9700430", "k3")
    -- dump(text, "onClickDesc text is: ")

    local view = Drequire("commonView.commonTipsView"):create({
            text = text,
        })
    PopupViewController:call("addPopupView", view)
end



return CallFriendsPointReward