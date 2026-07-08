---
--- Created by pengzhou.
--- DateTime: 2018/4/16 上午11:24
---

--public static final String REQUEST_ID = "alliance.hospital.firewounded";
--/**
--* @t|医院伤兵不治疗弄成死亡
--* @p id|UtfString|兵id
--* @p num|int|数量
--* @r|hospital|ISFSObject|医院伤兵信息
--*      id|UtfString,dead|int,heal|int,finishtime|long
--*/

local AllianceHospitalArmyFireCmd = class("AllianceHospitalArmyFireCmd", LuaCommandBase)

function AllianceHospitalArmyFireCmd:create(id ,num, callBack)
    -- body

    --Dprint("@@ AllianceHospitalArmyFireCmd ")
    local ret = AllianceHospitalArmyFireCmd.new()
    ret:initWithName("alliance.hospital.firewounded")

    ret:putParam("id", CCString:create(id))
    ret:putParam("num", CCInteger:create(tonumber(num)))

    ret._callBack = callBack

    self.isError = false

    return ret
end

function AllianceHospitalArmyFireCmd:handleReceive( dict )

    --Dprint("@@ AllianceHospitalArmyFireCmd rev" , self.isError)
    local tbl, params = self:parseMsg(dict,true)
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function AllianceHospitalArmyFireCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    -- if self._callBack then
    --     self._callBack(false)
    -- end
end

return AllianceHospitalArmyFireCmd