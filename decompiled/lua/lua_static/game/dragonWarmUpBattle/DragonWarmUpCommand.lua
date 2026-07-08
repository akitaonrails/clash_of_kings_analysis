local DragonWarmUpCommandCtl = class("DragonWarmUpCommandCtl")

--打开界面，请求比赛信息
local DWUInfoCmd = class("DWUInfoCmd",LuaCommandBase)
function DWUInfoCmd.req()
    local ret = DWUInfoCmd.new()    
    ret:initWithName("dragonbattletrain.getInfo")
    ret:send()
end
function DWUInfoCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    dump(tbl,"hxq command tbl is ")
    DragonWarmUpManager:parseWarmUpData(tbl)
    return true
end

--报名界面信息请求
local DWUSignUpCmd = class("DWUSignUpCmd",LuaCommandBase)
function DWUSignUpCmd.req()
    local ret = DWUSignUpCmd.new()
    ret:initWithName("dragonbattletrain.round")
    ret:send()
  end
  
function DWUSignUpCmd:handleReceive( dict )
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end    
    DragonWarmUpManager:parseSignUpInfo(tbl)
    return true
end

--报名提交
local DWUSignUpSendCmd = class("DWUSignUpSendCmd",LuaCommandBase)
function DWUSignUpSendCmd.req(index)
    local ret = DWUSignUpSendCmd.new()
    ret:initWithName("dragonbattletrain.apply")
    ret:putParam("index",CCInteger:create(index))
    ret.index = index
    ret:send()
  end
  
function DWUSignUpSendCmd:handleReceive( dict )
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    dump(tbl,"hxq tbl is")
    if (tbl.success and tbl.success == "1") then
        DragonWarmUpManager:applySuccess(self.index)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("114004"))        
    end
    return true
end

--出征人员列表请求
local DWUGroupListCmd = class("DWUGroupListCmd",LuaCommandBase)
function DWUGroupListCmd.req()
    local cmd = DWUGroupListCmd.new()
    cmd:initWithName("dragonbattletrain.member")
    cmd:send()
end
function DWUGroupListCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DragonWarmUpManager:parseManagerData(tbl)
end

--出战人员调整 
local DWUGroupChangeCmd = class("DWUGroupChangeCmd",LuaCommandBase)
function DWUGroupChangeCmd.req(uid,state)
    local cmd = DWUGroupChangeCmd.new()
    cmd:initWithName("dragonbattletrain.adjust")
    cmd:putParam("uid",CCString:create(uid))
    cmd:putParam("state",CCInteger:create(state))
    cmd:send()
    dump("hxq dragonbattletrain.adjust command send")
end

function DWUGroupChangeCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    dump(tbl,"hxq tbl is")
    DragonWarmUpManager:parseMamberState(tbl)
end

--请求进入战场
local DWUJoinBattleCmd = class("DWUJoinBattleCmd",LuaCommandBase)
function DWUJoinBattleCmd.req()
    local cmd = DWUJoinBattleCmd.new()
    cmd:initWithName("dragonbattletrain.enter")
    cmd:send()
end
function DWUJoinBattleCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DragonWarmUpManager:enterDragonBattleWorld(tbl)
end

--请求离开战场
local DWULeaveBattleCmd = class("DWULeaveBattleCmd",LuaCommandBase)
function DWULeaveBattleCmd.req()
    local cmd = DWULeaveBattleCmd.new()
    cmd:initWithName("dragonbattletrain.leave")
    cmd:send()
end
function DWULeaveBattleCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DragonWarmUpManager:leaveDragonBattle(tbl)
end

--进入战场后请求进入战场时间和可以出征时间
local DWUReqLimitTimeCmd = class("DWUReqLimitTimeCmd",LuaCommandBase)
function DWUReqLimitTimeCmd.req()
    local cmd = DWUReqLimitTimeCmd.new()
    cmd:initWithName("dragonbattletrain.limit")
    cmd:send()
end
function DWUReqLimitTimeCmd:handleReceive(dict)    
  local tbl,params = self:parseMsg(dict)
  if type(tbl)=='boolean' then
      return tbl
  end
  DragonWarmUpManager:parseBattleLimitInfo(tbl)
end

--点击UI宝箱领奖 
local DWUReqGetRewardCmd = class("DWUReqGetRewardCmd",LuaCommandBase)
function DWUReqGetRewardCmd.req()
    local cmd = DWUReqGetRewardCmd.new()
    cmd:initWithName("dragonbattletrain.receive")
    cmd:send()
end
function DWUReqGetRewardCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    DragonWarmUpManager:parseGetRewardInfo(tbl)
end

----------------------------------DragonWarmUpCommandCtl----------------------------------
--打开界面，请求比赛信息
function DragonWarmUpCommandCtl:reqWarmUpInfo()
    DWUInfoCmd.req()
end

--打开报名界面请求
function DragonWarmUpCommandCtl:reqSignUpInfo()
    DWUSignUpCmd.req()
end
--报名提交
function DragonWarmUpCommandCtl:sendSignUpCmd(index)
    DWUSignUpSendCmd.req(index)
end

--人员调整列表
function DragonWarmUpCommandCtl:reqManagerList()
    DWUGroupListCmd.req()
end
--进行人员调整
function DragonWarmUpCommandCtl:reqMamberAdjust(uid,state)   
    DWUGroupChangeCmd.req(uid,state)
end

--进入战场
function DragonWarmUpCommandCtl:sendEnterBattleCmd()
    DWUJoinBattleCmd.req()
end

--离开战场
function DragonWarmUpCommandCtl:sendLeaveBattleCmd()
    DWULeaveBattleCmd.req()
end

--进入战场请求限制信息
function DragonWarmUpCommandCtl:sendBattleLimitInfoCmd()
    DWUReqLimitTimeCmd.req()
end

--获取宝箱奖励
function DragonWarmUpCommandCtl:sendGetRwdCmd()
    DWUReqGetRewardCmd.req()
end
return DragonWarmUpCommandCtl