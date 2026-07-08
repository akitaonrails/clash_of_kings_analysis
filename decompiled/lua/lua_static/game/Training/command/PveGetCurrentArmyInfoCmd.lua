---
--- Created by pengzhou.
--- DateTime: 2018/5/14 下午5:29
---

local PveGetCurrentArmyInfoCmd = class("PveGetCurrentArmyInfoCmd", LuaCommandBase)

--- 领取奖励
function PveGetCurrentArmyInfoCmd:create(callBack, failCallBack )
    -- body
    local ret = PveGetCurrentArmyInfoCmd.new()
    ret:initWithName("newGeneralChall.getChallengeView")

    --Dprint("@@ PveGetCurrentArmyInfoCmd send")

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveGetCurrentArmyInfoCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end

    local tbl, params = self:parseMsg(dict,true)

    --Dprint("@@ PveGetCurrentArmyInfoCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveGetCurrentArmyInfoCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveGetCurrentArmyInfoCmd