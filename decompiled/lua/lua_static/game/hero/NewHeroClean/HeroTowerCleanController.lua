
----------------------------------------------------------------------
HeroTowerCleanInfoBackMsg = "HeroTowerCleanInfo_back_msg"
local HeroTowerCleanInfoCmd = class("HeroTowerCleanInfoCmd", LuaCommandBase)
function HeroTowerCleanInfoCmd.create(fundid)
    dump(fundid, "HeroTowerCleanInfoCmd fundid+++")
    local ret = HeroTowerCleanInfoCmd.new()
    ret:initWithName("newGeneralChall.quickbattle.info")
    return ret
end

function HeroTowerCleanInfoCmd:handleReceive(dict)
    dump("HeroTowerCleanInfoCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        dump(tbl, "error,bool???+++")
        return tbl
    end
    dump(tbl, "HeroTowerCleanInfoCmd:handleReceive+++ ", 10)
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end

----------------------------------------------------------------------
DoHeroTowerCleanBackMsg = "DoHeroTowerCleanBackMsg_back_msg"
DoHeroTowerCleanBackFailMsg = "DoHeroTowerCleanBackMsg_back_fail_msg"
local DoHeroTowerCleanCmd = class("DoHeroTowerCleanCmd", LuaCommandBase)
-- useGold：此字段为1表示消耗金币，为0表示消耗道具
function DoHeroTowerCleanCmd.create(useGold)
    dump(useGold, "DoHeroTowerCleanCmd fundid+++")
    local ret = DoHeroTowerCleanCmd.new()
    ret:initWithName("newGeneralChall.quickbattle")
    if useGold then
        ret:putParam("useGold", CCInteger:create(atoi(useGold)))
    end
    return ret
end

function DoHeroTowerCleanCmd:handleReceive(dict)
    dump("DoHeroTowerCleanCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        dump(tbl, "error,bool???+++")
        CCSafeNotificationCenter:postNotification(DoHeroTowerCleanBackFailMsg)
        return tbl
    end
    dump(tbl, "DoHeroTowerCleanCmd:handleReceive+++ ", 10)
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end
----------------------------------------------------------------------


HeroTowerCleanController = class("HeroTowerCleanController")
 
 _instanceHeroTowerCleanController = _instanceHeroTowerCleanController or nil
function HeroTowerCleanController.getInstance()
    if _instanceHeroTowerCleanController == nil then
        _instanceHeroTowerCleanController = HeroTowerCleanController.new()
    end
    return _instanceHeroTowerCleanController
end

function HeroTowerCleanController:ctor()
    dump("HeroTowerCleanController:ctor+++")
    self.remainItemCount = 0
end

function HeroTowerCleanController:initConfig(dataConfig)
    if dataConfig then
        local _list = dataConfig:objectForKey('hero_test')
        if _list then
            local data = dictToLuaTable(_list)
            if data then
                self.cleanPriceGold = data.k6   --英雄试炼扫荡金币价格
            end
        end
	end	
end

function HeroTowerCleanController:pullHeroTowerCleanInfo()
    dump("HeroTowerCleanController:pullHeroTowerCleanInfo+++")
    local function callbackFun( tbl )
        self:onProcessHeroTowerCleanInfoData(tbl)
    end 
    local cmd = HeroTowerCleanInfoCmd.create()
    cmd.callbackFun = callbackFun
    cmd:send()
end

 -- * @r|remainItemCount|int|剩余扫荡券数量
function HeroTowerCleanController:onProcessHeroTowerCleanInfoData(tbl)
    dump(tbl,"HeroTowerCleanController:onProcessHeroTowerCleanInfoData+++",10)
    self.remainItemCount = tonumber(tbl.remainItemCount) or 0
    CCSafeNotificationCenter:postNotification(HeroTowerCleanInfoBackMsg)
end

-- useGold：此字段为1表示消耗金币，为0表示消耗道具
function HeroTowerCleanController:doHeroTowerClean(useGold)
    dump(useGold, "HeroTowerCleanController:doHeroTowerClean+++")
    local function callbackFun( tbl )
        self:onProcessDoHeroTowerClean(tbl)
    end 
    local cmd = DoHeroTowerCleanCmd.create(useGold)
    cmd.callbackFun = callbackFun
    cmd:send()
end

-- * @p|groupId|Int|难度，1-4
-- * @r|stageReward|array|奖励列表
--      stage|int|关
--      reward|rewardArr|奖励
-- "groupId"         = "1
-- "remainItemCount" = "213571"
 -- "stageReward" = {
 --     1 = {
 --         "reward" = {
 --             1 = {
 --                 "type"  = "7"
 --                 "value" = {
 --                     "count"      = "15"
 --                     "itemId"     = "21258
 --                     "para1"      = "1"
 --                     "rewardAdd"  = "1"
 --                     "uuid"       = "7f4f4
 --                     "vanishTime" = "0"
 --                 }
 --             }
 --             2 = {
 --                 "type"  = "7"
 --                 "value" = {
 --                     "count"      = "2292"
 --                     "itemId"     = "21141
 --                     "para1"      = "109"
 --                     "para2"      = "5000"
 --                     "para3"      = "all"
 --                     "rewardAdd"  = "2"
 --                     "uuid"       = "9432c
 --                     "vanishTime" = "0"
 --                 }
 --             }
 --         }
 --         "stage"  = "1"
 --     }
function HeroTowerCleanController:onProcessDoHeroTowerClean(tbl)
    dump(tbl,"HeroTowerCleanController:onProcessDoHeroTowerClean+++",10)
    -- 4502084={0}试炼第{1}关卡
    -- 4502044=简单试炼
    -- 4502045=普通试炼
    -- 4502046=困难试炼
    -- 52052078=无尽的试炼
    local tblGroupNames = { getLang("4502092"),getLang("4502093"),getLang("4502094"),getLang("52052078") }
    local groupId = tonumber(tbl.groupId)
    for k,item in pairs(tbl.stageReward) do 
        item.titleName = getLang("4502084", tblGroupNames[groupId], item.stage)
        -- 更新背包数据
        if item.reward then
            RewardController:call("retReward", luaToArray(item.reward))
        end
    end
    dump(tbl,"HeroTowerCleanController:onProcessDoHeroTowerClean2+++",10)
    self.tblRewards = tbl.stageReward or {}
    CCSafeNotificationCenter:postNotification(DoHeroTowerCleanBackMsg)

    -- 刷新领主辅助
    require("game.city.CityAssistController").getInstance():setFinish("1")
    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
end

return HeroTowerCleanController











