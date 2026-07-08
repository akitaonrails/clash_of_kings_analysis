local MagicWeaponController = class("MagicWeaponController")

local MagicWeaponInstance = nil
function MagicWeaponController.getInstance()
	if MagicWeaponInstance == nil then
		MagicWeaponInstance = MagicWeaponController.new()
        guiCommonGlobal.controllerAutoPurge(MagicWeaponInstance)
	end
	return MagicWeaponInstance
end

function MagicWeaponController:ctor()   
    self.m_magicWeaponListMap = {}
    self.m_weaponLevelMap = {}
    self.m_weaponLevelIdMap = {}
    self.m_runeLevelMap = {}
    self.m_isInit = false
end

function MagicWeaponController:purge() 
    MagicWeaponInstance = nil
end

function MagicWeaponController:requireInitData()
    require("game.MagicWeapon.MagicWeaponCommands"):reqInitData()
end

function MagicWeaponController:requireInitDataAndOpenView()
    require("game.MagicWeapon.MagicWeaponCommands"):reqInitDataAndOpenView()
end

function MagicWeaponController:openMagicWeaponView()
    CCLoadSprite:call("loadDynamicResourceByName", "MagicWeapon_face")
    if not self.m_isInit then
        self:requireInitDataAndOpenView()
    else
        local view = Drequire("game.MagicWeapon.MagicWeaponView"):create()
        PopupViewController:addPopupInView(view)
    end
end

function MagicWeaponController:initServerData(tbl)
    if not tbl then
        return
    end

    self.m_isInit = true

    local weaponList = tbl.magicWeaponList or {}
    self.m_magicWeaponListMap = {}

    local xml = luaXmlController:getGroupByKey("luaxml_magic_weapon")
    local clone = luaXmlController:getCloneLuaXml(xml)
    for _, v in ipairs(weaponList) do
        local weaponId = v.weaponId or v.id
        if weaponId ~= nil then
            self.m_magicWeaponListMap[weaponId] = v
            if clone[weaponId] then 
                v.xmlData = clone[weaponId]
            end
        end
    end

    local xmlData = luaXmlController:getGroupByKey("luaxml_magic_weapon_level")
    local cloneData = luaXmlController:getCloneLuaXml(xmlData)

    self.m_weaponLevelMap = {}
    for _, v in pairs(cloneData) do
        local weaponId = v.magic_weapon
        local level = v.level

        self.m_weaponLevelMap[weaponId] = self.m_weaponLevelMap[weaponId] or {}
        self.m_weaponLevelMap[weaponId][level] = v

        self.m_weaponLevelIdMap[v.id] = v 
    end

    local runeData = luaXmlController:getGroupByKey("luaxml_magic_weapon_rune_level")
    local cloneRuneData = luaXmlController:getCloneLuaXml(runeData)

    self.m_runeLevelMap = {}
    for _, v in pairs(cloneRuneData) do
        local type = v.upgrade_type
        local level = v.level

        self.m_runeLevelMap[type] = self.m_runeLevelMap[type] or {}
        self.m_runeLevelMap[type][level] = v
    end
end

function MagicWeaponController:updateWeaponData(tbl)
    if not tbl or string.isNilOrEmpty(tbl.weaponId) then
        return
    end
    local weaponData = self.m_magicWeaponListMap[tbl.weaponId]
    if weaponData then
        weaponData.level = tbl.level
        weaponData.runeList = tbl.runeList
    end
    CCSafeNotificationCenter:postNotification("MagicWeaponView_onWeaponUpgrade")
end

function MagicWeaponController:updateRuneData(tbl)
    if not tbl or string.isNilOrEmpty(tbl.weaponId) then
        return
    end
    local runeData = tbl.rune
    local weaponData = self.m_magicWeaponListMap[tbl.weaponId]
    if weaponData then
        for i, rune in ipairs(weaponData.runeList) do
            if rune.runePos == runeData.runePos then
                weaponData.runeList[i] = runeData
                break
            end
        end
    end
    CCSafeNotificationCenter:postNotification("MagicWeaponView_onRuneUpgrade")
end

function MagicWeaponController:getWeaponLevelData(weaponId, level)
    return self.m_weaponLevelMap[weaponId][level]
end

function MagicWeaponController:getWeaponLevelDataById(id)
    return self.m_weaponLevelIdMap[id]
end

function MagicWeaponController:getRuneLevelData(type, level)
    return self.m_runeLevelMap[type][level]
end


function MagicWeaponController:getWeaponDataByIndex(index)
    for k, v in pairs(self.m_magicWeaponListMap) do
        if tonumber(v.xmlData.site) == index then
            return v
        end
    end
    return nil
end

function MagicWeaponController:getWeaponDataById(weaponId)
    return self.m_magicWeaponListMap[weaponId]
end

function MagicWeaponController:getWeaponColorBG(color)
    local ColorsBG = {
        [0] = "Common666_jineng_BG_bai.png",
        [1] = "Common666_jineng_BG_lv.png",
        [2] = "Common666_jineng_BG_lan.png",
        [3] = "Common666_jineng_BG_zi.png",
        [4] = "Common666_jineng_BG_cheng.png",
        [5] = "Common666_jineng_BG_jin.png"
    }
    return ColorsBG[tonumber(color)]
end

function MagicWeaponController:getWeaponColorBG2(color)
    local ColorsBG = {
        [0] = "Common666_wupin_BG_bai.png",
        [1] = "Common666_wupin_BG_lv.png",
        [2] = "Common666_wupin_BG_lan.png",
        [3] = "Common666_wupin_BG_zi.png",
        [4] = "Common666_wupin_BG_cheng.png",
        [5] = "Common666_wupin_BG_jin.png"
    }
    return ColorsBG[tonumber(color)]
end

function MagicWeaponController:getWeaponLabelColor(color)
    local Colors = {
        [0] = cc.c3b(255, 255, 255),
        [1] = cc.c3b(132, 233, 170),
        [2] = cc.c3b(61, 164, 198),
        [3] = cc.c3b(156, 100, 174),
        [4] = cc.c3b(208, 124, 68),
        [5] = cc.c3b(255, 182, 0)
    }
    
    return Colors[tonumber(color)]
end

function MagicWeaponController:getWeaponLabelColorStr(color)
    local Colors = {
        [0] = "<c ffffffff>",
        [1] = "<c 84e9aaff>",
        [2] = "<c 3da4c6ff>",
        [3] = "<c 9c64aeff>",
        [4] = "<c d07c44ff>",
        [5] = "<c ffb600ff>"
    }   
    return Colors[tonumber(color)]
end


function MagicWeaponController:getWeaponLevelAttList(weaponData)    
    local curLevel = weaponData.level
    local weaponId = weaponData.weaponId
    local attList = {}

    local index = tonumber(curLevel)

    for i = 1, index do
        local levelData = self.m_weaponLevelMap[weaponId][tostring(i)]
        local attDesVec = string.split(levelData.effect_dialog, "|")
        local attTypeVec = string.split(levelData.effect_value_type, "|")
        local attValueVec = string.split(levelData.effect_value, "|")
        local attSignVec = string.split(levelData.sign, "|")

        for j = 1, #attDesVec do
            local attDes = attDesVec[j]
            local attType = attTypeVec[j] or ""
            local attValue = tonumber(attValueVec[j]) or 0
            local attSign = attSignVec[j] or "0"
            if not attList[attDes] then
                attList[attDes] = {}
                attList[attDes].attDes = attDes
                attList[attDes].value = 0
                attList[attDes].type = attType
                attList[attDes].sign = attSign
            end
            attList[attDes].value = attList[attDes].value + attValue
        end
    end
    local arr = {}
    for _, v in pairs(attList) do
        table.insert(arr, v)
    end

    return arr
end

function MagicWeaponController:getWeaponLevelAttData(weaponId, level)
    local levelData = self.m_weaponLevelMap[weaponId][level]
    if not levelData then
        return nil
    end
    local attDesVec = string.split(levelData.effect_dialog, "|")
    local attTypeVec = string.split(levelData.effect_value_type, "|")
    local attValueVec = string.split(levelData.effect_value, "|")
    local attSignVec = string.split(levelData.sign, "|")

    local attList = {}
    for j = 1, #attDesVec do
        local attDes = attDesVec[j]
        local attType = attTypeVec[j] or ""
        local attValue = tonumber(attValueVec[j]) or 0
        local attSign = attSignVec[j] or "0"
        if not attList[attDes] then
            attList[attDes] = {}
            attList[attDes].attDes = attDes
            attList[attDes].value = 0
            attList[attDes].type = attType
            attList[attDes].sign = attSign
        end
        attList[attDes].value = attList[attDes].value + attValue
    end
    local arr = {}
    for _, v in pairs(attList) do
        table.insert(arr, v)
    end
    return arr
end

function MagicWeaponController:getRuneLevelAttList(runeData)
    local runeId = runeData.runeId
    local level = runeData.runeLevel

    local attList = {}
    local xmlData = luaXmlController:getPropDictByIdGroup("luaxml_magic_weapon_rune", runeId)
    if not xmlData then
        return nil
    end
    local attDesVec = string.split(xmlData.effect_dialog, "|")
    local attTypeVec = string.split(xmlData.effect_value_type, "|")
    local attValueVec = string.split(xmlData.effect_value, "|")
    local attValueAddVec = string.split(xmlData.effect_value_add, "|")
    local attSignVec = string.split(xmlData.sign, "|")

    for j = 1, #attDesVec do
        local attDes = attDesVec[j]
        local attType = attTypeVec[j] or attTypeVec[1] or ""
        local attSign = attSignVec[j] or "0"

        local initValue = tonumber(attValueVec[j]) or 0
        local addValue = tonumber(attValueAddVec[j]) or 0

        local value = (tonumber(level) - 1) * addValue + initValue
        attList[attDes] = {}
        attList[attDes].value = value
        attList[attDes].type = attType
        attList[attDes].attDes = attDes
        attList[attDes].sign = attSign
    end

    local arr = {}
    for _, v in pairs(attList) do
        table.insert(arr, v)
    end
    return arr
end

function MagicWeaponController:getRuneLevelAttData(runeId, level)
    local xmlData = luaXmlController:getPropDictByIdGroup("luaxml_magic_weapon_rune", runeId)
    if not xmlData then
        return nil
    end

    local maxLevel = tonumber(xmlData.max_level) or 0
    if tonumber(level) >= maxLevel then
        return nil
    end

    local attDesVec = string.split(xmlData.effect_dialog, "|")
    local attTypeVec = string.split(xmlData.effect_value_type, "|")
    local attValueAddVec = string.split(xmlData.effect_value_add, "|")
    local attSignVec = string.split(xmlData.sign, "|")

    local attList = {}
    for j = 1, #attDesVec do
        local attDes = attDesVec[j]
        local attType = attTypeVec[j] or attTypeVec[1] or ""
        local attSign = attSignVec[j] or "0"
        local addValue = tonumber(attValueAddVec[j]) or 0
        if not attList[attDes] then
            attList[attDes] = {}
            attList[attDes].attDes = attDes
            attList[attDes].value = 0
            attList[attDes].type = attType
            attList[attDes].sign = attSign
        end
        attList[attDes].value = attList[attDes].value + addValue
    end
    local arr = {}
    for _, v in pairs(attList) do
        table.insert(arr, v)
    end
    return arr
end

function MagicWeaponController:getAllWeaponAttList()
    local map = {}
    for _, weapon in pairs(self.m_magicWeaponListMap) do
        local list = self:getWeaponLevelAttList(weapon)
        for _, data in ipairs(list) do
            if not map[data.attDes] then
                map[data.attDes] = {}
                map[data.attDes].attDes = data.attDes
                map[data.attDes].value = 0
                map[data.attDes].type = data.type
            end
            map[data.attDes].value = map[data.attDes].value + data.value
        end
    end
    local arr = {}
    for _, v in pairs(map) do
        table.insert(arr, v)
    end
    return arr
end

function MagicWeaponController:getAllRuneAttList()
    local map = {}
    for _, weapon in pairs(self.m_magicWeaponListMap) do
        for i, rune in ipairs(weapon.runeList) do
            if rune.lock == "1" then
                local list = self:getRuneLevelAttList(rune)
                if list then
                    for _, data in ipairs(list) do
                        if not map[data.attDes] then
                            map[data.attDes] = {}
                            map[data.attDes].attDes = data.attDes
                            map[data.attDes].value = 0
                            map[data.attDes].type = data.type
                        end
                        map[data.attDes].value = map[data.attDes].value + data.value
                    end
                end
            end
        end 
    end
    local arr = {}
    for _, v in pairs(map) do
        table.insert(arr, v)
    end
    return arr
end

function MagicWeaponController:getWeaponStageAttList(levelData)
    local t = self.m_weaponLevelMap[levelData.magic_weapon]
    if not t or next(t) == nil then
        return {}
    end

    local map = {}
    for _, data in pairs(t) do
        if data.stage == levelData.stage then
            local attDesVec = string.split(data.effect_dialog, "|")
            local attTypeVec = string.split(data.effect_value_type, "|")
            local attValueVec = string.split(data.effect_value, "|")
            local attSignVec = string.split(data.sign, "|")

            for j = 1, #attDesVec do
                local attDes = attDesVec[j]
                local attType = attTypeVec[j] or attTypeVec[1] or ""
                local attValue = tonumber(attValueVec[j]) or 0
                local attSign = attSignVec[j] or "0"
                if not map[attDes] then
                    map[attDes] = {}
                    map[attDes].attDes = attDes
                    map[attDes].value = 0
                    map[attDes].type = attType
                    map[attDes].sign = attSign
                end
                map[attDes].value = map[attDes].value + attValue
            end
        end
    end
    local arr = {}
    for _, v in pairs(map) do
        table.insert(arr, v)
    end
    return arr
end
    

function MagicWeaponController:checkWeaponNotMax(weaponData)
    local curLevel = tonumber(weaponData.level)
    local maxLevel = tonumber(weaponData.xmlData.max_level)
    return curLevel < maxLevel
end

function MagicWeaponController:checkRuneNotMax(weaponData, runeData, runeIndex)
    if runeData.lock == "0" then
        return false
    end

    local levelData = self.m_weaponLevelMap[weaponData.weaponId][weaponData.level]
    if not levelData then
        return false
    end

    local levelStr = levelData.rune_max_level
    local arr = string.split(levelStr, "|")
    if runeIndex > #arr then
        return false
    end

    local maxLevel = tonumber(arr[runeIndex])
    local curLevel = tonumber(runeData.runeLevel)
    
    return curLevel < maxLevel
end

function MagicWeaponController:getRuneCanUpgradeWeaponLevelData(weaponData, runeData, runeIndex)
    -- 符文没解锁或者升不下去时 找能升级的武器的levelData
    local t = {}
    local nextLevel = weaponData.level

    local index = 0
    while true do
        index = index + 1
        if index > 99 then
            -- 防止死循环
            return nil
        end

        nextLevel = tostring(tonumber(nextLevel) + 1)
        local nextData = self.m_weaponLevelMap[weaponData.weaponId][nextLevel]
        if not nextData then
            return nil -- 等级超了 没找到
        end

        local levelStr = nextData.rune_max_level
        local arr = string.split(levelStr, "|")
        if runeIndex > #arr then
            return nil
        end

        local maxLevel = tonumber(arr[runeIndex])
        local curLevel = tonumber(runeData.runeLevel)
        if maxLevel > curLevel then
            return nextData -- 找到了
        end
    end
    return nil
end

function MagicWeaponController:getRuneUnlockWeaponData(weaponId, runeIndex)
    local map = self.m_weaponLevelMap[weaponId]
    for _, data in pairs(map) do
        if data.unlock_rune and runeIndex == tonumber(data.unlock_rune) and weaponId == data.magic_weapon then
            return data
        end
    end
    return nil
end

function MagicWeaponController:checkPowerOpen()
    return isFunOpenByKey('power_show_magic_weapon')
end

function MagicWeaponController:getSystemPower()
    local power = 0

    local data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "All_Magic_Weapon", "formulaIds")

    local idVec = string.split(data, ";") 
    
    local power1 = 0
    local power2 = 0

    for weaponId, weaponData in pairs(self.m_magicWeaponListMap) do
        local levelData = self.m_weaponLevelMap[weaponId][weaponData.level]
        for index, value in ipairs(idVec) do
            if value == "Single_Magic_Weapon" then
                power1 = self:getSingleWeaponPower(levelData) + power1
            elseif value == "Single_Magic_Weapon_Rune" then
                for i, runeData in ipairs(weaponData.runeList) do
                    if runeData.lock == "1" then
                        power2 = self:getSingleRunePower(runeData) + power2
                    end
                end
            end
        end 
    end

    power = power1 + power2
    return power
end

function MagicWeaponController:getSingleWeaponPower(levelData)
	local summary = PowerCtrl:getInstance():getSummary("MagicWeapon")
	local power = summary:summaryWeapon(levelData.id)
	return power
end

function MagicWeaponController:getSingleRunePower(levelData)
    local xmlData = luaXmlController:getPropDictByIdGroup("luaxml_magic_weapon_rune", levelData.runeId)
	local summary = PowerCtrl:getInstance():getSummary("MagicWeapon")
	local power = summary:summaryRune(xmlData.upgrade_type, levelData.runeLevel)
	return power
end

function MagicWeaponController:isItemEnough(consumeStr)
    local consumeArr = string.split(consumeStr, "|")
    for i, consume in ipairs(consumeArr) do
        local vec = string.split(consume, ";")
        if #vec == 2 then
            local itemId = vec[1]
            local needCount = tonumber(vec[2])

            local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
	        local count = info ~= nil and info:call("getCNT") or 0
            if count < needCount then
                return false
            end
        end
    end
    return true
end

function MagicWeaponController:checkWeaponCanUpgrade(weaponId, ignoreItem)
    local weaponData = self:getWeaponDataById(weaponId)
    if not self:checkWeaponNotMax(weaponData) then
        return false
    end
    if ignoreItem then
        return true
    end

    local levelData = self:getWeaponLevelData(weaponData.weaponId, weaponData.level)
    local consumeStr = levelData.item
    if not self:isItemEnough(consumeStr) then
        return false
    end
    return true
end

function MagicWeaponController:checkRuneCanUpgrade(weaponData, runeData, runeIndex, ignoreItem)
    if not self:checkRuneNotMax(weaponData, runeData, runeIndex) then
        return false
    end

    if ignoreItem then
        return true
    end

    local xmlData = luaXmlController:getPropDictByIdGroup("luaxml_magic_weapon_rune", runeData.runeId)
    local levelData = self:getRuneLevelData(xmlData.upgrade_type, runeData.runeLevel)
    local consumeStr = levelData.item
    if not self:isItemEnough(consumeStr) then
        return false
    end
    return true
end

function MagicWeaponController:checkHasCanUpgrade()
    if not self.m_isInit then
        return false
    end
    
    for weaponId, weaponData in pairs(self.m_magicWeaponListMap) do
        if self:checkWeaponCanUpgrade(weaponId, true) then
            return true
        end
        for i, runeData in ipairs(weaponData.runeList) do
            if self:checkRuneCanUpgrade(weaponData, runeData, i, true) then
                return true
            end 
        end
    end
    return false
end


return MagicWeaponController