---
--- Created by pengzhou.
--- DateTime: 2018/5/11 上午10:54
---


local PveSelectTrainingLevelCmd = class("PveSelectTrainingLevelCmd", LuaCommandBase)

function PveSelectTrainingLevelCmd:create(level, callBack, failCallBack )
    -- body
    local ret = PveSelectTrainingLevelCmd.new()
    ret:initWithName("newGeneralChall.setGroup")
    ret:putParam("groupId", CCInteger:create(tonumber(level)))

    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function PveSelectTrainingLevelCmd:handleReceive( dict )
    if (dict:valueForKey("cmd"):getCString() ~= self.name) then
        return false
    end
    local tbl, params = self:parseMsg(dict,true)

    --dump(tbl,"PveSelectTrainingLevelCmd rev")
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function PveSelectTrainingLevelCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    LuaController:flyHint("", "", getLang(tbl.errorCode))
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return PveSelectTrainingLevelCmd