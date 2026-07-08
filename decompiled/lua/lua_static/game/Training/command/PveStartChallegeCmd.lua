---
--- Created by pengzhou.
--- DateTime: 2018/5/12 下午2:14
---

local PveStartChallegeCmd = class("PveStartChallegeCmd", LuaCommandBase)

--- 领取奖励
function PveStartChallegeCmd:create(queueid,army, callBack, failCallBack )
    -- body
    local ret = PveStartChallegeCmd.new()

    ret:initWithName("newGeneralChall.challenge")
    ret:putParam("queueId",CCInteger:create(tonumber(queueid)))--队伍id
    ret:putParam("army",CCString:create(army))--队伍id

    --Dprint("@@ PveStartChallegeCmd send")

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveStartChallegeCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end
    local tbl, params = self:parseMsg(dict,true)

    --Dprint("@@ PveStartChallegeCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveStartChallegeCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveStartChallegeCmd