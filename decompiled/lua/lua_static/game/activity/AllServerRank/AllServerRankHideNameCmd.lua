---
--- Created by pengzhou.
--- DateTime: 2018/4/27 下午3:17
---

local AllServerRankHideNameCmd = class("TreasureGoldOpenCmd", LuaCommandBase)

function AllServerRankHideNameCmd:create(rankType, callBack, failCallBack )
    -- body

    local ret = AllServerRankHideNameCmd.new()
    ret:initWithName("global.celebrities.hide")
    ret:putParam("hideType", CCInteger:create(tonumber(rankType)))

    Dprint("@@ AllServerRankHideNameCmd",rankType)

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function AllServerRankHideNameCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function AllServerRankHideNameCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
            self._failCallBack(tbl)
    end
end

return AllServerRankHideNameCmd