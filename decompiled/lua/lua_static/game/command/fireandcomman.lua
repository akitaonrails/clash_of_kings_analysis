local FIRE = "army.fire"
local FORT_FIRE = "fort.destory"
local HOSPITAL_FIRE = "hospital.fire"

fireandcomman = class("fireandcomman", LuaCommandBase)

function fireandcomman:create(armyId,num,command)
    if command == nil then
        command = FIRE
    end
	local ret = fireandcomman.new()
    ret:initWithName(command)
	ret:putParam("id",CCString:create(armyId))
    ret:putParam("num",CCInteger:create(num))
	return ret
end

function fireandcomman:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if  cmdname ~= FIRE and cmdname ~= FORT_FIRE and cmdname ~= HOSPITAL_FIRE then
        return false;
    end
    local params = dict:objectForKey("params");
    
    local pStr = params:valueForKey("errorCode"):getCString();
    if pStr ~= "" then
        CCCommonUtilsForLua:call("flyText",getLang(pStr));
    else
        local id = params:valueForKey("id"):getCString();
        local value = params:valueForKey("free"):intValue();
        if cmdname == FIRE then
            local armyInfo = GlobalData:call("getArmyInfoById", id)
            if armyInfo then armyInfo:setProperty("free", value) end
        elseif cmdname == FORT_FIRE then
            local fortList =  GlobalData:call("shared"):getProperty("fortList")
            local fortInfo = fortList[id]
            if fortInfo then fortInfo:setProperty("free",value) end
        elseif cmdname == HOSPITAL_FIRE then
            local treatList = GlobalData:call("shared"):getProperty("treatList")
            local arr = params:objectForKey("hospital")
            for i = 0,arr:count()-1 do
                local dict = arr:objectAtIndex(i)
                local id = dict:valueForKey("id"):getCString()
                local dead = dict:valueForKey("dead"):intValue()
                local treatInfo = treatList[id]
                if treatInfo then treatInfo:setProperty("dead", dead) end
            end
        end
        MyPrint("")
        CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
        CCSafeNotificationCenter:postNotification(MSG_TROOPS_CHANGE)
        CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)
        
    end
    return true;
end