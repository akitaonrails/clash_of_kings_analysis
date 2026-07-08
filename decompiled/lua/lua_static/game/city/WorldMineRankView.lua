--@author: mm
--@date: 2017-01-17

--pre dec
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local WorldResourceType = WorldResourceType
-- local tonumber = tonumber
-- local pairs = pairs
-- local ipairs = ipairs
-- local table = table
-- local tostring = tostring
-- local PopupViewController = PopupViewController
local RewardType = RewardTypeConfig
-- local RewardController = RewardController
-- local string = string

local WorldMineScoreCell = Drequire("game.city.WorldMineScoreCell")
local WorldMineRewardCell = Drequire("game.city.WorldMineRewardCell")

local WorldMineRankPointView = Drequire("game.city.WorldMineRankPointView")
--const
local SCORE_RANK = 1
local REWARD_RANK = 2
local SELF_REWARD_RANK = 3
local WORLD_MINE_REWARD_SWITCH = "world.mine.reward.switch"
local WORLD_MINE_SCORE_RANK = "neutral.rank"
local NOTICE_WORLD_MINE_SCORE_RANK = "NOTICE_WORLD_MINE_SCORE_RANK"
local WORLD_MINE_REWARD_RANK = "neutral.award.show"
local NOTICE_WORLD_MINE_REWARD_RANK = "NOTICE_WORLD_MINE_REWARD_RANK"
local WORLD_MINE_SELF_REWARD_RANK = "neutral.score.reward.show"
local NOTICE_WORLD_MINE_SELF_REWARD_RANK = "NOTICE_WORLD_MINE_SELF_REWARD_RANK"
local NOTICE_WORLD_MINE_GET_REWARD = "NOTICE_WORLD_MINE_GET_REWARD"
local NOTICE_JUMP_TO_REWARD_TABLE = "NOTICE_JUMP_TO_REWARD_TABLE"

local viewSizeWidth = 640
local viewSizeHeight = 560
local viewSizeHeightShot = 440
local viewSizeDeltaHeight = 120
--class
local WorldMineRankView = class("WorldMineRankView",
    function()
        return PopupBaseView:create()
    end
)

--fields
WorldMineRankView.m_data = nil --arrayTable，展示出的tableview数据
WorldMineRankView.m_type = -1 --1=积分榜，2=奖励榜
WorldMineRankView.m_cellCount = 0 --每次刷新计算，省去遍历
WorldMineRankView.m_scoreData = nil --积分榜的全部数据。
WorldMineRankView.m_rewardData = nil --奖励榜的全部数据，用于截取部分并切换。
WorldMineRankView.m_rewardState = nil --奖励榜的全部数据的展开情况，false=关闭，true=展开（默认）
-- WorldMineRankView.m_dataCount = 0
-- WorldMineRankView.m_titleLabel = nil
-- WorldMineRankView.m_desLabel = nil
-- WorldMineRankView.m_beganPoint = cc.p(0, 0)
WorldMineRankView.m_scoreTabView = nil --tableview
WorldMineRankView.m_rewardTabView = nil --tableview
WorldMineRankView.m_myScore = -1 --int 我的分数

--functions
function WorldMineRankView:create() --view|void
    local view = WorldMineRankView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function WorldMineRankView:initView()
    if self:init(true) == false then
        Dprint("WorldMineRankView init error")
        return false
    end

    self:setIsHDPanel(true)
    local m_bIsPad = CCCommonUtils:isIosAndroidPad()
    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineRankView_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineRankView loadccb error")
        return false
    else
        Dprint("WorldMineRankView loadccb done")
    end

    if m_bIsPad then
        nodeccb:setScale(2.4 )
    end
    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    --顶部偏移
    -- local offH = 70
    -- self.m_topNode:setPositionY(self.m_topNode:getPositionY()-offH)
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    local shiftHeight = self:getExtendHeight()
    nodeccb:setPositionY(shiftHeight * 0.5)
    Dprint("WorldMineRankView:initView shiftHeight=", shiftHeight)
    --背景平铺
    CCCommonUtils:call("makeBatchBG", self.m_bgNode, winSize, cc.p(0.5, 1), 1)
    --按钮文本
    CCCommonUtils:setButtonTitle(self.m_btnScore, _lang("165218"))
    CCCommonUtils:setButtonTitle(self.m_btnReward, _lang("165219"))
    CCCommonUtils:setButtonTitle(self.m_btnSelfReward, _lang("165293"))
    --积分文本
    self.m_descLabel:setString(_lang("165221")) --我的积分
    self.m_myScore = ActivityController:call("getInstance"):getProperty("m_neutralScore")
    self.m_scoreLabel:setString(self.m_myScore)

    --积分列表
    --表头
    self.m_textTitle1:setString(_lang("165222")) --名字
    self.m_textTitle2:setString(_lang("165223")) --积分
    
    --容器
    local slSize = self.m_scoreList:getContentSize()
    local slHeight = slSize.height + shiftHeight
    self.m_scoreTabView = cc.TableView:create(cc.size(slSize.width, slHeight))
    self.m_scoreTabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scoreTabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_scoreList:addChild(self.m_scoreTabView)
    self.m_scoreTabView:setPositionY(self.m_scoreTabView:getPositionY() - shiftHeight)

    registerTableViewHandler(self, self.m_scoreTabView)

    --奖励列表
    local rlSize = self.m_rewardList:getContentSize()
    local rlHeight = rlSize.height + shiftHeight
    --列表高适配
    viewSizeHeight = rlHeight
    self.m_rewardTabView = cc.TableView:create(cc.size(rlSize.width, rlHeight))
    self.m_rewardTabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_rewardTabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_rewardList:addChild(self.m_rewardTabView)
    self.m_rewardTabView:setPositionY(self.m_rewardTabView:getPositionY() - shiftHeight)

    registerTableViewHandler(self, self.m_rewardTabView)

    --node事件
    registerNodeEventHandler(self)

    --REWARD榜展开关闭事件。
    registerScriptObserver(self, self.changePage, WORLD_MINE_REWARD_SWITCH)

    -- 样板数据，like使用，保留。
    -- self.m_scoreData = {}
    -- for i = 1, 12, 1 do
    --     local dd = {
    --         ["name"] = "Nicholas Zhao" .. i,
    --         ["score"] = (13 - i) * 12345678,
    --     }
    --     table.insert(self.m_scoreData, dd)
    -- end

    -- self.m_rewardData = {}
    -- self.m_rewardState = {}
    -- for i = 1, 50, 1 do
    --     local idx = math.floor( (i - 1) / 10) + 1
    --     local array = self.m_rewardData[idx]
    --     if array == nil then
    --         array = {}
    --         self.m_rewardData[idx] = array
    --         self.m_rewardState[idx] = true
    --     end

    --     local dd = nil
    --     if i % 10 == 1 then --title
    --         dd = {
    --             ["title"] = "Title Here " .. i,
    --             -- ["key"] = "KEY",
    --         }
    --     elseif i % 10 == 2 then --subtitle
    --         dd = {
    --             ["subtitle"] = "Hello Subtitle " .. i,
    --         }
    --     else --item
    --         if i % 2 == 0 then
    --             dd = {
    --                 ["type"] = 7, --goods
    --                 ["value"] = {
    --                     ["id"] = 211150,
    --                     ["num"] = i,
    --                 }
    --             }
    --         else
    --             dd = {
    --                 ["type"] = 14, --equip
    --                 ["value"] = {
    --                     ["id"] = 10000104,
    --                     ["num"] = i,
    --                 }
    --             }
    --         end
    --     end
    --     table.insert(array, dd)
    -- end
end

function WorldMineRankView:onEnter()
    registerScriptObserver(self, self.refreshScoreRank , NOTICE_WORLD_MINE_SCORE_RANK)
    registerScriptObserver(self, self.refreshRewardRank , NOTICE_WORLD_MINE_REWARD_RANK)
    registerScriptObserver(self, self.refreshSelfRewardRank , NOTICE_WORLD_MINE_SELF_REWARD_RANK)
    registerScriptObserver(self, self.refreshGetScoreRank , NOTICE_WORLD_MINE_GET_REWARD)
    registerScriptObserver(self, self.jumpToRewardTable , NOTICE_JUMP_TO_REWARD_TABLE)

    -- self:setTouchEnabled(true)
    --默认打开个人积分界面
    self:sendSelfRewardRankCommand()
end

function WorldMineRankView:onExit()
    unregisterScriptObserver(self, NOTICE_WORLD_MINE_SCORE_RANK)
    unregisterScriptObserver(self, NOTICE_WORLD_MINE_REWARD_RANK)
    unregisterScriptObserver(self, NOTICE_WORLD_MINE_SELF_REWARD_RANK)
    unregisterScriptObserver(self, NOTICE_WORLD_MINE_GET_REWARD)
    unregisterScriptObserver(self, NOTICE_JUMP_TO_REWARD_TABLE)
    -- self:setTouchEnabled(false)
end

function WorldMineRankView:sendScoreRankCommand()
    local WorldMineScoreRankCommand = Drequire("game.command.WorldMineScoreRankCommand")
    local cmd = WorldMineScoreRankCommand:create(WORLD_MINE_SCORE_RANK, NOTICE_WORLD_MINE_SCORE_RANK)
    cmd:send()
end

function WorldMineRankView:sendRewardRankCommand()
    local WorldMineRewardRankCommand = Drequire("game.command.WorldMineRewardRankCommand")
    local cmd = WorldMineRewardRankCommand:create(WORLD_MINE_REWARD_RANK, NOTICE_WORLD_MINE_REWARD_RANK)
    cmd:send()
end
function WorldMineRankView:sendSelfRewardRankCommand()
    local WorldMineSelfRewardRankCommand = Drequire("game.command.WorldMineSelfRewardRankCommand")
    local cmd = WorldMineSelfRewardRankCommand:create(WORLD_MINE_SELF_REWARD_RANK, NOTICE_WORLD_MINE_SELF_REWARD_RANK)
    cmd:send()
end

function WorldMineRankView:refreshScoreRank(dict)
    local dictT = dictToLuaTable(dict)

    self.m_scoreData = {}
    self.m_myScore = tonumber(dictT["myScore"])
    self.m_scoreLabel:setString(tostring(self.m_myScore))
    local arrayT = dictT["serverRanking"]
    if arrayT ~= nil then
        for i = 1, #arrayT, 1 do
            self.m_scoreData[i] = {
                ["name"] = arrayT[i].name .. "#" .. arrayT[i].serverId,
                ["score"] = arrayT[i].score,
            }
        end
    end

    self:switchRank(SCORE_RANK)
end

function WorldMineRankView:refreshRewardRank(dict)
    local dictT = dictToLuaTable(dict)
    local arrayT = dictT["xmlContent"]
    local rewardT = dictT["reward"]

    --解析data
    local data = {}
    for k, v in pairs(arrayT) do
        local score = string.trim(v["score"]) --0;5000分段
        local scoreList = data[score]
        if scoreList == nil then
            scoreList = {}
            data[score] = scoreList
        end

        local min = string.trim(v["min"])
        local max = string.trim(v["max"])
        local mmKey = nil
        if min == max then
            mmKey = tostring(min) --第1名
        else
            mmKey = min .. "-" .. max --第10-19名
        end

        local rewardId = string.trim(v["reward"])
        local rewardPack = nil
        for i = 1, #rewardT, 1 do
            if rewardT[i]["rewardId"] == rewardId then
                rewardPack = rewardT[i]["rewardContent"] --
            end
        end
        local rankEle = {
            ["rankSub"] = mmKey,
            ["rankReward"] = rewardPack,
            ["rankOrd"] = tonumber(min),
        }
        table.insert(scoreList, rankEle)
    end

    --先排序内部scoreList，获得data2。
    local data2 = {}
    for k, v in pairs(data) do
        local rankTable = {}
        for index, rankEle in pairs(v) do
            table.insert(rankTable, rankEle)
        end
        local function comp(v1, v2)
            return v1["rankOrd"] < v2["rankOrd"]
        end
        table.sort(rankTable, comp)

        data2[k] = {}
        data2[k]["rankArray"] = rankTable
    end

    --再排序data2，获得最终数据dataFin。
    local dataFin = {}
    for k, v in pairs(data2) do
        local hello = string.split(k, ";")
        v["ordinal"] = tonumber(hello[2])
        v["rankRange"] = hello[1] .. "-" .. hello[2] --0;5000分段
        table.insert(dataFin, v)
    end
    local function comp(v1, v2)
        return v1["ordinal"] < v2["ordinal"]
    end
    table.sort(dataFin, comp)

    --最终真实赋值
    self.m_rewardData = {}
    self.m_rewardState = {}
    for i = 1, #dataFin, 1 do
        self.m_rewardState[i] = 1 == i and true or false
        --标题：0-50000分
        local rd = {}
        table.insert(rd, { ["title"] = dataFin[i]["rankRange"] })
        --队列
        local rankArray = dataFin[i]["rankArray"]
        for j = 1, #rankArray, 1 do
            --副标题：第X名
            table.insert(rd, {["subtitle"] = rankArray[j]["rankSub"]})
            local rankReward = rankArray[j]["rankReward"]
            for m = 1, #rankReward, 1 do
                --奖励：具体物品
                table.insert(rd, rankReward[m])
            end
        end
        self.m_rewardData[i] = rd
    end

    self:switchRank(REWARD_RANK)
end
function WorldMineRankView:refreshGetScoreRank( dict )
    local dictT = dictToLuaTable(dict)
    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(dictT.reward), true)
    dump(dictT , "cjy refreshGetScoreRank")
    if self.m_isGetTbl then
        for k,v in pairs(self.m_isGetTbl) do
            if v.buttonIndex and tonumber(v.buttonIndex) == tonumber(dictT.index) then
                v.isGet = "1"
                break
            end
        end
    end
    self:changePage(CCInteger:create(-1))
end

function WorldMineRankView:refreshSelfRewardRank(dict)
    local dictT = dictToLuaTable(dict)
    local arrayT = dictT["reward_score_list"]
    local rewardT = dictT["reward_list"]
    local isGetT = dictT["reward_bool_list"]

    self.m_isGetTbl = {}
    local dataFin = {}
    for k,v in pairs(arrayT) do
        local subTable = {}
        subTable.subtitle = v
        table.insert( dataFin, subTable )
        for a,b in pairs(rewardT[k]) do
            table.insert( dataFin, b )
        end
        local subButton = {}
        subButton.buttonIndex = k - 1
        subButton.buttonReward = tonumber(v)
        subButton.buttonRewardMin = 0
        if k - 1 > 0 then
            subButton.buttonRewardMin = arrayT[k - 1]
        end
        subButton.isGet = isGetT[k]
        subButton.myScore = self.m_myScore
        table.insert(self.m_isGetTbl , subButton)
    end
    self.m_rewardData = {}
    table.insert(self.m_rewardData , dataFin)

    self.m_rewardState = {}
    for i=1,#self.m_rewardData do
        self.m_rewardState[i] = 1 == i and true or false
    end

    self:switchRank(SELF_REWARD_RANK)
end

function WorldMineRankView:switchRank(type) --void|int
    if (type ~= SCORE_RANK and type ~= REWARD_RANK and type ~= SELF_REWARD_RANK) then --必须是合法的切换。
        return
    end

    if (self.m_type == type) then --同页不刷新
        return
    end

    local titleText = type == SCORE_RANK and _lang("165216") or _lang("165217") --积分排行/积分奖励
    if type == SELF_REWARD_RANK then 
        titleText = getLang("165293")
    end
    self:setTitleName(titleText)
    -- self.m_titleText:setString(titleText)

    self.m_type = type
    if (self.m_type == SCORE_RANK) then --积分
        self.m_btnScore:setEnabled(false)
        self.m_btnReward:setEnabled(true)
        self.m_btnSelfReward:setEnabled(true)

        self.m_scoreNode:setVisible(true)
        self.m_rewardNode:setVisible(false)

        self.m_data = self.m_scoreData
        self.m_cellCount = table.nums(self.m_data)

        self.m_scoreTabView:reloadData()
        self.node_point:setVisible(false)
    elseif (self.m_type == REWARD_RANK) then --奖励
        self.m_rewardTabView:setViewSize(cc.size(viewSizeWidth , viewSizeHeight))
        self.m_btnScore:setEnabled(true)
        self.m_btnReward:setEnabled(false)
        self.m_btnSelfReward:setEnabled(true)

        self.m_scoreNode:setVisible(false)
        self.m_rewardNode:setVisible(true)

        self:changePage(CCInteger:create(-1))
        self.node_point:setVisible(false)
    elseif (self.m_type == SELF_REWARD_RANK) then --个人奖励
        self.m_rewardTabView:setViewSize(cc.size(viewSizeWidth , viewSizeHeight - viewSizeDeltaHeight))
        self.m_btnScore:setEnabled(true)
        self.m_btnReward:setEnabled(true)
        self.m_btnSelfReward:setEnabled(false)

        self.m_scoreNode:setVisible(false)
        self.m_rewardNode:setVisible(true)

        self:changePage(CCInteger:create(-1))
        self.node_point:setVisible(true)
    end
end

function WorldMineRankView:changePage(obj) --void|ccinteger
    local integer = tolua.cast(obj, "CCInteger")
    local idx = integer:getValue()
    Dprint("WorldMineRankView:changePage idx=", idx)
    if self.m_rewardState == nil then 
        return 
    end
    
    if idx < 0 then --保持进场状态
        --
    else --修改当前状态
        self.m_rewardState[idx] = not self.m_rewardState[idx]
    end
    self.m_data = {}
    local temp = 1
    for i = 1, #self.m_rewardData, 1 do
        for j = 1, #self.m_rewardData[i], 1 do
            if self.m_rewardData[i][j]["title"] ~= nil then --如果是标题，一直都需要，并赋予其本地状态。
                self.m_data[temp] = self.m_rewardData[i][j]
                self.m_data[temp]["type"] = self.m_rewardState[i]
                Dprint("WorldMineRankView:changePage rewardData i/j/type/key", i, j, self.m_rewardState[i], i)
                self.m_data[temp]["key"] = i
                temp = temp + 1
            elseif self.m_rewardState[i] == true then --如果是打开状态，则需要所有子项的数据。
                self.m_data[temp] = self.m_rewardData[i][j]
                temp = temp + 1
            end
        end
    end

    -- 矿脉优化，只改个人积分奖励
    self:getSelfRewardRankData()

    self.m_cellCount = table.nums(self.m_data)
    self.m_rewardTabView:reloadData()
    self.selfRankOffset = self.m_rewardTabView:getContentOffset()
    if self.m_type == SELF_REWARD_RANK then
        local view = WorldMineRankPointView:create(self.m_isGetTbl)
        self.node_point:addChild(view)
    end
end

-- 矿脉优化
function WorldMineRankView:getSelfRewardRankData()
    if self.m_type == SELF_REWARD_RANK then
        local rewardData = {}
        local subTileIndex = 0
        local oneArrData = {type = "rewArr", data = {}} -- 矿脉优化，奖励数组
        for i = 1, #self.m_data do
            if self.m_data[i]["subtitle"] ~= nil then -- 标题
                table.insert( rewardData, #rewardData + 1, self.m_data[i] )
                subTileIndex = i
            else -- 奖励
                if (i-subTileIndex) % 5 == 0 then
                    table.insert( oneArrData.data, #oneArrData.data+1, self.m_data[i])
                    table.insert( rewardData, #rewardData + 1, oneArrData )
                    oneArrData = {type = "rewArr", data = {}}
                else
                    table.insert( oneArrData.data, #oneArrData.data+1, self.m_data[i])
                    if i == #self.m_data or (i < #self.m_data and self.m_data[i+1]["subtitle"] ~= nil) then
                        table.insert( rewardData, #rewardData + 1, oneArrData )
                        oneArrData = {type = "rewArr", data = {}}
                    end
                end
            end
        end
        self.m_data = rewardData
    end
end

function WorldMineRankView:jumpToRewardTable(dict)
    if self.m_type == SELF_REWARD_RANK then
        local tbl = dictToLuaTable(dict)
        local idx = tbl.idx
        local subtitleIndex = 0
        for i = 1, #self.m_data do
            if self.m_data[i]["subtitle"] ~=nil then
                subtitleIndex = subtitleIndex + 1
                if subtitleIndex == idx + 1 then
                    self.m_rewardTabView:setContentOffset(cc.p(self.selfRankOffset.x, self.selfRankOffset.y + 80 * (i - 1)))
                end
            end
        end
    end
end

function WorldMineRankView:cellSizeForTable(table)
    if (self.m_type == SCORE_RANK) then
        return 620, 80
    elseif (self.m_type == REWARD_RANK) then
        return 620, 60
    else
        Dprint("WorldMineRankView:cellSizeForTable wrong type! value=", self.m_type)
        return 620, 80
    end
end

function WorldMineRankView:tableCellAtIndex(table, idx) -- cell|
    Dprint("WorldMineRankView:tableCellAtIndex idx=", idx)
    if (idx >= self.m_cellCount) then
        return nil
    end

    local info = nil
    
    if self.m_type == SCORE_RANK then
        local cell = table:dequeueCell() --WorldMineScoreCell
        if (idx < self.m_cellCount) then
            info = self.m_data[idx + 1]
            if(cell) then
                cell:refreshView(info, idx, 0)
            else
                cell = WorldMineScoreCell:create(info, idx, 0, self.m_scoreList)
            end
        end
        return cell
    elseif self.m_type == REWARD_RANK or self.m_type == SELF_REWARD_RANK then
        local cell = table:dequeueCell() --WorldMineRewardCell
        if (idx < self.m_cellCount) then
            if cell == nil then
                cell = WorldMineRewardCell:create()
            end
            info = self.m_data[idx + 1]

            if info["title"] ~= nil then
                local title = tostring(info["title"])
                local key =  info["key"]
                local type = info["type"]
                cell:setTitleData(title, type, key)
            elseif info["subtitle"] ~= nil then
                local title = tostring(info["subtitle"])
                local dialogId = "165225"
                if self.m_type == SELF_REWARD_RANK then
                    dialogId = "165318"
                end
                cell:setSubTitleData(title , dialogId)
            elseif info["buttonIndex"] ~= nil and info["buttonReward"] ~= nil then
                local isEnough = false
                if tonumber(info["buttonReward"]) <= self.m_myScore then
                    isEnough = true
                end 
                cell:setButtonCell(info["buttonIndex"] ,info["isGet"] , isEnough)
            else
                if self.m_type == SELF_REWARD_RANK then
                    if info["type"] == "rewArr" then
                        cell:setItemDataNew(info.data)
                    end
                else 
                    local type = tonumber(info["type"])
                    if type == RewardType.R_GOODS or type == RewardType.R_EQUIP then
                        local valueDict= info["value"]

                        local itemId = tonumber(valueDict["id"])
                        local rewardAdd = tonumber(valueDict["num"])
                        local nameStr = RewardController:call("getInstance"):call("getNameByType", type, itemId)
                        cell:setItemData(itemId, nameStr, rewardAdd, type)
                    else
                        local rewardAdd = tonumber(info["value"])
                        local nameStr = RewardController:call("getInstance"):call("getNameByType", type, 0)
                        cell:setItemData(0, nameStr, rewardAdd, type)
                    end
                end
            end
        end
        return cell
    else
        Dprint("WorldMineRankView:tableCellAtIndex wrong type! value=", self.m_type)
        return nil
    end
end

function WorldMineRankView:numberOfCellsInTableView(table)
    return self.m_cellCount
end

function WorldMineRankView:onClickScore(pSender, pCCControlEvent)
    self:sendScoreRankCommand()
    -- self:switchRank(SCORE_RANK)
end

function WorldMineRankView:onClickReward(pSender, pCCControlEvent)
    self:sendRewardRankCommand()
    -- self:switchRank(REWARD_RANK)
end

function WorldMineRankView:onClickSelfReward( pSender, pCCControlEvent )
    self:sendSelfRewardRankCommand()
end
function WorldMineRankView:onClickGetMore(pSender, pCCControlEvent)
    Dprint("WorldMineRankView:onClickGetMore")

    -- local WorldMineHowView = Drequire("game.city.WorldMineHowView")
    -- local view = WorldMineHowView:create()
    -- PopupViewController:addPopupView(view)

    local params = {}
    params.title = getLang("165226")
    params.info = getLang("165227")
    params.info = params.info .. "\n"
    params.info = params.info .. getLang("165228")
    params.info = params.info .. "\n"
    params.info = params.info .. getLang("165229")
    
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end


return WorldMineRankView



