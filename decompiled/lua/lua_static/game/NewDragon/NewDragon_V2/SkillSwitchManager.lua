local SkillSwitchManager = class("SkillSwitchManager")


--------------切页信息--------------
local reqDataCmd = class("reqDataCmd", LuaCommandBase)
function reqDataCmd:create(uuid)
    local cmd = reqDataCmd.new()
    cmd:initWithName("petDragon.getDragonSkillModelView")
    cmd:putParam("uuid", CCString:create(uuid))
    return cmd
end

function reqDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "reqDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.skillSwitch.data", params)
    return true
end
--------------切页信息--------------

--------------解锁切页--------------
local unlockCmd = class("unlockCmd", LuaCommandBase)
function unlockCmd:create(uuid, page)
    local cmd = unlockCmd.new()
    cmd:initWithName("petDragon.activeSkillPage")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:putParam("page", CCInteger:create(page))
    return cmd
end

function unlockCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "unlockCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.skillSwitch.unlockPage", params)
    return true
end
--------------解锁切页--------------

--------------切换切页--------------
local activeCmd = class("activeCmd", LuaCommandBase)
function activeCmd:create(uuid, page)
    local cmd = activeCmd.new()
    cmd:initWithName("petDragon.oneKeyChangeSkill")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:putParam("page", CCInteger:create(page))
    return cmd
end

function activeCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    if tbl.skillInfo then
        DragonController:call("refreshDragonSkillByUuid", tbl.infoDic.uuid, tbl.skillInfo)
    end

    DragonController:call("initDragonSkill", params)
    LuaController:call("flyHint", "", "", getLang("52034827"))
    -- CCSafeNotificationCenter:postNotification("msg.skillSwitch.data", params)
    return true
end
--------------激活切页--------------

--------------切页改名--------------
local nameCmd = class("nameCmd", LuaCommandBase)
function nameCmd:create(uuid, page, name)
    local cmd = nameCmd.new()
    cmd:initWithName("petDragon.changeSkillPageName")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:putParam("page", CCInteger:create(page))
    cmd:putParam("name", CCString:create(name))
    return cmd
end

function nameCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "nameCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.skillSwitch.name", params)
    return true
end
--------------切页改名--------------

--------------技能替换--------------
local replaceCmd = class("replaceCmd", LuaCommandBase)
function replaceCmd:create(dragonUuid, page, replaceUuid, uuid)
    local cmd = replaceCmd.new()
    cmd:initWithName("petDragon.changePetDragonSkillModel")
    cmd:putParam("dragonUuid", CCString:create(dragonUuid))
    cmd:putParam("page", CCInteger:create(page))
    cmd:putParam("replaceUuid", CCString:create(replaceUuid))
    cmd:putParam("uuid", CCString:create(uuid))
    return cmd
end

function replaceCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then 
        if tbl == true then
            GameController:call("removeWaitInterface")
        end
        return tbl 
    end

    --dump(tbl, "nameCmd handleReceive")
    GameController:call("removeWaitInterface")
    CCSafeNotificationCenter:postNotification("msg.skillSwitch.skill", params)
    CCSafeNotificationCenter:postNotification("dragonSkill_refresh_view")
    
    return true
end
--------------技能替换--------------


function SkillSwitchManager:reqSwitchData(uuid)
    local cmd = reqDataCmd:create(uuid)
    cmd:send()
end

function SkillSwitchManager:unlock(uuid, page)
    local cmd = unlockCmd:create(uuid, page)
    cmd:send()
end

function SkillSwitchManager:active(uuid, page)
    local cmd = activeCmd:create(uuid, page)
    cmd:send()
end

function SkillSwitchManager:changeName(uuid, page, name)
    local cmd = nameCmd:create(uuid, page, name)
    cmd:send()
end

function SkillSwitchManager:replace(dragonUuid, page, replaceUuid, uuid)
    GameController:call("showWaitInterface")
    local cmd = replaceCmd:create(dragonUuid, page, replaceUuid, uuid)
    cmd:send()
end

return SkillSwitchManager

