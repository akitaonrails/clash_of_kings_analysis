local Dprint = Dprint

--class
local SpyCmd = class("SpyCmd", LuaCommandBase)

--fields
SpyCmd.callback = nil

--functions
function SpyCmd.create(name, userName, uid, item, callback, heroid, skillid) --cmd|func
    local ret = SpyCmd.new()
    ret:initWithName(name)
    ret.callback = callback
    ret:putParam("uid",CCString:create(uid))
    ret:putParam("item",CCString:create(item))
    ret:putParam("name",CCString:create(userName))
    if heroid and skillid then -- skillid不为空时，加spyType，表示英雄使用技能，与使用道具区分
        ret:putParam('spyType', CCString:create('1'))
        ret:putParam('generalId', CCInteger:create(heroid))
        ret:putParam('skillId', CCString:create(skillid))
    end
    Dprint("SpyCmd | create")
    return ret
end

function SpyCmd.createPetSkill(name, userName, uid, callback, spyType, petId, skillId) --cmd|func
    local ret = SpyCmd.new()
    ret:initWithName(name)
    ret.callback = callback
    ret:putParam("uid",CCString:create(uid))
    ret:putParam("name",CCString:create(userName))
    ret:putParam('spyType', CCString:create(tostring(spyType)))
    ret:putParam('petId', CCString:create(petId))
    ret:putParam('skillId', CCString:create(skillId))
    return ret
end

function SpyCmd:handleReceive( dict )
    Dprint("SpyCmd: handleReceive")


    local params = dict:objectForKey("params")
    if nil == params then
        dump("SpyCmd.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        dump("SpyCmd.create errorCode...")
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    if self.callback ~= nil then
        self.callback(params)
    end

    return true
end

return SpyCmd
