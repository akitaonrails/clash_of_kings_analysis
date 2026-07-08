---
--- Created by pengzhou.
--- DateTime: 2018/5/16 下午6:43
---

local PveSelectHeroCmd = class("PveSelectHeroCmd", LuaCommandBase)

function PveSelectHeroCmd:create(heroids, callBack, failCallBack )
    -- body
    local ret = PveSelectHeroCmd.new()
    ret:initWithName("newGeneralChall.setQueue")
    ret:putParam("generalIdStrs",CCString:create(heroids))--队伍id

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveSelectHeroCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end

    local tbl, params = self:parseMsg(dict,true)

    --dump(tbl,"PveSelectHeroCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveSelectHeroCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveSelectHeroCmd