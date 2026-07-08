---
--- Created by pengzhou.
--- DateTime: 2018/5/12 上午11:05
---

local PveReceivedRewardCmd = class("PveReceivedRewardCmd", LuaCommandBase)

--- 领取奖励
function PveReceivedRewardCmd:create(level,callBack, failCallBack )
    -- body
    local ret = PveReceivedRewardCmd.new()
    ret:initWithName("newGeneralChall.receiveReward")
    ret:putParam("stage",CCInteger:create(tonumber(level)))--队伍id

    --Dprint("@@ PveReceivedRewardCmd send")

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveReceivedRewardCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end

    local tbl, params = self:parseMsg(dict,true)

    --Dprint("@@ PveReceivedRewardCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveReceivedRewardCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveReceivedRewardCmd