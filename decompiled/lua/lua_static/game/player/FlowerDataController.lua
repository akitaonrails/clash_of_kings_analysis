
local FlowerDataController = class("FlowerDataController")
PerFlowerCharmValue = PerFlowerCharmValue or -1

--------------------------- 获取数据 ---------------------------
local GetCharmDataCmd = class("GetCharmDataCmd", LuaCommandBase)
function GetCharmDataCmd.create(callBack)
	dump("GetCharmDataCmd.create+++")
    local ret = GetCharmDataCmd.new()
    ret._callBack = callBack
    ret:initWithName("flower.charm.mine")
    return ret
end

function GetCharmDataCmd:handleReceive(dict)
    dump("GetCharmDataCmd:handleReceive+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        dump(tbl,"GetCharmDataCmd boolean+++?")
        return tbl
    end
    dump(tbl,"GetCharmDataCmd:handleReceive+++",10)
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end
----------------------------------------------------------------


function FlowerDataController:ctor()
	self.msgCharmDataBack = "flower.charm.mine.data.back"
end

function FlowerDataController.initFlowerCharm(charmValue)
    PerFlowerCharmValue=charmValue
end

function FlowerDataController.getPerFlowerCharm(  )
    return PerFlowerCharmValue
end

function FlowerDataController.isFlowerCharmOpen(  )
    return CCCommonUtilsForLua:isFunOpenByKey("flower_charm")
end

-- {
--      "_cok_"          = "900390000054"
--      "addingTime"     = "1517900484"
--      "charmLv"        = "2"
--      "charmValue"     = "571"
--      "lastCharmLv"    = "2"
--      "lastCharmValue" = "571"
--      "residualTime"   = "1105326189"
--  }
function FlowerDataController:pullCharmData()
    dump("FlowerDataController:pullCharmData+++")
    self.allData = {}
    local function callBack(data)
        self:processData(data)
    end
    local cmd = GetCharmDataCmd.create(callBack)
    cmd:send()
end

function FlowerDataController:processData( tbl )
    -- dump(tbl, "FlowerDataController:processData+++",10)
    self.charmTblData = {}
    if tbl then 
        self.charmTblData = tbl
    end
    CCSafeNotificationCenter:call("postNotification", self.msgCharmDataBack)
end

function FlowerDataController:getMaxLv()
    local maxLv = 20
    local xmlData = CCCommonUtilsForLua:getGroupByKey("flower_charm")
    if xmlData then
        for k,v in pairs(xmlData) do
            if atoi(v.charm_lv) > maxLv then
                maxLv = atoi(v.charm_lv)
            end
        end
    end
    return tostring(maxLv)
end

return FlowerDataController