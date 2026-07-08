-- 建筑升级控制器
local BuildUpgradeController = class("BuildUpgradeController")
local _instance = _instance or nil

function BuildUpgradeController.getInstance()
    if not _instance then
        _instance = BuildUpgradeController.new()
    end
    return _instance
end

function BuildUpgradeController:ctor()
    self.m_buildingCfg = {}
    self:lazyInitXmlData()
end

function BuildUpgradeController:purge()
    _instance = nil
end

----------------------------cfg start------------------------------------
function BuildUpgradeController:lazyInitXmlData()
	if not self.initXml then
		self:getBuildingCfg()
		self.initXml = true
	end
end

function BuildUpgradeController:getBuildingCfg()
    if table.isNilOrEmpty(self.m_buildingCfg) then
        self.m_buildingCfg = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("building")
        for k,v in pairs(xmlData or {}) do
            self:parseCfgData(v)
            self.m_buildingCfg[v.id] = v
        end
    end

    return self.m_buildingCfg
end

function BuildUpgradeController:parseCfgData(v)
    if v.power then
        local powerList = {}
        local powerVec = string.split(v.power,";")
        local last = 0
        for index, value in ipairs(powerVec) do
            local levelPower = atoi(value)
            local addPower = levelPower - last
            if index == 1 then
                addPower = 0
            end
            addPower = math.max(addPower, 0)
            powerList[index] = {
                levelPower = levelPower,
                addPower = addPower,
            }
            last = levelPower
        end
        v.powerList = powerList
    end

    if v.star_power then
        local startPowerList = {}
        local startPowerArr = string.splitNSep(v.star_power, "|;" )
        for key, value in pairs(startPowerArr) do
            startPowerList[key] = value[2]
        end
        v.startPowerList = startPowerList
    end

    if v.information then
        v.informationList = self:analyzeInfomation(v)
    end

    -- if v.starInformation then
    --     self:analyzeStarInformation(v)
    -- end

    return v
end

function BuildUpgradeController:analyzeInfomation(v)
    local informationStr = v.information
    local lineItems = string.split(informationStr, "|")
    local list = {}
    local findStr = ""
    for i, lineInfo in ipairs(lineItems) do
        local tempData = {}
        if i == 1 then
            local temp = string.split(lineInfo, ";")
            for i, v in ipairs(temp) do
                if v == "102163" or v == "102263" or v == "102257" then
                    findStr = string.format("%s%s|", findStr, i)
                else
                    table.insert(tempData, v)
                end
            end
        else
            local temp = string.splitNSep(lineInfo,";,")
            for i, tinyItems in ipairs(temp) do
                local cellMsg = ""
                local size = #tinyItems
                if size == 1 then
                    cellMsg = tinyItems[1]
                elseif size == 2 then
                    cellMsg = tinyItems[2]
                elseif size == 3 then
                    cellMsg = tinyItems[2]
                end
                if not string.find(findStr, i.."|") then
                    table.insert(tempData, cellMsg)
                end
            end
        end
        list[i] = tempData
    end
    return list
end

function BuildUpgradeController:analyzeStarInformation(v)
    local starList = {}
    local starInformationStr = v.starInformation
    local lineItems = string.split(starInformationStr, "|")
    -- for i, lineInfo in ipairs(lineItems) do
    -- end
    return starList
end

function BuildUpgradeController:getBuildingCfgById(itemId)
    self:lazyInitXmlData()
    local cfg = self.m_buildingCfg[tostring(itemId)]
    return cfg
end

return BuildUpgradeController
