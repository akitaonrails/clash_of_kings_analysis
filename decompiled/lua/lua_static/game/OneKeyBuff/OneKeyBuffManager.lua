OneKeyBuffManager = OneKeyBuffManager or {}
OneKeyBuffManager.m_detailBuffTbl = {}
OneKeyBuffManager.BuffInfo = {}
OneKeyBuffManager.m_statusTimeTbl = {}
--------------------------- 获取信息 ------------------
local OneKeyBuffGetInfoCmd = class("OneKeyBuffGetInfoCmd", LuaCommandBase)
function OneKeyBuffGetInfoCmd.create()
    Dprint("OneKeyBuffGetInfoCmd ")
    local ret = OneKeyBuffGetInfoCmd.new()
    ret:initWithName("onekeybuff.get")
    return ret
end

function OneKeyBuffGetInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(flag, "OneKeyBuffGetInfoCmd:handleReceive -->")
    if (type(flag) == "boolean") then
        Dprint("OneKeyBuffGetInfoCmd error code")
        return flag
    end

    OneKeyBuffManager:refreshCmdInfo(flag)
	--cjy 延迟处理消息请求
	local function getStatusInfo( dt )
	    OneKeyBuffManager:startGetStatusInfo()
	end
	OneKeyBuffManager.schedulerID = cc.Director:getInstance():getScheduler():scheduleScriptFunc(getStatusInfo, 1, false)

    return true
end
------------------------------------------------------

--------------------------- 保存信息 ------------------
local OneKeyBuffSaveInfoCmd = class("OneKeyBuffSaveInfoCmd", LuaCommandBase)
function OneKeyBuffSaveInfoCmd.create(typeId, statusStr)
    Dprint("OneKeyBuffSaveInfoCmd ", typeId, statusStr)
    local ret = OneKeyBuffSaveInfoCmd.new()
    ret:initWithName("onekeybuff.save")
    ret:putParam("statusList", CCString:create(statusStr))
    ret:putParam("type", CCInteger:create(typeId))
    return ret
end

function OneKeyBuffSaveInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(flag, "OneKeyBuffSaveInfoCmd:handleReceive -->")
    if (type(flag) == "boolean") then
        Dprint("OneKeyBuffSaveInfoCmd error code")
        return flag
    end
    OneKeyBuffManager:refreshCmdInfo(flag)
    return true
end
------------------------------------------------------

--------------------------- 使用预设 ------------------
local OneKeyBuffUseInfoCmd = class("OneKeyBuffUseInfoCmd", LuaCommandBase)
function OneKeyBuffUseInfoCmd.create(typeId, coverOld)
    -- Dprint("OneKeyBuffUseInfoCmd ", typeId)
    local ret = OneKeyBuffUseInfoCmd.new()
    ret:initWithName("onekeybuff.use")
    ret:putParam("type", CCInteger:create(typeId))
    ret:putParam("coverOld", CCBool:create(coverOld))
    return ret
end

function OneKeyBuffUseInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(flag, "OneKeyBuffUseInfoCmd:handleReceive -->")
    if (type(flag) == "boolean") then
        Dprint("OneKeyBuffUseInfoCmd error code")
        return flag
    end
    OneKeyBuffManager:refreshCmdInfo(flag)
    
    --cjy 延迟处理消息请求
    local function getStatusInfo( dt )
        OneKeyBuffManager:startGetStatusInfo()
    end
    OneKeyBuffManager.schedulerID = cc.Director:getInstance():getScheduler():scheduleScriptFunc(getStatusInfo, 1, false)
    return true
end
------------------------------------------------------

--------------------------- 改名 ------------------
local OneKeyBuffRenameCmd = class("OneKeyBuffRenameCmd", LuaCommandBase)
function OneKeyBuffRenameCmd.create(typeId, name)
    Dprint("OneKeyBuffRenameCmd ", typeId, name)
    local ret = OneKeyBuffRenameCmd.new()
    ret:initWithName("onekeybuff.rename")
    ret:putParam("name", CCString:create(name))
    ret:putParam("type", CCInteger:create(typeId))
    return ret
end

function OneKeyBuffRenameCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(flag, "OneKeyBuffRenameCmd:handleReceive -->")
    if (type(flag) == "boolean") then
        Dprint("OneKeyBuffRenameCmd error code")
        return flag
    end
    OneKeyBuffManager:refreshCmdInfo(flag)
    return true
end
------------------------------------------------------

function OneKeyBuffManager.purge()
    OneKeyBuffManager.BuffInfo = nil
end

function OneKeyBuffManager.initBuffDataConfigData(dataConfig)
	if nil == dataConfig then
		return
	end
    if OneKeyBuffManager.tempMainTbl ~= nil then
        return
    end
    
    --	魔法学院
    local onekey_buff = dataConfig:objectForKey("onekey_buff")
    if onekey_buff then
        OneKeyBuffManager.m_onekey_buff = dictToLuaTable(onekey_buff)
        local tempTbl = string.split(OneKeyBuffManager.m_onekey_buff.k1, "|")
        local tempShowTbl = {}
        for i=1,tempTbl[2] do
            tempShowTbl[i] = i
        end
        OneKeyBuffManager.tempMainTbl = tempShowTbl
    end
end


function OneKeyBuffManager:refreshDetailBuffData(  )
    -- 时间戳
    local timeTbl = {}
    OneKeyBuffManager.m_statusTimeTbl = {}
    local items = ToolController:call("getInstance"):getProperty("m_statusItems")
    for k,item in pairs(items) do
        if item then 
            local startTime = item:valueForKey("startTime"):doubleValue()
            local endTime = item:valueForKey("endTime"):doubleValue()
            local time = WorldController:call("getTime")
            self.m_time = (endTime - time) / 1000
            max = (endTime - startTime) / 1000
            local data = dictToLuaTable(item)
            -- dump(data, "m_statusItemsm_statusItems")
            -- timeTbl[i] = data
            OneKeyBuffManager.m_statusTimeTbl[data.type2] = data
        end
    end
    -- dump(timeTbl, "timeTbltimeTbl")

    --buffIcon
    local iconTbl = {}
    for c,d in pairs(OneKeyBuffManager.m_statusIdItems) do
        local type2 = CCCommonUtilsForLua:getPropByIdGroup("city_buff", tostring(d), "type")
        local buffName = CCCommonUtilsForLua:getPropByIdGroup("city_buff", tostring(d), "name")
        local buffColor = CCCommonUtilsForLua:getPropByIdGroup("city_buff", tostring(d), "color")
        local buffId = CCCommonUtilsForLua:getPropByIdGroup("city_buff", tostring(d), "id")
        local tempTbl = {}
        tempTbl["buffName"] = buffName
        tempTbl["buffColor"] = buffColor
        tempTbl["buffId"] = buffId
        iconTbl[type2] = tempTbl
    end
    -- dump(iconTbl, "iconTbliconTbliconTbl")

    -- 物品信息
    --<ItemSpec id="108800" order="2" icon="item500" color="4" name="101400" description="101440" tips="137435" type="1"/>
    local tempTbl = {}
    local typeItems = ToolController:call("getInstance"):getProperty("m_typeItems")
    for k,array in pairs(typeItems) do
        if array then
            num = array:count()
            count = num
            for i = 0, num - 1 do
                local continue = false
                local dictInfo = array:objectAtIndex(i)
                local data = dictToLuaTable(dictInfo)
                if not tempTbl[data.type2] then 
                    tempTbl[data.type2] = {}
                end
                if iconTbl[data.type2] then
                    if iconTbl[data.type2].buffName then
                        data.buffName = iconTbl[data.type2].buffName
                    end
                    if iconTbl[data.type2].buffColor then
                        data.buffColor = iconTbl[data.type2].buffColor
                    end
                end
                table.insert(tempTbl[data.type2], data)
            end
        end
    end

    local i = 1
    OneKeyBuffManager.m_detailBuffTbl = {}
    for k,v in pairs(tempTbl) do
        OneKeyBuffManager.m_detailBuffTbl[i] = v
        i = i + 1
    end
    -- dump(OneKeyBuffManager.m_detailBuffTbl, "OneKeyBuffManager.m_detailBuffTbl")
    CCSafeNotificationCenter:postNotification("OneKeyBuffManager_refresh_selectView")
end

function OneKeyBuffManager:startGetStatusInfo(  )
	Dprint("OneKeyBuffManager:startGetStatusInfo")
	if OneKeyBuffManager.schedulerID then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(OneKeyBuffManager.schedulerID)
	end
    --new
    ToolController:call("getInstance"):setProperty("m_typeItems", {})

    self.m_statusIdItems = FunBuildController:call("getCityItemStatus")
    dump(self.m_statusIdItems, " status id items :")

    if self.filter_by_match_show == 1 then --需要过滤，根据march_show判断是否显示该项目
        local tmpStatusIdItems={}
        for i,v in ipairs(self.m_statusIdItems) do
            local march_show = CCCommonUtilsForLua:getPropByIdGroup("city_buff", v, "march_show")
            local select_show = CCCommonUtilsForLua:getPropByIdGroup("city_buff", v, "select_show")
            dump("i="..i.." value="..v.." march_show="..march_show)
            if march_show == "1" and select_show == "1" then
                tmpStatusIdItems[#tmpStatusIdItems + 1]=v
            end
        end
        self.m_statusIdItems=tmpStatusIdItems
    end
    
    local cmd = require("game.command.ShowStatusItemCmd").create(nil)
    cmd:send()
end

function OneKeyBuffManager:refreshCmdInfo( tbl )
--                                              "backList" = {
-- [11:37:30.447][1f51c380][CRI](LUA) $$$ -         1 = {
-- [11:37:30.447][1f51c380][CRI](LUA) $$$ -             "name"       = "123"
-- [11:37:30.447][1f51c380][CRI](LUA) $$$ -             "statusList" = *MAX NESTING*
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -             "type"       = "1"
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -         }
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -         2 = {
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -             "name"       = ""
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -             "statusList" = *MAX NESTING*
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -             "type"       = "2"
-- [11:37:30.448][1f51c380][CRI](LUA) $$$ -         }
-- [11:37:30.449][1f51c380][CRI](LUA) $$$ -         3 = {
-- [11:37:30.449][1f51c380][CRI](LUA) $$$ -             "name"       = ""
-- [11:37:30.449][1f51c380][CRI](LUA) $$$ -             "statusList" = *MAX NESTING*
-- [11:37:30.449][1f51c380][CRI](LUA) $$$ -             "type"       = "3"
-- [11:37:30.449][1f51c380][CRI](LUA) $$$ -         }
-- [11:37:30.449][1f51c380][CRI](LUA) $$$ -     }


    if tbl and tbl.backList then
        dump(tbl.backList, "before --------------")
        OneKeyBuffManager.BuffInfo = {}
        for a,b in pairs(tbl.backList) do
            local tempTbl = {}
            tempTbl.name = b.name
            tempTbl.type = b.type
            local tempStatusList = {}
            for c,d in pairs(b.statusList) do
                local type2 = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(d.itemId), "type2")
                tempStatusList[type2] = d
                d.statusType = type2
            end
            tempTbl.statusList = tempStatusList
            table.insert(OneKeyBuffManager.BuffInfo, tempTbl)
            dump(tempTbl, "tempTbl")
        end
        dump(OneKeyBuffManager.BuffInfo, "OneKeyBuffManager:refreshCmdInfo")
        CCSafeNotificationCenter:postNotification("OneKyeBuff.refreshCmdInfo")  
        --刷新保护结束时间
        if tbl.shieldEndTime then
            local playerInfo = GlobalData:call("getPlayerInfo")
            playerInfo:setProperty("protectTimeStamp", tonumber(tbl.shieldEndTime))
        end
        if tbl.deal then
            for k,v in pairs(tbl.deal) do
                local dict = luaToDict(v)
                ToolController:call("retUseTool", dict)
            end
        end
    end
end

--获取信息
function OneKeyBuffManager.getInfoCmd(  )
    local cmd = OneKeyBuffGetInfoCmd.create()
    cmd:send()
end

--保存信息
function OneKeyBuffManager.saveInfoCmd( typeId, statusStr )
    local cmd = OneKeyBuffSaveInfoCmd.create( typeId, statusStr)
    cmd:send()
end

--使用信息
function OneKeyBuffManager.useInfoCmd(typeId, coverOld)
    local cmd = OneKeyBuffUseInfoCmd.create(typeId, coverOld)
    cmd:send()
end

--改名
function OneKeyBuffManager.renameCmd( typeId, name )
    local cmd = OneKeyBuffRenameCmd.create(typeId, name)
    cmd:send()
end

return OneKeyBuffManager
