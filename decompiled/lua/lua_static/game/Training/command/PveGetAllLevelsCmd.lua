---
--- Created by pengzhou.
--- DateTime: 2018/5/15 下午7:18
---

local PveGetAllLevelsCmd = class("PveGetAllLevelsCmd", LuaCommandBase)

--- 领取奖励
function PveGetAllLevelsCmd:create(callBack, failCallBack )
    -- body
    local ret = PveGetAllLevelsCmd.new()
    ret:initWithName("newGeneralChall.getRoadView")

    --Dprint("@@ PveGetAllLevelsCmd send")

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveGetAllLevelsCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end

    local tbl, params = self:parseMsg(dict,true)

    --Dprint("@@ PveGetAllLevelsCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveGetAllLevelsCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveGetAllLevelsCmd