local GoldBasinController = class("GoldBasinController")
--[[
]]

--[[
通信协议：
打开界面
treasurebowl.data>{}
startTime 活动开启时间
endTime 活动结束时间
process 进度条进度值
processBoxStr 宝箱开启状态 1;3;5 表示1,3,5三个宝箱已经开过
index2Score 宝箱开启条件
index2Reward 宝箱开启奖励
lastFreeTime 上次免费抽奖时间戳
allServerGold 全服金币数
lotteryCost 每次抽奖需要消耗的金币数
goodsArray 奖品清单 {
  index 奖品索引
  goodsId 奖品道具
  goodsNum 奖品数量
}

抽奖
treasurebowl.lottery>{"num":10, "useFree":false}
num:抽奖数量
useFree:使用免费

luckyNumListStr 幸运数字列表
itemArray 抽中的奖品 {
  addCount 是抽中了多少个，千万别用count
}

领进度条宝箱
treasurebowl.acceptBoxReward>{"boxIndex":1}
rewardArray 奖励信息

抽奖记录
treasurebowl.lotteryrecord>{}
recordArray {
  time 抽奖时间戳
  goodsId 抽奖获得的道具
  goodsNum 抽奖获得的道具数量
  luckyNumber 幸运数字
  gold 抽奖获得的金币数量 0的时候需要客户端自己屏蔽
}

]]

--[[
176882=聚宝纳福
176883=聚宝纳福活动已开启，参与活动赢取海量金币奖励。
176884=纳福排行
176885=纳福记录
176886=恭喜：{0}服玩家{1}抽中幸运数字{2}，获得奖池金币{3}！
176887=奖金累计
176888=更多奖励
176889=积累纳福积分，开启积分好礼！
176890=纳福奖励
176891=聚宝盆奖励
176892=幸运数字
176893=本期活动排名奖励
176894=可获得当前聚宝盆内{0}金币
176895=纳福积分达到{0}分以上才能领取排行榜奖励
176896=排行榜奖励
176897=聚宝纳福说明
176898=1.活动期间使用金币即可进行纳福，每次纳福都可获得一个奖池中的道具奖励，同时会获得一个幸运数字和1点纳福积分；\n2.活动初始，聚宝盆内拥有{0}金币，全服所有玩家每纳福一次，聚宝盆中金币将会增加{1}金币，聚宝盆中的金币为全服共有；\n3.抽中幸运数字可以获得聚宝盆内不同比例的金币奖励（详情见奖励预览），金币全部被抽取完后聚宝盆金币将重置为初始的{0}金币；\n4.纳福积分达到对应的积分数，可以获得纳福积分宝箱奖励，需要玩家手动领取，活动结束未领取的将视为放弃领奖；\n5.全服纳福积分前100名的玩家，在活动结束之后，将获得一份纳福排行榜奖励，请获得排名的玩家注意查收邮件。ps：纳福积分达到{2}分以上才能领取排行榜奖励；不够积分的玩家，即使在排名奖励范围之内，也无法获得排行榜奖励。
176899=恭喜您
176900=获得纳福奖励
176901=获得幸运数字
176902=我参与聚宝纳福获得{0}*{1},幸运数字：{2}
176903=我参与聚宝纳福获得{0}*{1},幸运数字：{2},获得奖池金币{3}

]]

local RefreshSelfKeys = {
    "free",
    "rewards",
    "score",
    "total_gold"
}

local StringTbl = {
    -- ResPackage                 = "Tournament_face",--动态资源包

}


local MsgConfig = {
    BowlInfo = {"treasurebowl.data",""},
    BowlPray = {"treasurebowl.lottery",""},
    -- ScoreReward = {"treasurebowl.lotteryrecord",""},
    NaFuRecord = {"treasurebowl.lotteryrecord",""},
    BoxReward = {"treasurebowl.acceptboxreward",""},
}


local _instance = nil
function GoldBasinController.getInstance()
    if _instance == nil then
      --dump("GoldBasinController create one")
        _instance = GoldBasinController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GoldBasinController:ctor()
    self.m_onBowlInfoEvent =      utils.getEventClass():new()
    self.m_onBowlPrayEvent =      utils.getEventClass():new()
    self.m_onScoreRewardEvent =      utils.getEventClass():new()
    self.m_onNafuRecordEvent =      utils.getEventClass():new()
    self.m_onBoxRewardEvent = utils.getEventClass():new()

    self.m_onBowlInfoEvent:add(self.onBowInfoResp,self)
    self.m_actId = "57406"
    self:reset()
end

function GoldBasinController:getBowlInfoEvent(  )
    return self.m_onBowlInfoEvent
end

function GoldBasinController:getBowlPrayEvent(  )
    return self.m_onBowlPrayEvent
end

function GoldBasinController:getScoreRewardEvent(  )
    return self.m_onScoreRewardEvent
end

function GoldBasinController:getNafuRecordEvent(  )
    return self.m_onNafuRecordEvent
end

function GoldBasinController:getBoxRewardEvent(  )
    return self.m_onBoxRewardEvent
end

function GoldBasinController:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

function GoldBasinController:isOpen(  )
    return self:_isOpen("m_openFlag","treasure_bowl")
end

function GoldBasinController:isLocalRankOpen( )
    return self:_isOpen("m_localRank","treasure_bowl_local_rank")
end

function GoldBasinController:isGlobalRankOpen( )
    return self:_isOpen("m_globalRank","treasure_bowl_global_rank")
end

-- function GoldBasinController:getLadderInfoEvent(  )
--     return self.m_onLadderInfoEvent
-- end
function GoldBasinController:reset(  )
    self.m_curData = nil
end

function GoldBasinController:purge()
    self:reset()

    -- self.m_onBowlInfoEvent:remove(self.onBowInfoResp,self)
    -- _instance = nil
end

function GoldBasinController:refreshData( res )
    self.m_curData = self.m_curData or {}
    for k,v in pairs(res) do
        self.m_curData[k] = v
    end

    if res.newProcess then
        self.m_curData.process = res.newProcess
    end
  --dump(self.m_curData,"refreshRaceData")
end

--[[
    refresh 处理
]]

--[[
    消息处理
]]


--------------------BowlInfoCmd------------------------------------------
--[[

]]
local BowlInfoCmd = class("BowlInfoCmd", LuaCommandBase)
function BowlInfoCmd:ctor()
  --dump("BowlInfoCmd:ctor()")
    self.super.ctor(self, MsgConfig.BowlInfo[1])
end

function BowlInfoCmd:handleReceive(dict)

    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    --utils.dump(tbl,"BowlInfoCmd:handleReceive~~~~")

    local mgrIns = GoldBasinController.getInstance()
    mgrIns:refreshData(tbl)
    mgrIns.m_onBowlInfoEvent:emit(tbl)
    return true
end

--------------------BowlPrayCmd------------------------------------------
--[[

]]
local BowlPrayCmd = class("BowlPrayCmd", LuaCommandBase)
function BowlPrayCmd.create(prayTimes,isFree,from,adType)
  --dump(prayTimes,"BowlPrayCmd:ctor()" .. from)
    local ret = BowlPrayCmd.new()
    ret:initWithName(MsgConfig.BowlPray[1])
    ret:putParam("num",CCInteger:create(prayTimes))
    ret:putParam("useFree",CCBool:create(isFree))
    if adType then
        ret:putParam("videoType",CCInteger:create(adType))
    end
    ret.m_from = from
    return ret
end

function BowlPrayCmd:handleReceive(dict)
    GameController:call("removeWaitInterface")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    tbl.m_prayFrom = self.m_from
    self:mergeItemAndSkill(tbl)
    --utils.dump(tbl,"BowlPrayCmd:handleReceive~~~~")
    local mgrIns = GoldBasinController.getInstance()
    mgrIns:refreshData(tbl)
    mgrIns.m_onBowlPrayEvent:emit(tbl)
    require("game.controller.LuaAdController").getInstance():setData(tbl)
    return true
end

function BowlPrayCmd:mergeItemAndSkill( tbl )
    if not table.isNilOrEmpty( tbl.skillArray) then
        for _,v in ipairs(tbl.skillArray) do
            local t = {}
            for k1,v1 in pairs(v) do
                t[k1] = v1
            end
            t.itemId = v.skillId
            t.addCount = v.num
            table.insert(tbl.itemArray,t)
        end
    end
end

--------------------NafuRecordCmd------------------------------------------
--[[
]]
local NafuRecordCmd = class("NafuRecordCmd", LuaCommandBase)
function NafuRecordCmd.create()
  --dump("NafuRecordCmd:create()")

    local ret = NafuRecordCmd.new()
    ret:initWithName(MsgConfig.NaFuRecord[1])
    return ret
end

function NafuRecordCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if tbl.recordArray then
        table.sort(tbl.recordArray,function ( f,s )
            return tonumber(f.time) > tonumber(s.time)
        end)
    end
    --utils.dump(tbl,"NafuRecordCmd:handleReceive~~~~")
    GoldBasinController.getInstance().m_onNafuRecordEvent:emit(tbl)
    return true
end

--------------------BoxRewardCmd------------------------------------------
--[[
]]
local BoxRewardCmd = class("BoxRewardCmd", LuaCommandBase)
function BoxRewardCmd.create(boxIndex)
  --dump("BoxRewardCmd:create()")

    local ret = BoxRewardCmd.new()
    ret:initWithName(MsgConfig.BoxReward[1])
    ret:putParam("boxIndex",CCInteger:create(boxIndex))
    return ret
end

function BoxRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if tbl.infoDic and tbl.infoDic.boxIndex then
        local tIns = GoldBasinController.getInstance()

        tIns.m_curData = tIns.m_curData or {}
        if string.isNilOrEmpty(tIns.m_curData.processBoxStr) then
            tIns.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
        else
            tIns.m_curData.processBoxStr = string.format("%s;%s",tIns.m_curData.processBoxStr,tbl.infoDic.boxIndex)
        end
    end
    --utils.dump(tbl,"BoxRewardCmd:handleReceive~~~")
    createTableFlyReward(tbl.rewardArray)
    return true
end

--[[
]]

function GoldBasinController:requestBowlInfo(  )
    BowlInfoCmd.create():send()
end

function GoldBasinController:requestBowlPray( prayTimes,isFree,from )
    prayTimes = prayTimes or 1
    BowlPrayCmd.create(prayTimes,isFree,from):send()
end

function GoldBasinController:reqLuckDrawByAd( adType )
    if adType == AD_TYPE.NAFU_DRAW then
        BowlPrayCmd.create(1,false,"nafu",adType):send()
    end
end

function GoldBasinController:requestNafuRecord(  )
    NafuRecordCmd.create():send()
end

function GoldBasinController:requestBoxReward(  )
    BoxRewardCmd.create():send()
end

--[[
    resp
]]

function GoldBasinController:onBowInfoResp( res )
    --cclog("GoldBasinController:onBowInfoResp")
    self:showMainView(res)
end

function GoldBasinController:tryPray( coinNum,prayNum,costCoin,from )
    if coinNum == 0 then
        self:requestBowlPray(prayNum,not costCoin,from)
        return true
    else
        local _,mygold = utils.getItemNameByItemId(self:getTicketId())
        mygold = mygold and mygold:call("getCNT") or 0
        if mygold >= coinNum  then
            self:requestBowlPray(prayNum,false,from)
            return true
        else
            if self.m_isCheckFlag and self.m_lotteryId then
                local ShopMallController = require("game.shop.ShopMallController")
                -- 注意此处的表是使用 . 语法 的第一个参数
                ShopMallController.buyShopItem({retGetShopItemInfo=function (  )
                    self:tryPray(coinNum,prayNum,costCoin,from)
                    end,m_mallId=ShopMallController.getTicketMallId()},self.m_lotteryId,coinNum)
            else
                local ShopMallController = require("game.shop.ShopMallController")
                ShopMallController.showBuyTicketView(0)
            end
        end
    end
    return false
end

function GoldBasinController:getTicketId(  )
    local t_str = self:getCurrentData("ticketId")
    return t_str and tonumber(t_str) or 36000859
end

--[[
    get data methods
]]

function GoldBasinController:getActEndTime(  )
    return self.m_curData and self.m_curData.endTime and tonumber(self.m_curData.endTime)
end

function GoldBasinController:getCurrentData( key )
    if key then
        return self.m_curData and self.m_curData[key]
    end
    return self.m_curData
end

function GoldBasinController:getItemInBasin(  )

    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("treasure_bowl")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.goods_id] = v
        end
        self.m_itemInBasin = t
    end

    local t_data = self.m_curData.goodsArray
    for _,v in ipairs(t_data) do
        local ld_info = t[v.goodsId]
        if ld_info then
            for k1,v1 in pairs(ld_info) do
                v[k1] = v1
            end
        end
    end

    return t_data
end

function GoldBasinController:makeResReadyById( id )
    if string.isNilOrEmpty(id) or not self:isOpen() or self.m_hadLoadedRes then
        return
    end
    local res = self.m_activityPage
    if not res then
        res = CCCommonUtilsForLua:getGroupByKey("activity_page")
        self.m_activityPage = res
    end
    local pageInfo = res[id]
    if not pageInfo then
        return
    end

    local actId = pageInfo.call_activity
    if not string.isNilOrEmpty(actId) and actId == self.m_actId then
        --cclog("do makeResReadyById %s",id)
        self.m_hadLoadedRes = true
        CCLoadSprite:call("loadDynamicResourceByName", "GoldBasin_face")
        return true
    end

end

function GoldBasinController:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        BoxRewardCmd.create(boxInfo._boxIndex__):send()
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end

function GoldBasinController:getRandkOpenFlag(  )
    return self:isLocalRankOpen() and self:isGlobalRankOpen(),52
end

function GoldBasinController:getLuckyNumConfig( data )
    return data.luckyArray
end

--[[
    ui 相关
]]

function GoldBasinController:tempEntry(  )
    self:requestBowlInfo()
    -- self:showMainView()
end

function GoldBasinController:showMainView( data )
    local view = Drequire("game.activity.GoldBasin.GoldBasinMain"):create(data)
    PopupViewController:addPopupInView(view)
end

function GoldBasinController:showGoldBasinRewardPreview( data )
    local view = Drequire("game.activity.GoldBasin.GoldBasinRewardPreview"):create(data)
    PopupViewController:addPopupInView(view)
end

function GoldBasinController:showNaFuRecord( res )
    --cclog("showNaFuRecord ....")
    local view = Drequire("game.activity.GoldBasin.NaFuRecord"):create(res)
    PopupViewController:addPopupView(view)
end

function GoldBasinController:showNaFuCongra( res )
    local view = Drequire("game.activity.GoldBasin.NaFuCongra"):create(res)
    PopupViewController:addPopupView(view)
end

function GoldBasinController:showRateHelp( res )
    local view = Drequire("game.activity.GoldBasin.BasinRateView"):create(self.m_curData)
    PopupViewController:addPopupView(view)
end

function GoldBasinController:setLotteryId( id )
    self.m_lotteryId = id
end

function GoldBasinController:setCheckFlag( flag )
    self.m_isCheckFlag = flag
end

-- 获取npc的坐标和缩放倍数
function GoldBasinController:getNpcData()
    local _x,_y = unpack(require("game.ImperialScene.ImperialScenePosManager").getInstance():getPosition("GoldBasinNpc"))

    local _xmlScale = 1
    local _scale = tonumber(_xmlScale) or 1

    local _dynamicRes = "Tournament_face"
    return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

function GoldBasinController:createNpc()
    if not self:isOpen() then
        return nil
    end
    return Drequire("game.activity.GoldBasin.GoldBasinNpc"):create()
end

function GoldBasinController:getActId(  )
    return self.m_actId
end

function GoldBasinController:getNumberRate(  )
    local ts = self.m_numberRate
    if not ts then
        local panel_data = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.m_actId)
        if not table.isNilOrEmpty(panel_data) and not string.isNilOrEmpty(panel_data.para1) then
            ts = string.splitNSep(panel_data.para1,"|;")
            for i,v in ipairs(ts) do
                v[2] = v[2] .. '%'
            end
            self.m_numberRate = ts
        end
    end
    return ts
end

function GoldBasinController:getLotteryType(  )
    return require("game.shop.ShopMallController").getTicketType().GoldBasin
end

return GoldBasinController