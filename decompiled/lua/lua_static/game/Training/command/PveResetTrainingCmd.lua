---
--- Created by pengzhou.
--- DateTime: 2018/5/11 下午6:37
---

local PveResettrainingCmd = class("PveResettrainingCmd", LuaCommandBase)

function PveResettrainingCmd:create(callBack, failCallBack )
    -- body
    local ret = PveResettrainingCmd.new()
    ret:initWithName("newGeneralChall.resetChallenge")

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveResettrainingCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end

    local tbl, params = self:parseMsg(dict,true)

    --dump(tbl,"PveResettrainingCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveResettrainingCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveResettrainingCmd