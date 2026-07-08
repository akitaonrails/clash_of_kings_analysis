--[[
	战场消息类
	2018.7.2	Awen
]]

-- 请求获取战场基础数据
BattlefieldReqInfoCmd = class("BattlefieldReqInfoCmd", LuaCommandBase)

function BattlefieldReqInfoCmd.req()
    local ret = BattlefieldReqInfoCmd.new()
    ret:initWithName("battlefield.info")
    ret:send()
end

function BattlefieldReqInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'BattlefieldReqInfoCmd:handleReceive')
    BattlefieldController.getInstance():ackInfo(tbl)
    return true
end
----------------------------------------【先祖战场 start】----------------------------------------
-- 请求战绩
AncestralRecordCmd = class("AncestralRecordCmd", LuaCommandBase)
function AncestralRecordCmd.req()
    local cmd = AncestralRecordCmd.new()
    cmd:initWithName('ancestrial.military')
    cmd:send()
end

function AncestralRecordCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    BattlefieldController.getInstance():ackAncestralRecord(dict)
    return true
end

--请求战绩分享数据记录
AncestralShareDataCmd = class("AncestralShareDataCmd",LuaCommandBase)
function AncestralShareDataCmd:req(lastEndTime)
    local cmd = AncestralShareDataCmd.new()
    cmd:initWithName("ancestrial.sharedata")
    cmd:putParam("endTime",CCString:create(lastEndTime))
    cmd:send()
end
function AncestralShareDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    BattlefieldController.getInstance():ackAncestralShareData(dict)  
    return true
end

--成功分享战绩
AncestralShareCmd = class("AncestralShareCmd",LuaCommandBase)
function AncestralShareCmd:req(shareId,endTime)
    local cmd = AncestralShareCmd.new()
    cmd:initWithName("ancestrial.share")
    cmd:putParam("shareId",CCString:create(shareId))
    cmd:putParam("endTime",CCString:create(endTime))
    cmd:send()
end
function AncestralShareCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    BattlefieldController.getInstance():ackAncestralShareBack(dict)  
    return true
end

-- 提交视频流畅度投票
AncestralVoteCmd = class("AncestralVoteCmd", LuaCommandBase)
function AncestralVoteCmd:req(option)
    Dprint('AncestralVoteCmd:req')
    local cmd = AncestralVoteCmd.new()
    cmd:initWithName('ancestrial.videoVote')
    cmd:putParam("option", CCInteger:create(option))
    cmd:send()
end

function AncestralVoteCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'AncestralVoteCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralVote(tbl)
    return true
end

-- 请求申请匹配
AncestralApplyCmd = class("AncestralApplyCmd", LuaCommandBase)
function AncestralApplyCmd.req()
    local cmd = AncestralApplyCmd.new()
    cmd:initWithName('ancestrial.apply')
    cmd:send()
end

function AncestralApplyCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'AncestralApplyCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralApply(tbl)
    return true
end 

-- 请求确认参战
AncestralConfirmCmd = class("AncestralConfirmCmd", LuaCommandBase)
-- int|apply(0同意，1拒绝)
function AncestralConfirmCmd:req(apply)
    Dprint('AncestralConfirmCmd:req')
    local cmd = AncestralConfirmCmd.new()
    cmd:initWithName('ancestrial.confirm')
    cmd:putParam("apply", CCInteger:create(apply))
    self.v_apply = apply
    cmd:send()
end

function AncestralConfirmCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'AncestralConfirmCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralConfirm(tbl,self.v_apply)
    return true
end

-- 请求进入先祖战场
AncestralEnterCmd = class("AncestralEnterCmd", LuaCommandBase)
function AncestralEnterCmd.req()
    Dprint('AncestralEnterCmd.req')
    local cmd = AncestralEnterCmd.new()
    cmd:initWithName('ancestrial.enter')
    cmd:send()
end

function AncestralEnterCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        if tbl then
            GameController:call("removeWaitInterface")
        end
        return tbl
    end

    -- dump(tbl, 'AncestralEnterCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralEnter(tbl)
    return true
end

-- 请求观战
AncestralOBCmd = class('AncestralOBCmd', LuaCommandBase)
function AncestralOBCmd.req()
    Dprint('AncestralOBCmd.req')
    local cmd = AncestralOBCmd.new()
    cmd:initWithName('ancestrial.willob')
    cmd:send()
end

function AncestralOBCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'AncestralOBCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralOB(tbl)
    return true
end

-- 请求将要离开先祖战场
AncestralWillLeaveCmd = class("AncestralWillLeaveCmd", LuaCommandBase)
function AncestralWillLeaveCmd.req()
    Dprint('AncestralWillLeaveCmd.req')
    local cmd = AncestralWillLeaveCmd.new()
    cmd:initWithName('ancestrial.willleave')
    cmd:send()
end

function AncestralWillLeaveCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'AncestralWillLeaveCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralWillLeave(tbl, true)
    return true
end 

-- 请求离开先祖战场
AncestralLeaveCmd = class("AncestralLeaveCmd", LuaCommandBase)
function AncestralLeaveCmd.req()
    Dprint('AncestralLeaveCmd.req')
    local cmd = AncestralLeaveCmd.new()
    cmd:initWithName('ancestrial.leave')
    cmd:send()
end

function AncestralLeaveCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    
    -- dump(tbl, 'AncestralLeaveCmd:handleReceive')
    BattlefieldController.getInstance():ackLeaveAncestral(tbl)
    return true
end    
 

----------------------------------------【先祖战场 end】------------------------------------------ 

----------------------------------------【文明争霸 start】------------------------------------------ 
-- 请求申请匹配
AncestralTestApplyCmd = class("AncestralTestApplyCmd", LuaCommandBase)
function AncestralTestApplyCmd.req()
    local cmd = AncestralTestApplyCmd.new()
    cmd:initWithName('ancestrial.alApply')
    cmd:send()
end

function AncestralTestApplyCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'AncestralTestApplyCmd:handleReceive')
    LuaController:flyHint("", "", getLang("682045"))
    return true
end 


-- 请求进入先祖战场
AncestralTestEnterCmd = class("AncestralTestEnterCmd", LuaCommandBase)
function AncestralTestEnterCmd.req()
    Dprint('AncestralTestEnterCmd.req')
    local cmd = AncestralTestEnterCmd.new()
    cmd:initWithName('ancestrial.alEnter')
    cmd:send()
end

function AncestralTestEnterCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == 'boolean' then
        if tbl then
            GameController:call("removeWaitInterface")
        end
        return tbl
    end

    -- dump(tbl, 'AncestralTestEnterCmd:handleReceive')
    BattlefieldController.getInstance():ackAncestralEnter(tbl)
    return true
end


-- 请求进入先祖战场
AncestralGetArmyCmd = class("AncestralGetArmyCmd", LuaCommandBase)
function AncestralGetArmyCmd.req()
    Dprint('AncestralGetArmyCmd.req')
    local cmd = AncestralGetArmyCmd.new()
    cmd:initWithName('ancestrial.getFreeArmy')
    cmd:send()
end

function AncestralGetArmyCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    -- dump(tbl, 'AncestralGetArmyCmd:handleReceive')
    return true
end

----------------------------------------【文明争霸 end】------------------------------------------ 
