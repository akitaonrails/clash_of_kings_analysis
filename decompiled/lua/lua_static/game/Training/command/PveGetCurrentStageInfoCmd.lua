---
--- Created by pengzhou.
--- DateTime: 2018/5/12 上午11:02
---

--- 当前关卡详细信息
local PveGetCurrentStageInfoCmd = class("PveGetCurrentStageInfoCmd", LuaCommandBase)

function PveGetCurrentStageInfoCmd:create(callBack, failCallBack )
    -- body
    local ret = PveGetCurrentStageInfoCmd.new()
    ret:initWithName("newGeneralChall.getChallengeView")

    --Dprint("@@ PveGetCurrentStageInfoCmd send")

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveGetCurrentStageInfoCmd:handleReceive( dict )

    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end

    local tbl, params = self:parseMsg(dict,true)

    --Dprint("@@ PveGetCurrentStageInfoCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveGetCurrentStageInfoCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveGetCurrentStageInfoCmd