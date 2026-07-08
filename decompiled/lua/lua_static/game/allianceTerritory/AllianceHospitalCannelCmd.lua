---
--- Created by pengzhou.
--- DateTime: 2018/4/16 上午10:11
---

-- 服务器定义
--public static final String REQUEST_ID = "alliance.hospital.cancel";
--/**
--* @t|医院伤兵取消治疗
--* @p quid|UtfString|队列id
--* @r|hospital|SFSArray|医院伤兵信息
--*      id|UtfString,dead|int,heal|int,finishtime|long
--*/

local AllianceHospitalCannelCmd = class("AllianceHospitalCannelCmd", LuaCommandBase)

function AllianceHospitalCannelCmd:create(uuid, callBack)
    -- body
    local ret = AllianceHospitalCannelCmd.new()
    ret:initWithName("alliance.hospital.cancel")

    ret:putParam("quid", CCString:create(uuid))

    ret._callBack = callBack

    self.isError = false

    return ret
end

function AllianceHospitalCannelCmd:handleReceive( dict )

    --Dprint("@@ AllianceHospitalCannelCmd rev")
    local tbl, params = self:parseMsg(dict,true)
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function AllianceHospitalCannelCmd:errorCallBack( tbl )
    -- body

    --Dprint("@@ AllianceHospitalCannelCmd err")
    self.isError = true
    -- if self._callBack then
    --     self._callBack(false)
    -- end
end

return AllianceHospitalCannelCmd