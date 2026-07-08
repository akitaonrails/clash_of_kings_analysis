
-- LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
Rechare_Legend_Alliance=1  --联盟传奇
Rechare_Legend_Kingdom=2   --王国传奇
Recharge_Legend_Total_Recharge = 3 --总充值
Recharge_Legend_Total_People = 4   --总人数
local uiProto = {["57676"] = "alliance.newServer.recharge.getInfo"}
--------------------------------------联盟充值数据-------------------------------------------
AllianceRechargeGetDataBack = "Alliance_Recharge_Get_Data_Back"
local AllianceRechargeGetDataCmd = class("AllianceRechargeGetDataCmd", LuaCommandBase)
function AllianceRechargeGetDataCmd.create(actId)
    local ret = AllianceRechargeGetDataCmd.new()
    local proto = uiProto[actId] or "alliance.recharge.getInfo"
    ret:initWithName(proto)
    return ret
end

function AllianceRechargeGetDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if not tbl then 
        return true
    end
    -- utils.dump(tbl, "AllianceRechargeGetDataCmd:handleReceive+++ ", 10)
    RechargeLegendController:processAllianceRechargeLegendData(tbl)
    return true
end


--------------------------------------王国累充数据-------------------------------------------
KingdomRechargeGetDataMsg = "kingdom.recharge.getInfo"
local KingdomRechargeGetDataCmd = class("KingdomRechargeGetDataCmd", LuaCommandBase)
function KingdomRechargeGetDataCmd.create()
    local ret = KingdomRechargeGetDataCmd.new()
    ret:initWithName(KingdomRechargeGetDataMsg)
    return ret
end

function KingdomRechargeGetDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if not tbl then 
        return true
    end
    RechargeLegendController:processKingdomRechargeLegendData(tbl)
    return true
end

--------------------------------------联盟累充排行榜数据-------------------------------------------
local AllianceRechargeGetRankDataCmd = class("AllianceRechargeGetRankDataCmd", LuaCommandBase)
function AllianceRechargeGetRankDataCmd.create(rankType, pageNo)
    local ret = AllianceRechargeGetRankDataCmd.new()
    ret:initWithName("alliance.recharge.getRank")
    -- type 1 金币数目 2 充值人数
    ret:putParam("type", CCInteger:create(tonumber(rankType)))
    -- 分页的页号 从 0 开始
    ret:putParam("page", CCInteger:create(tonumber(pageNo)))
    return ret
end

function AllianceRechargeGetRankDataCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= self.name then
        return false
    end
    local params = dict:objectForKey("params")
    if params == nil then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        CCSafeNotificationCenter:call("postNotification", "ALLIANCE_RANK_DATA_FAIL", params)
        return true
    end
    CCSafeNotificationCenter:call("postNotification", "ALLIANCE_RANK_DATA_SUCCESS", params)
    return true
end

RechargeLegendController = class("RechargeLegendController")

function RechargeLegendController:ctor()
	self.LegendType = Rechare_Legend_Alliance
    self.totalPeople = "0"
    self.totalRecharge = "0"
end

--     kingdomCharge(long) 王国充值金币数
--     kingdomNum(int)     王国充值人数
--     userCharge(long)    个人充值金币数
--     rewardCharge(long)  个人领奖到哪个充值档位
--     rewardNum(int)      个人领奖到那个人数档位
--     k1(String)          配置
--     k2(String)          配置
--     k3(String)          配置
--     k4(String)          配置
--     k5(String)          配置
function RechargeLegendController:processKingdomRechargeLegendData(rawData)
    self.rechargeLegendKingdomData = rawData
    CCSafeNotificationCenter:postNotification(KingdomRechargeGetDataMsg)
end

function RechargeLegendController:getKingdomRechargeLegendData()
    if self.rechargeLegendKingdomData then
        return self.rechargeLegendKingdomData
    end
    return nil
end

function RechargeLegendController:initRechargeLegendConfigData( dataConfig )
	if dataConfig then
        local alliance_recharge = dataConfig:objectForKey("alliance_recharge")
        if alliance_recharge then
            alliance_recharge = tolua.cast(alliance_recharge, "CCDictionary")
            self.m_alliance_recharge = dictToLuaTable(alliance_recharge)
        end
    end
end

function RechargeLegendController:getRewardIds()
    return RechargeLegendController.m_alliance_recharge or nil
end

function RechargeLegendController:getTotalRecharge()
    local recharge = 0
    if self.rechargeLegendData then 
        recharge = self.rechargeLegendData.totalRecharge
    end 
    return recharge
end

function RechargeLegendController:getTotalPeople()
    local total = 0
    if self.rechargeLegendData then 
        total = self.rechargeLegendData.totalPeople
    end 
    return total
end

function  RechargeLegendController:getLegendType(  )
    return self.LegendType
end

function RechargeLegendController:setLegendType( type )
    self.LegendType = type
end

function RechargeLegendController:getTitle( )
    local title = ""
    if self.LegendType == Rechare_Legend_Alliance then 
        title = getLang("9200237")
    elseif self.LegendType == Rechare_Legend_Kingdom then 
        title = getLang("9200739")
    end
    return title
end

function RechargeLegendController:getTotalGoldLabelStr( )
    local title = ""
    if self.LegendType == Rechare_Legend_Alliance then 
        title = getLang("9200238")..self.totalRecharge
    elseif self.LegendType == Rechare_Legend_Kingdom then 
        title = getLang("")
    end
    return title
end

function RechargeLegendController:getTotalPeopleLabelStr( )
    local title = ""
    if self.LegendType == Rechare_Legend_Alliance then 
        title = getLang("9200239")..self.totalPeople
    elseif self.LegendType == Rechare_Legend_Kingdom then 
        title = getLang("")
    end
    return title
end

function RechargeLegendController:getActDesLabelStr( )
    local title = getLang("9200243") 
    return title
end

function RechargeLegendController:getActDetailDesLabelStr( )
    local title = getLang("9200242") -- 多行
    return title
end

function RechargeLegendController:getGoldTableViewData( )
    local data = {}
    if self.rechargeLegendData then 
        data = self.rechargeLegendData.boxRecharge
    end
    return data
end

function RechargeLegendController:getAllData( )
    return self.rechargeLegendData or nil
end

function RechargeLegendController:getManTableViewData( )
    local data = {}
    if self.rechargeLegendData then 
        data = self.rechargeLegendData.boxPeople
    end
    return data
end

function RechargeLegendController:processAllianceRechargeLegendData(rawData)
    local function processData(data) 
        -- local function sortfunc(a,b)
        --     return tonumber(a.target) < tonumber(b.target) 
        -- end
        if data and #(data) > 1 then 
            -- table.sort(data, sortfunc)
            if data[1].index then
                table.sort(data,function ( f,s )
                    return tonumber(f.index) < tonumber(s.index)
                end)
            end
            local len  = #(data)
            for i=1,len do  --插入bottom数据
                if i == 1 then 
                    data[1].bottom = "0"
                else
                    data[i].bottom = data[i-1].target
                end
            end
        end
    end
    processData(rawData.boxPeople)
    processData(rawData.boxRecharge)
    self.totalPeople = rawData.totalPeople or "-1"
    self.totalRecharge = rawData.totalRecharge or "-1"
    self.rechargeLegendData = rawData
    -- dump(rawData, "after sort+++")
    -- dump(self.totalPeople..","..self.totalRecharge)
    CCSafeNotificationCenter:postNotification(AllianceRechargeGetDataBack)
end

function RechargeLegendController:pullRechargeLegendViewData( actId)
    if self.LegendType == Rechare_Legend_Alliance then 
        local cmd = AllianceRechargeGetDataCmd.create(actId)
        cmd:send()
    elseif self.LegendType == Rechare_Legend_Kingdom then 
        local cmd = KingdomRechargeGetDataCmd.create()
        cmd:send()
    end
end

function RechargeLegendController:filterRewardId( tbl,res )
    if not table.isNilOrEmpty(tbl) then
        for k,v in ipairs(tbl) do
            -- table.insertUnique(res,v,function ( cur )
            --     return cur.reward == v.reward
            -- end)
            for k,v in ipairs(tbl) do
                table.insert(res,v.reward)
            end
        end
    end
end

function RechargeLegendController:prepareRewardIdsTbl(  )
    if self:isFlagV1Open() then
        if not self.m_rewardIdsTbl then
            self.m_rewardIdsTbl = {}
            if not table.isNilOrEmpty(self.rechargeLegendData) then
                self:filterRewardId(self.rechargeLegendData.boxPeople,self.m_rewardIdsTbl)
                self:filterRewardId(self.rechargeLegendData.boxRecharge,self.m_rewardIdsTbl)
            end
        end
    else
        if not self.m_rewardIdsTbl then
            self.m_rewardIdsTbl = {}
            local tempRewardData = RechargeLegendController:getRewardIds()
            local tempRewardTbl = string.split(tempRewardData.k3, "|")
            if tempRewardTbl then
                for i,v in ipairs(tempRewardTbl) do
                    local tempTbl = string.split(v, ";")
                    if tempTbl and #tempTbl == 2 then
                        table.insert(self.m_rewardIdsTbl, tempTbl[2])
                    end
                end
            end
            local tempRewardTbl2 = string.split(tempRewardData.k4, "|")
            if tempRewardTbl2 then
                for i,v in ipairs(tempRewardTbl2) do
                    local tempTbl = string.split(v, ";")
                    if tempTbl and #tempTbl == 2 then
                        table.insert(self.m_rewardIdsTbl, tempTbl[2])
                    end
                end
            end
        end
    end
end

function RechargeLegendController:checkIsGetReward( )
    self:prepareRewardIdsTbl()
    -- Dprint("checkIsGetReward ")
    -- if not self.m_rewardIdsTbl then
    --     self.m_rewardIdsTbl = {}
    --     local tempRewardData = RechargeLegendController:getRewardIds()
    --     local tempRewardTbl = string.split(tempRewardData.k3, "|")
    --     if tempRewardTbl then
    --         for i,v in ipairs(tempRewardTbl) do
    --             local tempTbl = string.split(v, ";")
    --             if tempTbl and #tempTbl == 2 then
    --                 table.insert(self.m_rewardIdsTbl, tempTbl[2])
    --             end
    --         end
    --     end
    --     local tempRewardTbl2 = string.split(tempRewardData.k4, "|")
    --     if tempRewardTbl2 then
    --         for i,v in ipairs(tempRewardTbl2) do
    --             local tempTbl = string.split(v, ";")
    --             if tempTbl and #tempTbl == 2 then
    --                 table.insert(self.m_rewardIdsTbl, tempTbl[2])
    --             end
    --         end
    --     end
    -- end

    local tempRewardArr = {}
    if not self.m_rewardData then
        self.m_rewardData = {}
    end

    --utils.dump(self.m_rewardIdsTbl,"self.m_rewardIdsTbl,,,")

    local tmp_arr = {}
    for i,v in ipairs(self.m_rewardIdsTbl) do
        table.insertUnique(tmp_arr,v)
    end

    --utils.dump(tmp_arr,"tmp_arr,,,")
    for i,v in ipairs(tmp_arr) do
        -- "50000;250883|300000;250884|500000;250885|1000000;250886|3000000;250887"
        if not self.m_rewardData[v] then
            local rwd = GlobalData:call("getCachedRewardData", v)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(tempRewardArr, v)
            else
                self.m_rewardData[v] = rwdData
            end
        end
    end
    -- 请求奖励
    if #tempRewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", tempRewardArr)
        return false
    else
        return true
    end
end

function RechargeLegendController:getRewardData( )
    return self.m_rewardData or nil
end

function RechargeLegendController:getAllianceRankData(rankType, pageNo)
    local cmd = AllianceRechargeGetRankDataCmd.create(rankType, pageNo)
    cmd:send()
end

function RechargeLegendController:isFlagV1Open(  )
    return true
end

function RechargeLegendController:getViewPath(  )
    return self:isFlagV1Open() and "game.RechargeLegend.RechargeLegendViewV1" or "game.RechargeLegend.RechargeLegendView"
end

function RechargeLegendController:getLimit( rewardLimit,limitKey )
    if self:isFlagV1Open() and not table.isNilOrEmpty(self.rechargeLegendData) then
        assert(self.rechargeLegendData[limitKey],string.format("no %s from server data",limitKey))
        local tKey = "m_" .. limitKey
        local tm = self[tKey]
        if not tm then
            local t = string.splitNSep(self.rechargeLegendData[limitKey],"|;")
            tm = {}
            for k,v in ipairs(t) do
                tm[v[1]] = v[2]
            end
            self[tKey] = tm
        end

        assert(tm[rewardLimit],string.format("no rewardLimit %s find in %s",rewardLimit,limitKey))
        return tm[rewardLimit]
    end
end

function RechargeLegendController:getRankTipConfig( rankName )
    local rd = self.rechargeLegendData
    local cfgArr = rd and rd.rankConfigArray and rd.rankConfigArray[1]
    local tk = rankName == "pay_total_alliance_gold" and "allianceRewardLimit" or "memberRewardLimit"
    return cfgArr and {cfgArr[tk],self.rechargeLegendData.localRefreshTime or 60} or 
    {"2000",self.rechargeLegendData.localRefreshTime or 60}
end

function RechargeLegendController:getUserPayGold(  )
    return self.rechargeLegendData and self.rechargeLegendData.userGold or "0"
end

function RechargeLegendController:getRankLimit( rankName )
    local sd = self.rechargeLegendData

    local rdx = rankName == "pay_total_alliance_gold" and "1" or "2"

    local ra = sd.rankConfigArray and table.find( sd.rankConfigArray,function ( cur )
        return cur.rankType == rdx
    end)
    if ra then
        return {ra.allianceRewardLimit or "50000" , ra.memberRewardLimit or "500"}
    end
    return {"50000","500"}
end

return RechargeLegendController

