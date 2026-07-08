QuickUpgradeController = class("QuickUpgradeController")


function QuickUpgradeController:ctor()
    local quickBuildingTable = CCCommonUtilsForLua:getGroupByKey("quick_building")

    self.buildingUpgradeGroup = {}
    for k, v in pairs(quickBuildingTable) do
        self.buildingUpgradeGroup[v.groupid] = self.buildingUpgradeGroup[v.groupid] or {}
        local buildingName = getLang(CCCommonUtilsForLua:getPropById(v.buildingid, "name"))
        local buildingIcon = CCCommonUtilsForLua:getPropById(v.buildingid, "pic").."_"..GlobalData:call("shared"):getProperty("contryResType")..".png"
        local toLevel = v.Targetlv
        local buildingID = v.buildingid

        table.insert(self.buildingUpgradeGroup[v.groupid], {
            UpgradeName = buildingName,
            ToLevel = toLevel,
            Icon = buildingIcon,
            UpgradeID = buildingID
            })

    end

    local quickScienceTable = CCCommonUtilsForLua:getGroupByKey("quick_science")

    self.scienceUpgradeGroup = {}
    for k, v in pairs(quickScienceTable) do
        self.scienceUpgradeGroup[v.groupid] = self.scienceUpgradeGroup[v.groupid] or {}
        local scienceName = getLang(CCCommonUtilsForLua:getPropById(v.scienceid, "name"))
        local scienceIcon = CCCommonUtilsForLua:getPropById(v.scienceid, "icon")..".png"
        local toLevel = v.Targetlv
        local scienceID = v.scienceid

        table.insert(self.scienceUpgradeGroup[v.groupid], {
            UpgradeName = scienceName,
            ToLevel = toLevel,
            Icon = scienceIcon,
            UpgradeID = scienceID
            })

    end
end

function QuickUpgradeController:CheckBuildingCanUpgrade(itemID)
    
    local upgradeGroupID = CCCommonUtilsForLua:call("getPropById", tostring(itemID), "type2")
    local errorBuildingName = ""
    for k, v in pairs(self.buildingUpgradeGroup[upgradeGroupID]) do
        if FunBuildController:call("getMaxLvBuildByType", atoi(v.UpgradeID)) == 0 then
            if errorBuildingName == "" then
                errorBuildingName = "["..v.UpgradeName.."]"
            else
                errorBuildingName = errorBuildingName.."["..v.UpgradeName.."]"
            end
        end
    end

    return errorBuildingName
end

function QuickUpgradeController:GetUpgradeDataByItemID(itemID, itemType)
    if itemType == 52 then
        local upgradeGroupID = CCCommonUtilsForLua:call("getPropById", tostring(itemID), "type2")
        return self.buildingUpgradeGroup[tostring(upgradeGroupID)]
    else
        local upgradeGroupID = CCCommonUtilsForLua:call("getPropById", tostring(itemID), "type2")
        return self.scienceUpgradeGroup[tostring(upgradeGroupID)]
    end
end

local __instance = nil 

function QuickUpgradeController.getInstance(  )
    if nil == __instance then
        __instance = QuickUpgradeController.new()
    end
    return __instance
end
