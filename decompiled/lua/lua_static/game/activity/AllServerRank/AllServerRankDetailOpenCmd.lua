---
--- Created by pengzhou.
--- DateTime: 2018/4/25 下午3:16
---

local AllServerRankDetailOpenCmd = class("TreasureGoldOpenCmd", LuaCommandBase)

function AllServerRankDetailOpenCmd:create(rankType, callBack, failCallBack )
    -- body

    --Dprint("@@ AllServerRankDetailOpenCmd", rankType)

    local ret = AllServerRankDetailOpenCmd.new()
    ret:initWithName("global.celebrities.rank")
    ret:putParam("rankType", CCInteger:create(tonumber(rankType)))

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function AllServerRankDetailOpenCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end 
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function AllServerRankDetailOpenCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    if self._failCallBack then
        self._failCallBack()
    end
end

return AllServerRankDetailOpenCmd